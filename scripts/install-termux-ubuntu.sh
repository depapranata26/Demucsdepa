#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VENV=${DEMUCS_VENV:-"$ROOT/.venv"}

if [ ! -r /etc/os-release ] || ! grep -qi '^ID=ubuntu' /etc/os-release; then
    echo "Run this installer inside Ubuntu started with: proot-distro login ubuntu" >&2
    exit 1
fi

if [ "$(uname -m)" != "aarch64" ]; then
    echo "Warning: this installer is optimized for AArch64 Termux devices." >&2
fi

AVAILABLE_KB=$(df -Pk "$ROOT" | awk 'NR == 2 {print $4}')
if [ "${AVAILABLE_KB:-0}" -lt 2097152 ]; then
    echo "At least 2 GB of free storage is required before installation." >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
    ffmpeg \
    libsndfile1 \
    python3 \
    python3-pip \
    python3-soundfile \
    python3-torch \
    python3-torchaudio \
    python3-venv

python3 -m venv --system-site-packages "$VENV"
"$VENV/bin/python" -m pip install --upgrade pip setuptools wheel
"$VENV/bin/python" -m pip install --upgrade -r "$ROOT/requirements-termux.txt"
"$VENV/bin/python" -m pip install --no-deps --editable "$ROOT"

"$VENV/bin/python" -c \
    "import soundfile, torch, torchaudio, demucs; print('Demucs ready:', demucs.__version__, 'Torch:', torch.__version__, 'Torchaudio:', torchaudio.__version__)"

cat <<EOF

Installation complete.
Run:
  $ROOT/scripts/demucs-termux /path/to/song.mp3

The first run downloads the selected model into:
  $ROOT/.cache/torch
EOF
