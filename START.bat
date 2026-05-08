@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"
"D:\Git\cmd\git.exe" init
"D:\Git\cmd\git.exe" add .
"D:\Git\cmd\git.exe" commit -m "Initial commit: A-Stock Market Monitor"
"D:\Git\cmd\git.exe" branch -M main
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git
"D:\Git\cmd\git.exe" push -u origin main
pause
