# Install Git for Windows

Write-Host "Downloading Git..." -ForegroundColor Cyan

# Download Git installer
$gitInstaller = "$env:TEMP\git-installer.exe"
Invoke-WebRequest -Uri "https://github.com/git-for-windows/git/releases/download/v2.44.0.windows.1/Git-2.44.0-64-bit.exe" -OutFile $gitInstaller

Write-Host "Installing Git (please follow the wizard)..." -ForegroundColor Yellow

# Run installer with silent options
Start-Process -FilePath $gitInstaller -ArgumentList "/VERYSILENT", "/NORESTART", "/NOCANCEL", "/SP-", "/CLOSEAPPLICATIONS", "/RESTARTAPPLICATIONS", "/COMPONENTS=\"icons,ext\"" -Wait

# Refresh environment variables
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "[SUCCESS] Git installed!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Verifying installation..." -ForegroundColor Cyan

# Verify
git --version

Write-Host ""
Write-Host "Now run: deploy.bat" -ForegroundColor Yellow
Write-Host "Press any key to exit..."
Read-Host
