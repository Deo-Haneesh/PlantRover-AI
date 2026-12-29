# PlantRover AI - Start with Serial Bridge
# Starts backend, serial bridge, and frontend

Write-Host "`n=== PlantRover AI - Serial Bridge Mode ===" -ForegroundColor Cyan

# Check project directory
if (-not (Test-Path "backend") -or -not (Test-Path "frontend")) {
    Write-Host "ERROR: Run this script from the project root directory!" -ForegroundColor Red
    exit 1
}

# Check if pyserial is installed
Write-Host "`nChecking dependencies..." -ForegroundColor Yellow
$pipList = & backend\.venv\Scripts\pip.exe list 2>&1
if ($pipList -notmatch "pyserial") {
    Write-Host "Installing pyserial..." -ForegroundColor Yellow
    & backend\.venv\Scripts\pip.exe install pyserial
    Write-Host "Done!" -ForegroundColor Green
}

# Start Backend
Write-Host "`nStarting Backend API..." -ForegroundColor Green

$backendCmd = "cd '$PWD\backend'; .\.venv\Scripts\Activate.ps1; Write-Host '`n=== Backend API ===' -ForegroundColor Green; Write-Host 'API: http://127.0.0.1:8000' -ForegroundColor Cyan; Write-Host 'Docs: http://127.0.0.1:8000/docs`n' -ForegroundColor Cyan; uvicorn app.main:app --reload --host 0.0.0.0"

Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendCmd
Write-Host "  Backend terminal opened" -ForegroundColor White
Start-Sleep -Seconds 3

# Start Serial Bridge
Write-Host "`nStarting Serial Bridge..." -ForegroundColor Green

$bridgeCmd = "cd '$PWD\backend'; .\.venv\Scripts\Activate.ps1; Write-Host '`n=== Serial Bridge ===' -ForegroundColor Green; Write-Host 'Reading from COM15' -ForegroundColor Cyan; Write-Host 'Close Arduino Serial Monitor if open!`n' -ForegroundColor Yellow; python serial_bridge.py"

Start-Process powershell -ArgumentList "-NoExit", "-Command", $bridgeCmd
Write-Host "  Serial bridge terminal opened" -ForegroundColor White
Start-Sleep -Seconds 2

# Start Frontend
Write-Host "`nStarting Frontend Dashboard..." -ForegroundColor Green

$frontendCmd = "cd '$PWD\frontend'; Write-Host '`n=== Frontend Dashboard ===' -ForegroundColor Green; Write-Host 'Dashboard: http://localhost:3000`n' -ForegroundColor Cyan; npm run dev"

Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendCmd
Write-Host "  Frontend terminal opened" -ForegroundColor White

Start-Sleep -Seconds 2

Write-Host "`n========================================" -ForegroundColor Gray
Write-Host "`nAll services starting up..." -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Make sure ESP32 is connected via USB" -ForegroundColor White
Write-Host "  2. Close Arduino Serial Monitor (if open)" -ForegroundColor White
Write-Host "  3. Wait 10 seconds" -ForegroundColor White
Write-Host "  4. Open: http://localhost:3000" -ForegroundColor Cyan
Write-Host "`n========================================`n" -ForegroundColor Gray
