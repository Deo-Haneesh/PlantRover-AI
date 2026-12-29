# PlantRover AI - Testing Guide

Comprehensive testing procedures for all system components.

## Table of Contents
1. [Backend API Testing](#backend-api-testing)
2. [Frontend Testing](#frontend-testing)
3. [ESP32 Hardware Testing](#esp32-hardware-testing)
4. [Integration Testing](#integration-testing)
5. [Performance Testing](#performance-testing)

---

## Backend API Testing

### Manual Testing with cURL

**Health Check:**
```powershell
curl http://127.0.0.1:8000/api/health
```

Expected response:
```json
{
  "api": "online",
  "database": "ready",
  "timestamp": "2026-12-27T05:00:00.000000+00:00"
}
```

**Create Reading:**
```powershell
$data = @{
    soil_moisture = 65
    temperature = 28.5
    humidity = 70
    distance = 25
    source = "test"
} | ConvertTo-Json

Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings' `
    -Method Post -Body $data -ContentType 'application/json'
```

**Get Latest Reading:**
```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings/latest'
```

**List All Readings:**
```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings?limit=10'
```

### Interactive API Documentation

FastAPI provides automatic interactive docs:

1. Start backend server
2. Open browser: http://127.0.0.1:8000/docs
3. Explore endpoints with "Try it out" button

Alternative Redoc UI: http://127.0.0.1:8000/redoc

### Test Data Generation Script

Create `backend/test_data.py`:

```python
import requests
import random
import time
from datetime import datetime

API_URL = "http://127.0.0.1:8000/api/readings"

def generate_reading():
    return {
        "soil_moisture": random.uniform(40, 85),
        "temperature": random.uniform(20, 35),
        "humidity": random.uniform(50, 90),
        "distance": random.uniform(10, 100),
        "source": "test_script"
    }

def send_readings(count=10, interval=1):
    for i in range(count):
        reading = generate_reading()
        response = requests.post(API_URL, json=reading)
        
        if response.ok:
            print(f"✓ Reading {i+1}/{count} sent: {response.json()['id']}")
        else:
            print(f"✗ Error: {response.status_code}")
        
        if i < count - 1:
            time.sleep(interval)

if __name__ == "__main__":
    print("Sending 10 test readings...")
    send_readings(10, 2)  # 10 readings, 2 seconds apart
    print("\nDone! Check dashboard.")
```

Run:
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
python test_data.py
```

### Validation Testing

**Test boundary values:**

```powershell
# Valid: Within range
$valid = '{"soil_moisture":50,"temperature":25,"humidity":60,"distance":30}'
Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings' `
    -Method Post -Body $valid -ContentType 'application/json'

# Invalid: Soil moisture > 100
$invalid = '{"soil_moisture":150,"temperature":25,"humidity":60,"distance":30}'
# Should return 422 Validation Error

# Invalid: Temperature out of range
$invalid2 = '{"temperature":100,"humidity":60,"distance":30}'
# Should return 422 Validation Error
```

**Expected validation rules:**
- `soil_moisture`: 0-100
- `temperature`: -20 to 80
- `humidity`: 0-100
- `distance`: 0-500
- At least one field must be non-null

---

## Frontend Testing

### Visual Testing

**Manual checklist:**

1. **Responsive Design**
   - Desktop (1920px+)
   - Tablet (768px-1100px)
   - Mobile (320px-740px)
   - Use browser DevTools responsive mode

2. **Navigation**
   - All 6 navigation items clickable
   - Active state highlights correctly
   - Smooth transitions

3. **Dashboard Page**
   - 4 metric cards display
   - Camera feed loads or shows error
   - Sensor trend chart renders
   - System status shows correct states

4. **Live Monitoring**
   - Real-time updates (4s polling)
   - Refresh button works
   - Reading table scrollable

5. **Settings Page**
   - Input fields editable
   - Save button applies changes
   - Reset button restores defaults

### Browser Compatibility

Test in:
- ✅ Chrome 120+
- ✅ Firefox 121+
- ✅ Edge 120+
- ✅ Safari 17+ (macOS)

### Performance Testing

**Lighthouse Audit:**

1. Open Chrome DevTools
2. Go to Lighthouse tab
3. Select "Desktop" or "Mobile"
4. Click "Analyze page load"

**Target scores:**
- Performance: 90+
- Accessibility: 95+
- Best Practices: 90+
- SEO: 90+

**Network throttling:**

DevTools → Network → Throttling
- Fast 3G
- Slow 3G
- Offline (should show connection error)

### Console Error Check

Open browser console (F12):
- ❌ No JavaScript errors
- ⚠️ Warnings are acceptable
- ℹ️ Info logs expected (React DevTools)

---

## ESP32 Hardware Testing

### Individual Sensor Tests

**DHT11 Test:**
```cpp
#include <DHT.h>

#define DHT_PIN 4
DHT dht(DHT_PIN, DHT11);

void setup() {
  Serial.begin(115200);
  dht.begin();
}

void loop() {
  float temp = dht.readTemperature();
  float hum = dht.readHumidity();
  
  Serial.printf("Temp: %.1f°C, Humidity: %.0f%%\n", temp, hum);
  delay(2000);
}
```

Expected output:
```
Temp: 28.5°C, Humidity: 65%
Temp: 28.4°C, Humidity: 65%
```

**Soil Moisture Test:**
```cpp
#define SOIL_PIN 34

void setup() {
  Serial.begin(115200);
}

void loop() {
  int raw = analogRead(SOIL_PIN);
  Serial.printf("Raw ADC: %d\n", raw);
  delay(1000);
}
```

Expected ranges:
- In air (dry): 2500-3000
- In water (wet): 1000-1500

**HC-SR04 Test:**
```cpp
#define TRIG_PIN 5
#define ECHO_PIN 18

void setup() {
  Serial.begin(115200);
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
}

void loop() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);
  
  long duration = pulseIn(ECHO_PIN, HIGH);
  float distance = duration * 0.0343 / 2;
  
  Serial.printf("Distance: %.1f cm\n", distance);
  delay(500);
}
```

Expected output:
```
Distance: 25.3 cm
Distance: 25.2 cm
```

### WiFi Connection Test

```cpp
#include <WiFi.h>

const char* SSID = "YOUR_SSID";
const char* PASSWORD = "YOUR_PASSWORD";

void setup() {
  Serial.begin(115200);
  WiFi.begin(SSID, PASSWORD);
  
  Serial.print("Connecting");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  
  Serial.println("\n✓ Connected!");
  Serial.print("IP: ");
  Serial.println(WiFi.localIP());
}

void loop() {}
```

### ESP32-CAM Test

**Upload firmware and check serial monitor:**

```
=== PlantRover AI - ESP32-CAM Starting ===
✓ Camera initialized
Starting WiFi Access Point...
✓ AP IP address: 192.168.4.1
✓ HTTP server started on port 81
=== Camera Ready ===
Stream URL: http://192.168.4.1:81/stream
```

**Test stream:**
1. Connect to WiFi: "PlantRover_CAM" (password: plantrover123)
2. Open browser: http://192.168.4.1:81/
3. Verify live video appears

---

## Integration Testing

### End-to-End Test Flow

**Scenario: ESP32 → Backend → Frontend**

1. **Start backend** (Terminal 1)
   ```powershell
   cd backend
   .\.venv\Scripts\Activate.ps1
   uvicorn app.main:app --host 0.0.0.0
   ```

2. **Start frontend** (Terminal 2)
   ```powershell
   cd frontend
   npm run dev
   ```

3. **Send test reading** (Terminal 3)
   ```powershell
   $data = @{
       soil_moisture = 72
       temperature = 29.1
       humidity = 68
       distance = 22
       source = "integration_test"
   } | ConvertTo-Json
   
   Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings' `
       -Method Post -Body $data -ContentType 'application/json'
   ```

4. **Verify in dashboard**
   - Open http://localhost:3000
   - Check metric cards show new values
   - Verify reading appears in table
   - Confirm chart updates

5. **Check database**
   ```powershell
   cd backend
   sqlite3 data/plantrover.db "SELECT * FROM readings ORDER BY id DESC LIMIT 5;"
   ```

### API Rate Testing

**Load test with multiple requests:**

```powershell
# PowerShell script
1..100 | ForEach-Object {
    $data = @{
        soil_moisture = Get-Random -Minimum 40 -Maximum 85
        temperature = Get-Random -Minimum 20 -Maximum 35
        humidity = Get-Random -Minimum 50 -Maximum 90
        distance = Get-Random -Minimum 10 -Maximum 100
        source = "load_test"
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/readings' `
        -Method Post -Body $data -ContentType 'application/json' | Out-Null
    
    Write-Progress -Activity "Load Testing" -Status "$_ of 100" -PercentComplete $_
}

Write-Host "✓ 100 readings sent successfully"
```

Check performance:
- All requests succeed (200 OK)
- Average response time < 50ms
- No database errors

---

## Performance Testing

### Backend Benchmarks

**Using Apache Bench (if installed):**
```bash
ab -n 1000 -c 10 http://127.0.0.1:8000/api/health
```

Target metrics:
- Requests/sec: 1000+
- Time per request: <10ms
- Failed requests: 0

### Database Performance

**Check database size:**
```powershell
(Get-Item backend/data/plantrover.db).Length / 1MB
```

**Query performance:**
```sql
-- Enable timing
.timer on

-- Test queries
SELECT COUNT(*) FROM readings;
SELECT * FROM readings ORDER BY id DESC LIMIT 20;
SELECT AVG(temperature) FROM readings WHERE source = 'esp32';
```

Expected: <1ms for most queries

### Frontend Bundle Size

```powershell
cd frontend
npm run build
```

Check output:
```
Route (app)                    Size
┌ ○ /                          ~200 KB
└ ○ /_not-found                0 B
```

Target: Total bundle < 500 KB

### Memory Usage

**Backend:**
```powershell
Get-Process python | Select-Object Name, @{Name="Memory(MB)";Expression={$_.WS / 1MB}}
```

Target: <100 MB

**Frontend (dev mode):**
```powershell
Get-Process node | Select-Object Name, @{Name="Memory(MB)";Expression={$_.WS / 1MB}}
```

---

## Automated Testing (Future)

### Backend Unit Tests

Create `backend/tests/test_api.py`:

```python
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health():
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json()["api"] == "online"

def test_create_reading():
    data = {
        "soil_moisture": 65,
        "temperature": 28.5,
        "humidity": 70,
        "distance": 25,
        "source": "test"
    }
    response = client.post("/api/readings", json=data)
    assert response.status_code == 200
    assert response.json()["ok"] == True

def test_validation():
    invalid_data = {"soil_moisture": 150}  # Out of range
    response = client.post("/api/readings", json=invalid_data)
    assert response.status_code == 422
```

Run:
```powershell
pip install pytest
pytest tests/
```

### Frontend Component Tests

Create `frontend/__tests__/page.test.tsx`:

```typescript
import { render, screen } from '@testing-library/react'
import Home from '@/app/page'

describe('Dashboard', () => {
  it('renders navigation items', () => {
    render(<Home />)
    expect(screen.getByText('Dashboard')).toBeInTheDocument()
    expect(screen.getByText('Live Monitoring')).toBeInTheDocument()
  })
})
```

Setup:
```powershell
npm install --save-dev @testing-library/react @testing-library/jest-dom jest
npm test
```

---

## Troubleshooting Tests

### Common Issues

**Backend not responding:**
```powershell
# Check if server is running
netstat -ano | findstr :8000

# Check logs
# Terminal should show uvicorn output
```

**Frontend API calls fail:**
- Verify `.env.local` has correct API URL
- Check CORS settings in backend
- Ensure backend is accessible from browser

**ESP32 won't connect:**
- Verify WiFi credentials
- Check 2.4GHz network (not 5GHz)
- Confirm laptop IP is correct
- Test with ping: `ping 192.168.1.100`

**Database locked error:**
- Only one write operation at a time
- Close any SQLite browser tools
- Restart backend server

---

## Test Checklist

Before considering system "production-ready":

### Backend
- [ ] All API endpoints return correct responses
- [ ] Validation rejects invalid data
- [ ] Database writes persist correctly
- [ ] CORS allows frontend access
- [ ] Error handling returns proper status codes
- [ ] API documentation is accurate

### Frontend
- [ ] All pages render without errors
- [ ] Responsive on mobile, tablet, desktop
- [ ] Data updates within 4 seconds
- [ ] Camera stream handles errors gracefully
- [ ] Settings persist during session
- [ ] No console errors

### Hardware
- [ ] ESP32 connects to WiFi reliably
- [ ] All sensors return valid readings
- [ ] Data POSTs successfully to backend
- [ ] ESP32-CAM stream is stable
- [ ] Power supply is adequate
- [ ] Wiring is secure

### Integration
- [ ] End-to-end data flow works
- [ ] Multiple devices can connect
- [ ] System recovers from disconnections
- [ ] Database handles concurrent writes
- [ ] Performance meets targets

---

**Last Updated**: 2026-12-27
