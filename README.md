# Baloo Benchmark

Unified benchmarking and hand-tuning workspace for the **Baloo** soft dual-arm robot across four controllers: **Open-Loop**, **6-Joint Slip-Correction PID**, **PPO RL (`lucky-silence-739`)**, and **MPPI**.

This umbrella repository pins compatible versions of [`baloo-gym`](https://github.com/apd915/baloo-gym) and [`baloo-mujoco-sim`](https://github.com/apd915/baloo-mujoco-sim) via Git submodules, bundles the RL evaluation checkpoint (`checkpoints/lucky-silence-739/model.zip`) and deterministic 1,000-box LHS test set (`1000_lhs_samples.txt`), and provides a single setup and benchmark entry point.

---

## Repository Structure

```text
baloo-benchmark/
├── setup.sh                              # One-command venv + C++ plugin + XML setup
├── evaluate_unified.py                   # -> baloo-gym/evaluate_unified.py
├── HAND_TUNING_GUIDE.md                  # -> baloo-mujoco-sim/docs/hand_tuning_guide.md
├── 1000_lhs_samples.txt                  # Deterministic 1,000 LHS boxes (seed=42)
├── checkpoints/lucky-silence-739/
│   └── model.zip                         # Pretrained PPO RL policy (7.3 MB)
├── run_weekend_eval.sh                   # Sequential 1,000-trial 4-controller suite
├── run_parallel_bg.sh                    # Background 4-controller runner
├── run_parallel_tmux.sh                  # 2x2 tmux dashboard runner
├── baloo-gym/                            # Submodule: envs, RL, PIDHugger, evaluate_unified
└── baloo-mujoco-sim/                     # Submodule: MuJoCo XML, C++ plugins, PID/MPPI scripts
```

---

## Setup from Scratch (Ubuntu / Linux)

### Prerequisites
* `git`, `cmake`, `g++`, `curl`, `tar`
* [`uv`](https://docs.astral.sh/uv/getting-started/installation/)
* `sudo` access (used by `baloo-mujoco-sim/install.sh` to install `ruckig v0.14.0` and run `ldconfig`)
* OpenGL / EGL libraries for MuJoCo rendering (e.g., `libgl1`, `libglfw3`, `libegl1`)

### Clone & Install
```bash
git clone --recurse-submodules https://github.com/apd915/baloo-benchmark.git
cd baloo-benchmark
bash setup.sh
source baloo-gym/.venv/bin/activate
```

`setup.sh` will:
1. Create `baloo-gym/.venv` and install both `baloo-gym` and `baloo-mujoco-sim` in editable mode.
2. Build `ruckig v0.14.0` and the custom MuJoCo C++ plugins (`libjoint_angle_estimator.so`, `libRuckigActuator.so`, `libMotionProfileServo.so`).
3. Regenerate `baloo_v0.2.0.xml` with your local mesh paths.

---

## Quick Start

### 1. Interactive 3D Hand-Tuning (Single Box)
Run a single box in the interactive MuJoCo 3D viewer (prints a per-joint chamber-pressure saturation summary and saves a `2x3` histogram under `evaluation_results/handtuned_plots/`):

```bash
# PID (edit gains in baloo-mujoco-sim/src/baloo_mujoco_sim/controllers/PID/pid_controller_handtuned.py)
python -m baloo_mujoco_sim.controllers.PID.pid_controller_handtuned        # Default 3 kg box
python -m baloo_mujoco_sim.controllers.PID.pid_controller_handtuned 419    # Heavy 9.1 kg box
python -m baloo_mujoco_sim.controllers.PID.pid_controller_handtuned 336    # Rotated 49.4° box

# MPPI (edit weights in baloo-mujoco-sim/src/baloo_mujoco_sim/controllers/mpc/mpc_controller_handtuned.py)
python -m baloo_mujoco_sim.controllers.mpc.mpc_controller_handtuned 126
python -m baloo_mujoco_sim.controllers.mpc.mpc_controller_handtuned 419
```

See [HAND_TUNING_GUIDE.md](HAND_TUNING_GUIDE.md) for the full PID and MPPI tuning workflow.

### 2. Fast Batch Validation (Terminal-Only)
Test your hand-tuned PID or MPPI parameters across 20 LHS boxes without writing logs/videos (`--no_save`):

```bash
python evaluate_unified.py --controller pid --percentile p99 --condition nopert --num_trials 20 --no_save
python evaluate_unified.py --controller pid --percentile p99 --condition pert100 --num_trials 20 --no_save

python evaluate_unified.py --controller mppi --percentile p99 --condition nopert --num_trials 20 --no_save
```

Useful flags:
* `--pid_source {handtuned,optuna}` (default: `handtuned`)
* `--mppi_source {handtuned,curtis}` (default: `handtuned`)
* `--no_save` — runs fresh and prints results to the terminal only.

### 3. Full 1,000-Trial Benchmark Suite
Run all 4 controllers (`rl`, `open_loop`, `pid`, `mppi`) across `p90`, `p95`, `p99` pressure limits and `0 N` / `100 N` perturbations:

```bash
bash run_weekend_eval.sh
# or run all 4 controllers concurrently in tmux:
bash run_parallel_tmux.sh
```

Results, histograms, rollout videos, and `unified_comparison.md` / `unified_comparison.csv` are written under `evaluation_results/`.
