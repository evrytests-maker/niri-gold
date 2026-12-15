#!/usr/bin/env python3
"""Copy the Cloud Gold profile, leaving the default Niri entry point alone."""
import argparse
import filecmp
import os
from pathlib import Path
import shutil
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--apply', action='store_true', help='install instead of previewing')
args = parser.parse_args()
source = Path(__file__).resolve().parent / 'home'
home = Path.home().resolve()
if os.geteuid() == 0:
    parser.error('Run as your desktop user, not root.')
plan = []
for src in sorted(source.rglob('*')):
    if src.is_symlink():
        parser.error(f'Unexpected link in source: {src}')
    if not src.is_file() or '__pycache__' in src.parts:
        continue
    rel = src.relative_to(source)
    dst = home / rel
    if dst.parent.resolve() != dst.parent:
        parser.error(f'Refusing redirected directory: {dst.parent}')
    if dst.exists() and not dst.is_symlink():
        if not dst.is_file():
            parser.error(f'Not a file: {dst}')
        if filecmp.cmp(src, dst, shallow=False) and (src.stat().st_mode ^ dst.stat().st_mode) & 0o111 == 0:
            continue
    replace = dst.exists() or dst.is_symlink()
    plan.append((src, dst, rel, replace))
    print('replace' if replace else 'add', rel)
print(f'{len(plan)} changes.')
if not args.apply or not plan:
    raise SystemExit(0)
backup = Path(tempfile.mkdtemp(prefix='.cloud-gold-backup-', dir=home))
print('Backup:', backup, flush=True)
for src, dst, rel, replace in plan:
    if replace:
        (backup / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(dst, backup / rel, follow_symlinks=False)
with (backup / 'added.txt').open('w') as added:
    for src, dst, rel, replace in plan:
        dst.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=dst.parent, delete=False) as tmp:
            staging = Path(tmp.name)
        try:
            shutil.copy(src, staging)
            staging.replace(dst)
            if not replace:
                print(rel, file=added, flush=True)
        finally:
            staging.unlink(missing_ok=True)
