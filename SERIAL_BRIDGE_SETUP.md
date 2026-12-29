# 🔌 PlantRover AI - Serial Bridge Setup

**Your Existing Setup is Perfect!** This guide integrates your working serial bridge with the PlantRover dashboard.

---

## 📊 How Your Setup Works

```
ESP32 (USB) → Serial Bridge (Python) → Backend API → Dashboard
   2 seconds      reads JSON          saves to DB    displays live
```

**Advantages of Serial Bridge:**
- ✅ No WiFi configuration needed
- ✅ More stable than WiFi
- ✅ Easier debugging
- ✅ No firewall issues
- ✅ Works even without network

---

## 🚀 Quick Start (3 Terminals)

### Terminal 1: Backend
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
uvicorn app.main:app --reload --host 0.0.0.0
```

### Terminal 2: Serial Bridge
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
python serial_bridge.py
```

### Terminal 3: Frontend
```powershell
cd frontend
npm run dev
```

Then open: **http://localhost:3000**

---

## 📝 Setup Steps

### Step 1: Check Your COM Port

**Windows Device Manager:**
1. Win+X → Device Manager
2. Expand "Ports (COM & LPT)"
3. Find "USB Serial Port (COM#)" or "CP210x" or "CH340"
4. Note the COM number (e.g., COM15)

**Or via PowerShell:**
```powershell
Get-WmiObject Win32_SerialPort | Select-Object DeviceID, Description
```

### Step 2: Update COM Port (if needed)

Edit `backend/serial_bridge.py`:
```python
PORT = "COM15"  # ← Change this to your COM port
```

### Step 3: Install pyserial (First Time Only)

```powershell
cd backend
.\.venv\Scripts\Activate.ps1
pip install pyserial
```

### Step 4: Upload ESP32 Firmware

**Use your existing firmware** or the one in:
- `firmware/plantrover_esp32_serial.ino`

**Upload via Arduino IDE:**
1. Open the .ino file
2. Select: Tools → Board → ESP32 Dev Module
3. Select: Tools → Port → Your COM port
4. Click Upload (→)

### Step 5: Start the System

**Option A: Automatic (use the script below)**

**Option B: Manual (3 terminals as shown above)**

---

## 🎯 Data Flow

### ESP32 Firmware Output (Serial):
```json
{"temperature":28.5,"humidity":70.0,"soil_moisture":62,"distance":25.3,"source":"esp32_live"}
```

### Serial Bridge Receives:
```
✓ Dashboard response: 200
Temperature: 28.5°C | Humidity: 70% | Soil: 62% | Distance: 25.3cm
------------------------------------------------------------
```

### Dashboard Shows:
- Metric cards update every 2 seconds
- Charts show real-time trends
- Table adds new rows
- Source shows "esp32_live"

---

## 🖥️ What You'll See

### Terminal 1 (Backend):
```
INFO: Uvicorn running on http://0.0.0.0:8000
INFO: Started server process [12345]
INFO: Application startup complete.
INFO: 127.0.0.1:52847 - "POST /api/readings HTTP/1.1" 200 OK
```

### Terminal 2 (Serial Bridge):
```
PlantRover AI - Serial Bridge
============================================================
Connecting to ESP32 on COM15 at 115200 baud...
✓ Connected to COM15!
Waiting for sensor readings...

[DEBUG] ESP32 Sensor Node Ready
✓ Dashboard response: 200
Temperature: 28.5°C | Humidity: 70% | Soil: 62% | Distance: 25.3cm
------------------------------------------------------------
✓ Dashboard response: 200
Temperature: 28.6°C | Humidity: 71% | Soil: 63% | Distance: 25.1cm
------------------------------------------------------------
```

### Terminal 3 (Frontend):
```
▲ Next.js 14.2.24
- Local: http://localhost:3000
✓ Ready in 8.1s
```

### Browser (Dashboard):
```
● SENSOR DATA RECEIVED (green indicator)

Soil Moisture: 62%     [updating every 2s]
Temperature: 28.5°C    [updating every 2s]
Humidity: 70%          [updating every 2s]
Distance: 25.3cm       [updating every 2s]

Source: esp32_live
```

