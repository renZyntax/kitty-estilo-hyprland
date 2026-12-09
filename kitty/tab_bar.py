"""Título de cada pestaña de kitty: el nombre que le pusiste o la carpeta.

kitty llama a draw_title(data) al dibujar cada pestaña: es el {custom} de
tab_title_template en kitty.conf, que le antepone el número de la pestaña (el de
Cmd+1…9). Sin un nombre puesto con Cmd+Shift+I, va el último tramo de la carpeta
del panel activo.
"""

from __future__ import annotations

from pathlib import Path
from typing import Any

from kitty.fast_data_types import get_boss


def get_folder_name(path: str | None) -> str:
    """Devuelve el último tramo de una carpeta; la carpeta personal es «~»."""
    # Igual que en window_title_bar.py: kitty carga cada archivo por separado.
    if not path:
        return ""
    folder = Path(path)
    if folder == Path.home():
        return "~"
    return folder.name or str(folder)


def draw_title(data: dict[str, Any]) -> str:
    """Devuelve el nombre puesto a la pestaña o la carpeta de su panel activo."""
    # Si una versión nueva de kitty cambia algo de lo que se usa aquí, la pestaña
    # muestra el título de siempre.
    try:
        tab = get_boss().tab_for_id(data["tab_id"])
        if tab is None:
            return data["title"]
        if tab.name:
            return tab.name
        folder = get_folder_name(tab.get_cwd_of_active_window(oldest=True))
        return folder or data["title"]
    except (AttributeError, KeyError, OSError, TypeError):
        return data["title"]
