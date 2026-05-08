# A股大盘监控系统 - GitHub一键部署脚本 (Windows PowerShell版)
# 使用方法: 右键 -> 使用PowerShell运行

param(
    [string]$ProxyHost = "",
    [string]$ProxyPort = "443",
    [string]$ProxyUser = "",
    [string]$ProxyPass = ""
)

$ErrorActionPreference = "Stop"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "📊 A股大盘监控系统 - GitHub部署" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# 检查GitHub CLI
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "❌ GitHub CLI未安装" -ForegroundColor Red
    Write-Host "请先安装: https://cli.github.com/" -ForegroundColor Yellow
    Write-Host "安装命令: winget install GitHub.cli" -ForegroundColor Gray
    exit 1
}

# 检查GitHub登录状态
try {
    gh auth status 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "⚠️ 未登录GitHub，正在打开浏览器..." -ForegroundColor Yellow
        gh auth login
    }
} catch {
    Write-Host "⚠️ 未登录GitHub，正在打开浏览器..." -ForegroundColor Yellow
    gh auth login
}

# 配置变量
$RepoName = "stock-market-monitor"
$RepoDesc = "A股大盘监控系统 - 自动抓取数据生成图表"

Write-Host ""
Write-Host "1️⃣ 创建GitHub仓库..." -ForegroundColor Green

# 检查仓库是否已存在
$existingRepo = gh repo view "$RepoName" 2>$null
if ($existingRepo) {
    Write-Host "   仓库已存在，使用现有仓库" -ForegroundColor Yellow
} else {
    gh repo create $RepoName --public --description $RepoDesc --clone
}

# 进入仓库目录
Set-Location -Path ".\$RepoName" -ErrorAction SilentlyContinue
if (-not (Test-Path ".\README.md")) {
    Set-Location ..
    Remove-Item -Path ".\$RepoName" -Recurse -Force -ErrorAction SilentlyContinue
    gh repo create $RepoName --public --description $RepoDesc --clone
    Set-Location ".\$RepoName"
}

# 复制项目文件
$sourceDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceFiles = @("market_monitor.py", "generate_chart.py", "generate_report.py", 
                  "requirements.txt", "README.md", ".github\workflows\market_monitor.yml")

foreach ($file in $sourceFiles) {
    $srcPath = Join-Path $sourceDir $file
    if (Test-Path $srcPath) {
        $destPath = Join-Path "." $file
        $destDir = Split-Path -Parent $destPath
        if (-not (Test-Path $destDir)) {
            New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        }
        Copy-Item -Path $srcPath -Destination $destPath -Force
        Write-Host "   ✓ 复制: $file" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "2️⃣ 配置Secrets..." -ForegroundColor Green

# 交互式输入
if ([string]::IsNullOrEmpty($ProxyHost)) {
    Write-Host ""
    Write-Host "📋 请提供代理信息 (直接回车使用默认值):" -ForegroundColor Yellow
    $ProxyHost = Read-Host "代理服务器 (如: 63950cfc-tes1s0-tgmt3n-dz3j.ctupro.wkuaishou.com)"
    if ([string]::IsNullOrEmpty($ProxyHost)) { $ProxyHost = "63950cfc-tes1s0-tgmt3n-dz3j.ctupro.wkuaishou.com" }
}

if ([string]::IsNullOrEmpty($ProxyPort)) {
    $ProxyPort = Read-Host "代理端口 (默认: 443)"
    if ([string]::IsNullOrEmpty($ProxyPort)) { $ProxyPort = "443" }
}

if ([string]::IsNullOrEmpty($ProxyUser)) {
    $ProxyUser = Read-Host "代理用户名 (如: 7c3707da-243a-11f1-9856-f23c9313b177)"
    if ([string]::IsNullOrEmpty($ProxyUser)) { $ProxyUser = "7c3707da-243a-11f1-9856-f23c9313b177" }
}

if ([string]::IsNullOrEmpty($ProxyPass)) {
    $ProxyPass = Read-Host "代理密码 (同上)"
    if ([string]::IsNullOrEmpty($ProxyPass)) { $ProxyPass = "7c3707da-243a-11f1-9856-f23c9313b177" }
}

Write-Host ""
Write-Host "🔐 添加代理Secrets..." -ForegroundColor Cyan
gh secret set PROXY_HOST --body $ProxyHost
gh secret set PROXY_PORT --body $ProxyPort
gh secret set PROXY_USERNAME --body $ProxyUser
gh secret set PROXY_PASSWORD --body $ProxyPass

Write-Host ""
Write-Host "3️⃣ 推送代码..." -ForegroundColor Green
git init 2>$null
git add .
git commit -m "feat: 初始化A股大盘监控系统"
git branch -M main
git remote set-url origin https://github.com/$(gh api user --jq .login)/$RepoName.git 2>$null
git push -u origin main

Write-Host ""
Write-Host "4️⃣ 触发首次测试运行..." -ForegroundColor Green
gh workflow run market_monitor.yml --ref main

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "✅ 部署完成!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 接下来:" -ForegroundColor Yellow
Write-Host "1. 访问 https://github.com/$(gh api user --jq .login)/$RepoName" 
Write-Host "2. 查看Actions标签页，查看任务执行状态"
Write-Host ""
Write-Host "⏰ 执行时间:" -ForegroundColor Cyan
Write-Host "  - 开盘监控: 周一至周五 09:30 (北京时间)"
Write-Host "  - 收盘监控: 周一至周五 15:00 (北京时间)"
Write-Host ""

# 获取用户名
$username = gh api user --jq .login
Write-Host "🌐 仓库地址: https://github.com/$username/$RepoName" -ForegroundColor Cyan
Write-Host "📊 Actions: https://github.com/$username/$RepoName/actions" -ForegroundColor Cyan
