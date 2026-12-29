# 🎯 PlantRover AI - Visual Startup Guide

## 📺 What You'll See: Step by Step

---

## 🚀 AUTOMATIC START (Recommended)

### Step 1: Run the script
```powershell
.\start_plantrover.ps1
```

### Step 2: Terminal Windows Open

**Terminal 1 appears (Backend):**
```
=== PlantRover AI Backend ===
API: http://127.0.0.1:8000
Docs: http://127.0.0.1:8000/docs

INFO:     Will watch for changes in these directories: ['X:\\...\\backend']
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
INFO:     Started reloader process [19272] using WatchFiles
INFO:     Started server process [15432]
INFO:     Waiting for application startup.
INFO:     Application startup complete.
```
✅ **Backend Ready!**

**Terminal 2 appears (Frontend):**
```
=== PlantRover AI Dashboard ===
Dashboard: http://localhost:3000

> plantrover-ai-dashboard@1.0.0 dev
> next dev
  ▲ Next.js 14.2.24
  - Local:        http://localhost:3000
  - Environments: .env.local

 ✓ Starting...
 ✓ Ready in 8.1s
```
✅ **Frontend Ready!**

### Step 3: Open Browser
Navigate to: **http://localhost:3000**

**You'll see:**
```
┌─────────────────────────────────────────────┐
│ 🌿 PlantRover AI Dashboard                 │
├─────────────────────────────────────────────┤
│                                             │
│  FIELD INTELLIGENCE PLATFORM                │
│  Intelligent Plant Health                   │
│  Monitoring Rover                           │
│                                             │
│  ● API ONLINE · WAITING FOR SENSORS         │
│  🕐 27 Dec 2026 · 10:30:45 AM IST          │
│                                             │
├─────────────────────────────────────────────┤
│  📊 Metrics:                                │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐      │
│  │ 65%  │ │28.5°C│ │ 70%  │ │ 25cm │      │
│  │Soil  │ │ Temp │ │Humid │ │ Dist │      │
│  └──────┘ └──────┘ └──────┘ └──────┘      │
└─────────────────────────────────────────────┘
```

---

## 🔧 MANUAL START (Full Control)

### Visual Timeline

```
TIME    TERMINAL 1              TERMINAL 2              BROWSER
0:00    [Open PowerShell]       
0:05    cd backend              
0:10    .\.venv\Scripts\Activate
0:12    (.venv) PS >            
0:15    uvicorn app.main:app... 
0:17    ✓ Server starting...    
0:20    ✓ Server ready!         [Open NEW window]       
0:25                            cd frontend             
0:30                            npm run dev             
0:35                            ✓ Next.js starting...   
0:40                            ✓ Ready in 8s!          [Open browser]
0:45                                                    Navigate to localhost:3000
0:50                                                    ✓ Dashboard loads!
```

---

## 📸 Screenshots Description

### 1. **Backend Terminal**
```
╔══════════════════════════════════════════════════╗
║ Windows PowerShell                               ║
╠══════════════════════════════════════════════════╣
║ (.venv) PS X:\...\backend>                      ║
║ uvicorn app.main:app --reload --host 0.0.0.0    ║
║                                                  ║
║ INFO:  Uvicorn running on http://0.0.0.0:8000   ║
║ INFO:  Started server process [19272]           ║
║ INFO:  Application startup complete.            ║
║                                                  ║
║ ● Waiting for requests...                       ║
╚══════════════════════════════════════════════════╝
```

### 2. **Frontend Terminal**
```
╔══════════════════════════════════════════════════╗
║ Windows PowerShell                               ║
╠══════════════════════════════════════════════════╣
║ PS X:\...\frontend>                             ║
║ npm run dev                                      ║
║                                                  ║
║   ▲ Next.js 14.2.24                            ║
║   - Local:        http://localhost:3000         ║
║                                                  ║
║  ✓ Ready in 8.1s                               ║
║                                                  ║
║ ○ Compiling / ...                               ║
║ ✓ Compiled / in 1.2s                           ║
╚══════════════════════════════════════════════════╝
```

