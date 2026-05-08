# A股大盘监控系统 - GitHub Actions

定时抓取A股大盘指数数据，生成可视化图表，自动同步到腾讯文档。

## 功能特性

- 📊 实时监控上证指数、深证成指、创业板指
- 📈 生成交互式K线图表
- ☁️ 通过代理节点访问国内金融网站
- 📱 图表自动上传到腾讯文档

## 执行时间

- 开盘监控：周一至周五 09:30（北京时间）
- 收盘监控：周一至周五 15:00（北京时间）

## 技术架构

- **数据源**：通过代理访问新浪财经/腾讯财经
- **图表生成**：Python + matplotlib
- **代理服务**：Clash订阅节点

## 文件说明

```
├── market_monitor.py      # 主监控脚本
├── requirements.txt      # Python依赖
├── .github/
│   └── workflows/
│       └── market_monitor.yml  # GitHub Actions配置
```

## 配置 Secrets

在GitHub仓库设置中添加以下Secrets：

| Secret名称 | 说明 | 示例值 |
|-----------|------|--------|
| PROXY_HOST | 代理服务器地址 | 见Clash订阅 |
| PROXY_PORT | 代理端口 | 443 |
| PROXY_USERNAME | 代理用户名 | 7c3707da-xxx |
| PROXY_PASSWORD | 代理密码 | 7c3707da-xxx |
| TENCENT_DOCS_TOKEN | 腾讯文档访问令牌 | (可选) |

## 使用协议

本工具仅供个人学习研究使用，数据来源于公开网络接口。
