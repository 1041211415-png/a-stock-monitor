@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo === DEPLOY SCRIPT ===
echo.

echo Checking files...
dir *.py *.md *.yml *.txt /b

echo.
echo Running git commands...
"D:\Git\cmd\git.exe" init
"D:\Git\cmd\git.exe" add .
"D:\Git\cmd\git.exe" commit -m "Deploy"
"D:\Git\cmd\git.exe" branch -M main
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git

echo.
echo Press any key to push...
pause >nul

echo Pushing...
"D:\Git\cmd\git.exe" push -u origin main

echo.
echo === COMPLETE ===
echo.
pause
