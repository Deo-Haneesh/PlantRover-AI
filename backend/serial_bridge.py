
"""
PlantRover AI - Serial Bridge
Reads sensor data from ESP32 via USB Serial and forwards it to FastAPI.
"""

import json
import serial
import urllib.request
import urllib.error
import sys
import time

# ============================================================
# CONFIGURATION
# ============================================================

PORT = "COM15"  # Change if your ESP32 uses another COM port
BAUD_RATE = 115200
API_URL = "http://127.0.0.1:8000/api/readings"


# ============================================================
# SEND DATA TO BACKEND
# ============================================================

def send_to_dashboard(data):
    """Send sensor data to the backend API."""

    payload = json.dumps(data).encode("utf-8")

    request = urllib.request.Request(
        API_URL,
        data=payload,
        headers={"Content-Type": "application/json"},
        method="POST"
    )

    try:
        with urllib.request.urlopen(request, timeout=5) as response:
            print(f"✓ Dashboard response: {response.status}")
            return True

    except urllib.error.URLError as error:
        print(f"✗ API connection error: {error}")
        return False

    except Exception as error:
        print(f"✗ Unexpected API error: {error}")
        return False


# ============================================================
# SAFE SENSOR VALUE FORMATTING
# ============================================================

def format_value(value, unit="", decimals=1):
    """Format sensor values safely, including None."""

    if value is None:
        return "N/A"

    try:
        return f"{float(value):.{decimals}f}{unit}"
    except (ValueError, TypeError):
        return "N/A"


def display_readings(data):
    """Display sensor readings without crashing on missing values."""

    temperature = format_value(
        data.get("temperature"), "°C", 1
    )

    humidity = format_value(
        data.get("humidity"), "%", 0
    )

    soil = format_value(
        data.get("soil_moisture"), "%", 0
    )

    distance = format_value(
        data.get("distance"), "cm", 1
    )

    print(
        f"Temperature: {temperature} | "
        f"Humidity: {humidity} | "
        f"Soil: {soil} | "
        f"Distance: {distance}"
    )

    print("-" * 60)


# ============================================================
# MAIN SERIAL BRIDGE
# ============================================================

def main():

    print("=" * 60)
    print("PlantRover AI - Serial Bridge")
    print("=" * 60)

    print(f"Connecting to ESP32 on {PORT} at {BAUD_RATE} baud...")

    try:

        with serial.Serial(
            PORT,
            BAUD_RATE,
            timeout=2
        ) as esp:

            print(f"✓ Connected to {PORT}!")
            print("Waiting for sensor readings...\n")

            # Allow ESP32 serial connection to stabilize
            time.sleep(2)

            while True:

                line = esp.readline().decode(
                    "utf-8",
                    errors="ignore"
                ).strip()

                if not line:
                    continue

                # Display non-JSON debug messages
                if not line.startswith("{"):
                    print(f"[DEBUG] {line}")
                    continue

                try:

                    data = json.loads(line)

                    # Verify ESP32 source
                    if data.get("source") != "esp32_live":
                        print("[INFO] Ignored non-live ESP32 data")
                        continue

                    # Forward readings to FastAPI
                    success = send_to_dashboard(data)

                    if success:
                        display_readings(data)

                except json.JSONDecodeError:
                    print(f"✗ Invalid JSON: {line}")

                except Exception as error:
                    print(f"✗ Reading processing error: {error}")

    except serial.SerialException as error:

        print(f"\n✗ Serial connection error: {error}")

        print("\nTroubleshooting:")
        print("  1. Check ESP32 USB connection")
        print("  2. Verify COM port in Device Manager")
        print("  3. Close Arduino Serial Monitor")
        print("  4. Check USB cable and port")
        print("  5. Ensure no other program is using COM15")

        sys.exit(1)

    except KeyboardInterrupt:

        print("\n\nBridge stopped by user.")
        sys.exit(0)


# ============================================================
# ENTRY POINT
# ============================================================

if __name__ == "__main__":
    main()
