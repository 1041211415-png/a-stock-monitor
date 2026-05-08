@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo === PUSH TO GITHUB ===
echo.

echo [Step 1] Remove old remote...
"D:\Git\cmd\git.exe" remote remove origin 2>nul

echo [Step 2] Add remote...
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git

echo [Step 3] Create main branch from master...
"D:\Git\cmd\git.exe" checkout -b main

echo [Step 4] Push main branch...
"D:\Git\cmd\git.exe" push -u origin main

echo.
echo === COMPLETE ===
pause
