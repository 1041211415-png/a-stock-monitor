@echo off
chcp 65001 >nul
echo ========================================
echo A股大盘指数监控系统 - 一键部署
echo ========================================
echo.

REM 检查git
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] Git未安装，请先安装: https://git-scm.com/download/win
    pause
    exit /b 1
)

REM 检查gh
where gh >nul 2>&1
if %errorlevel% neq 0 (
    echo [警告] GitHub CLI未安装
    echo 请手动创建仓库: https://github.com/new
    echo 仓库名: a-stock-monitor
    echo.
    set /p manual="是否已完成手动创建? (y/n): "
    if /i not "!manual!"=="y" (
        pause
        exit /b 1
    )
)

echo [1/5] 检查Git配置...
git config --global user.name >nul 2>&1
if %errorlevel% neq 0 (
    set /p name="输入您的名字: "
    git config --global user.name "!name!"
)

git config --global user.email >nul 2>&1
if %errorlevel% neq 0 (
    set /p email="输入您的邮箱: "
    git config --global user.email "!email!"
)

echo [2/5] 初始化Git仓库...
if not exist .git (
    git init
    echo ✓ Git仓库初始化完成
)

echo [3/5] 创建GitHub仓库...
if exist .git\config (
    findstr /C:"remote " .git\config >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ 远程仓库已配置
        goto push
    )
)

REM 使用gh创建仓库
gh repo create a-stock-monitor --public --description "A股大盘指数监控系统" 2>nul
if %errorlevel% equ 0 (
    echo ✓ GitHub仓库创建成功
) else (
    echo [提示] 如果仓库已存在，继续执行...
)

:push
echo [4/5] 添加文件到Git...
git add .

echo [5/5] 提交并推送...
git commit -m "Initial commit: A股大盘指数监控系统

- 支持监控上证指数、深证成指、创业板指
- 自动抓取新浪财经数据
- GitHub Actions自动每日更新
- 生成趋势图和Markdown报告" 2>nul

git branch -M main 2>nul

REM 获取GitHub用户名
for /f "tokens=*" %%i in ('gh api user --jq .login 2^>nul') do set USERNAME=%%i

if "%USERNAME%"=="" (
    set /p USERNAME="输入您的GitHub用户名: "
)

git remote add origin https://github.com/%USERNAME%/a-stock-monitor.git 2>nul
git remote set-url origin https://github.com/%USERNAME%/a-stock-monitor.git 2>nul

echo.
echo 正在推送到GitHub...
git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo ✓ 部署成功！
    echo ========================================
    echo.
    echo 仓库地址: https://github.com/%USERNAME%/a-stock-monitor
    echo Actions:   https://github.com/%USERNAME%/a-stock-monitor/actions
    echo.
    echo 下一步:
    echo 1. 访问仓库查看代码
    echo 2. 在Settings ^> Actions中启用GitHub Actions
    echo 3. 配置Secrets (PROXY_HOST等)
    echo.
) else (
    echo.
    echo [错误] 推送失败，请检查:
    echo 1. GitHub登录状态: gh auth login
    echo 2. 仓库是否存在
    echo 3. 网络连接
    echo.
)

pause
