"""Pruebas del kitten dwindle_split: hacia dónde abre el panel y cuándo para."""

from types import SimpleNamespace
from typing import Any

from dwindle_split import choose_location, handle_result, has_room


def test_wide_panel_opens_right() -> None:
    """Un panel más ancho que alto abre el nuevo a la derecha."""
    assert choose_location(1200, 600) == "vsplit"


def test_tall_panel_opens_below() -> None:
    """Un panel más alto que ancho abre el nuevo abajo."""
    assert choose_location(600, 1200) == "hsplit"


def test_square_panel_opens_right() -> None:
    """Un panel cuadrado abre el nuevo a la derecha."""
    assert choose_location(800, 800) == "vsplit"


def test_room_with_four_panels() -> None:
    """Con 4 paneles abiertos, cabe uno más."""
    assert has_room(4)


def test_no_room_with_five_panels() -> None:
    """Con 5 paneles abiertos, ya no cabe otro."""
    assert not has_room(5)


class FakeBoss:
    """Una kitty falsa: anota con qué opciones se abre cada panel."""

    def __init__(self, panel_count: int, right: int, bottom: int) -> None:
        geometry = SimpleNamespace(left=100, top=700, right=right, bottom=bottom)
        self.active_window = SimpleNamespace(geometry=geometry)
        windows = SimpleNamespace(num_groups=panel_count)
        self.active_tab = SimpleNamespace(windows=windows)
        self.launched = []

    def launch(self, *args: str) -> None:
        self.launched.append(args)


def test_measures_the_active_panel() -> None:
    """El tamaño sale de los bordes del panel, esté donde esté en la ventana."""
    wide, tall = FakeBoss(1, 900, 1300), FakeBoss(1, 600, 1300)
    handle_result([], "", 1, wide)
    handle_result([], "", 1, tall)
    assert wide.launched == [("--location=vsplit", "--cwd=current")]
    assert tall.launched == [("--location=hsplit", "--cwd=current")]


def test_opens_nothing_with_five_panels() -> None:
    """Con 5 paneles abiertos, el atajo no hace nada."""
    boss = FakeBoss(5, 900, 1300)
    handle_result([], "", 1, boss)
    assert boss.launched == []


def test_opens_right_if_kitty_changes() -> None:
    """Si kitty ya no dice cuántos paneles hay ni su tamaño, abre a la derecha."""
    boss: Any = FakeBoss(1, 900, 1300)
    boss.active_tab = boss.active_window = None
    handle_result([], "", 1, boss)
    assert boss.launched == [("--location=vsplit", "--cwd=current")]


def test_runs_without_its_own_window() -> None:
    """kitty llama a handle_result sin abrir una ventana para el kitten."""
    kitten: Any = handle_result
    assert kitten.no_ui
