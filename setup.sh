#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
unset VIRTUAL_ENV

echo "=== Baloo Benchmark Setup ==="
echo "Workspace: $ROOT_DIR"

if ! command -v uv >/dev/null 2>&1; then
    echo "Error: 'uv' is required. Install it from https://docs.astral.sh/uv/getting-started/installation/"
    exit 1
fi

for tool in cmake g++ curl tar; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: '$tool' is required to build the MuJoCo C++ plugins."
        exit 1
    fi
done

echo "[1/4] Ensuring git submodules are checked out..."
if [ ! -e "$ROOT_DIR/baloo-gym/pyproject.toml" ] || [ ! -e "$ROOT_DIR/baloo-mujoco-sim/pyproject.toml" ]; then
    git -C "$ROOT_DIR" submodule update --init --recursive
fi

echo "[2/4] Creating Python environment in baloo-gym/.venv via uv..."
uv venv "$ROOT_DIR/baloo-gym/.venv" --clear

# Activate unified venv so baloo-mujoco-sim/install.sh (--active) targets it
# shellcheck source=/dev/null
source "$ROOT_DIR/baloo-gym/.venv/bin/activate"

echo "[3/4] Syncing dependencies, building Ruckig + MuJoCo C++ plugins, and regenerating XML..."
cd "$ROOT_DIR/baloo-mujoco-sim"
bash install.sh

echo "[4/4] Verifying editable installs..."
uv pip install --python "$ROOT_DIR/baloo-gym/.venv/bin/python" --no-deps -e "$ROOT_DIR/baloo-gym" -e "$ROOT_DIR/baloo-mujoco-sim"
"$ROOT_DIR/baloo-gym/.venv/bin/python" -c "import baloo_gym, baloo_mujoco_sim; print('baloo_gym:', baloo_gym.__file__); print('baloo_mujoco_sim:', baloo_mujoco_sim.__file__)"

echo ""
echo "Setup complete! Activate the environment with:"
echo "  source baloo-gym/.venv/bin/activate"
