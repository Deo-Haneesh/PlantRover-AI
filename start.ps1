# PlantRover AI - Simple Startup Script
# Starts both backend and frontend

Write-Host "`n=== PlantRover AI - Quick Start ===" -ForegroundColor Cyan

# Check project directory
if (-not (Test-Path "backend") -or -not (Test-Path "frontend")) {
    Write-Host "ERROR: Run this script from the project root directory!" -ForegroundColor Red
    exit 1
}

# Start Backend
Write-Host "`nStarting Backend Server..." -ForegroundColor Green

if (-not (Test-Path "backend\.venv\Scripts\python.exe")) {
    Write-Host "Virtual environment not found. Creating..." -ForegroundColor Yellow
    Push-Location backend
    python -m venv .venv
    .\.venv\Scripts\Activate.ps1
    pip install -r requirements.txt
    Pop-Location
}

$backendCmd = "cd '$PWD\backend'; .\.venv\Scripts\Activate.ps1; Write-Host 'Backend API: http://127.0.0.1:8000' -ForegroundColor Cyan; uvicorn app.main:app --reload --host 0.0.0.0"

Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendCmd
Write-Host "Backend terminal opened" -ForegroundColor Green
Write-Host "  API: http://127.0.0.1:8000" -ForegroundColor Cyan

Start-Sleep -Seconds 2

# Start Frontend
Write-Host "`nStarting Frontend Dashboard..." -ForegroundColor Green

if (-not (Test-Path "frontend\node_modules")) {
    Write-Host "Dependencies not installed. Installing..." -ForegroundColor Yellow
    Push-Location frontend
    npm install
    Pop-Location
}

if (-not (Test-Path "frontend\.env.local")) {
    Write-Host "Creating .env.local..." -ForegroundColor Yellow
    Copy-Item "frontend\.env.local.example" "frontend\.env.local"
}

$frontendCmd = "cd '$PWD\frontend'; Write-Host 'Dashboard: http://localhost:3000' -ForegroundColor Cyan; npm run dev"

Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendCmd
Write-Host "Frontend terminal opened" -ForegroundColor Green
Write-Host "  Dashboard: http://localhost:3000" -ForegroundColor Cyan

Start-Sleep -Seconds 2

Write-Host "`n========================================" -ForegroundColor Gray
Write-Host "`nServices are starting up..." -ForegroundColor Green
Write-Host "Wait 10-15 seconds, then open:" -ForegroundColor Yellow
Write-Host "  http://localhost:3000" -ForegroundColor Cyan
Write-Host "`n========================================`n" -ForegroundColor Gray
