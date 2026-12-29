#!/usr/bin/env bash
# instalar.sh: enlaza la configuración de este repo en tu Mac.
#
# Cada archivo queda enlazado (ln -s) donde lo busca su programa, así que lo que
# cambies en el repo rige al instante. Si ya tienes un archivo en ese lugar, no se
# borra: se renombra con .respaldo-AAAAMMDD-HHMMSS. Puedes ejecutarlo las veces que
# quieras: lo que ya está enlazado no se toca.
#
# Uso: ./instalar.sh <parte>...   (sin argumentos muestra la ayuda)

# Va antes que todo lo propio de bash, para avisar si lo abren con zsh o con dash.
if [ -z "${BASH_VERSION:-}" ]; then
  echo "Ejecútalo con bash: ./instalar.sh" >&2
  exit 1
fi

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" >/dev/null && pwd -P)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
PARTS=(kitty zsh nvim yazi fastfetch bat nano)
BACKUP_COUNT=0

# Muestra una ruta con ~ en lugar de tu carpeta personal.
pretty_path() {
  case "$1" in
    "$HOME"/*) printf '%s/%s' '~' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

report() {
  printf '  %-12s %s\n' "$1" "$2"
}

warn() {
  printf '  aviso: %s\n' "$1" >&2
}

die() {
  printf 'instalar.sh: %s\n' "$1" >&2
  exit 1
}

show_help() {
  local config
  config="$(pretty_path "$CONFIG_DIR")"
  cat <<EOF
Uso: ./instalar.sh <parte>...

Enlaza la configuración del repo en tu Mac. Si ya tienes un archivo en ese lugar,
lo renombra con .respaldo-AAAAMMDD-HHMMSS: no borra nada.

Partes:
  kitty      kitty.conf, borders.conf, current-theme.conf, startup.conf, el
             kitten dwindle_split.py y los nombres de paneles y pestañas
             (window_title_bar.py y tab_bar.py), en $config/kitty
  zsh        .zshrc, .zprofile, .p10k.zsh y .hushlogin, en tu carpeta personal
  nvim       la carpeta $config/nvim entera
  yazi       yazi.toml, keymap.toml, theme.toml, init.lua, package.toml y el
             plugin wrap-preview, en $config/yazi; luego instala los demás
             plugins y el tema con ya pkg install
  fastfetch  $config/fastfetch/config.jsonc
  bat        $config/bat/config
  nano       ~/.nanorc
  todo       todas las anteriores

Ejemplos:
  ./instalar.sh todo
  ./instalar.sh kitty zsh

Los programas se instalan aparte, con Homebrew: brew bundle (ver el README).
EOF
}

is_part() {
  local part
  for part in "${PARTS[@]}" todo; do
    [[ "$1" == "$part" ]] && return 0
  done
  return 1
}

# Renombra $1 con .respaldo-<fecha>; si ese nombre ya existe, le suma -1, -2…
back_up() {
  local target="$1" backup n=1
  backup="$target.respaldo-$STAMP"
  while [[ -e "$backup" || -L "$backup" ]]; do
    backup="$target.respaldo-$STAMP-$n"
    n=$((n + 1))
  done
  mv "$target" "$backup"
  BACKUP_COUNT=$((BACKUP_COUNT + 1))
  report "respaldo" "$(pretty_path "$backup")"
}

# Crea la carpeta $1. Si en su lugar, o en el de una carpeta que la contiene, hay un
# archivo o un enlace roto, mkdir no puede crearla: lo respalda antes.
make_dir() {
  local path="$1"
  until [[ -d "$path" ]]; do
    if [[ -e "$path" || -L "$path" ]]; then
      back_up "$path"
      break
    fi
    path="$(dirname "$path")"
  done
  mkdir -p "$1"
}

# Enlaza $1 (ruta dentro del repo) en $2. Si en $2 ya hay otra cosa, la respalda
# antes; si $2 ya lleva al mismo archivo del repo, no hace nada.
link_item() {
  local src="$REPO_DIR/$1" dest="$2"

  [[ -e "$src" ]] || die "falta $1 en el repo"
  # -ef compara el archivo real: cubre el enlace directo y también una carpeta
  # que ya apunta al repo, donde respaldar movería un archivo del propio repo.
  if [[ "$dest" -ef "$src" ]]; then
    report "ya enlazado" "$(pretty_path "$dest")"
    return 0
  fi
  make_dir "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    back_up "$dest"
  fi
  ln -s "$src" "$dest"
  report "enlazado" "$(pretty_path "$dest")"
}

install_kitty() {
  local file
  for file in kitty.conf borders.conf current-theme.conf startup.conf \
    dwindle_split.py window_title_bar.py tab_bar.py; do
    link_item "kitty/$file" "$CONFIG_DIR/kitty/$file"
  done
}

install_zsh() {
  local file
  for file in .zshrc .zprofile .p10k.zsh .hushlogin; do
    link_item "zsh/$file" "$HOME/$file"
  done
  # Sin --keep-zshrc, el instalador de Oh My Zsh cambia tu .zshrc por su plantilla.
  if [[ ! -r "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]]; then
    cat >&2 <<'EOF'
  aviso: falta Oh My Zsh. Instálalo así, para que no reemplace tu .zshrc:
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc
EOF
  fi
}

install_nvim() {
  local backups_before="$BACKUP_COUNT"
  link_item nvim "$CONFIG_DIR/nvim"
  if ((BACKUP_COUNT > backups_before)); then
    warn "si nvim falla al abrir, renombra también ~/.local/share/nvim, donde
         quedaron los plugins de tu configuración anterior"
  fi
}

# Verdadero si $2 es un plugin o un tema que ya pkg instala en la configuración $1:
# una carpeta (no un enlace) que termina en .yazi, dentro de plugins/ o flavors/.
is_yazi_package() {
  local dir="$1" target="$2" parent
  [[ -d "$target" && ! -L "$target" && "$target" == *.yazi ]] || return 1
  parent="$(dirname "$target")"
  [[ "$parent" -ef "$dir/plugins" || "$parent" -ef "$dir/flavors" ]]
}

# Corre ya pkg install en $1 hasta que termine bien, con 10 intentos como mucho.
# Si ya tenías un plugin o el tema con otro contenido, yazi se detiene y pide
# borrarlo o pisarlo con --discard: en lugar de eso, se respalda y se repite.
# Ante cualquier otra falla, muestra el mensaje de ya.
install_yazi_packages() {
  local dir="$1" output target attempt=1
  # Las comillas invertidas son parte del mensaje de yazi, no un comando.
  # shellcheck disable=SC2016
  local pattern='delete it from `([^`]+)`'

  until output="$(YAZI_CONFIG_HOME="$dir" ya pkg install 2>&1)"; do
    target=""
    if [[ $output =~ $pattern ]]; then
      target="${BASH_REMATCH[1]}"
    fi
    if ((attempt == 10)) || ! is_yazi_package "$dir" "$target"; then
      printf '%s\n' "$output" | sed 's/^/    /' >&2
      warn "ya pkg install no terminó; su mensaje está arriba. Cuando lo resuelvas,
         ejecuta de nuevo: ./instalar.sh yazi"
      return 0
    fi
    back_up "$target"
    attempt=$((attempt + 1))
  done
  report "instalados" "los plugins y el tema"
}

# Archivo por archivo y no la carpeta entera: ya pkg install escribe en plugins/
# y flavors/, y eso no debe caer dentro del repo.
install_yazi() {
  local dir="$CONFIG_DIR/yazi" file
  for file in yazi.toml keymap.toml theme.toml init.lua package.toml; do
    link_item "yazi/$file" "$dir/$file"
  done
  link_item yazi/plugins/wrap-preview.yazi "$dir/plugins/wrap-preview.yazi"
  if ! command -v ya >/dev/null 2>&1; then
    warn "no encuentro ya, que viene con yazi; instala yazi y ejecuta: ya pkg install"
    return 0
  fi
  report "instalando" "los plugins y el tema de package.toml (ya pkg install)"
  install_yazi_packages "$dir"
}

install_fastfetch() {
  link_item fastfetch/config.jsonc "$CONFIG_DIR/fastfetch/config.jsonc"
}

install_bat() {
  link_item bat/config "$CONFIG_DIR/bat/config"
}

install_nano() {
  link_item nano/.nanorc "$HOME/.nanorc"
}

main() {
  local arg part requested=" "

  if [[ $# -eq 0 ]]; then
    show_help
    return 0
  fi
  # Primero se revisan todas las partes, para no dejar nada a medias por un error.
  for arg in "$@"; do
    case "$arg" in
      -h | --help | ayuda)
        show_help
        return 0
        ;;
    esac
    if ! is_part "$arg"; then
      printf 'No existe la parte «%s».\n\n' "$arg" >&2
      show_help >&2
      exit 2
    fi
    requested+="$arg "
  done
  if [[ $EUID -eq 0 ]]; then
    die "no lo ejecutes con sudo; los enlaces van en tu carpeta personal"
  fi

  for part in "${PARTS[@]}"; do
    case "$requested" in
      *" $part "* | *" todo "*)
        printf '%s\n' "$part"
        "install_$part"
        ;;
    esac
  done

  printf '\nListo. Cierra la terminal y ábrela de nuevo para ver los cambios.\n'
  if ((BACKUP_COUNT > 0)); then
    printf 'Respaldos: %d (terminan en .respaldo-%s).\n' "$BACKUP_COUNT" "$STAMP"
  fi
}

main "$@"
