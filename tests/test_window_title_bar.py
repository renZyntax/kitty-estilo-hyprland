"""Pruebas de la barra de cada panel: qué dice y cuándo se vuelve a dibujar."""

from collections.abc import Callable
from types import SimpleNamespace
from typing import Any

import pytest
import window_title_bar
from window_title_bar import build_title, draw_window_title


@pytest.mark.parametrize(
    ("program", "title", "expected"),
    [
        ("nvim", "nvim app.py", "nvim · tienda · app.py"),
        ("nvim", "nvim -d a.txt b.txt", "nvim · tienda · -d a.txt b.txt"),
        ("claude", "✳ Carrito", "claude · tienda · ✳ Carrito"),
        ("claude", "Claude Code", "claude · tienda · Claude Code"),
        ("yazi", "Yazi: tienda", "yazi · tienda"),
        ("Python", "python3 app.py", "python3 · tienda · app.py"),
        ("Python", "pytest", "Python · tienda · pytest"),
        ("sleep", "FOO=1 sleep 6", "sleep · tienda · FOO=1 sleep 6"),
    ],
)
def test_title_of_a_running_program(program: str, title: str, expected: str) -> None:
    """La barra dice programa, carpeta y título, sin repetir."""
    title_bar = build_title(
        program, "tienda", title, is_shell_waiting=False, is_named=False
    )
    assert title_bar == expected


@pytest.mark.parametrize(
    ("program", "title"),
    [
        ("nvim", "nvim app.py"),
        ("yazi", "Yazi: tienda"),
        ("sleep", "FOO=1 sleep 6"),
        ("make", "CC=gcc DEBUG=1 /usr/bin/make todo"),
    ],
)
def test_same_title_while_kitty_still_sees_the_shell(program: str, title: str) -> None:
    """Recién lanzada una orden, la barra ya dice lo mismo que dirá después."""
    just_launched, running = (
        build_title(seen, "tienda", title, is_shell_waiting=False, is_named=False)
        for seen in ("zsh", program)
    )
    assert just_launched == running


def test_waiting_shell_hides_its_title() -> None:
    """Con el shell esperando, no salen el usuario ni el nombre de la Mac."""
    title_bar = build_title(
        "zsh", "tienda", "yo@mac: ~/tienda", is_shell_waiting=True, is_named=False
    )
    assert title_bar == "zsh · tienda"


def test_named_panel_keeps_its_name() -> None:
    """El nombre puesto con Cmd+I sale siempre, también con el shell esperando."""
    title_bar = build_title(
        "zsh", "tienda", "Carrito", is_shell_waiting=True, is_named=True
    )
    assert title_bar == "zsh · tienda · Carrito"


class FakeKitty:
    """Un panel de kitty y sus temporizadores, que corren cuando la prueba lo pide."""

    def __init__(self) -> None:
        self.program = "-zsh"
        self.has_shell = True
        self.title = "python3 app.py"
        self.title_bar = ""
        self.timers = []
        window = SimpleNamespace(
            # oldest pide el programa que lanzaste y no uno que este haya abierto.
            get_exe_of_child=lambda oldest: self.program if oldest else "hijo",
            get_cwd_of_child=lambda oldest: "/tmp/tienda" if oldest else "/tmp/otra",
            override_title=None,
            tabref=lambda: SimpleNamespace(update_window_title_bars=self.draw),
        )
        self.window = window
        self.windows = {1: window}

    def draw(self) -> None:
        self.window.root_in_foreground_processes = (
            self.program == "-zsh" or not self.has_shell
        )
        data: Any = SimpleNamespace(window_id=1, title=self.title)
        self.title_bar = draw_window_title(data)

    def add_timer(self, callback: Callable, interval: float, repeats: bool) -> None:
        assert not repeats
        self.timers.append(callback)

    def run_timers(self) -> None:
        timers, self.timers = self.timers, []
        for callback in timers:
            callback(None)


@pytest.fixture
def kitty(monkeypatch: pytest.MonkeyPatch) -> FakeKitty:
    """Una kitty falsa con un solo panel, el 1."""
    fake = FakeKitty()
    boss = SimpleNamespace(window_id_map=fake.windows)
    monkeypatch.setattr(window_title_bar, "get_boss", lambda: boss)
    monkeypatch.setattr(window_title_bar, "add_timer", fake.add_timer)
    monkeypatch.setattr(window_title_bar, "_rechecked_titles", {})
    return fake


def test_title_bar_finds_a_program_that_starts_late(kitty: FakeKitty) -> None:
    """Si el título cambia antes de que arranque el programa, la barra se corrige."""
    kitty.draw()
    assert kitty.title_bar == "zsh · tienda"
    kitty.program = "python3"
    kitty.run_timers()
    assert kitty.title_bar == "python3 · tienda · app.py"


def test_title_bar_follows_the_compiled_program(kitty: FakeKitty) -> None:
    """Con `cpp juego.cpp`, la barra pasa del compilador al programa."""
    kitty.title = "cpp juego.cpp"
    kitty.draw()
    kitty.program = "clang"
    kitty.run_timers()
    kitty.program = "juego"
    kitty.run_timers()
    assert kitty.title_bar == "juego · tienda · cpp juego.cpp"


def test_waiting_shell_is_not_rechecked_forever(kitty: FakeKitty) -> None:
    """Con el shell esperando, las revisiones se acaban y no se acumulan."""
    kitty.draw()
    for _ in window_title_bar.RECHECK_DELAYS:
        kitty.draw()
        assert len(kitty.timers) == 1
        kitty.run_timers()
    assert kitty.timers == []


def test_a_new_title_replaces_the_old_rechecks(kitty: FakeKitty) -> None:
    """Al cambiar el título, solo siguen las revisiones del nuevo."""
    kitty.draw()
    kitty.title = "yo@mac: ~/tienda"
    kitty.draw()
    kitty.run_timers()
    assert len(kitty.timers) == 1


def test_recheck_of_a_closed_panel(kitty: FakeKitty) -> None:
    """Si el panel se cerró antes de la segunda revisión, no pasa nada."""
    kitty.draw()
    kitty.windows.clear()
    kitty.run_timers()
    assert kitty.title_bar == "zsh · tienda"


def test_program_launched_without_a_shell(kitty: FakeKitty) -> None:
    """Un panel que abre claude directo, sin zsh, muestra también su título."""
    kitty.program, kitty.has_shell, kitty.title = "claude", False, "✳ Carrito"
    kitty.draw()
    assert kitty.title_bar == "claude · tienda · ✳ Carrito"
    assert kitty.timers == []


def test_shows_the_usual_title_if_something_is_missing(kitty: FakeKitty) -> None:
    """Si el panel ya no está o kitty cambió, queda el título de siempre."""
    del kitty.window.get_cwd_of_child
    kitty.draw()
    assert kitty.title_bar == "python3 app.py"
    kitty.windows.clear()
    kitty.title = "otro"
    kitty.draw()
    assert kitty.title_bar == "otro"
