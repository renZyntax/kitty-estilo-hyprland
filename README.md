# kitty-estilo-hyprland

Con esta configuración, la terminal de mi Mac se maneja como mi Hyprland de Linux. En kitty, Cmd hace de tecla Super y Cmd+Enter abre un panel nuevo que se acomoda solo, como en el layout dwindle. El panel activo lleva un borde cian y las pestañas hacen de workspaces. Alrededor van zsh, Neovim con LazyVim, yazi, fastfetch, bat y nano, ya configurados.

Lo armé de a pocos, con tutoriales y muchas pruebas, y lo comparto para que no tengas que repetir ese camino. Todo pasa dentro de kitty, así que el repo no instala un gestor de ventanas ni cambia los ajustes de macOS.

## Qué incluye

| Carpeta | Qué trae |
| --- | --- |
| `kitty/` | Los atajos con Cmd, el kitten `dwindle_split.py`, un borde cian en el panel activo y rojo en los demás, el tema Night Owl, una estela detrás del cursor y la ventana sin barra de título, maximizada al abrir. |
| `zsh/` | Oh My Zsh con su plugin de git, el prompt Powerlevel10k, sugerencias sacadas del historial, resaltado de comandos, `ls` con íconos (eza) y alias cortos. |
| `nvim/` | LazyVim con soporte para Python, TypeScript, C y C++ y JSON, el tema fluoromachine, una portada con banner propio, Harpoon, Undotree, Neo-tree y yazi dentro del editor. |
| `yazi/` | Vista previa de markdown con glow, el estado de git de cada archivo, un filtro que busca mientras escribes y el tema Dracula. |
| `fastfetch/` | Los datos del sistema con el logo de Arch. |
| `bat/` | Las líneas largas ajustadas al ancho de la terminal. |
| `nano/` | Números de línea, ajuste de líneas largas, sangría automática y tabulación de 4 espacios. |
| `Brewfile` | Los programas que instala Homebrew: kitty, Neovim, yazi, fastfetch, bat, nano, eza, Powerlevel10k, los dos plugins de zsh, ripgrep, fd, fzf, lazygit, glow, zoxide, Node, tree-sitter, tmux, zellij, pipes.sh y la fuente Meslo Nerd Font. Oh My Zsh se instala aparte. |
| `instalar.sh` | El instalador, que enlaza cada archivo donde lo busca su programa. |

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

## Atajos

### kitty

Están en `kitty/kitty.conf`, cada uno con su comentario. Además, `Ctrl+Cmd+,`, que kitty trae de fábrica, recarga la configuración después de editarla. El foco sigue al mouse, así que el panel activo es el que tiene el puntero encima.

