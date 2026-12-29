# 🔌 PlantRover AI - Hardware Setup Guide

Complete guide to connect ESP32 sensors and get live readings.

---

## 📦 What You Need

### Hardware Components:
- [ ] ESP32 Development Board (NodeMCU-32S or similar)
- [ ] DHT11 Temperature & Humidity Sensor
- [ ] Capacitive Soil Moisture Sensor v1.2
- [ ] HC-SR04 Ultrasonic Distance Sensor
- [ ] Breadboard
- [ ] Jumper wires (Male-to-Male, Male-to-Female)
- [ ] USB cable (Micro-USB or USB-C depending on ESP32)
- [ ] (Optional) ESP32-CAM module for camera

### Software:
- [ ] Arduino IDE installed
- [ ] ESP32 board support installed
- [ ] DHT sensor library installed

---

## 🔌 Step 1: Wire the Sensors

### Wiring Diagram

```
ESP32 Pin Layout:
┌────────────────────────────────┐
│  3.3V  GND  GPIO4  GPIO34      │
│   │     │     │       │        │
│   │     │     │       │        │
└───┼─────┼─────┼───────┼────────┘
    │     │     │       │
    │     │     │       └─── Soil Moisture (AOUT)
    │     │     └─────────── DHT11 (DATA)
    │     └───────────────── All GND connections
    └─────────────────────── All VCC connections


ESP32 Pin    →    Sensor Pin
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

DHT11 Sensor:
  3.3V       →    VCC (red wire)
  GND        →    GND (black wire)
  GPIO 4     →    DATA (yellow wire)

Soil Moisture Sensor:
  3.3V       →    VCC
  GND        →    GND
  GPIO 34    →    AOUT (Analog output)

HC-SR04 Distance Sensor:
  5V         →    VCC (needs 5V!)
  GND        →    GND
  GPIO 5     →    TRIG
  GPIO 18    →    ECHO
```

### Visual Connection Guide

```
                    ┌─────────────┐
                    │   ESP32     │
                    │             │
        ┌───────────┤ 3.3V        │
        │     ┌─────┤ GND         │
        │     │  ┌──┤ GPIO 4      │
        │     │  │ ┌┤ GPIO 34     │
        │     │  │ ││ GPIO 5      ├──┐
        │     │  │ ││ GPIO 18     ├─┐│
        │     │  │ │└─────────────┘ ││
        │     │  │ │                ││
        ↓     ↓  ↓ ↓                ↓↓
      ┌──────────┐ ┌──────────┐  ┌────────┐
      │  DHT11   │ │  Soil    │  │HC-SR04 │
      │          │ │ Moisture │  │        │
      │ VCC  GND │ │ VCC  AOUT│  │TRIG  EC│
      │      DATA│ │      GND │  │        │
      └──────────┘ └──────────┘  └────────┘
```

### Pin Summary Table

| Sensor | Sensor Pin | ESP32 Pin | Wire Color (suggested) |
|--------|------------|-----------|------------------------|
| DHT11 | VCC | 3.3V | Red |
| DHT11 | GND | GND | Black |
| DHT11 | DATA | GPIO 4 | Yellow |
| Soil | VCC | 3.3V | Red |
| Soil | GND | GND | Black |
| Soil | AOUT | GPIO 34 | Green |
| HC-SR04 | VCC | 5V | Red |
| HC-SR04 | GND | GND | Black |
| HC-SR04 | TRIG | GPIO 5 | Blue |
| HC-SR04 | ECHO | GPIO 18 | Orange |

---

## 💻 Step 2: Install Arduino IDE & Libraries

### 2.1 Install Arduino IDE

1. Download from: https://www.arduino.cc/en/software
2. Install (accept default settings)
3. Open Arduino IDE

### 2.2 Add ESP32 Board Support

1. Open Arduino IDE
2. Go to: **File → Preferences**
3. In "Additional Board Manager URLs", add:
   ```
   https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
   ```
4. Click **OK**
5. Go to: **Tools → Board → Boards Manager**
6. Search: **esp32**
7. Install: **esp32 by Espressif Systems** (latest version)
8. Wait for installation to complete

### 2.3 Install Required Libraries

Go to: **Sketch → Include Library → Manage Libraries**

Install these libraries:
- **DHT sensor library** by Adafruit (search: "DHT sensor")
- **Adafruit Unified Sensor** (dependency, should auto-install)

---

## 📝 Step 3: Configure the Firmware

