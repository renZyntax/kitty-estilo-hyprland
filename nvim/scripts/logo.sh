#!/bin/sh
python3 - <<'EOF'
import os

# Z: relleno rojo intenso, borde guinda
Z_FILL   = '\033[38;5;196m'
Z_BORDER = '\033[38;5;88m'

# ren / yntax: relleno hueso, borde cyan
T_FILL   = '\033[38;5;230m'
T_BORDER = '\033[38;5;51m'

R = '\033[0m'

LINES = [
    "██████╗ ███████╗███╗   ██╗███████╗██╗   ██╗███╗   ██╗████████╗ █████╗ ██╗  ██╗",
    "██╔══██╗██╔════╝████╗  ██║╚══███╔╝╚██╗ ██╔╝████╗  ██║╚══██╔══╝██╔══██╗╚██╗██╔╝",
    "██████╔╝█████╗  ██╔██╗ ██║  ███╔╝  ╚████╔╝ ██╔██╗ ██║   ██║   ███████║ ╚███╔╝ ",
    "██╔══██╗██╔══╝  ██║╚██╗██║ ███╔╝    ╚██╔╝  ██║╚██╗██║   ██║   ██╔══██║ ██╔██╗ ",
    "██║  ██║███████╗██║ ╚████║███████╗   ██║   ██║ ╚████║   ██║   ██║  ██║██╔╝ ██╗",
    "╚═╝  ╚═╝╚══════╝╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝  ╚═══╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝",
]

# Z ocupa las columnas 26-33 (8 chars) en cada línea
Z_START, Z_END = 26, 34

def colorize(text, fill, border):
    out = []
    for ch in text:
        if ch == ' ':
            out.append(ch)
        elif ch == '█':
            out.append(f'{fill}{ch}')
        else:
            out.append(f'{border}{ch}')
    return ''.join(out)

for line in LINES:
    ren   = colorize(line[:Z_START],  T_FILL, T_BORDER)
    z     = colorize(line[Z_START:Z_END], Z_FILL, Z_BORDER)
    yntax = colorize(line[Z_END:],    T_FILL, T_BORDER)
    print(f'{ren}{z}{yntax}{R}')

EOF
