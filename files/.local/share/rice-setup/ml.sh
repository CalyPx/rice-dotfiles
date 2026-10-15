#!/usr/bin/env bash
# ML environment: Python 3.12 venv with PyTorch (CUDA matched to your NVIDIA driver), numpy, pandas, opencv, jupyter.
# Run:  bash ~/.local/share/rice-setup/ml.sh        (downloads a few GB, takes a while)
set -u
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
export PATH="$HOME/.local/bin:$PATH"

log "GPU"
if have nvidia-smi; then
  nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader
else
  warn "nvidia-smi not found, so the NVIDIA driver is not working. torch will fall back to CPU."
  warn "Fix: enable RPM Fusion, then: sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda  (reboot after)."
fi

have uv || { log "Installing uv"; curl -LsSf https://astral.sh/uv/install.sh | sh; export PATH="$HOME/.local/bin:$PATH"; }
have uv || { warn "uv missing, stopping."; exit 1; }

ENV="$HOME/.venvs/ml"
log "Creating $ENV (Python 3.12)"
mkdir -p "$HOME/.venvs"
uv venv --python 3.12 "$ENV" || { warn "venv creation failed"; exit 1; }

log "Installing PyTorch (CUDA build picked automatically from your driver)"
uv pip install --python "$ENV/bin/python" torch torchvision torchaudio --torch-backend=auto || warn "torch install failed"

log "Installing the data/ML stack"
uv pip install --python "$ENV/bin/python" numpy pandas scipy matplotlib seaborn scikit-learn opencv-python pillow tqdm jupyterlab ipykernel \
  || warn "some packages failed"
"$ENV/bin/python" -m ipykernel install --user --name ml --display-name "Python (ml)" >/dev/null 2>&1

# VS Code: use this env by default
S="$HOME/.config/Code/User/settings.json"
if [ -f "$S" ] && ! grep -q defaultInterpreterPath "$S"; then
  sed -i '0,/^{/s//{\n  "python.defaultInterpreterPath": "${userHome}\/.venvs\/ml\/bin\/python",/' "$S"
fi

log "Check"
"$ENV/bin/python" - <<'PY'
import torch
print("torch", torch.__version__)
ok = torch.cuda.is_available()
print("cuda available:", ok)
if ok:
    print("gpu:", torch.cuda.get_device_name(0))
    x = torch.randn(2000, 2000, device="cuda"); print("matmul on gpu ok:", float((x @ x).mean()) == float((x @ x).mean()))
PY
echo
echo "Use it:  ml          (activate the env in any terminal)"
echo "         jl          (open JupyterLab)"
echo "         In VS Code notebooks pick the kernel 'Python (ml)'."
