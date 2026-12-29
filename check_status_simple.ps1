# PlantRover AI - Simple Status Check

Write-Host "`n=== PlantRover AI Status Check ===" -ForegroundColor Cyan

# Project Structure
Write-Host "`nProject Structure:" -ForegroundColor Yellow
"backend", "frontend", "firmware" | ForEach-Object {
    if (Test-Path $_) {
        Write-Host "  OK: $_/" -ForegroundColor Green
    } else {
        Write-Host "  MISSING: $_/" -ForegroundColor Red
    }
}

# Python
Write-Host "`nPython:" -ForegroundColor Yellow
try {
    $pythonVer = python --version 2>&1
    Write-Host "  OK: $pythonVer" -ForegroundColor Green
} catch {
    Write-Host "  NOT FOUND" -ForegroundColor Red
}

# Backend Virtual Environment
if (Test-Path "backend\.venv") {
    Write-Host "  OK: Virtual environment exists" -ForegroundColor Green
} else {
    Write-Host "  MISSING: Virtual environment" -ForegroundColor Red
}

# Node.js
Write-Host "`nNode.js:" -ForegroundColor Yellow
try {
    $nodeVer = node --version 2>&1
    Write-Host "  OK: $nodeVer" -ForegroundColor Green
} catch {
    Write-Host "  NOT FOUND" -ForegroundColor Red
}

# Frontend Dependencies
if (Test-Path "frontend\node_modules") {
    Write-Host "  OK: Dependencies installed" -ForegroundColor Green
} else {
    Write-Host "  MISSING: Run 'npm install' in frontend/" -ForegroundColor Red
}

# Configuration
Write-Host "`nConfiguration:" -ForegroundColor Yellow
if (Test-Path "frontend\.env.local") {
    Write-Host "  OK: .env.local exists" -ForegroundColor Green
} else {
    Write-Host "  MISSING: Copy .env.local.example to .env.local" -ForegroundColor Yellow
}

# Database
if (Test-Path "backend\data\plantrover.db") {
    $dbSize = (Get-Item "backend\data\plantrover.db").Length / 1KB
    Write-Host "  OK: Database exists ($([math]::Round($dbSize, 1)) KB)" -ForegroundColor Green
} else {
    Write-Host "  INFO: Database will be created on first run" -ForegroundColor Cyan
}

# Running Services
Write-Host "`nRunning Services:" -ForegroundColor Yellow

$backendOK = $false
try {
    $r = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($r.StatusCode -eq 200) {
        Write-Host "  OK: Backend is running (port 8000)" -ForegroundColor Green
        $backendOK = $true
    }
} catch {
    Write-Host "  NOT RUNNING: Backend (port 8000)" -ForegroundColor Red
}

$frontendOK = $false
try {
    $r = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($r.StatusCode -eq 200) {
        Write-Host "  OK: Frontend is running (port 3000)" -ForegroundColor Green
        $frontendOK = $true
    }
} catch {
    Write-Host "  NOT RUNNING: Frontend (port 3000)" -ForegroundColor Red
}

# Network Info
Write-Host "`nNetwork:" -ForegroundColor Yellow
$ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.IPAddress -notmatch "^127\." -and $_.IPAddress -notmatch "^169\.254\."
}
if ($ips) {
    $ips | ForEach-Object {
        Write-Host "  $($_.InterfaceAlias): $($_.IPAddress)" -ForegroundColor Cyan
    }
}

# Summary
Write-Host "`n========================================" -ForegroundColor Gray

if ($backendOK -and $frontendOK) {
    Write-Host "`nALL SYSTEMS OPERATIONAL!" -ForegroundColor Green
    Write-Host "`nDashboard: http://localhost:3000" -ForegroundColor Cyan
    Write-Host "API Docs: http://127.0.0.1:8000/docs" -ForegroundColor Cyan
} else {
    Write-Host "`nSome services are not running" -ForegroundColor Yellow
    Write-Host "`nTo start: .\start_plantrover.ps1" -ForegroundColor Cyan
}

Write-Host "`n========================================`n" -ForegroundColor Gray
