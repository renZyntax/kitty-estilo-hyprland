"""Kitten de kitty que parte el panel activo como el layout dwindle de Hyprland.

Con `launch --location=split`, kitty elige la dirección del corte por el número de
celdas (columnas contra filas). Como una celda es más alta que ancha, un panel casi
cuadrado en píxeles tiene muchas más columnas que filas, y kitty casi siempre lo
parte en vertical: no alterna.

Hyprland, con su layout dwindle (el que trae por defecto), decide por la proporción
en píxeles: si el panel es más ancho que alto, el nuevo va a la derecha; si es más
alto que ancho, va abajo. De ahí sale el patrón derecha, abajo, derecha, abajo. Este
kitten copia ese criterio y, además, no pasa de MAX_SPLITS paneles por pestaña.

Se activa desde kitty.conf con `map cmd+enter kitten dwindle_split.py`.
"""

from __future__ import annotations

from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from kitty.boss import Boss

# Tope de paneles por pestaña: con más, cada uno queda tan chico que no se lee nada.
MAX_SPLITS = 5


def choose_location(width: int, height: int) -> str:
    """Devuelve dónde abrir el panel nuevo según el tamaño del activo, en píxeles."""
    # Más ancho que alto, o cuadrado: a la derecha. Más alto que ancho: abajo.
    return "vsplit" if width >= height else "hsplit"


def has_room(panel_count: int) -> bool:
    """Indica si la pestaña admite un panel más."""
    return panel_count < MAX_SPLITS


def main(args: list[str]) -> str:
    """No muestra nada: todo el trabajo ocurre en handle_result."""
    return ""


def handle_result(
    args: list[str], answer: str, target_window_id: int, boss: Boss
) -> None:
    """Abre un panel nuevo, en el directorio del activo, a la derecha o abajo."""
    # Si no puede contar los paneles (por ejemplo, porque cambió la API de kitty),
    # parte igual.
    try:
        tab = boss.active_tab
        if tab is not None and not has_room(tab.windows.num_groups):
            return
    except (AttributeError, TypeError):
        pass

    # Si no puede leer el tamaño del panel activo, abre a la derecha.
    location = "vsplit"
    try:
        geometry = boss.active_window.geometry
        location = choose_location(
            geometry.right - geometry.left, geometry.bottom - geometry.top
        )
    except (AttributeError, TypeError):
        pass
    boss.launch(f"--location={location}", "--cwd=current")


# Le indica a kitty que llame a handle_result sin abrir una ventana para el kitten.
handle_result.no_ui = True
