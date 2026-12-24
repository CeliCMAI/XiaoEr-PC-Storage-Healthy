@echo off
setlocal
title Build XiaoEr PC ^& Storage Healthy
cd /d "%~dp0"

echo [1/3] Checking Python...
call :findpy
if defined PY goto havepy

echo.
echo Python is not installed (or not on PATH).
where winget >nul 2>&1
if errorlevel 1 goto manual

choice /c YN /m "Install Python 3.12 automatically with winget now"
if errorlevel 2 goto manual
winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
if errorlevel 1 goto manual

rem refresh PATH for this window (default per-user install location)
set "PATH=%LOCALAPPDATA%\Programs\Python\Python312;%LOCALAPPDATA%\Programs\Python\Python312\Scripts;%LOCALAPPDATA%\Programs\Python\Launcher;%PATH%"
call :findpy
if defined PY goto havepy
echo.
echo Python installed. Please CLOSE this window and double-click build.bat again.
pause
exit /b 0

:manual
echo.
echo Please install Python manually:
echo   1. Go to https://www.python.org/downloads/
echo   2. Run the installer and TICK "Add python.exe to PATH"
echo   3. Then double-click build.bat again
start "" https://www.python.org/downloads/
pause
exit /b 1

:havepy
echo Using: %PY%
%PY% --version

echo [2/3] Installing psutil and pyinstaller...
%PY% -m pip install --upgrade pip psutil pyinstaller
if errorlevel 1 ( echo pip install failed & pause & exit /b 1 )

echo [3/3] Building XiaoErHealthy.exe ...
%PY% -m PyInstaller --noconfirm --clean --onefile --noconsole ^
    --name XiaoErHealthy ^
    --icon logo.ico ^
    xiaoer_healthy.py
if errorlevel 1 ( echo Build failed & pause & exit /b 1 )

echo.
echo Done!  Your app is here:  %~dp0dist\XiaoErHealthy.exe
explorer "%~dp0dist"
pause
exit /b 0

rem ---- find a real Python (skip the Microsoft Store stub) ----
:findpy
set "PY="
py -3 -c "import sys" >nul 2>&1 && set "PY=py -3" && exit /b 0
python -c "import sys" >nul 2>&1 && set "PY=python" && exit /b 0
python3 -c "import sys" >nul 2>&1 && set "PY=python3" && exit /b 0
for %%V in (313 312 311 310 39) do (
    if exist "%LOCALAPPDATA%\Programs\Python\Python%%V\python.exe" (
        set "PY="%LOCALAPPDATA%\Programs\Python\Python%%V\python.exe""
        exit /b 0
    )
)
exit /b 0
