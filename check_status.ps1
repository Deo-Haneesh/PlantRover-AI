# PlantRover AI - System Status Checker
# Verifies all components and dependencies

Write-Host "`n╔════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   PlantRover AI - Status Check Tool   ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════╝`n" -ForegroundColor Cyan

$allGood = $true

# Check: Project Structure
Write-Host "📁 Project Structure" -ForegroundColor Yellow
$requiredDirs = @("backend", "frontend", "firmware")
foreach ($dir in $requiredDirs) {
    if (Test-Path $dir) {
        Write-Host "  ✓ $dir/" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $dir/ (missing)" -ForegroundColor Red
        $allGood = $false
    }
}

# Check: Python
Write-Host "`n🐍 Python Environment" -ForegroundColor Yellow
try {
    $pythonVersion = & python --version 2>&1
    if ($pythonVersion -match "Python (\d+\.\d+)") {
        $version = [version]$matches[1]
        if ($version -ge [version]"3.11") {
            Write-Host "  ✓ Python $version installed" -ForegroundColor Green
        } else {
            Write-Host "  ⚠️  Python $version (3.11+ recommended)" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ✗ Python not found" -ForegroundColor Red
    $allGood = $false
}

# Check: Backend Virtual Environment
if (Test-Path "backend\.venv\Scripts\python.exe") {
    Write-Host "  ✓ Backend virtual environment exists" -ForegroundColor Green
    
    $venvPython = & backend\.venv\Scripts\python.exe --version 2>&1
    Write-Host "    └─ $venvPython" -ForegroundColor Gray
} else {
    Write-Host "  ✗ Backend virtual environment not found" -ForegroundColor Red
    Write-Host "    Run: cd backend && python -m venv .venv" -ForegroundColor Gray
    $allGood = $false
}

# Check: Backend Dependencies
if (Test-Path "backend\.venv\Scripts\pip.exe") {
    $pipList = & backend\.venv\Scripts\pip.exe list 2>&1
    $packages = @("fastapi", "uvicorn", "pydantic")
    $allInstalled = $true
    
    foreach ($pkg in $packages) {
        if ($pipList -match $pkg) {
            Write-Host "  ✓ $pkg installed" -ForegroundColor Green
        } else {
            Write-Host "  ✗ $pkg not installed" -ForegroundColor Red
            $allInstalled = $false
        }
    }
    
    if (-not $allInstalled) {
        Write-Host "    Run: cd backend; .\.venv\Scripts\Activate.ps1; pip install -r requirements.txt" -ForegroundColor Gray
        $allGood = $false
    }
}

# Check: Node.js
Write-Host "`n📦 Node.js Environment" -ForegroundColor Yellow
try {
    $nodeVersion = & node --version 2>&1
    if ($nodeVersion -match "v(\d+)\.") {
        $version = [int]$matches[1]
        if ($version -ge 18) {
            Write-Host "  ✓ Node.js $nodeVersion installed" -ForegroundColor Green
        } else {
            Write-Host "  ⚠️  Node.js $nodeVersion (v18+ recommended)" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ✗ Node.js not found" -ForegroundColor Red
    $allGood = $false
}

# Check: npm
try {
    $npmVersion = & npm --version 2>&1
    Write-Host "  ✓ npm $npmVersion installed" -ForegroundColor Green
} catch {
    Write-Host "  ✗ npm not found" -ForegroundColor Red
    $allGood = $false
}

# Check: Frontend Dependencies
if (Test-Path "frontend\node_modules") {
    Write-Host "  ✓ Frontend dependencies installed" -ForegroundColor Green
    
    $packageJson = Get-Content "frontend\package.json" | ConvertFrom-Json
    Write-Host "    └─ Next.js $($packageJson.dependencies.next)" -ForegroundColor Gray
    Write-Host "    └─ React $($packageJson.dependencies.react)" -ForegroundColor Gray
} else {
    Write-Host "  ✗ Frontend dependencies not installed" -ForegroundColor Red
    Write-Host "    Run: cd frontend; npm install" -ForegroundColor Gray
    $allGood = $false
}

# Check: Configuration Files
Write-Host "`n⚙️  Configuration Files" -ForegroundColor Yellow

if (Test-Path "frontend\.env.local") {
    Write-Host "  ✓ frontend/.env.local exists" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  frontend/.env.local not found" -ForegroundColor Yellow
    Write-Host "    Run: Copy-Item frontend\.env.local.example frontend\.env.local" -ForegroundColor Gray
}

if (Test-Path "backend\data") {
    Write-Host "  ✓ backend/data/ directory exists" -ForegroundColor Green
} else {
    Write-Host "  ℹ️  backend/data/ will be created on first run" -ForegroundColor Cyan
}

# Check: Database
if (Test-Path "backend\data\plantrover.db") {
    $dbSize = (Get-Item "backend\data\plantrover.db").Length
    $dbSizeMB = [math]::Round($dbSize / 1MB, 2)
    $dbSizeStr = "$dbSizeMB MB"
    Write-Host "  ✓ Database exists ($dbSizeStr)" -ForegroundColor Green
    
    # Try to query database
    try {
        $sqliteCmd = "sqlite3"
        $count = & $sqliteCmd "backend\data\plantrover.db" "SELECT COUNT(*) FROM readings;" 2>&1
        if ($count -match '^\d+$') {
            Write-Host "    └─ $count readings stored" -ForegroundColor Gray
        }
    } catch {
        # SQLite3 not in PATH, skip query
    }
} else {
    Write-Host "  ℹ️  Database will be created on first run" -ForegroundColor Cyan
}

# Check: Git
Write-Host "`n🔧 Version Control" -ForegroundColor Yellow
if (Test-Path ".git") {
    Write-Host "  ✓ Git repository initialized" -ForegroundColor Green
    
    try {
        $gitBranch = & git branch --show-current 2>&1
        $gitCommits = & git rev-list --count HEAD 2>&1
        Write-Host "    └─ Branch: $gitBranch ($gitCommits commits)" -ForegroundColor Gray
    } catch {
        # Git commands failed
    }
} else {
    Write-Host "  ℹ️  Not a git repository" -ForegroundColor Cyan
    Write-Host "    Run: git init" -ForegroundColor Gray
}

# Check: Running Services
Write-Host "`n🚀 Running Services" -ForegroundColor Yellow

$backendOnline = $false
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✓ Backend API is running (port 8000)" -ForegroundColor Green
        $backendOnline = $true
        
        $health = $response.Content | ConvertFrom-Json
        Write-Host "    └─ Status: $($health.api), DB: $($health.database)" -ForegroundColor Gray
    }
} catch {
    Write-Host "  ✗ Backend API not running" -ForegroundColor Red
    Write-Host "    Start: cd backend; uvicorn app.main:app --reload" -ForegroundColor Gray
}

$frontendOnline = $false
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✓ Frontend dashboard is running (port 3000)" -ForegroundColor Green
        $frontendOnline = $true
    }
} catch {
    Write-Host "  ✗ Frontend not running" -ForegroundColor Red
    Write-Host "    Start: cd frontend; npm run dev" -ForegroundColor Gray
}

