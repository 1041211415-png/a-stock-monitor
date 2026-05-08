@echo off
echo ========================================
echo A-Stock Monitor - One-Click Deploy
echo ========================================
echo.

REM Check git
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Git not found. Install: https://git-scm.com/download/win
    pause
    exit /b 1
)
echo [OK] Git found

REM Check gh
where gh >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] GitHub CLI not found
    echo Please manually create repo: https://github.com/new
    echo Repo name: a-stock-monitor
    echo.
    set /p manual="Already created manually? (y/n): "
    if /i not "!manual!"=="y" (
        pause
        exit /b 1
    )
) else (
    echo [OK] GitHub CLI found
)

echo.
echo [Step 1/4] Checking Git config...
git config --global user.name >nul 2>&1
if %errorlevel% neq 0 (
    set /p name="Enter your name: "
    git config --global user.name "!name!"
)

git config --global user.email >nul 2>&1
if %errorlevel% neq 0 (
    set /p email="Enter your email: "
    git config --global user.email "!email!"
)
echo [OK] Git config ready

echo.
echo [Step 2/4] Initializing Git repo...
if not exist .git (
    git init
    echo [OK] Git repo initialized
)

echo.
echo [Step 3/4] Creating GitHub repo...
gh repo create a-stock-monitor --public --description "A-Stock Market Monitor" 2>nul
if %errorlevel% equ 0 (
    echo [OK] GitHub repo created
) else (
    echo [INFO] Repo may already exist, continuing...
)

echo.
echo [Step 4/4] Pushing code to GitHub...
git add .
git commit -m "Initial commit: A-Stock Market Monitor

- Monitor Shanghai, Shenzhen, ChiNext indices
- Auto-fetch Sina Finance data
- GitHub Actions auto daily update
- Generate trend charts and reports" 2>nul

git branch -M main 2>nul

REM Get GitHub username
for /f "tokens=*" %%i in ('gh api user --jq .login 2^>nul') do set USERNAME=%%i

if "%USERNAME%"=="" (
    set /p USERNAME="Enter your GitHub username: "
)

git remote add origin https://github.com/%USERNAME%/a-stock-monitor.git 2>nul
git remote set-url origin https://github.com/%USERNAME%/a-stock-monitor.git 2>nul

echo.
echo Pushing to GitHub...
git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo [SUCCESS] Deploy Complete!
    echo ========================================
    echo.
    echo Repo URL: https://github.com/%USERNAME%/a-stock-monitor
    echo Actions:  https://github.com/%USERNAME%/a-stock-monitor/actions
    echo.
    echo Next Steps:
    echo 1. Visit repo to view code
    echo 2. Enable Actions in Settings
    echo 3. Add Secrets (PROXY_HOST, etc.)
) else (
    echo.
    echo [ERROR] Push failed. Check:
    echo 1. GitHub login: gh auth login
    echo 2. Repo exists
    echo 3. Network connection
)

echo.
pause
