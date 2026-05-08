@echo off
chcp 65001 >nul
echo ========================================
echo A-Stock Monitor - Direct Deploy (CMD only)
echo ========================================
echo.

set REPO_URL=https://github.com/1041211415-png/a-stock-monitor.git

echo Step 1: Navigate to project...
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"
echo Current dir: %CD%
echo.

echo Step 2: Git config (if needed)...
git config --global user.name "1041211415-png" 2>nul
git config --global user.email "1041211415-png@users.noreply.github.com" 2>nul
echo [OK] Git config set
echo.

echo Step 3: Init repo (if needed)...
if not exist .git (
    git init
    echo [OK] Repo initialized
) else (
    echo [SKIP] Repo already exists
)
echo.

echo Step 4: Add files...
git add .
echo [OK] Files added
echo.

echo Step 5: Commit...
git commit -m "Initial commit: A-Stock Market Monitor" 2>nul
if %errorlevel% equ 0 (
    echo [OK] Committed
) else (
    echo [INFO] Already committed or nothing to commit
)
echo.

echo Step 6: Set remote...
git remote remove origin 2>nul
git remote add origin %REPO_URL%
echo [OK] Remote set: %REPO_URL%
echo.

echo Step 7: Set branch...
git branch -M main
echo [OK] Branch set to main
echo.

echo Step 8: Push to GitHub...
echo Pushing... (may ask for username/password or token)
git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo [SUCCESS] Deployed!
    echo ========================================
    echo.
    echo Your repo: https://github.com/1041211415-png/a-stock-monitor
) else (
    echo.
    echo [ERROR] Push failed.
    echo.
    echo Solutions:
    echo 1. Generate token: https://github.com/settings/tokens
    echo 2. Use: git push https://<TOKEN>@github.com/1041211415-png/a-stock-monitor.git
    echo.
)

pause