# Check: Firewall
Write-Host "`n🔥 Firewall Configuration" -ForegroundColor Yellow
$firewallRule = Get-NetFirewallRule -DisplayName "PlantRover AI - FastAPI Backend" -ErrorAction SilentlyContinue
if ($firewallRule) {
    $enabled = $firewallRule.Enabled
    if ($enabled -eq "True") {
        Write-Host "  ✓ Firewall rule exists and is enabled" -ForegroundColor Green
    } else {
        Write-Host "  ⚠️  Firewall rule exists but is disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  Firewall rule not found" -ForegroundColor Yellow
    Write-Host "    Run as Admin: .\setup_firewall.ps1" -ForegroundColor Gray
}

# Check: Network Information
Write-Host "`n🌐 Network Configuration" -ForegroundColor Yellow
$adapters = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.IPAddress -notmatch "^127\." -and
    $_.IPAddress -notmatch "^169\.254\." -and
    $_.InterfaceAlias -notmatch "Loopback"
}

if ($adapters.Count -gt 0) {
    foreach ($adapter in $adapters) {
        $status = (Get-NetAdapter -InterfaceAlias $adapter.InterfaceAlias).Status
        $icon = if ($status -eq "Up") { "✓" } else { "✗" }
        $color = if ($status -eq "Up") { "Green" } else { "Red" }
        
        Write-Host "  $icon $($adapter.InterfaceAlias): " -NoNewline -ForegroundColor $color
        Write-Host $adapter.IPAddress -ForegroundColor Cyan
    }
    
    if ($backendOnline) {
        $primaryIP = $adapters[0].IPAddress
        Write-Host "`n    ESP32 endpoint: " -NoNewline -ForegroundColor Gray
        Write-Host "http://$primaryIP:8000/api/readings" -ForegroundColor Cyan
    }
} else {
    Write-Host "  ⚠️  No active network adapters found" -ForegroundColor Yellow
}

# Summary
Write-Host "`n════════════════════════════════════════" -ForegroundColor Gray

if ($allGood -and $backendOnline -and $frontendOnline) {
    Write-Host "`n✅ All systems operational!" -ForegroundColor Green
    Write-Host "`n🌿 PlantRover AI is ready to use" -ForegroundColor Cyan
    Write-Host "   Dashboard: http://localhost:3000" -ForegroundColor White
    Write-Host "   API Docs: http://127.0.0.1:8000/docs" -ForegroundColor White
} elseif ($allGood) {
    Write-Host "`n⚠️  Dependencies OK, but services not running" -ForegroundColor Yellow
    Write-Host "`n   Quick start: .\start_plantrover.ps1" -ForegroundColor Cyan
} else {
    Write-Host "`n⚠️  Some issues detected" -ForegroundColor Yellow
    Write-Host "`n   Review the checks above and fix any ✗ items" -ForegroundColor Gray
    Write-Host "   Then run: .\start_plantrover.ps1" -ForegroundColor Cyan
}

Write-Host "`n════════════════════════════════════════`n" -ForegroundColor Gray
