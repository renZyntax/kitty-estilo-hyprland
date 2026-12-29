# kitty-estilo-hyprland

[![CI](https://github.com/renZyntax/kitty-estilo-hyprland/actions/workflows/ci.yml/badge.svg)](https://github.com/renZyntax/kitty-estilo-hyprland/actions/workflows/ci.yml)

![kitty abre cinco paneles uno tras otro, con yazi, Neovim, py app.py, pytest y ls, y luego los pasa por sus cinco layouts](docs/demo.gif)

En el GIF, Cmd+Enter abre cada panel, Cmd+flechas pasa de un panel a otro y Cmd+L recorre los cinco layouts.

Con esta configuración, la terminal de mi Mac se maneja como mi Hyprland en Fedora. En kitty, Cmd hace de tecla Super y Cmd+Enter abre un panel nuevo que se acomoda solo, como en el layout dwindle. El panel activo lleva un borde cian y las pestañas hacen de workspaces. Alrededor van zsh, Neovim con LazyVim, yazi, fastfetch, bat y nano, ya configurados.

Lo armé de a pocos, con tutoriales y muchas pruebas, y lo comparto para que no tengas que repetir ese camino. Todo pasa dentro de kitty, así que el repo no instala un gestor de ventanas ni cambia los ajustes de macOS.

## Qué incluye

| Carpeta | Qué trae |
| --- | --- |
| `kitty/` | Los atajos con Cmd, el kitten `dwindle_split.py`, el nombre de cada panel y de cada pestaña, un borde de esquinas redondeadas, cian en el panel activo y rojo en los demás, el tema Night Owl, una estela detrás del cursor y la ventana sin la barra de título de macOS, maximizada al abrir. |
| `zsh/` | Oh My Zsh con su plugin de git, el prompt Powerlevel10k, sugerencias sacadas del historial, resaltado de comandos, `ls` con íconos (eza) y alias cortos. |
| `nvim/` | LazyVim con soporte para Python, TypeScript, C y C++ y JSON, el tema fluoromachine, una portada con banner propio, Harpoon, Undotree, Neo-tree y yazi dentro del editor. |
| `yazi/` | Vista previa de markdown con glow, el estado de git de cada archivo, un filtro que busca mientras escribes y el tema Dracula. |
| `fastfetch/` | Los datos del sistema con el logo de Arch. |
| `bat/` | Las líneas largas ajustadas al ancho de la terminal. |
| `nano/` | Números de línea, ajuste de líneas largas, sangría automática y tabulación de 4 espacios. |
| `Brewfile` | Los programas que instala Homebrew: kitty, Neovim, yazi, fastfetch, bat, nano, eza, Powerlevel10k, los dos plugins de zsh, ripgrep, fd, fzf, lazygit, glow, Node, tree-sitter y pipes.sh. Oh My Zsh se instala aparte. |
| `instalar.sh` | El instalador, que enlaza cada archivo donde lo busca su programa. |
| `tests/` | Las pruebas del kitten `dwindle_split.py`, de las barras de los paneles, de las funciones de C y C++ de zsh y del instalador, que corren con pytest. |

## El kitten dwindle

Hyprland, con su layout dwindle, parte el espacio según su forma: si la ventana activa es más ancha que alta, la nueva aparece a la derecha, y si es más alta que ancha, aparece abajo. kitty también puede elegir solo hacia dónde partir un panel (`launch --location=split`), pero compara columnas contra filas, y como cada celda de texto es más alta que ancha, casi siempre pone el panel nuevo al costado.

El kitten `dwindle_split.py` mide el panel activo en píxeles y decide como Hyprland: a la derecha si es más ancho que alto, o cuadrado, y abajo si es más alto. El panel nuevo abre en la misma carpeta y se queda con el foco, así que al repetir Cmd+Enter sale el patrón derecha, abajo, derecha, abajo. En una ventana apaisada, cinco paneles quedan así, numerados en el orden en que se abrieron:

```text
┌─────────────────────┬─────────────────────┐
│                     │                     │
│                     │                     │
│                     │          2          │
│                     │                     │
│                     │                     │
│          1          ├──────────┬──────────┤
│                     │          │          │
│                     │          │    4     │
│                     │    3     │          │
│                     │          ├──────────┤
│                     │          │    5     │
│                     │          │          │
└─────────────────────┴──────────┴──────────┘
```

Cada pestaña admite hasta 5 paneles, porque con más ya no se lee ninguno: con 5 abiertos, Cmd+Enter no hace nada. El patrón se ve en el layout splits, que es el que kitty usa al abrir; los otros layouts de Cmd+L acomodan los paneles a su manera.

Las pruebas de `tests/test_dwindle_split.py` comprueban las dos decisiones del kitten: hacia dónde abre el panel nuevo y cuándo deja de abrir más. Para correrlas, instala pytest con `brew install pytest` y escribe `pytest` en la carpeta del repo. GitHub también las corre cada vez que se sube un cambio.

## El nombre de cada panel

Cada panel lleva arriba una barra con el programa que corre, su carpeta y, si lo tiene, un título, como `claude · tienda · Carrito` o `nvim · tienda · app.py`. La del panel activo va en cian, igual que su borde, y las de los demás, en un cian más apagado. La sumé porque suelo tener abiertas varias sesiones de Claude y de otros agentes a la vez, y así no las confundo. Sale siempre, también con un solo panel, así que no aparece de golpe cuando abres el segundo.

![Cuatro paneles con su barra. La del activo, en cian, dice nvim · tienda · app.py, y las de los demás, en un cian más apagado, yazi · tienda arriba a la derecha y zsh · tienda en los dos de abajo. Al pie, las pestañas WorkSpace 1, en cian, y 2: notas](docs/captura.png)

El programa sale del proceso que está en primer plano, así que la barra reconoce `claude`, `nvim` o cualquier otro programa sin que configures nada. El título es el nombre que le pongas al panel con Cmd+I o, si no tiene uno, el que ponga el programa. A una sesión de Claude Code puedes darle nombre al abrirla, con `claude -n Carrito`, o después, con `/rename Carrito`. Mientras el shell espera una orden, la barra muestra solo el shell y la carpeta, como `zsh · tienda`.

Con dos o más workspaces aparece la barra de pestañas, donde cada una se llama `WorkSpace` y su número, el de Cmd+1 a Cmd+9. La activa va en cian y las demás, en el cian apagado de las barras. Si le pones nombre a una con Cmd+Shift+I, pasa a mostrar su número y ese nombre, como `2: backend`: así llegas a ella con Cmd+2 sin confundirte de workspace. Las barras de los paneles las arma `kitty/window_title_bar.py`, y las pestañas, `kitty/tab_bar.py`. kitty incorporó las barras por panel en su versión 0.46; si tienes una anterior, actualízala con `brew upgrade --cask kitty`.

## Atajos

### kitty

Están en `kitty/kitty.conf`, cada uno con su comentario. Desde la versión 0.47, kitty vuelve a leer la configuración por su cuenta cada vez que guardas un archivo; con `Ctrl+Cmd+,`, que trae de fábrica, la recargas a mano. El foco sigue al mouse, así que el panel activo es el que tiene el puntero encima.

| Atajo | Qué hace |
| --- | --- |
| Cmd+Enter o Cmd+D | Abre un panel nuevo al estilo dwindle |
| Cmd+Shift+D | Abre un panel nuevo, siempre a la derecha |
| Cmd+W | Cierra el panel activo. Si corre un programa, como Claude Code o nvim, antes pregunta: Y o Enter lo cierran, y N o Esc lo dejan abierto |
| Cmd+flechas | Pasa al panel de al lado |
| Cmd+Shift+flechas | Cambia el tamaño del panel de a un paso |
| Cmd+R | Entra al modo de cambio de tamaño: ajustas con las flechas y sales con Enter o Esc |
| Cmd+B | Empareja el tamaño de los paneles |
| Cmd+Shift+S | Intercambia dos paneles: kitty pone una letra sobre cada uno y eliges con ella |
| Cmd+I | Le pone nombre al panel activo; si lo dejas vacío, vuelve al automático |
| Cmd+L | Pasa al siguiente layout: splits, stack, grid, tall y fat |
| Cmd+Shift+F | Agranda el panel activo a toda la pestaña; al repetirlo, vuelve a su sitio |
| Cmd+T | Abre una workspace nueva en la carpeta actual |
| Cmd+1 a Cmd+9 | Va a la workspace de ese número, si ya existe |
| Cmd+Shift+] y Cmd+Shift+[ | Pasa a la workspace siguiente o a la anterior |
| Cmd+Shift+Enter | Lleva el panel activo a una workspace nueva |
| Ctrl+Cmd+1 a Ctrl+Cmd+9 | Manda el panel activo a la workspace de ese número, si ya existe |
| Cmd+Shift+I | Le pone nombre a la workspace activa, que pasa a verse como `2: backend`; si lo dejas vacío, vuelve a `WorkSpace 2` |

### Neovim

La tecla líder es Espacio, como en LazyVim, y sus atajos de siempre están en [lazyvim.org/keymaps](https://www.lazyvim.org/keymaps). El repo suma o cambia estos:

| Atajo | Qué hace |
| --- | --- |
| Espacio e | Abre o cierra el explorador de archivos (Neo-tree) |
| Espacio f y | Abre yazi en el archivo actual |
| Espacio f Y | Abre yazi en la carpeta de trabajo |
| Espacio h a | Marca el archivo en Harpoon |
| Espacio h h | Abre el menú de Harpoon |
| Espacio 1 a Espacio 4 | Salta al archivo marcado con ese número |
| Espacio u u | Muestra el historial de cambios como un árbol (Undotree) |
| Espacio c h | Alterna entre un .cpp y su .h |

Neovim usa el portapapeles de macOS: lo que copias con `y` lo pegas con Cmd+V en cualquier aplicación, y lo que copias afuera lo pegas con `p`.

Si abres una carpeta, por ejemplo con `nvim .`, aparece yazi para elegir el archivo. Los plugins no se actualizan solos: abre `:Lazy` y pulsa `U` cuando quieras ponerlos al día.

### yazi

Con `~`, yazi muestra todos sus atajos. El repo suma o cambia estos:

| Tecla | Qué hace |
| --- | --- |
| `\` | Muestra u oculta la vista previa |
| `B` | Abre el archivo con bat, a pantalla completa |
| `f` | Filtra la carpeta mientras escribes |

Para copiar la ruta del archivo, yazi ya trae `c` y luego `c`.

### Alias de zsh

| Alias | Qué hace |
| --- | --- |
| `n`, `y`, `b`, `f` | Abren nvim, yazi, bat y fastfetch |
| `py`, `c`, `e`, `o` | Corren python3, clear, exit y open |
| `ls` | Lista con íconos; `lp`, `lt` y `ld` muestran solo los .py, los .txt o las carpetas |
| `uz archivo.zip destino/` | Descomprime con la herramienta de macOS (ditto) |
| `pipes` | Muestra la animación de tuberías de pipes.sh |
| `cpp archivo.cpp`, `x archivo.c` | Compilan con g++ o gcc, corren el programa y borran el ejecutable |
| `run` | Compila juntos todos los .cpp de la carpeta, corre el programa y lo borra |
| `tc nombre` | Crea nombre.cpp y nombre.h |
| `mvclass` | Mueve los .h a Encabezado/ y los .cpp a Origen/; crea la carpeta que falte y pregunta antes de reemplazar un archivo |

También están los alias de git de Oh My Zsh, como `gst`, `gco` y `gl`. Mientras escribes, zsh te sugiere en gris un comando del historial, y la flecha → lo acepta. Con Ctrl+R buscas en el historial escribiendo cualquier parte del comando, y Ctrl+T pega la ruta de un archivo de la carpeta; los dos usan fzf.

## Instalación

Necesitas macOS con [Homebrew](https://brew.sh).

1. Clona el repo en una carpeta donde vaya a quedarse. Los enlaces apuntan ahí, así que si después la mueves tienes que volver a correr el instalador.

   ```sh
   git clone https://github.com/renZyntax/kitty-estilo-hyprland.git ~/kitty-estilo-hyprland
   cd ~/kitty-estilo-hyprland
   ```

2. Instala los programas del `Brewfile`:

   ```sh
   brew bundle
   ```

3. Instala Oh My Zsh con la opción `--keep-zshrc`. Sin ella, su instalador cambia tu `~/.zshrc` por su plantilla.

   ```sh
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --keep-zshrc
   ```

4. Desde la carpeta del repo, enlaza la configuración:

   ```sh
   cd ~/kitty-estilo-hyprland
   ./instalar.sh todo
   ```

   También puedes elegir partes, por ejemplo `./instalar.sh kitty zsh`, y sin argumentos el instalador muestra la ayuda. Si ya tenías un archivo donde va un enlace, lo renombra con `.respaldo-` y la fecha en lugar de borrarlo. Lo que ya está enlazado no lo toca, así que puedes correrlo las veces que quieras. La parte de yazi descarga además sus plugins y su tema con `ya pkg install`, y para eso necesita internet. Si ya tenías alguno de ellos con otro contenido, yazi no lo reemplaza: el instalador lo renombra con `.respaldo-` y vuelve a intentarlo.

5. Cierra la terminal y abre kitty. La primera vez que abras Neovim, LazyVim descarga sus plugins; espera a que termine.

## Cómo personalizarlo

Tus alias privados, las rutas de tus proyectos y tus claves van en `~/.zshrc.local`, que `.zshrc` carga al final. Tu PATH y lo que imprima algo al abrir la terminal van en `~/.zprofile.local`, que `.zprofile` carga antes: si ese texto saliera desde `~/.zshrc.local`, Powerlevel10k lo mostraría con una advertencia. Los dos archivos quedan fuera del repo, así que no se suben por accidente.

`kitten themes` cambia el tema de kitty. Escribe a través de los enlaces, así que el cambio queda en `kitty/current-theme.conf` y `kitty/kitty.conf` del repo. Los colores de los bordes, las barras y las pestañas se mantienen porque están en `kitty/borders.conf`, que kitty lee después del tema; para cambiar uno, edita su línea ahí. Si prefieres los del tema, borra la línea `include borders.conf` al final de `kitty.conf`.

El texto de cada barra de panel va al centro. Para moverlo, cambia `center` por `left` o `right` en la línea `window_title_bar_align` de `kitty/kitty.conf`. Si no quieres las barras, pon `0` en `window_title_bar_min_windows`; con `2`, solo salen cuando hay dos o más paneles a la vista.

Las esquinas redondeadas salen de `window_border_radius`, también en `kitty/kitty.conf`: con `0` quedan rectas, y kitty las trae desde la versión 0.49. El borde que se ve con un solo panel sale de `draw_window_borders_for_single_window`.

`p10k configure` cambia el estilo del prompt, pero borra `~/.p10k.zsh` y escribe uno nuevo en su lugar, de modo que el archivo deja de ser un enlace al repo. Para guardar el nuevo prompt en el repo, corre esto desde su carpeta:

```sh
mv ~/.p10k.zsh zsh/.p10k.zsh && ./instalar.sh zsh
```

La portada de Neovim muestra el banner de `nvim/scripts/logo.sh`, que dice NEOVIM con la V en rojo. Para poner tu nombre, copia ese archivo como `nvim/scripts/logo.local.sh` y cambia la lista `LINES`: la portada usa `logo.local.sh` si existe, y git lo ignora, así que tu banner se queda en tu máquina. Las letras son del tipo ANSI Shadow, que traen los generadores de texto ASCII. El script pinta de rojo las columnas 27 a 35, donde va la V; si cambias el texto, ajusta `ACCENT_START` y `ACCENT_END` a la parte que quieras resaltar. El tema del editor se elige en `nvim/lua/plugins/productivity.lua`.

Neovim no trae ningún asistente de IA. Si quieres uno, abre `:LazyExtras` y actívalo con `x`: LazyVim ofrece, entre otros, Copilot, Codeium, Supermaven, Tabnine, Avante y Claude Code. Tu elección queda anotada en `nvim/lazyvim.json`.

El logo de fastfetch está en `fastfetch/config.jsonc`, en `"logo": {"source": "Arch"}`, y `fastfetch --list-logos` muestra los que trae.

## Cómo volver atrás

Para deshacer una parte, borra el enlace y devuélvele su nombre al respaldo que hizo el instalador. Por ejemplo, con `.zshrc`:

```sh
rm ~/.zshrc
mv ~/.zshrc.respaldo-20261207-153000 ~/.zshrc
```

La fecha del respaldo es la de tu instalación, y el instalador muestra cada respaldo que hace. Borrar un enlace no toca el archivo del repo. En el caso de `~/.config/nvim`, que es un enlace a una carpeta, escribe `rm ~/.config/nvim` tal cual, sin `-r` y sin barra al final.

## Créditos

Este repo usa o adapta el trabajo de:

- [Oh My Zsh](https://ohmyz.sh), para administrar la configuración de zsh.
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k), de romkatv, para el prompt.
- El [starter de LazyVim](https://github.com/LazyVim/starter), de folke, como base de la configuración de Neovim.
- [Night Owl para kitty](https://github.com/Glazy/night-owl-kitty-theme), de Luke Glazebrook, como tema de kitty.
- Los [plugins](https://github.com/yazi-rs/plugins) y el [tema Dracula](https://github.com/yazi-rs/flavors) de yazi-rs.
- [fastfetch](https://github.com/fastfetch-cli/fastfetch), para mostrar los datos del sistema.

Es un desarrollo asistido por IA: lo preparé con Claude, de Anthropic, que me ayudó a revisar cada archivo, corregir lo que no funcionaba, escribir el instalador con sus pruebas y redactar este README.

## Agradecimientos

Aprendí a armar esta configuración con las guías y los videos de:

- [Josean Martinez](https://www.josean.com/), por su [guía para la terminal de macOS](https://www.josean.com/posts/how-to-setup-alacritty-terminal) y sus [dotfiles](https://github.com/josean-dev/dev-environment-files).
- [HolaMundo](https://www.youtube.com/@HolaMundoDev), de Nicolás Schürmann, por sus videos sobre la terminal.
- [FernuDev](https://github.com/FernuDev), por sus videos sobre Linux.
- [Fazt](https://www.youtube.com/@FaztTech), por sus tutoriales de programación, que sigo como guía general.

## Licencia

El repo usa la licencia MIT, que está en `LICENSE`: puedes usarlo, copiarlo y modificarlo, siempre que conserves el aviso de copyright. El tema Night Owl (MIT) y el starter de LazyVim (Apache-2.0, en `nvim/LICENSE`) mantienen las suyas.

## Versiones probadas

macOS 27.2.1 en una Mac con Apple Silicon, kitty 0.51.1, zsh 5.9, Neovim 0.13.0, yazi 26.9.1 y fastfetch 2.72.0. El instalador funciona con el bash 3.2 que trae macOS y con el 5.3 de Homebrew.
