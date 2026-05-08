@echo off
cd /d "C:\Users\吴精琛\WorkBuddy\Claw\github-market-monitor"

echo === PUSH WITH OUTPUT ===
echo.

echo [1] Remote...
"D:\Git\cmd\git.exe" remote -v
echo.

echo [2] Branch...
"D:\Git\cmd\git.exe" branch
echo.

echo [3] Status...
"D:\Git\cmd\git.exe" status
echo.

echo [4] Log...
"D:\Git\cmd\git.exe" log --oneline
echo.

echo [5] Push with full output...
"D:\Git\cmd\git.exe" push -u origin main --verbose --debug 2>&1

echo.
echo Press any key to close...
pause >nul
