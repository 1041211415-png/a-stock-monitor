@echo off
echo ========================================
echo Installing Git for Windows
echo ========================================
echo.

echo [1/2] Downloading Git installer...
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/git-for-windows/git/releases/download/v2.44.0.windows.1/Git-2.44.0-64-bit.exe' -OutFile '%TEMP%\git-installer.exe'"

echo [2/2] Running installer...
echo Please follow the wizard, click Next to install with default settings.
echo.
start /wait %TEMP%\git-installer.exe

echo.
echo ========================================
echo Installation complete!
echo ========================================
echo.
echo Refreshing environment...
refreshenv >nul 2>&1

echo.
echo Verifying installation...
git --version

if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] Git is ready!
    echo.
    echo Now run: deploy.bat
) else (
    echo.
    echo [INFO] Please restart your terminal and run deploy.bat
    echo Or manually add Git to PATH: C:\Program Files\Git\cmd
)

echo.
pause
