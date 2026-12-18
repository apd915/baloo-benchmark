#!/usr/bin/env bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

echo "=== Starting Baloo Unified 4-Controller Weekend Benchmark ==="
echo "Timestamp: $(date)"
echo "Host: $(hostname)"
echo "PID: $$"

exec "$DIR/baloo-gym/.venv/bin/python" "$DIR/evaluate_unified.py" \
    --controller all \
    --condition both \
    --num_trials 1000 \
    --num_detail 5 \
    --output_dir "$DIR/evaluation_results/unified_weekend"
