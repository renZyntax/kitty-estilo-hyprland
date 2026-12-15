"""Pruebas del kitten dwindle_split: hacia dónde abre el panel y cuándo para."""

from dwindle_split import choose_location, has_room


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
