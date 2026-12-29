# .zshrc: zsh con Oh My Zsh, Powerlevel10k, sugerencias, resaltado y alias cortos.
# Lo tuyo (rutas de tus proyectos, alias privados, claves) va en ~/.zshrc.local,
# que este archivo carga al final y que nunca se sube al repo.

# Instant prompt de Powerlevel10k: el prompt aparece al toque mientras carga lo demás.
# Tiene que quedar cerca del inicio; lo que pida datos por teclado va antes de este bloque.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Carpeta de Homebrew: /opt/homebrew en Apple Silicon y /usr/local en Intel.
# .zprofile la define con `brew shellenv`; si no, se asume la de Apple Silicon.
_brew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"

# --- Oh My Zsh ---

# Solo el plugin git (alias como gst, gco, gl). El tema queda vacío porque
# Powerlevel10k se carga más abajo desde Homebrew; así no se carga dos veces.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git)
source "$ZSH/oh-my-zsh.sh"

# Oh My Zsh ya pone el título de la terminal, y lo arma con los alias resueltos: con
# `n app.py`, la barra del panel dice «nvim · carpeta · app.py». Por eso se le pide a
# la integración de kitty que no ponga encima el suyo, que es la orden tal como la
# escribiste; así, además, las barras se redibujan menos veces.
if [[ -n $KITTY_SHELL_INTEGRATION ]] &&
  (( $+functions[omz_termsupport_preexec] )); then
  KITTY_SHELL_INTEGRATION+=" no-title"
fi

# --- Alias cortos ---

alias py='python3'
alias c='clear'
alias n='nvim'
alias b='bat'
alias e='exit'
alias f='fastfetch'
alias y='yazi'
alias o='open'
alias pipes='pipes.sh'
# uz archivo.zip destino/: descomprime con la herramienta de macOS
alias uz='ditto -x -k'

# ls con íconos (eza); con auto salen en la terminal, pero no al mandar la lista a
# otro programa o a un archivo. Los tres de abajo también pasan por eza:
# lp, solo los .py; lt, solo los .txt; ld, solo las carpetas.
alias ls='eza --icons=auto'
alias lp='ls -lha *.py'
alias lt='ls -lha *.txt'
alias ld='ls -lha -d */'

# --- C y C++: compilar, correr y borrar el ejecutable ---

# tc nombre: crea nombre.cpp y nombre.h
tc() {
  if [[ -z $1 ]]; then
    print -u2 "Uso: tc nombre"
    return 1
  fi
  touch "$1.cpp" "$1.h"
}

# _build_and_run compilador nombre archivo...: compila, corre el programa en la
# carpeta actual y devuelve su código de salida. El ejecutable va en una carpeta
# temporal, para no pisar un archivo tuyo que se llame igual, y se borra siempre,
# también si cortas el programa con Ctrl+C.
_build_and_run() {
  local compiler="$1" name="$2" dir
  shift 2
  dir="$(mktemp -d "${TMPDIR:-/tmp}/programa.XXXXXX")" || return 1
  {
    "$compiler" -o "$dir/$name" "$@" && "$dir/$name"
  } always {
    rm -f "$dir/$name"
    rmdir "$dir"
  }
}

# cpp archivo.cpp: compila con g++, corre el programa y borra el ejecutable
cpp() {
  if [[ -z $1 || ${1:r} == "$1" ]]; then
    print -u2 "Uso: cpp archivo.cpp"
    return 1
  fi
  _build_and_run g++ "${1:t:r}" "$1"
}

# x archivo.c: lo mismo, pero con gcc
x() {
  if [[ -z $1 || ${1:r} == "$1" ]]; then
    print -u2 "Uso: x archivo.c"
    return 1
  fi
  _build_and_run gcc "${1:t:r}" "$1"
}

# run: compila juntos todos los .cpp de la carpeta (proyectos con clases), corre y borra
run() {
  _build_and_run g++ app_ejecutable *.cpp
}

# mvclass: ordena un proyecto de C++, con los .h en Encabezado/ y los .cpp en Origen/.
# Crea la carpeta que falte y pregunta antes de reemplazar un archivo.
function mvclass {
  local -a headers=(*.h(N)) sources=(*.cpp(N))
  if (( ! $#headers && ! $#sources )); then
    print -u2 "mvclass: en esta carpeta no hay archivos .h ni .cpp"
    return 1
  fi
  if (( $#headers )); then
    mkdir -p Encabezado && mv -i -- $headers Encabezado/ || return
  fi
  if (( $#sources )); then
    mkdir -p Origen && mv -i -- $sources Origen/
  fi
}

# --- Node con nvm, cargado a demanda ---

# Cargar nvm en cada terminal nueva tarda unos 0,25 s. Aquí Node queda en el PATH desde
# el inicio (la versión más nueva que instalaste con nvm), con las mismas variables que
# pone nvm, y nvm se carga recién la primera vez que lo escribes. Sin nvm no se define
# nada: con el Node de Homebrew, el prompt mostraría «system» todo el tiempo.
if [[ -s $HOME/.nvm/nvm.sh ]]; then
  export NVM_DIR="$HOME/.nvm"
  _nvm_node_bins=("$NVM_DIR"/versions/node/v*/bin(Nn[-1]))
  if (( ${#_nvm_node_bins} )); then
    export NVM_BIN="${_nvm_node_bins[1]}"
    export NVM_INC="${NVM_BIN:h}/include/node"
    # Como nvm: quita las rutas de Node que traiga la shell de afuera, pone la suya
    # primero y solo toca MANPATH si ya viene con algo.
    path=("$NVM_BIN" "${(@)path:#$NVM_DIR/versions/node/*/bin}")
    if [[ -n $MANPATH ]]; then
      manpath=("${NVM_BIN:h}/share/man"
        "${(@)manpath:#$NVM_DIR/versions/node/*/share/man}")
      export MANPATH
    fi
  fi
  unset _nvm_node_bins
  nvm() {
    unset -f nvm
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi

# PATH sin carpetas repetidas: si una ya estaba, queda donde apareció primero.
typeset -U path

# --- Búsqueda en el historial ---

# fzf: Ctrl+R busca en el historial mientras escribes y Ctrl+T pega la ruta de un
# archivo de la carpeta.
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# --- Prompt y plugins ---

# Powerlevel10k. Para cambiar su estilo: p10k configure (reescribe ~/.p10k.zsh).
[[ -r "$_brew_prefix/share/powerlevel10k/powerlevel10k.zsh-theme" ]] &&
  source "$_brew_prefix/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Sugerencias en gris sacadas del historial; la flecha → las acepta.
[[ -r "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Lo tuyo, fuera del repo. Va antes del resaltado para que este también lo cubra.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

# Resaltado de sintaxis: tiene que ir al final, como pide su README.
[[ -r "$_brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "$_brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

unset _brew_prefix
