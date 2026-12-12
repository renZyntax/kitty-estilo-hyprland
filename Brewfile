# Brewfile: lo que usa esta configuración. Se instala todo con: brew bundle
# Oh My Zsh no está en Homebrew: se instala con su script (ver el README).

# La terminal. Trae sus propios íconos (Symbols Nerd Font), así que no hace falta
# instalar una Nerd Font aparte.
cask "kitty"

# zsh: prompt, sugerencias y resaltado
brew "powerlevel10k"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"

# Herramientas de la terminal
brew "eza"
brew "bat"
brew "fastfetch"
brew "nano"            # el nano de macOS es pico y no lee ~/.nanorc
brew "tmux"
brew "zellij"
brew "pipes-sh"

# Neovim (LazyVim) y lo que necesita
brew "neovim"
brew "tree-sitter-cli"  # nvim-treesitter lo usa para compilar los parsers
brew "node"             # Mason instala con npm varios servidores de lenguaje
brew "lazygit"
brew "ripgrep"
brew "fd"
brew "fzf"              # también busca en el historial de zsh (Ctrl+R)

# yazi y sus vistas previas
brew "yazi"
brew "glow"
brew "zoxide"           # salta a carpetas ya visitadas: j en zsh y z en yazi