| Atajo | Qué hace |
| --- | --- |
| Cmd+Enter o Cmd+D | Abre un panel nuevo al estilo dwindle |
| Cmd+Shift+D | Abre un panel nuevo, siempre a la derecha |
| Cmd+W | Cierra el panel activo |
| Cmd+flechas | Pasa al panel de al lado |
| Cmd+Shift+flechas | Cambia el tamaño del panel de a un paso |
| Cmd+R | Entra al modo de cambio de tamaño: ajustas con las flechas y sales con Enter o Esc |
| Cmd+B | Empareja el tamaño de los paneles |
| Cmd+Shift+S | Intercambia dos paneles: kitty pone una letra sobre cada uno y eliges con ella |
| Cmd+L | Pasa al siguiente layout: splits, stack, grid, tall y fat |
| Cmd+T | Abre una workspace nueva en la carpeta actual |
| Cmd+1 a Cmd+9 | Va a la workspace de ese número, si ya existe |
| Cmd+Shift+] y Cmd+Shift+[ | Pasa a la workspace siguiente o a la anterior |
| Cmd+Shift+Enter | Lleva el panel activo a una workspace nueva |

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
| `t`, `z` | Abren tmux y zellij |
| `py`, `c`, `e`, `o` | Corren python3, clear, exit y open |
| `ls` | Lista con íconos; `lp`, `lt` y `ld` muestran solo los .py, los .txt o las carpetas |
| `uz archivo.zip destino/` | Descomprime con la herramienta de macOS (ditto) |
| `pipes` | Muestra la animación de tuberías de pipes.sh |
| `cpp archivo.cpp`, `x archivo.c` | Compilan con g++ o gcc, corren el programa y borran el ejecutable |
| `run` | Compila juntos todos los .cpp de la carpeta, corre el programa y lo borra |
| `tc nombre` | Crea nombre.cpp y nombre.h |
| `mvclass` | Mueve los .h a Encabezado/ y los .cpp a Origen/ |

También están los alias de git de Oh My Zsh, como `gst`, `gco` y `gl`. Mientras escribes, zsh te sugiere en gris un comando del historial, y la flecha → lo acepta.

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

   También puedes elegir partes, por ejemplo `./instalar.sh kitty zsh`, y sin argumentos el instalador muestra la ayuda. Si ya tenías un archivo donde va un enlace, lo renombra con `.respaldo-` y la fecha en lugar de borrarlo. Lo que ya está enlazado no lo toca, así que puedes correrlo las veces que quieras. La parte de yazi descarga además sus plugins y su tema con `ya pkg install`, y para eso necesita internet.

5. Cierra la terminal y abre kitty. La primera vez que abras Neovim, LazyVim descarga sus plugins; espera a que termine.

## Cómo personalizarlo

Tus alias privados, las rutas de tus proyectos y tus claves van en `~/.zshrc.local`. `.zshrc` lo carga al final, y como ese archivo queda fuera del repo, no se sube por accidente.

`kitten themes` cambia el tema de kitty. Escribe a través de los enlaces, así que el cambio queda en `kitty/current-theme.conf` y `kitty/kitty.conf` del repo. Los bordes cian y rojo se mantienen porque están en `kitty/borders.conf`, que kitty lee después del tema. Si prefieres los del tema, borra la línea `include borders.conf` al final de `kitty.conf`.

`p10k configure` cambia el estilo del prompt, pero borra `~/.p10k.zsh` y escribe uno nuevo en su lugar, de modo que el archivo deja de ser un enlace al repo. Para guardar el nuevo prompt en el repo, corre esto desde su carpeta:

```sh
mv ~/.p10k.zsh zsh/.p10k.zsh && ./instalar.sh zsh
```

El banner de la portada de Neovim es la lista `LINES` de `nvim/scripts/logo.sh`. El script pinta de rojo las columnas 26 a 33, donde va la Z, y el resto en otro color. Si cambias el texto, ajusta `Z_START` y `Z_END` a la parte que quieras resaltar. El tema del editor se elige en `nvim/lua/plugins/productivity.lua`.

El logo de fastfetch está en `fastfetch/config.jsonc`, en `"logo": {"source": "Arch"}`, y `fastfetch --list-logos` muestra los que trae.

## Cómo volver atrás

Para deshacer una parte, borra el enlace y devuélvele su nombre al respaldo que hizo el instalador. Por ejemplo, con `.zshrc`:

```sh
rm ~/.zshrc
mv ~/.zshrc.respaldo-20261207-153000 ~/.zshrc
```

La fecha del respaldo es la de tu instalación, y el instalador muestra cada respaldo que hace. Borrar un enlace no toca el archivo del repo. En el caso de `~/.config/nvim`, que es un enlace a una carpeta, escribe `rm ~/.config/nvim` tal cual, sin `-r` y sin barra al final.

## Créditos

No seguí una sola configuración. De cada tutorial tomaba lo que más me gustaba y lo probaba en mi Mac, y cuando malograba algo, buscaba en qué fallaba. Así fui aprendiendo. Estas son las guías y los canales que más me sirvieron:

- [Josean Martinez](https://www.josean.com/posts/how-to-setup-alacritty-terminal). Su guía para dejar a punto la terminal de macOS me enseñó a instalar Powerlevel10k, la fuente Meslo Nerd Font y los plugins de sugerencias y resaltado de zsh. El `ls` con eza sale de [su configuración](https://github.com/josean-dev/dev-environment-files).
- [HolaMundo](https://www.youtube.com/@HolaMundoDev), el canal de Nicolás Schürmann, de donde salió mucho de lo que implementé.
- [FernuDev](https://github.com/FernuDev), cuyos videos me sirvieron de guía.
- [Fazt](https://www.youtube.com/@FaztTech), otro canal donde veía tutoriales.

Después usé IA para ordenarlo todo y publicarlo, así que este repo es un desarrollo asistido por IA. Lo preparé con Claude, de Anthropic, que me ayudó a revisar cada archivo, corregir lo que no funcionaba, escribir el instalador con sus pruebas y redactar este README.

El repo se apoya en el trabajo de [Oh My Zsh](https://ohmyz.sh), [Powerlevel10k](https://github.com/romkatv/powerlevel10k) de romkatv, el [starter de LazyVim](https://github.com/LazyVim/starter) de folke, [Night Owl para kitty](https://github.com/Glazy/night-owl-kitty-theme) de Luke Glazebrook, los [plugins](https://github.com/yazi-rs/plugins) y el [tema Dracula](https://github.com/yazi-rs/flavors) de yazi-rs y [fastfetch](https://github.com/fastfetch-cli/fastfetch).

## Licencia

El repo usa la licencia MIT, que está en `LICENSE`: puedes usarlo, copiarlo y modificarlo, siempre que conserves el aviso de copyright. El tema Night Owl (MIT) y el starter de LazyVim (Apache-2.0, en `nvim/LICENSE`) mantienen las suyas.

## Versiones probadas

macOS 27.2.1 en una Mac con Apple Silicon, kitty 0.51.1, zsh 5.9, Neovim 0.12.7, yazi 26.9.1 y fastfetch 2.72.0. El instalador funciona con el bash 3.2 que trae macOS y con el 5.3 de Homebrew.
