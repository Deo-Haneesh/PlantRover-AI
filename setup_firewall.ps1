# PlantRover AI - Windows Firewall Setup
# Run as Administrator to allow ESP32 connections

Write-Host "`n=== PlantRover AI - Firewall Configuration ===" -ForegroundColor Green

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "❌ ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "`nRight-click PowerShell and select 'Run as Administrator', then run this script again.`n" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n✓ Running with Administrator privileges" -ForegroundColor Green

# Check if rule already exists
$existingRule = Get-NetFirewallRule -DisplayName "PlantRover AI - FastAPI Backend" -ErrorAction SilentlyContinue

if ($existingRule) {
    Write-Host "`n⚠️  Firewall rule already exists. Removing old rule..." -ForegroundColor Yellow
    Remove-NetFirewallRule -DisplayName "PlantRover AI - FastAPI Backend"
}

# Create inbound rule for port 8000
Write-Host "`nCreating firewall rule for port 8000..." -ForegroundColor Cyan

try {
    New-NetFirewallRule `
        -DisplayName "PlantRover AI - FastAPI Backend" `
        -Description "Allow ESP32 devices to send sensor data to PlantRover AI backend" `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 8000 `
        -Action Allow `
        -Profile Private,Domain `
        -Enabled True | Out-Null
    
    Write-Host "✓ Firewall rule created successfully!" -ForegroundColor Green
    
} catch {
    Write-Host "❌ ERROR: Failed to create firewall rule" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Display your IP addresses
Write-Host "`n=== Your Network Configuration ===" -ForegroundColor Cyan
Write-Host "`nUse one of these IP addresses in your ESP32 firmware:"

$adapters = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.IPAddress -notmatch "^127\." -and
    $_.IPAddress -notmatch "^169\.254\." -and
    $_.InterfaceAlias -notmatch "Loopback"
}

foreach ($adapter in $adapters) {
    $status = (Get-NetAdapter -InterfaceAlias $adapter.InterfaceAlias).Status
    $color = if ($status -eq "Up") { "Green" } else { "Yellow" }
    
    Write-Host "`n  Interface: " -NoNewline
    Write-Host $adapter.InterfaceAlias -ForegroundColor $color
    Write-Host "  IP Address: " -NoNewline
    Write-Host $adapter.IPAddress -ForegroundColor Cyan -NoNewline
    Write-Host " ($status)"
}

Write-Host "`n=== ESP32 Configuration ===" -ForegroundColor Cyan
Write-Host "`nIn your ESP32 firmware (plantrover_esp32.ino), update this line:"
Write-Host '  const char* API_ENDPOINT = "http://' -NoNewline
Write-Host "<YOUR_IP>" -ForegroundColor Yellow -NoNewline
Write-Host ':8000/api/readings";'

Write-Host "`nExample:" -ForegroundColor Gray
$firstIP = $adapters[0].IPAddress
Write-Host "  const char* API_ENDPOINT = " -NoNewline -ForegroundColor Gray
Write-Host """http://$firstIP:8000/api/readings""" -ForegroundColor Cyan -NoNewline
Write-Host ";" -ForegroundColor Gray

Write-Host "`n=== Next Steps ===" -ForegroundColor Green
Write-Host "  1. Update ESP32 firmware with your IP address"
Write-Host "  2. Upload firmware to ESP32"
Write-Host "  3. Start the backend server: uvicorn app.main:app --host 0.0.0.0"
Write-Host "  4. ESP32 should now be able to send data!`n"

# Test backend connectivity
Write-Host "=== Testing Backend Connection ===" -ForegroundColor Cyan
Write-Host "Starting backend server test...`n"

$backendRunning = $false
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ Backend is running and accessible!" -ForegroundColor Green
        $backendRunning = $true
    }
} catch {
    Write-Host "⚠️  Backend not running or not accessible" -ForegroundColor Yellow
    Write-Host "   Make sure to start it with: uvicorn app.main:app --host 0.0.0.0`n" -ForegroundColor Gray
}

if ($backendRunning) {
    Write-Host "`nTesting external access..."
    $testIP = $adapters[0].IPAddress
    try {
        $response = Invoke-WebRequest -Uri "http://$($testIP):8000/api/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
        Write-Host "✓ Backend is accessible from network at http://$testIP:8000" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  Could not access backend from network IP" -ForegroundColor Yellow
        Write-Host "   This might be normal if backend isn't running" -ForegroundColor Gray
    }
}

Write-Host "`n=== Setup Complete! ===" -ForegroundColor Green
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
