#!/usr/bin/env bash
# Runs all 4 controllers concurrently in the background

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON="$DIR/baloo-gym/.venv/bin/python"
OUT="$DIR/evaluation_results/unified_weekend"
cd "$DIR"

echo "=== Launching 4 Controllers Concurrently ==="

nohup $PYTHON evaluate_unified.py --controller open_loop --condition both --num_trials 1000 --num_detail 5 --output_dir "$OUT" > open_loop.log 2>&1 &
PID_OL=$!

nohup $PYTHON evaluate_unified.py --controller pid --condition both --num_trials 1000 --num_detail 5 --output_dir "$OUT" > pid.log 2>&1 &
PID_PID=$!

nohup $PYTHON evaluate_unified.py --controller rl --condition both --num_trials 1000 --num_detail 5 --output_dir "$OUT" > rl.log 2>&1 &
PID_RL=$!

nohup $PYTHON evaluate_unified.py --controller mppi --condition both --num_trials 1000 --num_detail 5 --output_dir "$OUT" > mppi.log 2>&1 &
PID_MPPI=$!

echo "🚀 All 4 controllers running concurrently in the background!"
echo "  [1] Open-Loop  (PID $PID_OL) -> open_loop.log"
echo "  [2] PID        (PID $PID_PID) -> pid.log"
echo "  [3] RL (PPO)   (PID $PID_RL) -> rl.log"
echo "  [4] MPPI       (PID $PID_MPPI) -> mppi.log"
echo ""
echo "All results saving to: $OUT"
echo "When all finish, run 'python evaluate_unified.py --merge' to compile the comparison table."
