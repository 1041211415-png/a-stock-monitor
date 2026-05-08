#!/bin/bash
# A股大盘监控系统 - GitHub一键部署脚本
# 使用方法: bash setup.sh

set -e

echo "============================================"
echo "📊 A股大盘监控系统 - GitHub部署"
echo "============================================"

# 检查GitHub CLI
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI未安装"
    echo "请先安装: https://cli.github.com/"
    exit 1
fi

# 检查GitHub登录状态
if ! gh auth status &> /dev/null; then
    echo "⚠️ 未登录GitHub，正在打开浏览器..."
    gh auth login
fi

# 配置变量
REPO_NAME="stock-market-monitor"
REPO_DESCRIPTION="A股大盘监控系统 - 自动抓取数据生成图表"

echo ""
echo "1️⃣ 创建GitHub仓库..."
gh repo create "$REPO_NAME" --public --description "$REPO_DESCRIPTION" --clone

cd "$REPO_NAME"

echo ""
echo "2️⃣ 配置Secrets..."

# 提示用户输入代理信息
echo ""
echo "📋 请提供Clash订阅中的代理信息:"
read -p "代理服务器地址 (如: 63950cfc-tes1s0-tgmt3n-dz3j.ctupro.wkuaishou.com): " PROXY_HOST
read -p "代理端口 (如: 443): " PROXY_PORT
read -p "代理用户名 (如: 7c3707da-243a-11f1-9856-f23c9313b177): " PROXY_USER
read -p "代理密码 (同上): " PROXY_PASS

# 添加Secrets
echo ""
echo "🔐 添加代理Secrets..."
gh secret set PROXY_HOST --body "$PROXY_HOST"
gh secret set PROXY_PORT --body "$PROXY_PORT"
gh secret set PROXY_USERNAME --body "$PROXY_USER"
gh secret set PROXY_PASSWORD --body "$PROXY_PASS"

echo ""
echo "3️⃣ 推送代码..."
git add .
git commit -m "feat: 初始化A股大盘监控系统"
git push origin main

echo ""
echo "4️⃣ 启用GitHub Pages (可选)..."
gh repo edit "$REPO_NAME" --enable-pages

echo ""
echo "============================================"
echo "✅ 部署完成!"
echo "============================================"
echo ""
echo "📋 接下来:"
echo "1. 访问 https://github.com/YOUR_USERNAME/$REPO_NAME"
echo "2. 查看Actions标签页，查看定时任务执行状态"
echo "3. 配置GitHub Pages后，访问 https://YOUR_USERNAME.github.io/$REPO_NAME"
echo ""
echo "⏰ 执行时间:"
echo "  - 开盘监控: 周一至周五 09:30 (北京时间)"
echo "  - 收盘监控: 周一至周五 15:00 (北京时间)"
echo ""
