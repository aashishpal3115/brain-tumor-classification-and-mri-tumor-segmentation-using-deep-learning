@echo off
REM One-command dev startup for the Brain Tumor Segmentation web app.
REM Equivalent of "npm run dev" -- just double-click or run: dev.bat
cd /d "%~dp0"

set "VENV_PYTHON=C:\venvs\bts\Scripts\python.exe"
if not exist "%VENV_PYTHON%" (
    echo Virtual environment not found at %VENV_PYTHON%
    echo See WINDOWS_SETUP.md for setup instructions.
    pause
    exit /b 1
)

set APP_ENV=development
"%VENV_PYTHON%" -m uvicorn web.main:app --host 127.0.0.1 --port 8000 --reload
pause
