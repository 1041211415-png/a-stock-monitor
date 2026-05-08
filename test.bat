@echo off
chcp 65001 >nul
echo 测试脚本
echo =========
echo 当前目录: %CD%
echo.
echo 检查文件:
dir *.py *.bat *.yml *.md
echo.
echo 测试完成 - 按任意键退出
pause
