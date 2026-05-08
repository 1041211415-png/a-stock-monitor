@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo === PUSH TO GITHUB ===
echo.

echo [1] Set remote...
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git

echo [2] Create main branch...
"D:\Git\cmd\git.exe" branch -M main

echo [3] Push...
"D:\Git\cmd\git.exe" push -u origin main

echo.
echo Done!
pause
