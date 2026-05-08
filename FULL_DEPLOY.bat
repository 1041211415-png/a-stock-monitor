@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo Step 1: Initialize Git...
"D:\Git\cmd\git.exe" init
"D:\Git\cmd\git.exe" config user.name "1041211415-png"
"D:\Git\cmd\git.exe" config user.email "1041211415-png@users.noreply.github.com"

echo Step 2: Add all files...
"D:\Git\cmd\git.exe" add .

echo Step 3: Create commit...
"D:\Git\cmd\git.exe" commit -m "Initial commit: A-Stock Market Monitor"

echo Step 4: Create main branch...
"D:\Git\cmd\git.exe" branch -M main

echo Step 5: Set remote...
"D:\Git\cmd\git.exe" remote remove origin 2>nul
"D:\Git\cmd\git.exe" remote add origin https://github.com/1041211415-png/a-stock-monitor.git

echo Step 6: Push to GitHub...
"D:\Git\cmd\git.exe" push -u origin main

echo.
echo Done! Check https://github.com/1041211415-png/a-stock-monitor
pause
