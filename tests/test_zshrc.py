"""Pruebas de las funciones de C y C++ de zsh/.zshrc, en una carpeta temporal."""

import os
import shutil
import signal
import subprocess
import time
from pathlib import Path

import pytest

ZSHRC = Path(__file__).parent.parent / "zsh" / ".zshrc"
START = "# --- C y C++"
END = "# --- Node con nvm"

pytestmark = pytest.mark.skipif(
    not (shutil.which("zsh") and shutil.which("g++") and shutil.which("gcc")),
    reason="necesita zsh, g++ y gcc",
)


def get_script(command: str) -> str:
    """Devuelve la sección de C y C++ del .zshrc, seguida de una orden."""
    text = ZSHRC.read_text()
    section = text[text.index(START) : text.index(END)]
    # Con eval, zsh ya conoce los alias de la sección cuando lee la orden.
    return f"setopt aliases\n{section}\neval '{command}'"


def run_zsh(command: str, folder: Path) -> subprocess.CompletedProcess[str]:
    """Corre una orden con las funciones del .zshrc, sin leer el resto."""
    return subprocess.run(
        ["zsh", "-f", "-c", get_script(command)],
        cwd=folder,
        env={**os.environ, "TMPDIR": str(folder.parent)},
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        timeout=30,
        check=False,
    )


def get_names(folder: Path) -> list[str]:
    """Devuelve los nombres de lo que hay en una carpeta, en orden."""
    return sorted(path.name for path in folder.iterdir())


@pytest.fixture
def project(tmp_path: Path) -> Path:
    """Una carpeta vacía; lo temporal de las funciones cae al lado."""
    folder = tmp_path / "proyecto"
    folder.mkdir()
    return folder


@pytest.mark.parametrize(
    ("command", "source", "neighbor"),
    [
        ("cpp notas.cpp", "notas.cpp", "notas"),
        ("x notas.c", "notas.c", "notas"),
        ("run", "notas.cpp", "app_ejecutable"),
    ],
)
def test_keeps_a_file_named_like_the_program(
    project: Path, command: str, source: str, neighbor: str
) -> None:
    """Un archivo que se llama como el ejecutable no se pisa ni se borra."""
    (project / source).write_text("int main() { return 0; }\n")
    (project / neighbor).write_text("mis apuntes")
    assert run_zsh(command, project).returncode == 0
    assert (project / neighbor).read_text() == "mis apuntes"
    assert get_names(project) == sorted([source, neighbor])
    assert get_names(project.parent) == ["proyecto"]


@pytest.mark.parametrize(
    ("command", "source"), [("cpp a.cpp", "a.cpp"), ("x a.c", "a.c"), ("run", "a.cpp")]
)
def test_returns_the_exit_code_of_the_program(
    project: Path, command: str, source: str
) -> None:
    """`cpp a.cpp && …` solo sigue si el programa terminó bien."""
    (project / source).write_text("int main() { return 7; }\n")
    assert run_zsh(command, project).returncode == 7


def test_fails_when_it_does_not_compile(project: Path) -> None:
    """Si el código no compila, la orden falla y no deja nada."""
    (project / "a.cpp").write_text("int main( {\n")
    assert run_zsh("cpp a.cpp", project).returncode != 0
    assert get_names(project) == ["a.cpp"]
    assert get_names(project.parent) == ["proyecto"]


def test_deletes_the_program_after_ctrl_c(project: Path) -> None:
    """Ctrl+C corta el programa y el ejecutable se borra igual."""
    (project / "a.c").write_text(
        "#include <stdio.h>\n#include <unistd.h>\n"
        'int main(void) { puts("listo"); fflush(stdout); sleep(20); }\n'
    )
    process = subprocess.Popen(
        ["zsh", "-f", "-i", "-c", get_script("x a.c")],
        cwd=project,
        env={**os.environ, "TMPDIR": str(project.parent)},
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )
    assert process.stdout is not None
    assert process.stdout.readline() == b"listo\n"
    time.sleep(0.1)
    # Como en la terminal, la señal les llega a zsh y al programa.
    os.killpg(process.pid, signal.SIGINT)
    process.wait(timeout=10)
    process.stdout.close()
    assert get_names(project) == ["a.c"]
    assert get_names(project.parent) == ["proyecto"]


def test_tc_without_a_name(project: Path) -> None:
    """Sin nombre, tc explica su uso en lugar de crear «.cpp» y «.h» ocultos."""
    result = run_zsh("tc", project)
    assert result.returncode == 1
    assert "Uso: tc nombre" in result.stderr
    assert get_names(project) == []


def test_mvclass_without_headers(project: Path) -> None:
    """Si solo hay .cpp, los mueve igual; y crea la carpeta que falte."""
    (project / "main.cpp").touch()
    assert run_zsh("mvclass", project).returncode == 0
    assert get_names(project / "Origen") == ["main.cpp"]


def test_mvclass_does_not_overwrite(project: Path) -> None:
    """Un archivo que ya estaba en la carpeta no se pisa sin preguntar."""
    (project / "Encabezado").mkdir()
    (project / "Encabezado" / "a.h").write_text("anterior")
    (project / "a.h").write_text("nuevo")
    run_zsh("mvclass", project)
    assert (project / "Encabezado" / "a.h").read_text() == "anterior"
