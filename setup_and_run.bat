@echo off
cd /d "%~dp0"

echo Creating virtual environment...
if not exist venv\ (
    python -m venv venv
)

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Upgrading pip...
python -m pip install --upgrade pip

echo Installing dependencies...
pip install --no-cache-dir -r requirements.txt
if errorlevel 1 (
    echo Failed to install dependencies
    pause
    exit /b 1
)

echo Starting the Flask application...
python app.py

pause 