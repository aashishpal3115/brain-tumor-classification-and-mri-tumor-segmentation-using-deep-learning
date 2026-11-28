# Windows Setup Guide

Step-by-step instructions to run the Brain Tumor Segmentation project locally on
Windows 10/11. Verified on Windows 11, Python 3.13, CPU-only PyTorch.

## Prerequisites

- Windows 10/11 (64-bit)
- ~8 GB free disk space (PyTorch + dependencies)
- No GPU required — everything runs on CPU. CUDA is used automatically if an
  NVIDIA GPU with drivers is present.

## 1. Install Python

Install Python 3.13 (or 3.12) from <https://www.python.org/downloads/> or via winget:

```powershell
winget install --id Python.Python.3.13 -e
```

**Important:** during installation, tick **"Add python.exe to PATH"**.

Verify in a *new* PowerShell window:

```powershell
python --version   # should print Python 3.13.x
```

If `python` still opens the Microsoft Store, disable the app execution alias:
Settings → Apps → Advanced app settings → App execution aliases → turn off
`python.exe` / `python3.exe`.

## 2. Create the virtual environment

> **Why not inside the project folder?** On Windows, deep paths under
> OneDrive/Desktop exceed the 260-character MAX_PATH limit and torch's license
> files fail to install (`WinError 206`). Create the venv at a short path
> instead — it does not need to live inside the repo.

```powershell
cd "C:\Users\pal08\OneDrive\Desktop\brain tumor project\Brain-Tumor-Segmentation-master\Brain-Tumor-Segmentation-master"

python -m venv C:\venvs\bts
C:\venvs\bts\Scripts\Activate.ps1
```

If activation is blocked by execution policy, run once:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## 3. Install dependencies

CPU-only PyTorch first (avoids the ~2.5 GB CUDA-bundled wheel; this machine has
no NVIDIA GPU):

```powershell
python -m pip install --upgrade pip
python -m pip install torch==2.13.0 torchvision==0.28.0 --index-url https://download.pytorch.org/whl/cpu
python -m pip install -r requirements.txt -r requirements-web.txt
```

If you have an NVIDIA GPU, skip the `--index-url` line and install the CUDA
build from <https://pytorch.org/get-started/locally/> instead.

## 4. Verify the model checkpoint

The trained weights ship with the repo:

```powershell
python -c "import torch; from bts.model import DynamicUNet; from bts.classifier import BrainTumorClassifier; m = DynamicUNet([16,32,64,128,256]); BrainTumorClassifier(m, torch.device('cpu')).restore_model(r'saved_models/UNet-[16, 32, 64, 128, 256].pt'); print('checkpoint OK')"
```

Expected: `checkpoint OK`. The file is `saved_models/UNet-[16, 32, 64, 128, 256].pt` (~7.4 MB).

## 5. Run inference from the CLI

```powershell
# Single image -> writes <name>_predicted.png next to the input (or into --ofp)
python api.py --file "images\0.94109_656.png" --ofp "images\API\Predicted_Mask"

# Whole folder -> --folder (alias of --dir) and --odp
python api.py --folder "C:\path\to\images" --odp "C:\path\to\output"

# Help
python api.py -h
```

## 6. Run the web app

**Easiest — one command** (equivalent of `npm run dev`):

```powershell
.\dev.ps1        # PowerShell
.\dev.bat        # Command Prompt / double-click in Explorer
```

Or run uvicorn directly:

```powershell
$env:APP_ENV = "development"   # disables the per-IP rate limit for local testing
python -m uvicorn web.main:app --host 127.0.0.1 --port 8000 --reload
```

Then open <http://127.0.0.1:8000>.

- `GET /` — upload / sample picker UI
- `GET /about`, `GET /gallery` — info and results gallery
- `POST /api/predict` — accepts multipart `file` (image) **or** form field
  `sample_id` (one of the 12 curated samples)
- `GET /healthz` — health check

Leave `APP_ENV` unset for production-like behavior (10 predictions/minute per IP).

## 7. Dataset (optional — only needed for training)

The web app and CLI never need the full dataset; `images/` and
`web/static/samples/` already contain usable test MRIs. To download the
Jun Cheng dataset (~several GB) for training only:

```powershell
python setup_scripts/download_dataset.py
python setup_scripts/unzip_dataset.py
python setup_scripts/extract_images.py
```

## Common errors and solutions

| Error | Cause / Fix |
|---|---|
| `WinError 206 filename or extension is too long` during pip install | Venv path too deep (OneDrive/Desktop). Recreate the venv at `C:\venvs\bts` (step 2). |
| `OSError: [WinError 4551] ... torch_python.dll` on first `import torch` | Windows Smart App Control blocked the DLL on first evaluation. Simply retry the command — SAC allows it after the reputation check completes. If it persists, check Windows Security → App & browser control → Smart App Control settings. |
| `python : The term 'python' is not recognized` | Python not on PATH, or the Microsoft Store alias is shadowing it. See step 1. |
| `ModuleNotFoundError: No module named 'bts'` / checkpoint not found | You must run commands from the repo root (`...\Brain-Tumor-Segmentation-master\Brain-Tumor-Segmentation-master`), where `bts/` and `saved_models/` live. |
| `429 Too many requests` from `/api/predict` | Rate limiter active. Set `$env:APP_ENV="development"` before starting uvicorn. |
| Inference very slow | Normal on CPU (~0.5–2 s per 512×512 image). Use fewer `torch` threads is already capped by the web app; for the CLI you can set `torch.set_num_threads` or just be patient. |
| `CUDA out of memory` / no GPU | Not applicable on CPU builds; install the CUDA torch build only if you have an NVIDIA GPU. |
