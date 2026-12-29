"""Barra con el nombre de cada panel de kitty: «programa · carpeta · título».

kitty llama a draw_window_title(data) cada vez que dibuja la barra de un panel: es
el {custom} de window_title_template en kitty.conf. La redibuja cuando cambia el
foco, el título de algún panel de la pestaña o la carpeta que informa la
integración con el shell. Con el shell en primer plano, recheck_later pide una vez
más, por si el programa recién arranca.

- programa: el que corre en primer plano (claude, agy, nvim…), sin alias ni
  envoltorios. Mientras el shell espera órdenes, el shell.
- carpeta: el último tramo de la carpeta de ese programa.
- título: el nombre que le pusiste con Cmd+I o, si no, el que pone el programa
  (Claude Code pone el tema de la sesión o el nombre de `claude -n`), sin repetir
  el programa ni la carpeta. Mientras el shell espera, ninguno: su título repetiría
  la carpeta, y el de Oh My Zsh dice tu usuario y el nombre de tu Mac.
"""

from __future__ import annotations

import re
from pathlib import Path
from typing import TYPE_CHECKING

from kitty.fast_data_types import add_timer, get_boss

if TYPE_CHECKING:
    from kitty.window_title_bar import WindowTitleData

SEPARATOR = " · "
SHELLS = frozenset({"bash", "dash", "fish", "ksh", "nu", "sh", "tcsh", "zsh"})
# Una variable delante de una orden, como FOO=1 en «FOO=1 make».
ASSIGNMENT = re.compile(r"[A-Za-z_]\w*=")
# Segundos entre una revisión de recheck_later y la siguiente: la primera espera a que
# arranque el programa y las otras, a que termine lo que corre antes (un compilador).
RECHECK_DELAYS = (0.2, 0.8, 4.0)

# El título con que recheck_later revisó cada panel por última vez.
_rechecked_titles: dict[int, str] = {}


def get_program_name(command: str) -> str:
    """Devuelve el nombre del programa de una orden: «-zsh» y «/bin/zsh» dan «zsh»."""
    return Path(command).name.lstrip("-")


def get_ordered_program(title: str) -> str:
    """Devuelve el programa de una orden, sin las variables que lleve delante."""
    for word in title.split():
        if not ASSIGNMENT.match(word):
            return get_program_name(word)
    return ""


def strip_version(name: str) -> str:
    """Devuelve el nombre en minúsculas y sin versión: «python3» da «python»."""
    return name.lower().rstrip("0123456789.")


def is_same_program(name: str, program: str) -> bool:
    """Indica si dos nombres son del mismo programa: «python3» y «Python» lo son."""
    base = strip_version(name)
    return bool(base) and base == strip_version(program)


def get_folder_name(path: str | None) -> str:
    """Devuelve el último tramo de una carpeta; la carpeta personal es «~»."""
    if not path:
        return ""
    folder = Path(path)
    if folder == Path.home():
        return "~"
    return folder.name or str(folder)


def build_title(
    program: str, folder: str, title: str, *, is_shell_waiting: bool, is_named: bool
) -> str:
    """Arma «programa · carpeta · título» y omite las partes vacías."""
    if is_named:
        detail = title
    elif is_shell_waiting:
        detail = ""
    else:
        words = title.split(maxsplit=1)
        first_word = words[0] if words else ""
        rest = words[1] if len(words) > 1 else ""
        # «Yazi: tienda» es un rótulo que pone el propio programa, no una orden.
        is_label = first_word.endswith(":")
        if is_label:
            first_program = first_word[:-1].lower()
        else:
            first_program = get_program_name(first_word)
        # Recién lanzada una orden, kitty todavía puede ver al shell en primer plano
        # unos milisegundos; el título dice cuál es el programa.
        if program in SHELLS and first_program:
            program = (
                first_program if is_label else get_ordered_program(title) or program
            )
        if first_program == program:
            # Sin repetir el programa: «nvim cv.tex» queda «cv.tex».
            detail = rest
        elif is_same_program(first_program, program) and (
            is_label or first_program.islower()
        ):
            # El mismo programa con otro nombre: `python3 app.py` corre como «Python».
            # Manda lo que escribiste, salvo que sea un rótulo.
            if not is_label:
                program = first_program
            detail = rest
        else:
            detail = title
        # Sin repetir la carpeta: yazi titula «Yazi: tienda» estando en tienda.
        if detail == folder:
            detail = ""
    return SEPARATOR.join(part for part in (program, folder, detail) if part)


def recheck_later(window_id: int, title: str) -> None:
    """Vuelve a dibujar las barras unas pocas veces por cada título nuevo.

    Al lanzar una orden, el título suele cambiar antes de que exista el programa, y
    kitty no redibuja la barra cuando este arranca: sin estas revisiones, se quedaría
    en «zsh · carpeta» mientras el programa corre, o en el compilador con `cpp`.
    """
    if _rechecked_titles.get(window_id) == title:
        return
    _rechecked_titles[window_id] = title
    delays = iter(RECHECK_DELAYS)

    def redraw(timer_id: int | None) -> None:
        window = get_boss().window_id_map.get(window_id)
        tab = window.tabref() if window is not None else None
        if tab is None:
            _rechecked_titles.pop(window_id, None)
        elif _rechecked_titles.get(window_id) == title:
            tab.update_window_title_bars()
            wait_next()

    def wait_next() -> None:
        delay = next(delays, None)
        if delay is not None:
            add_timer(redraw, delay, False)

    wait_next()


def draw_window_title(data: WindowTitleData) -> str:
    """Devuelve el texto de la barra del panel data.window_id."""
    # Si una versión nueva de kitty cambia algo de lo que se usa aquí, la barra
    # muestra el título de siempre: ante un error, kitty la dejaría vacía.
    try:
        window = get_boss().window_id_map.get(data.window_id)
        if window is None:
            return data.title
        program = get_program_name(window.get_exe_of_child(oldest=True))
        if program in SHELLS:
            recheck_later(data.window_id, data.title)
        return build_title(
            program,
            get_folder_name(window.get_cwd_of_child(oldest=True)),
            data.title,
            is_shell_waiting=program in SHELLS and window.root_in_foreground_processes,
            is_named=bool(window.override_title),
        )
    except (AttributeError, KeyError, OSError, TypeError):
        return data.title
