#!/usr/bin/env python3
"""Download and verify the pinned Sparkle 2 release archive and extract framework + CLI tools."""
import hashlib
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent.parent
SPARKLE_VERSION = '2.10.1'
SPARKLE_FILENAME = f'Sparkle-{SPARKLE_VERSION}.tar.xz'
SPARKLE_URL = f'https://github.com/sparkle-project/Sparkle/releases/download/{SPARKLE_VERSION}/{SPARKLE_FILENAME}'
SPARKLE_SHA256 = '1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27'


def verify(path: Path, expected: str) -> None:
    with path.open('rb') as handle:
        actual = hashlib.file_digest(handle, 'sha256').hexdigest()
    if actual != expected:
        raise ValueError(f'Sparkle checksum mismatch for {path.name}: expected {expected}, got {actual}')


def ensure_sparkle(root: Path = ROOT) -> Path:
    downloads = root / '.build/downloads'
    downloads.mkdir(parents=True, exist_ok=True)
    archive = downloads / SPARKLE_FILENAME
    sparkle_dir = root / '.build/sparkle'
    marker = sparkle_dir / '.version'

    if marker.exists() and marker.read_text().strip() == f'{SPARKLE_VERSION}:{SPARKLE_SHA256}':
        if (sparkle_dir / 'Sparkle.framework').is_dir() and (sparkle_dir / 'bin/generate_appcast').is_file():
            return sparkle_dir

    # Reuse archive already placed in .build/sparkle if present.
    alt_archive = sparkle_dir / SPARKLE_FILENAME
    if not archive.exists() and alt_archive.exists():
        verify(alt_archive, SPARKLE_SHA256)
        shutil.copy2(alt_archive, archive)

    if archive.exists():
        verify(archive, SPARKLE_SHA256)
    else:
        partial = archive.with_suffix('.xz.partial')
        try:
            subprocess.run([
                'curl', '--fail', '--location', '--retry', '3',
                '--connect-timeout', '30', '--max-time', '600',
                '--proto', '=https', '--proto-redir', '=https',
                '--output', str(partial), SPARKLE_URL,
            ], check=True)
            verify(partial, SPARKLE_SHA256)
            partial.replace(archive)
        finally:
            partial.unlink(missing_ok=True)

    staging = root / '.build/sparkle-extract'
    if staging.exists():
        shutil.rmtree(staging)
    staging.mkdir(parents=True, exist_ok=True)
    try:
        subprocess.run(['tar', '-xJf', str(archive), '-C', str(staging)], check=True)
        if sparkle_dir.exists():
            shutil.rmtree(sparkle_dir)
        staging.rename(sparkle_dir)
        marker.write_text(f'{SPARKLE_VERSION}:{SPARKLE_SHA256}\n')
    finally:
        if staging.exists():
            shutil.rmtree(staging)

    return sparkle_dir


def main() -> None:
    path = ensure_sparkle(ROOT)
    print(f'Sparkle {SPARKLE_VERSION} ready at {path}')


if __name__ == '__main__':
    main()
