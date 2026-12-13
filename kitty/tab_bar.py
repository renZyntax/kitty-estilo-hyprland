"""Nombre de cada pestaña de kitty, que hace de workspace.

Sin nombre, la pestaña se llama «WorkSpace» y su número, el de Cmd+1…9: lo pone
la plantilla tab_title_template de kitty.conf. kitty llama a draw_title(data)
para el {custom} de esa plantilla: si le pusiste un nombre a la pestaña con
Cmd+Shift+I, la pestaña muestra su número y ese nombre («2: backend»).
"""

from __future__ import annotations

from typing import Any

from kitty.fast_data_types import get_boss

SEPARATOR = ": "


def draw_title(data: dict[str, Any]) -> str:
    """Devuelve «número: nombre» si la pestaña tiene un nombre puesto; si no, nada."""
    # Sin texto de aquí, la plantilla pone «WorkSpace N». Así queda también si una
    # versión nueva de kitty cambia algo de lo que se usa aquí.
    try:
        index = data["index"]
        tab = get_boss().tab_for_id(data["tab_id"])
        name = tab.name if tab is not None else ""
    except (AttributeError, KeyError, TypeError):
        return ""
    return f"{index}{SEPARATOR}{name}" if name else ""
