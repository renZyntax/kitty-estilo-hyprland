"""Pruebas de instalar.sh cuando una carpeta de ~/.config no se puede usar."""

import subprocess
from pathlib import Path

import pytest

REPO = Path(__file__).parent.parent


@pytest.mark.parametrize("obstacle", ["enlace roto", "archivo"])
@pytest.mark.parametrize("blocked", [".config", ".config/bat"])
def test_backs_up_what_blocks_a_folder(
    tmp_path: Path, blocked: str, obstacle: str
) -> None:
    """Un enlace roto o un archivo en el lugar de una carpeta se respalda."""
    path = tmp_path / blocked
    path.parent.mkdir(exist_ok=True)
    if obstacle == "archivo":
        path.write_text("mis datos")
    else:
        path.symlink_to(tmp_path / "ya-no-existe")

    result = subprocess.run(
        ["bash", REPO / "instalar.sh", "bat"],
        env={"HOME": str(tmp_path), "PATH": "/usr/bin:/bin"},
        capture_output=True,
        text=True,
        timeout=30,
        check=False,
    )

    assert result.returncode == 0, result.stderr
    assert (tmp_path / ".config/bat/config").samefile(REPO / "bat/config")
    (backup,) = path.parent.glob(f"{path.name}.respaldo-*")
    if obstacle == "archivo":
        assert backup.read_text() == "mis datos"
    else:
        assert backup.is_symlink()
