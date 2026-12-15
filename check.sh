#!/usr/bin/env bash
# Validate an isolated install. Never start the desktop or change a power profile.
set -euo pipefail
cd -- "$(dirname -- "$0")"
test_home=$(mktemp -d)
trap 'rm -rf -- "$test_home"' EXIT
export HOME="$test_home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"
mkdir -p "$HOME/.config/kitty"
echo original > "$HOME/.config/kitty/kitty.conf"
python3 install.py >/dev/null
test ! -e "$HOME/.config/niri"
python3 install.py --apply >/dev/null
grep -qx original "$HOME"/.cloud-gold-backup-*/.config/kitty/kitty.conf
python3 install.py | grep -Fx '0 changes.'
test ! -e "$HOME/.config/niri/config.kdl"
niri validate -c "$HOME/.config/niri/hakuspace.kdl"
python3 - <<'PY'
from pathlib import Path
import json, subprocess
for path in Path('home').rglob('*'):
    if not path.is_file():
        continue
    text = path.read_text()
    first = text.partition('\n')[0]
    if path.suffix == '.py' or (first.startswith('#!') and 'python' in first):
        compile(text, str(path), 'exec')
    elif path.suffix == '.sh' or (first.startswith('#!') and 'sh' in first):
        subprocess.run(['bash', '-n', str(path)], check=True)
    elif path.suffix == '.json':
        json.loads(text)
PY
echo 'Cloud Gold: OK'
