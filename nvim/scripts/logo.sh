#!/bin/sh
# Banner de la portada de Neovim. Para poner el tuyo sin tocar este archivo, cópialo
# como logo.local.sh en esta misma carpeta y cambia LINES: la portada usa ese archivo
# si existe, y git lo ignora.
python3 - <<'EOF'
# Letra resaltada (la V): relleno rojo intenso, borde guinda
ACCENT_FILL = "\033[38;5;196m"
ACCENT_BORDER = "\033[38;5;88m"

# Las demás letras: relleno hueso, borde cian
TEXT_FILL = "\033[38;5;230m"
TEXT_BORDER = "\033[38;5;51m"

RESET = "\033[0m"

LINES = [
    "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
    "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
    "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
    "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
    "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
    "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
]

# La V ocupa las columnas 27 a 35 (9 caracteres) en cada línea
ACCENT_START, ACCENT_END = 27, 36

# Ancho de la portada (el width de snacks.dashboard, 60 si no se cambia)
DASHBOARD_WIDTH = 60


def colorize(text, fill, border):
    """Pinta los bloques con el color de relleno y el resto con el del borde."""
    colored = []
    for char in text:
        if char == " ":
            colored.append(char)
        elif char == "█":
            colored.append(f"{fill}{char}")
        else:
            colored.append(f"{border}{char}")
    return "".join(colored)


# Centra el banner con respecto a la portada, igual que las opciones de abajo. Un
# banner más ancho que la portada empieza en su borde izquierdo.
margin = " " * max(0, (DASHBOARD_WIDTH - len(LINES[0])) // 2)
for line in LINES:
    before = colorize(line[:ACCENT_START], TEXT_FILL, TEXT_BORDER)
    accent = colorize(line[ACCENT_START:ACCENT_END], ACCENT_FILL, ACCENT_BORDER)
    after = colorize(line[ACCENT_END:], TEXT_FILL, TEXT_BORDER)
    print(f"{margin}{before}{accent}{after}{RESET}")
EOF
