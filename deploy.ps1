# A股大盘指数监控系统 - 一键部署脚本
# 使用方法：在PowerShell中执行 .\deploy.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "A股大盘指数监控系统 - GitHub部署" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查gh CLI是否安装
Write-Host "[1/5] 检查GitHub CLI..." -ForegroundColor Yellow
try {
    $ghVersion = gh --version
    Write-Host "✓ GitHub CLI已安装: $($ghVersion[0])" -ForegroundColor Green
} catch {
    Write-Host "✗ GitHub CLI未安装，请先安装: https://cli.github.com/" -ForegroundColor Red
    exit 1
}

# 检查git是否安装
Write-Host ""
Write-Host "[2/5] 检查Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version
    Write-Host "✓ Git已安装: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Git未安装，请先安装: https://git-scm.com/" -ForegroundColor Red
    exit 1
}

# 获取GitHub用户名
Write-Host ""
Write-Host "[3/5] 获取GitHub用户信息..." -ForegroundColor Yellow
$githubUser = gh api user --jq '.login' 2>$null
if (-not $githubUser) {
    Write-Host "✗ 未登录GitHub，请先执行: gh auth login" -ForegroundColor Red
    exit 1
}
Write-Host "✓ GitHub用户: $githubUser" -ForegroundColor Green

# 创建GitHub仓库
Write-Host ""
Write-Host "[4/5] 创建GitHub仓库..." -ForegroundColor Yellow
$repoName = "a-stock-monitor"
$repoExists = gh repo list --json name --jq ".[] | select(.name == `"$repoName`") | .name" 2>$null

if ($repoExists -eq $repoName) {
    Write-Host "✓ 仓库 $repoName 已存在" -ForegroundColor Yellow
} else {
    gh repo create $repoName --public --description "A股大盘指数监控系统 - 自动抓取新浪财经数据，生成趋势图和报告"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ 仓库创建成功: https://github.com/$githubUser/$repoName" -ForegroundColor Green
    } else {
        Write-Host "✗ 仓库创建失败" -ForegroundColor Red
        exit 1
    }
}

# 初始化并推送代码
Write-Host ""
Write-Host "[5/5] 初始化并推送代码..." -ForegroundColor Yellow

# 初始化git仓库
if (-not (Test-Path ".git")) {
    git init
    Write-Host "✓ Git仓库初始化完成" -ForegroundColor Green
}

# 添加所有文件
git add .
Write-Host "✓ 文件已添加到暂存区" -ForegroundColor Green

# 提交
$commitMsg = @"
Initial commit: A股大盘指数监控系统

- 支持监控上证指数、深证成指、创业板指
- 自动抓取新浪财经数据
- GitHub Actions自动每日更新
- 生成趋势图和Markdown报告
"@
git commit -m $commitMsg
Write-Host "✓ 代码已提交" -ForegroundColor Green

# 设置主分支
git branch -M main

# 添加远程仓库
$remoteUrl = "https://github.com/$githubUser/$repoName.git"
$existingRemote = git remote get-url origin 2>$null

if ($existingRemote -ne $remoteUrl) {
    if ($existingRemote) {
        git remote set-url origin $remoteUrl
    } else {
        git remote add origin $remoteUrl
    }
    Write-Host "✓ 远程仓库已配置: $remoteUrl" -ForegroundColor Green
}

# 推送代码
Write-Host ""
Write-Host "正在推送代码到GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "✓ 部署成功！" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "仓库地址: https://github.com/$githubUser/$repoName" -ForegroundColor Cyan
    Write-Host "Actions页面: https://github.com/$githubUser/$repoName/actions" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "下一步:" -ForegroundColor Yellow
    Write-Host "1. 访问仓库地址查看代码" -ForegroundColor White
    Write-Host "2. 在Settings > Actions > General中启用GitHub Actions" -ForegroundColor White
    Write-Host "3. Actions将每日自动运行（默认UTC 01:00）" -ForegroundColor White
    Write-Host "4. 可手动触发：Actions > Update Stock Market Data > Run workflow" -ForegroundColor White
} else {
    Write-Host ""
    Write-Host "✗ 代码推送失败，请检查错误信息" -ForegroundColor Red
    exit 1
}
