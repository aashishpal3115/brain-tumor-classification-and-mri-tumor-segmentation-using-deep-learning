# One-command dev startup for the Brain Tumor Segmentation web app.
# Equivalent of "npm run dev" -- run:  .\dev.ps1
Set-Location $PSScriptRoot

$VenvPython = "C:\venvs\bts\Scripts\python.exe"
if (-not (Test-Path $VenvPython)) {
    Write-Error "Virtual environment not found at $VenvPython - see WINDOWS_SETUP.md"
    exit 1
}

$env:APP_ENV = "development"
& $VenvPython -m uvicorn web.main:app --host 127.0.0.1 --port 8000 --reload
