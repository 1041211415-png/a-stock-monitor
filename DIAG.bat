@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo === DIAGNOSTIC REPORT ===
echo.

echo [1] Git version...
"D:\Git\cmd\git.exe" --version
echo.

echo [2] Current directory...
echo %CD%
echo.

echo [3] Files to commit...
"D:\Git\cmd\git.exe" status
echo.

echo [4] Init repo...
"D:\Git\cmd\git.exe" init
echo.

echo [5] Config...
"D:\Git\cmd\git.exe" config user.name "1041211415-png"
"D:\Git\cmd\git.exe" config user.email "test@test.com"
echo.

echo [6] Add files...
"D:\Git\cmd\git.exe" add .
echo.

echo [7] Commit...
"D:\Git\cmd\git.exe" commit -m "Initial commit"
echo.

echo [8] Branch...
"D:\Git\cmd\git.exe" branch
echo.

echo [9] Remote...
"D:\Git\cmd\git.exe" remote -v
echo.

echo === READY TO PUSH ===
echo Run this command to push:
echo "D:\Git\cmd\git.exe" push -u origin master
echo.

pause
