#!/usr/bin/env bash
# Launches all 4 controllers concurrently in a 2x2 split-pane tmux dashboard

SESSION="eval_parallel"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON="$DIR/baloo-gym/.venv/bin/python"
OUT="$DIR/evaluation_results/unified_weekend"

tmux kill-session -t "$SESSION" 2>/dev/null || true

# Pane 0 (top-left): Open-Loop
tmux new-session -d -s "$SESSION" -n "benchmark" \
  "cd $DIR && $PYTHON evaluate_unified.py --controller open_loop --condition both --num_trials 1000 --num_detail 5 --output_dir $OUT 2>&1 | tee open_loop.log; exec bash"

# Pane 1 (top-right): PID
tmux split-window -h -t "$SESSION:0" \
  "cd $DIR && $PYTHON evaluate_unified.py --controller pid --condition both --num_trials 1000 --num_detail 5 --output_dir $OUT 2>&1 | tee pid.log; exec bash"

# Pane 2 (bottom-left): RL
tmux split-window -v -t "$SESSION:0.0" \
  "cd $DIR && $PYTHON evaluate_unified.py --controller rl --condition both --num_trials 1000 --num_detail 5 --output_dir $OUT 2>&1 | tee rl.log; exec bash"

# Pane 3 (bottom-right): MPPI
tmux split-window -v -t "$SESSION:0.2" \
  "cd $DIR && $PYTHON evaluate_unified.py --controller mppi --condition both --num_trials 1000 --num_detail 5 --output_dir $OUT 2>&1 | tee mppi.log; exec bash"

# Select pane layout even
tmux select-layout -t "$SESSION:0" tiled

echo "✅ All 4 controllers launched concurrently in tmux session '$SESSION'!"
echo "👉 Run 'tmux attach -t $SESSION' to view the 4-way dashboard."