### 3. **Browser (Dashboard)**
```
╔══════════════════════════════════════════════════════╗
║ 🌐 http://localhost:3000                            ║
╠══════════════════════════════════════════════════════╣
║                                                      ║
║  🌿 PlantRover AI                                   ║
║  ════════════════════════════════                   ║
║                                                      ║
║  📊 FIELD INTELLIGENCE PLATFORM                     ║
║                                                      ║
║  Intelligent Plant Health Monitoring Rover          ║
║  Real-time sensing. Visual inspection.              ║
║                                                      ║
║  ● API ONLINE · WAITING FOR SENSORS                 ║
║  🕐 27 Dec 2026 · 10:30:45 AM IST                  ║
║                                                      ║
║  ┌─────────────────────────────────────┐           ║
║  │  Soil Moisture      Temperature     │           ║
║  │     65%                28.5°C       │           ║
║  │  Capacitive sensor   DHT11 sensor   │           ║
║  └─────────────────────────────────────┘           ║
║                                                      ║
║  📹 Live Camera Feed  |  📊 Sensor Activity        ║
║                                                      ║
╚══════════════════════════════════════════════════════╝
```

### 4. **API Documentation**
```
╔══════════════════════════════════════════════════════╗
║ 🌐 http://127.0.0.1:8000/docs                       ║
╠══════════════════════════════════════════════════════╣
║  PlantRover AI API - v1.0.0                         ║
║  ════════════════════════════════                   ║
║                                                      ║
║  🟢 GET  /                                          ║
║  🟢 GET  /api/health                                ║
║  🟢 POST /api/readings                              ║
║  🟢 GET  /api/readings                              ║
║  🟢 GET  /api/readings/latest                       ║
║  🟢 POST /api/scans                                 ║
║  🟢 GET  /api/scans                                 ║
║  🟢 GET  /api/status                                ║
║                                                      ║
║  [Authorize] [Try it out]                           ║
╚══════════════════════════════════════════════════════╝
```

---

## ✅ SUCCESS INDICATORS

### ✓ Backend is Running
- ✅ Terminal shows "Uvicorn running on http://0.0.0.0:8000"
- ✅ No red error messages
- ✅ http://127.0.0.1:8000/api/health returns JSON

### ✓ Frontend is Running  
- ✅ Terminal shows "Ready in X.Xs"
- ✅ No compilation errors
- ✅ http://localhost:3000 loads the dashboard

### ✓ System is Connected
- ✅ Dashboard shows "API ONLINE" (green indicator)
- ✅ Metric cards display data or "—"
- ✅ No "BACKEND OFFLINE" warning

---

## 🎨 Color Codes in Dashboard