---

## 🔧 Troubleshooting

### "Serial connection error: could not open port"

**Causes:**
- Arduino Serial Monitor is open (close it!)
- Another program using the port
- Wrong COM port number

**Solution:**
```powershell
# Close Arduino Serial Monitor
# Check COM port:
Get-WmiObject Win32_SerialPort | Select-Object DeviceID, Description

# Update PORT in serial_bridge.py
```

### "Module 'serial' not found"

**Solution:**
```powershell
cd backend
.\.venv\Scripts\Activate.ps1
pip install pyserial
```

### "API connection error"

**Solution:**
- Verify backend is running (Terminal 1)
- Check: http://127.0.0.1:8000/api/health
- Restart backend if needed

### Bridge connects but no data

**Check:**
1. ESP32 firmware is uploaded
2. ESP32 has power (USB connected)
3. Serial Monitor shows JSON output
4. JSON has `"source":"esp32_live"`

---

## 📊 Sensor Timing

| Event | Interval |
|-------|----------|
| ESP32 reads sensors | Every 2 seconds |
| ESP32 sends to Serial | Every 2 seconds |
| Bridge forwards to API | Immediately |
| Dashboard polls API | Every 4 seconds |
| **Effective update rate** | **~2 seconds** |

This is **faster** than the WiFi version (10 seconds)!

---

## 🎨 Customization

### Change Update Rate

Edit `firmware/plantrover_esp32_serial.ino`:
```cpp
delay(2000);  // milliseconds (2 seconds)
```

Recommendations:
- Fast: 1000 (1 second)
- Normal: 2000 (2 seconds) ← Current
- Slow: 5000 (5 seconds)

### Add More Sensors

The bridge forwards any JSON with these fields:
- `temperature`
- `humidity`
- `soil_moisture`
- `distance`
- `source` (must be "esp32_live")

Add new sensors to ESP32 firmware and they'll automatically appear!

---

## 🔄 Comparison: Serial vs WiFi

| Feature | Serial Bridge | WiFi Direct |
|---------|---------------|-------------|
| **Setup** | Easier | More complex |
| **Reliability** | Very stable | Can disconnect |
| **Speed** | 2-second updates | 10-second updates |
| **Debugging** | Easy (Serial Monitor) | Harder |
| **Portability** | Requires USB cable | Wireless |
| **Firewall** | No issues | May need config |

**Recommendation:** Use **Serial Bridge** for development, **WiFi** for deployment.

---

## ✅ Success Checklist

After setup, verify:

- [ ] ESP32 connected via USB
- [ ] COM port identified (e.g., COM15)
- [ ] pyserial installed (`pip list | findstr serial`)
- [ ] ESP32 firmware uploaded
- [ ] Backend running (Terminal 1)
- [ ] Serial bridge running (Terminal 2)
- [ ] Frontend running (Terminal 3)
- [ ] Bridge shows "✓ Dashboard response: 200"
- [ ] Dashboard at http://localhost:3000 shows live data
- [ ] Data updates every 2 seconds

---

## 🚀 Next Steps

### Keep This Setup

Your serial bridge setup is production-ready! You can:
- Add more sensors
- Adjust update rates
- Deploy dashboard to cloud
- Keep ESP32 connected via USB

### Add WiFi Later (Optional)

If you want wireless operation:
- Use `firmware/plantrover_esp32.ino` (WiFi version)
- Both can coexist (different source IDs)

### Add Camera

Upload `firmware/esp32cam_mjpeg_stream.ino` to ESP32-CAM for live video.

---

## 📚 Files Reference

| File | Purpose |
|------|---------|
| `backend/serial_bridge.py` | Python bridge script |
| `firmware/plantrover_esp32_serial.ino` | ESP32 firmware (Serial mode) |
| `SERIAL_BRIDGE_SETUP.md` | This guide |

---

**You're all set! Your serial bridge setup is perfect for development.** 🎉
