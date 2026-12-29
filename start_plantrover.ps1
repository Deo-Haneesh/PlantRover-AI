# PlantRover AI - Quick Start Script
# Starts both backend and frontend in separate terminals

param(
    [switch]$BackendOnly,
    [switch]$FrontendOnly
)

$ErrorActionPreference = "Stop"

Write-Host "`n╔════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   PlantRover AI - Quick Start Tool    ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════╝`n" -ForegroundColor Cyan

# Check if we're in the project root
if (-not (Test-Path "backend") -or -not (Test-Path "frontend")) {
    Write-Host "❌ ERROR: Run this script from the project root directory!`n" -ForegroundColor Red
    exit 1
}

function Start-Backend {
    Write-Host "🚀 Starting Backend Server..." -ForegroundColor Green
    
    # Check if virtual environment exists
    if (-not (Test-Path "backend\.venv\Scripts\python.exe")) {
        Write-Host "❌ Virtual environment not found!" -ForegroundColor Red
        Write-Host "   Creating virtual environment...`n" -ForegroundColor Yellow
        
        Push-Location backend
        python -m venv .venv
        .\.venv\Scripts\Activate.ps1
        pip install -r requirements.txt
        Pop-Location
        
        Write-Host "✓ Virtual environment created`n" -ForegroundColor Green
    }
    
    # Start backend in new terminal
    $backendCmd = "cd '$PWD\backend'; .\.venv\Scripts\Activate.ps1; Write-Host '`n=== PlantRover AI Backend ===' -ForegroundColor Green; Write-Host 'API: http://127.0.0.1:8000' -ForegroundColor Cyan; Write-Host 'Docs: http://127.0.0.1:8000/docs`n' -ForegroundColor Cyan; uvicorn app.main:app --reload --host 0.0.0.0"
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendCmd
    Write-Host "✓ Backend terminal opened" -ForegroundColor Green
    Write-Host "  API: http://127.0.0.1:8000" -ForegroundColor Cyan
    Write-Host "  Docs: http://127.0.0.1:8000/docs`n" -ForegroundColor Cyan
}

function Start-Frontend {
    Write-Host "🌐 Starting Frontend Dashboard..." -ForegroundColor Green
    
    # Check if node_modules exists
    if (-not (Test-Path "frontend\node_modules")) {
        Write-Host "❌ Dependencies not installed!" -ForegroundColor Red
        Write-Host "   Installing dependencies...`n" -ForegroundColor Yellow
        
        Push-Location frontend
        npm install
        Pop-Location
        
        Write-Host "✓ Dependencies installed`n" -ForegroundColor Green
    }
    
    # Check if .env.local exists
    if (-not (Test-Path "frontend\.env.local")) {
        Write-Host "⚠️  Creating .env.local from example..." -ForegroundColor Yellow
        Copy-Item "frontend\.env.local.example" "frontend\.env.local"
        Write-Host "✓ Environment file created`n" -ForegroundColor Green
    }
    
    # Start frontend in new terminal
    $frontendCmd = "cd '$PWD\frontend'; Write-Host '`n=== PlantRover AI Dashboard ===' -ForegroundColor Green; Write-Host 'Dashboard: http://localhost:3000`n' -ForegroundColor Cyan; npm run dev"
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendCmd
    Write-Host "✓ Frontend terminal opened" -ForegroundColor Green
    Write-Host "  Dashboard: http://localhost:3000`n" -ForegroundColor Cyan
}

function Show-Info {
    Start-Sleep -Seconds 2
    
    Write-Host "════════════════════════════════════════" -ForegroundColor Gray
    Write-Host "`n📊 System Status:`n" -ForegroundColor Cyan
    
    # Check backend
    $backendOnline = $false
    try {
        $response = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✓ Backend: " -NoNewline -ForegroundColor Green
            Write-Host "ONLINE" -ForegroundColor Green
            $backendOnline = $true
        }
    } catch {
        Write-Host "  ⏳ Backend: " -NoNewline -ForegroundColor Yellow
        Write-Host "Starting..." -ForegroundColor Yellow
    }
    
    # Check frontend
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✓ Frontend: " -NoNewline -ForegroundColor Green
            Write-Host "ONLINE" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ⏳ Frontend: " -NoNewline -ForegroundColor Yellow
        Write-Host "Starting..." -ForegroundColor Yellow
    }
    
    Write-Host "`n════════════════════════════════════════`n" -ForegroundColor Gray
    
    if ($backendOnline) {
        Write-Host "🌿 PlantRover AI is ready!" -ForegroundColor Green
        Write-Host "`nOpen your browser:" -ForegroundColor Cyan
        Write-Host "  → Dashboard: http://localhost:3000" -ForegroundColor White
        Write-Host "  → API Docs: http://127.0.0.1:8000/docs`n" -ForegroundColor White
    } else {
        Write-Host "⏳ Services are starting up..." -ForegroundColor Yellow
        Write-Host "   Wait 10-15 seconds, then check:" -ForegroundColor Gray
        Write-Host "   → http://localhost:3000`n" -ForegroundColor Gray
    }
    
    Write-Host "📝 Useful Commands:" -ForegroundColor Cyan
    Write-Host "   Send test data: " -ForegroundColor Gray -NoNewline
    Write-Host ".\test_reading.ps1" -ForegroundColor White
    Write-Host "   Setup firewall: " -ForegroundColor Gray -NoNewline
    Write-Host ".\setup_firewall.ps1" -ForegroundColor White
    Write-Host "   View this help: " -ForegroundColor Gray -NoNewline
    Write-Host "Get-Help .\start_plantrover.ps1`n" -ForegroundColor White
}

# Main execution
try {
    if ($BackendOnly) {
        Start-Backend
    } elseif ($FrontendOnly) {
        Start-Frontend
    } else {
        Start-Backend
        Start-Sleep -Seconds 2
        Start-Frontend
        Show-Info
    }
    
    Write-Host "════════════════════════════════════════" -ForegroundColor Gray
    Write-Host "`n✓ Startup complete!" -ForegroundColor Green
    Write-Host "`n💡 TIP: Keep this window open for status info" -ForegroundColor Yellow
    Write-Host "   Close the terminal windows to stop services`n" -ForegroundColor Gray
    
} catch {
    Write-Host "`n❌ ERROR: Startup failed!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "`nPress any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}
