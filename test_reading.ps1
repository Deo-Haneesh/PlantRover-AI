# PlantRover AI - Test Data Sender
# Sends simulated sensor readings to the backend

param(
    [int]$Count = 1,
    [int]$Interval = 2,
    [switch]$Random,
    [string]$ApiUrl = "http://127.0.0.1:8000"
)

$ErrorActionPreference = "Stop"

Write-Host "`n🌿 PlantRover AI - Test Data Sender`n" -ForegroundColor Green

# Check if backend is running
try {
    $health = Invoke-RestMethod -Uri "$ApiUrl/api/health" -TimeoutSec 2
    Write-Host "✓ Backend is online" -ForegroundColor Green
    Write-Host "  Database: $($health.database)" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Backend not accessible at $ApiUrl" -ForegroundColor Red
    Write-Host "   Make sure the backend is running!`n" -ForegroundColor Yellow
    exit 1
}

Write-Host "`nSending $Count reading(s) with $Interval second interval...`n" -ForegroundColor Cyan

function Get-RandomReading {
    return @{
        soil_moisture = [math]::Round((Get-Random -Minimum 40 -Maximum 85), 1)
        temperature = [math]::Round((Get-Random -Minimum 20 -Maximum 35), 1)
        humidity = [math]::Round((Get-Random -Minimum 50 -Maximum 90), 1)
        distance = [math]::Round((Get-Random -Minimum 10 -Maximum 100), 1)
        source = "test_script"
    }
}

function Get-FixedReading {
    param([int]$index)
    
    # Predefined realistic readings
    $readings = @(
        @{soil_moisture=65; temperature=28.5; humidity=70; distance=25},
        @{soil_moisture=62; temperature=27.8; humidity=68; distance=30},
        @{soil_moisture=68; temperature=29.2; humidity=72; distance=22},
        @{soil_moisture=64; temperature=28.1; humidity=69; distance=28},
        @{soil_moisture=66; temperature=28.9; humidity=71; distance=26}
    )
    
    $reading = $readings[$index % $readings.Count]
    $reading.source = "test_script"
    return $reading
}

$successCount = 0
$failCount = 0

for ($i = 0; $i -lt $Count; $i++) {
    $reading = if ($Random) { Get-RandomReading } else { Get-FixedReading -index $i }
    
    try {
        $response = Invoke-RestMethod -Uri "$ApiUrl/api/readings" `
            -Method Post `
            -Body ($reading | ConvertTo-Json) `
            -ContentType "application/json" `
            -TimeoutSec 5
        
        Write-Host "✓ Reading $($i+1)/$Count sent" -NoNewline -ForegroundColor Green
        Write-Host " → ID: $($response.id)" -ForegroundColor Cyan
        Write-Host "  Soil: $($reading.soil_moisture)% | " -NoNewline -ForegroundColor Gray
        Write-Host "Temp: $($reading.temperature)°C | " -NoNewline -ForegroundColor Gray
        Write-Host "Humidity: $($reading.humidity)% | " -NoNewline -ForegroundColor Gray
        Write-Host "Distance: $($reading.distance)cm" -ForegroundColor Gray
        
        $successCount++
        
    } catch {
        Write-Host "✗ Reading $($i+1)/$Count failed" -ForegroundColor Red
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        $failCount++
    }
    
    # Delay between readings (except for last one)
    if ($i -lt $Count - 1) {
        Start-Sleep -Seconds $Interval
    }
}

Write-Host "`n════════════════════════════════════════" -ForegroundColor Gray
Write-Host "📊 Summary:" -ForegroundColor Cyan
Write-Host "  Total sent: $Count" -ForegroundColor White
Write-Host "  Success: " -NoNewline
Write-Host $successCount -ForegroundColor Green
Write-Host "  Failed: " -NoNewline
Write-Host $failCount -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Gray" })

if ($successCount -gt 0) {
    Write-Host "`n✓ Check the dashboard at http://localhost:3000" -ForegroundColor Green
    
    try {
        $latest = Invoke-RestMethod -Uri "$ApiUrl/api/readings/latest" -TimeoutSec 2
        Write-Host "`n📈 Latest reading in database:" -ForegroundColor Cyan
        Write-Host "  Time: $($latest.timestamp)" -ForegroundColor Gray
        Write-Host "  Soil: $($latest.soil_moisture)% | " -NoNewline -ForegroundColor Gray
        Write-Host "Temp: $($latest.temperature)°C | " -NoNewline -ForegroundColor Gray
        Write-Host "Humidity: $($latest.humidity)% | " -NoNewline -ForegroundColor Gray
        Write-Host "Distance: $($latest.distance)cm" -ForegroundColor Gray
    } catch {
        # Silently ignore if latest reading can't be fetched
    }
}

Write-Host "`n════════════════════════════════════════`n" -ForegroundColor Gray

<#
.SYNOPSIS
    Sends test sensor readings to PlantRover AI backend

.DESCRIPTION
    Useful for testing the data pipeline without ESP32 hardware.
    Sends realistic or random sensor data to the FastAPI backend.

.PARAMETER Count
    Number of readings to send (default: 1)

.PARAMETER Interval
    Seconds between readings (default: 2)

.PARAMETER Random
    Generate random values instead of predefined readings

.PARAMETER ApiUrl
    Backend API URL (default: http://127.0.0.1:8000)

.EXAMPLE
    .\test_reading.ps1
    Send one predefined reading

.EXAMPLE
    .\test_reading.ps1 -Count 10 -Interval 1
    Send 10 readings with 1 second between each

.EXAMPLE
    .\test_reading.ps1 -Count 5 -Random
    Send 5 random readings

.EXAMPLE
    .\test_reading.ps1 -ApiUrl "http://192.168.1.100:8000"
    Send to a specific IP address
#>
