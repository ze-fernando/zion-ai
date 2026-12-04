#!/usr/bin/env python3
import hashlib
import os
import platform
import shutil
import subprocess
import sys
import tarfile
import tempfile
from dataclasses import dataclass
from pathlib import Path, PurePosixPath


@dataclass(frozen=True)
class Release:
    name: str
    version: str
    checksum: str


@dataclass(frozen=True)
class SetupError:
    message: str


MEMORY_RELEASE = Release(
    "ai-memory",
    "3.1.2",
    "8805f9a84f75f06cc778eb3b117b14746971e0af3fd5e8bea6bf8eaa46588a99",
)


def run(arguments: list[str]) -> bool:
    try:
        return subprocess.run(arguments, check=False).returncode == 0
    except OSError as error:
        print(f"Falha ao executar {arguments[0]}: {error}", file=sys.stderr)
        return False


def install_release(release: Release, home: Path) -> Path | SetupError:
    existing = shutil.which(release.name)
    binary = home / ".local/bin" / release.name
    if existing or os.access(binary, os.X_OK):
        return Path(existing) if existing else binary
    library = home / ".local/lib" / release.name
    if (
        library.exists()
        or library.is_symlink()
        or binary.is_symlink()
        or binary.exists()
    ):
        return SetupError(
            f"Instalação parcial existente de {release.name}; revise sem sobrescrever arquivos."
        )
    asset = f"{release.name}-linux-x86_64.tar.gz"
    url = f"https://github.com/akitaonrails/{release.name}/releases/download/v{release.version}/{asset}"
    with tempfile.TemporaryDirectory(prefix=f"{release.name}-") as directory:
        archive_path = Path(directory) / asset
        if not run(
            [
                "curl",
                "--fail",
                "--silent",
                "--show-error",
                "--location",
                "--proto",
                "=https",
                "--proto-redir",
                "=https",
                "--tlsv1.2",
                "--output",
                str(archive_path),
                url,
            ]
        ):
            return SetupError(f"Download de {release.name} falhou.")
        with archive_path.open("rb") as downloaded:
            checksum = hashlib.file_digest(downloaded, "sha256").hexdigest()
        if checksum != release.checksum:
            return SetupError(f"SHA-256 inválido para {release.name}.")
        staging = Path(directory) / "release"
        try:
            with tarfile.open(archive_path) as archive:
                for member in archive.getmembers():
                    path = PurePosixPath(member.name)
                    if (
                        path.is_absolute()
                        or ".." in path.parts
                        or not (member.isfile() or member.isdir())
                    ):
                        return SetupError(
                            f"Arquivo inseguro na release de {release.name}."
                        )
                archive.extractall(staging, filter="data")
        except tarfile.TarError:
            return SetupError(f"Release inválida de {release.name}.")
        candidates = [path for path in staging.rglob(release.name) if path.is_file()]
        if len(candidates) != 1:
            return SetupError(
                f"Binário ausente ou ambíguo na release de {release.name}."
            )
        library.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(candidates[0].parent, library)
        installed = library / release.name
        installed.chmod(0o755)
        binary.parent.mkdir(parents=True, exist_ok=True)
        binary.symlink_to(installed)
    return binary


def main() -> int:
    if sys.version_info < (3, 12):
        print("É necessário Python 3.12 ou superior.", file=sys.stderr)
        return 1
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        print(
            "A instalação do ai-memory requer Linux x86_64.", file=sys.stderr
        )
        return 1
    for command in ("curl", "systemctl"):
        if not shutil.which(command):
            print(
                f"Comando necessário: {command}. Instale-o antes de continuar.",
                file=sys.stderr,
            )
            return 1
    try:
        binary = install_release(MEMORY_RELEASE, Path.home())
        if isinstance(binary, SetupError):
            print(binary.message, file=sys.stderr)
            return 1
        if not run([str(binary), "setup", "--yes"]):
            print(
                "Falha no setup oficial do ai-memory; confira as linhas problem:.",
                file=sys.stderr,
            )
            return 1
    except OSError as error:
        print(f"Falha ao preparar ai-memory: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
