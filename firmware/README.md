# PlantRover AI - ESP32 Firmware

## Hardware Setup

### Components Required
- ESP32 Development Board
- DHT11 Temperature & Humidity Sensor
- Capacitive Soil Moisture Sensor v1.2
- HC-SR04 Ultrasonic Distance Sensor
- Breadboard and jumper wires
- USB cable for programming

### Wiring Diagram

**DHT11:**
- VCC → 3.3V
- GND → GND
- DATA → GPIO 4

**Soil Moisture Sensor:**
- VCC → 3.3V
- GND → GND
- AOUT → GPIO 34 (ADC1_CH6)

**HC-SR04:**
- VCC → 5V
- GND → GND
- TRIG → GPIO 5
- ECHO → GPIO 18

## Software Setup

### 1. Install Arduino IDE
Download from: https://www.arduino.cc/en/software

### 2. Install ESP32 Board Support
1. Open Arduino IDE
2. Go to File → Preferences
3. Add to "Additional Board Manager URLs":
   ```
   https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
   ```
4. Go to Tools → Board → Boards Manager
5. Search "esp32" and install "esp32 by Espressif Systems"

### 3. Install Required Libraries
Go to Sketch → Include Library → Manage Libraries, then install:
- **DHT sensor library** by Adafruit
- **Adafruit Unified Sensor** (dependency)

### 4. Configure the Firmware

Open `plantrover_esp32.ino` and edit these lines:

```cpp
const char* WIFI_SSID = "YOUR_WIFI_SSID";        // Your WiFi name
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD"; // Your WiFi password
const char* API_ENDPOINT = "http://192.168.1.100:8000/api/readings"; // Your laptop's IP
```

**To find your laptop's IP address:**

**Windows:**
```powershell
ipconfig
```
Look for "IPv4 Address" under your active network adapter (e.g., 192.168.1.100)

**Linux/Mac:**
```bash
ifconfig
```

### 5. Upload to ESP32

1. Connect ESP32 to your computer via USB
2. Select board: Tools → Board → ESP32 Dev Module
3. Select port: Tools → Port → COM# (Windows) or /dev/ttyUSB# (Linux)
4. Click Upload button (→)

## Calibration

### Soil Moisture Sensor

The firmware uses these default values:
- `SOIL_DRY_VALUE = 2800` (sensor in air)
- `SOIL_WET_VALUE = 1200` (sensor in water)

**To calibrate:**

1. Upload this test sketch to read raw values:
```cpp
void setup() {
  Serial.begin(115200);
}

void loop() {
  int value = analogRead(34);
  Serial.println(value);
  delay(1000);
}
```

2. Record the value when sensor is dry (in air) → Update `SOIL_DRY_VALUE`
3. Record the value when sensor is wet (in water) → Update `SOIL_WET_VALUE`
4. Re-upload the main firmware with updated values

## Testing

### Serial Monitor Test

1. Open Tools → Serial Monitor (set to 115200 baud)
2. You should see:
```
=== PlantRover AI - ESP32 Starting ===
Connecting to WiFi: YourNetworkName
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
```

### Troubleshooting

**"WiFi Connection Failed"**
- Check SSID and password are correct
- Ensure ESP32 is within WiFi range
- Try 2.4GHz network (ESP32 doesn't support 5GHz)

**"HTTP Error"**
- Verify backend is running: http://127.0.0.1:8000/api/health
- Check laptop IP address is correct in `API_ENDPOINT`
- Ensure ESP32 and laptop are on same network
- Check Windows Firewall allows port 8000

**"Failed to read from DHT11"**
- Check wiring connections
- Verify DHT11 is powered (3.3V)
- Try adding a 10kΩ pull-up resistor between DATA and VCC

**Distance sensor returns 0**
- Check 5V power supply to HC-SR04
- Verify TRIG and ECHO pins are correct
- Ensure there's an object within 2-400cm range

## Network Configuration

Both ESP32 and your laptop must be on the same network:
- ESP32 connects to your WiFi router
- Laptop connected to same WiFi
- Backend running on laptop with firewall allowing port 8000

## Data Contract

The ESP32 POSTs JSON to `http://<laptop-ip>:8000/api/readings`:

```json
{
  "soil_moisture": 62.0,
  "temperature": 28.4,
  "humidity": 67.0,
  "distance": 32.0,
  "source": "esp32"
}
```

**Field Specifications:**
- `soil_moisture`: 0-100% (calibrated)
- `temperature`: -20 to 80°C
- `humidity`: 0-100% relative humidity
- `distance`: 0-500 cm
- `source`: identifier string

## Reading Interval

Default: 10 seconds (10000 ms)

To change, edit this line:
```cpp
#define READING_INTERVAL 10000  // milliseconds
```

Recommended ranges:
- Fast monitoring: 5000 ms (5 seconds)
- Normal: 10000 ms (10 seconds)  
- Battery saving: 30000 ms (30 seconds)
