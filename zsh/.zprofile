# .zprofile: se lee al iniciar sesión, antes de .zshrc.
# Pone Homebrew en el PATH y define HOMEBREW_PREFIX, que usa .zshrc.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Lo tuyo para el inicio de sesión (tu PATH y lo que imprima algo al abrir la
# terminal) va en ~/.zprofile.local, fuera del repo.
if [[ -r ~/.zprofile.local ]]; then
  source ~/.zprofile.local
fi
