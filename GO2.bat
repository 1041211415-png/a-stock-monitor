@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo Working in: %CD%
echo.

echo [1] Initialize git...
if not exist .git (
    "D:\Git\cmd\git.exe" init
    "D:\Git\cmd\git.exe" config user.name "1041211415-png"
    "D:\Git\cmd\git.exe" config user.email "user@github.com"
)
echo [OK]

echo [2] Add files...
"D:\Git\cmd\git.exe" add .
echo [OK]

echo [3] Commit...
"D:\Git\cmd\git.exe" commit -m "Initial: A-Stock Monitor"
echo [OK]

echo [4] Branch...
"D:\Git\cmd\git.exe" branch -M main
echo [OK]

echo [5] Remote...
"D:\Git\cmd\git.exe" remote remove origin 2>nul
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git
echo [OK]

echo [6] Push...
"D:\Git\cmd\git.exe" push -u origin main

echo.
echo Done! Check https://github.com/1041211415-png/a-stock-monitor
pause