### 3.1 Open the Firmware File

1. Navigate to your project folder
2. Open: `firmware/plantrover_esp32.ino` with Arduino IDE

### 3.2 Update Configuration

Find these lines at the top and update them:

```cpp
// ========== CONFIGURATION ==========
const char* WIFI_SSID = "YOUR_WIFI_SSID";        // ← Your WiFi name
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD"; // ← Your WiFi password
const char* API_ENDPOINT = "http://192.168.1.100:8000/api/readings"; // ← Your laptop IP
```

### 3.3 Find Your Laptop's IP Address

**Windows (PowerShell):**
```powershell
ipconfig
```

Look for "IPv4 Address" under your active network adapter.  
Example output:
```
Wireless LAN adapter Wi-Fi:
   IPv4 Address. . . . . . . . . . . : 10.2.13.179
```

**Your API endpoint should be:**
```cpp
const char* API_ENDPOINT = "http://10.2.13.179:8000/api/readings";
```

⚠️ **Important**: 
- Use your laptop's **local network IP** (not 127.0.0.1)
- Both ESP32 and laptop must be on the **same WiFi network**
- Use **2.4GHz WiFi** (ESP32 doesn't support 5GHz)

---

## 🔧 Step 4: Upload Firmware to ESP32

### 4.1 Connect ESP32 to Computer

1. Connect ESP32 to your computer via USB cable
2. Wait for Windows to recognize the device

### 4.2 Select Board in Arduino IDE

1. Go to: **Tools → Board → esp32**
2. Select: **ESP32 Dev Module** (or your specific board model)

### 4.3 Select COM Port

1. Go to: **Tools → Port**
2. Select the port with your ESP32 (e.g., COM3, COM4, etc.)
   - If you don't see any ports, install the USB driver:
     - CP2102: https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers
     - CH340: Search "CH340 driver download"

### 4.4 Upload the Code

1. Click the **Upload** button (→) in Arduino IDE
2. Wait for compilation (may take 1-2 minutes first time)
3. Watch the progress bar at the bottom

**Expected output:**
```
Sketch uses 234506 bytes (17%) of program storage space.
Connecting........____....
Writing at 0x00008000... (100 %)
Wrote 234506 bytes at 0x00010000 in 20.3 seconds
Hard resetting via RTS pin...
```

✅ **Upload complete!**

---

## 📡 Step 5: Test the ESP32

### 5.1 Open Serial Monitor

1. Click: **Tools → Serial Monitor**
2. Set baud rate to: **115200** (bottom-right dropdown)

### 5.2 Check the Output

You should see:

```
=== PlantRover AI - ESP32 Starting ===
Connecting to WiFi: YourWiFiName
.....
✓ WiFi Connected!
ESP32 IP Address: 192.168.1.X
Setup complete. Starting sensor loop...

--- Sensor Readings ---
Temperature: 28.5°C
Humidity: 65%
Soil Moisture: 62%
Distance: 25.3 cm

Sending to backend...
Payload: {"soil_moisture":62.0,"temperature":28.5,"humidity":65.0,"distance":25.3,"source":"esp32"}
✓ HTTP Response Code: 200
Response: {"ok":true,"id":7,"timestamp":"2026-12-27T05:10:00.000000+00:00"}
------------------------
```

✅ **If you see "HTTP Response Code: 200" - SUCCESS!**

---

## 🎯 Step 6: View Live Data on Dashboard

### 6.1 Make Sure Backend is Running

```powershell
# If not running, start it:
cd backend
.\.venv\Scripts\Activate.ps1
uvicorn app.main:app --reload --host 0.0.0.0
```

### 6.2 Make Sure Frontend is Running

```powershell
# If not running, start it:
cd frontend
npm run dev
```

### 6.3 Open Dashboard

Navigate to: **http://localhost:3000**

### 6.4 Watch Live Updates

- Dashboard refreshes every **4 seconds**
- ESP32 sends data every **10 seconds**
- You'll see:
  - Metric cards update with real values
  - Trend chart shows new data points
  - Reading table adds new rows
  - "Source" column shows "esp32"

---

## 🎨 Step 7: Calibrate Sensors (Optional)

### Soil Moisture Calibration

The default values work for most sensors, but for accuracy:

1. **Get DRY value:**
   - Keep sensor in air (completely dry)
   - Note the raw value in Serial Monitor
   - Update `SOIL_DRY_VALUE` in firmware

2. **Get WET value:**
   - Submerge sensor in water (not the electronics!)
   - Note the raw value
   - Update `SOIL_WET_VALUE` in firmware

3. Upload firmware again

---

## 🐛 Troubleshooting

### ESP32 Won't Connect to WiFi

**Symptoms:** Serial monitor shows "Connecting....." forever

**Solutions:**
- Check SSID and password are correct
- Ensure using 2.4GHz WiFi (not 5GHz)
- Try moving ESP32 closer to router
- Check if WiFi requires captive portal login

### HTTP Error / Connection Failed

**Symptoms:** Serial monitor shows "HTTP Error: -1" or "Connection refused"

**Solutions:**
- Verify backend is running: http://127.0.0.1:8000/api/health
- Check laptop IP is correct in firmware
- Ensure ESP32 and laptop on same network
- Check Windows Firewall:
  ```powershell
  .\setup_firewall.ps1  # Run as Administrator
  ```
- Test connection: `ping 10.2.13.179` from another device

### Sensor Reads 0 or NaN

**DHT11 returns NaN:**
- Check wiring (DATA pin to GPIO 4)
- Try adding 10kΩ pull-up resistor between DATA and VCC
- Wait 2-3 seconds between readings

**Soil moisture reads 0:**
- Check AOUT connected to GPIO 34
- Verify sensor has power (LED should light up)
- Try different analog pin (GPIO 32, 33, 35, 36)

**Distance sensor returns 0:**
- Ensure HC-SR04 has 5V power (not 3.3V)
- Check TRIG → GPIO 5, ECHO → GPIO 18
- Ensure object is 2cm - 400cm away
- Check for obstructions

### Upload Failed

**Error: "Failed to connect to ESP32"**
- Press and hold BOOT button on ESP32
- Click Upload
- Release BOOT button when "Connecting..." appears

**Error: "Port not found"**
- Install USB driver (CP2102 or CH340)
- Try different USB cable (some are power-only)
- Check Device Manager for COM port

### Dashboard Shows Old Data

- Dashboard polls every 4 seconds
- ESP32 sends every 10 seconds
- Wait up to 14 seconds for update
- Check Serial Monitor shows "HTTP Response Code: 200"
- Refresh browser page

---

## 📊 Expected Readings

### Normal Values:

| Sensor | Range | Typical Indoor |
|--------|-------|----------------|
| Temperature | 20-35°C | 22-28°C |
| Humidity | 30-90% | 40-60% |
| Soil Moisture | 0-100% | 40-70% (depends on plant) |
| Distance | 2-400cm | Varies |

---

## 🎯 Success Checklist

After completing all steps, you should have:

- [ ] All sensors wired to ESP32
- [ ] Arduino IDE with ESP32 support installed
- [ ] DHT library installed
- [ ] Firmware configured with WiFi credentials
- [ ] Laptop IP address updated in firmware
- [ ] Firmware uploaded successfully to ESP32
- [ ] Serial Monitor shows "HTTP Response Code: 200"
- [ ] Backend running on laptop
- [ ] Frontend running on laptop
- [ ] Dashboard shows live data from ESP32
- [ ] Data updates every 10 seconds

✅ **If all checked - You have live sensor data! 🎉**

---

## 🚀 Next Steps

### Add ESP32-CAM for Live Video

1. Upload `firmware/esp32cam_mjpeg_stream.ino` to ESP32-CAM
2. Connect to "PlantRover_CAM" WiFi
3. Update camera URL in dashboard settings
4. View live stream at http://192.168.4.1:81

### Optimize Reading Interval

Change this in firmware:
```cpp
#define READING_INTERVAL 10000  // milliseconds
```

Recommendations:
- Fast monitoring: 5000 (5 seconds)
- Normal: 10000 (10 seconds)  
- Battery saving: 30000 (30 seconds)

### Add More Sensors

The ESP32 has many free pins. You can add:
- Light sensor (LDR)
- pH sensor
- Water level sensor
- PIR motion sensor

---

## 📞 Need Help?

**Check these files:**
- `TESTING.md` - Hardware testing procedures
- `ARCHITECTURE.md` - System design
- `firmware/README.md` - Original firmware guide

**Common issues:**
- WiFi problems → Check 2.4GHz network
- HTTP errors → Run `.\setup_firewall.ps1` as Admin
- Sensor problems → Check wiring and power

---

**Good luck! 🌱**