| Color | Meaning |
|-------|---------|
| 🟢 Green (#9be36c) | Online, healthy, success |
| 🟡 Amber (#f4c36b) | Warning, waiting, attention needed |
| 🔴 Red | Error, offline, failed |
| 🔵 Cyan (#53d7a2) | Information, links, highlights |

---

## 📊 Dashboard Sections

```
┌─────────────────────────────────────────┐
│  Sidebar (Left)                         │
│  ├─ Dashboard           ← Current       │
│  ├─ Live Monitoring                     │
│  ├─ Plant Scans                         │
│  ├─ Plant Health AI                     │
│  ├─ Settings                            │
│  └─ About Project                       │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  Main Area (Right)                      │
│  ├─ Hero Banner                         │
│  ├─ 4 Metric Cards (Soil/Temp/Hum/Dist)│
│  ├─ Camera Feed + Sensor Chart         │
│  └─ System Status + Recent Readings    │
└─────────────────────────────────────────┘
```

---

## 🔄 Real-Time Updates

The dashboard **automatically refreshes** every 4 seconds:

```
Time     Dashboard Display
─────────────────────────────────
10:30:00 Shows last reading: 10:29:55
10:30:04 Checks API (auto-refresh)
10:30:04 Updates if new data available
10:30:08 Checks API again
10:30:12 Checks API again
...
```

---

## 🧪 Testing: Send Data

### Command:
```powershell
.\test_reading.ps1
```

### What You See:

**Terminal Output:**
```
🌿 PlantRover AI - Test Data Sender

✓ Backend is online
  Database: ready

Sending 1 reading(s) with 2 second interval...

✓ Reading 1/1 sent → ID: 7
  Soil: 65% | Temp: 28.5°C | Humidity: 70% | Distance: 25cm

════════════════════════════════════════
📊 Summary:
  Total sent: 1
  Success: 1
  Failed: 0

✓ Check the dashboard at http://localhost:3000
════════════════════════════════════════
```

**Dashboard Updates** (within 4 seconds):
```
Before:  Soil: 62%  →  After:  Soil: 65%
         Temp: 27°C         Temp: 28.5°C
         
[Chart shows new data point]
[Table shows new row at top]
```

---

## 🌐 Network Access

### From Same Computer:
- Dashboard: `http://localhost:3000`
- API: `http://127.0.0.1:8000`

### From Other Devices (same WiFi):
- Dashboard: `http://10.2.13.179:3000` (requires Next.js config change)
- API: `http://10.2.13.179:8000`

### From ESP32:
```cpp
const char* API_ENDPOINT = "http://10.2.13.179:8000/api/readings";
```

---

## 📱 Mobile View

Dashboard is **responsive** and works on:
- 📱 Phones (320px+)
- 📱 Tablets (768px+)
- 💻 Laptops (1024px+)
- 🖥️ Desktops (1920px+)

---

## ⏱️ Typical Startup Times

| Component | Time | Status Check |
|-----------|------|--------------|
| Backend | 2s | "Application startup complete" |
| Frontend | 8s | "Ready in 8.1s" |
| Browser Load | 2s | Dashboard renders |
| **Total** | **~12s** | ✅ Ready to use |

---

## 🛑 How to Stop

### Visual Guide:
```
Active:                         Stopping:
┌─────────┐  ┌─────────┐      ┌─────────┐  ┌─────────┐
│Terminal1│  │Terminal2│      │Terminal1│  │Terminal2│
│ ✓ Run   │  │ ✓ Run   │      │ Ctrl+C  │  │ Ctrl+C  │
│ [logs]  │  │ [logs]  │  →   │ Stopped │  │ Stopped │
└─────────┘  └─────────┘      └─────────┘  └─────────┘
     ↓             ↓                ↓            ↓
Dashboard works!              Dashboard offline
```

**Method 1:** Press `Ctrl+C` in each terminal  
**Method 2:** Close terminal windows  

---

## 🎯 Quick Command Reference

```powershell
# Start everything
.\start_plantrover.ps1

# Check what's running
.\check_status_simple.ps1

# Send test data
.\test_reading.ps1

# Send multiple readings
.\test_reading.ps1 -Count 10 -Interval 1

# Configure firewall
.\setup_firewall.ps1  # Run as Admin
```

---

## 📸 Expected Screens Summary

| Screen | URL | What You See |
|--------|-----|--------------|
| Dashboard | `localhost:3000` | Dark green theme, metrics, charts |
| API Docs | `127.0.0.1:8000/docs` | Swagger UI, all endpoints |
| Health Check | `127.0.0.1:8000/api/health` | JSON: `{"api":"online"}` |
| Latest Reading | `127.0.0.1:8000/api/readings/latest` | JSON with sensor data |

---

## 🎓 What "Ready" Looks Like

```
✅ SYSTEM READY CHECKLIST:

Backend Terminal:
  ✓ Shows "Uvicorn running on http://0.0.0.0:8000"
  ✓ Shows "Application startup complete"
  ✓ No red error messages
  ✓ Cursor is waiting (not at prompt)

Frontend Terminal:
  ✓ Shows "Next.js 14.2.24"
  ✓ Shows "Ready in X.Xs"
  ✓ Shows "Local: http://localhost:3000"
  ✓ No compilation errors

Browser:
  ✓ Dashboard loads (dark green theme)
  ✓ Shows "API ONLINE" indicator (green)
  ✓ Metrics display (with data or "—")
  ✓ No error popups or red banners
  
Status:
  ✓ .\check_status_simple.ps1 shows all OK
  ✓ http://127.0.0.1:8000/api/health returns JSON
  ✓ Can send test data with .\test_reading.ps1
```

**If all checked → YOU'RE READY! 🎉**

---

**Happy Monitoring! 🌿**
