@echo off
setlocal EnableDelayedExpansion

title EPL Printer Setup
color 07

REM === Check for admin privileges ===
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================
echo   EPL Printer - Setup ^& Print
echo ============================================
echo.

REM === Check if Python is installed ===
where python >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] Python is already installed.
    python --version
    echo.
    goto :install_deps
)

echo [..] Python not found. Installing Python 3.12...
echo.

REM === Download Python installer ===
set "PYTHON_URL=https://www.python.org/ftp/python/3.12.7/python-3.12.7-amd64.exe"
set "INSTALLER=%TEMP%\python_installer.exe"

powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%PYTHON_URL%' -OutFile '%INSTALLER%' -UseBasicParsing"

if not exist "%INSTALLER%" (
    echo [FAIL] Could not download Python installer.
    echo        Please check your internet connection.
    echo.
    pause
    exit /b 1
)

REM === Install Python silently ===
echo [..] Installing Python (this may take a minute)...
"%INSTALLER%" /quiet InstallAllUsers=1 PrependPath=1 Include_pip=1 Include_launcher=1

REM === Clean up installer ===
del "%INSTALLER%" >nul 2>&1

REM === Refresh PATH ===
set "PATH=C:\Program Files\Python312;C:\Program Files\Python312\Scripts;%PATH%"

REM === Verify installation ===
where python >nul 2>&1
if %errorLevel% neq 0 (
    echo [FAIL] Python installation failed.
    echo        Please install Python manually from https://www.python.org
    echo.
    pause
    exit /b 1
)

echo [OK] Python installed successfully.
python --version
echo.

:install_deps
echo [..] Installing pywin32...
pip install pywin32 --quiet --disable-pip-version-check
if %errorLevel% neq 0 (
    echo [FAIL] Could not install pywin32.
    echo        Try running: pip install pywin32
    echo.
    pause
    exit /b 1
)
echo [OK] pywin32 installed.
echo.

REM === Get the directory where this .bat file lives ===
set "SCRIPT_DIR=%~dp0"

REM === Check if print_epl.py exists next to this .bat file ===
if not exist "%SCRIPT_DIR%print_epl.py" (
    echo [FAIL] print_epl.py was not found next to this .bat file.
    echo        Place print_epl.py in the same folder as this .bat file.
    echo.
    pause
    exit /b 1
)

REM === Check for EPL file argument or prompt user ===
if "%~1"=="" (
    echo ============================================
    echo   Usage: Drop an .epl file onto this .bat
    echo   Or drag an .epl file onto this file.
    echo ============================================
    echo.
    echo To print, drag and drop an .epl file onto this .bat file.
    echo.
    pause
    exit /b 0
)

REM === Print the EPL file ===
echo [..] Printing: %~1
echo.
python "%SCRIPT_DIR%print_epl.py" "%~1"
echo.
pause
