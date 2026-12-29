/*
 * PlantRover AI - ESP32 Sensor Node
 * 
 * Collects sensor data and sends to FastAPI backend
 * - DHT11: Temperature & Humidity
 * - Capacitive Soil Moisture Sensor
 * - HC-SR04: Ultrasonic Distance
 * 
 * Hardware Connections:
 * - DHT11: Data pin -> GPIO 4
 * - Soil Moisture: Analog out -> GPIO 34 (ADC1_CH6)
 * - HC-SR04 Trig: GPIO 5
 * - HC-SR04 Echo: GPIO 18
 */

#include <WiFi.h>
#include <HTTPClient.h>
#include <DHT.h>

// ========== CONFIGURATION ==========
const char* WIFI_SSID = "YOUR_WIFI_SSID";        // Replace with your WiFi name
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD"; // Replace with your WiFi password
const char* API_ENDPOINT = "http://192.168.1.100:8000/api/readings"; // Replace with your laptop IP

// Pin Definitions
#define DHT_PIN 4
#define DHT_TYPE DHT11
#define SOIL_PIN 34       // ADC1_CH6 (analog)
#define TRIG_PIN 5
#define ECHO_PIN 18

// Sensor Calibration
#define SOIL_DRY_VALUE 2800   // ADC value when sensor is in air (dry)
#define SOIL_WET_VALUE 1200   // ADC value when sensor is in water (wet)

// Timing
#define READING_INTERVAL 10000  // Send data every 10 seconds (10000 ms)

// ========== GLOBALS ==========
DHT dht(DHT_PIN, DHT_TYPE);
unsigned long lastReadingTime = 0;

void setup() {
  Serial.begin(115200);
  Serial.println("\n=== PlantRover AI - ESP32 Starting ===");
  
  // Initialize DHT sensor
  dht.begin();
  
  // Initialize HC-SR04
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  
  // Connect to WiFi
  connectWiFi();
  
  Serial.println("Setup complete. Starting sensor loop...\n");
}

void loop() {
  unsigned long currentTime = millis();
  
  // Check if it's time to take a reading
  if (currentTime - lastReadingTime >= READING_INTERVAL) {
    lastReadingTime = currentTime;
    
    // Read all sensors
    float temperature = readTemperature();
    float humidity = readHumidity();
    float soilMoisture = readSoilMoisture();
    float distance = readDistance();
    
    // Display readings
    Serial.println("--- Sensor Readings ---");
    Serial.printf("Temperature: %.1f°C\n", temperature);
    Serial.printf("Humidity: %.0f%%\n", humidity);
    Serial.printf("Soil Moisture: %.0f%%\n", soilMoisture);
    Serial.printf("Distance: %.1f cm\n", distance);
    
    // Send to backend
    sendToBackend(temperature, humidity, soilMoisture, distance);
  }
  
  delay(100); // Small delay to prevent tight loop
}

void connectWiFi() {
  Serial.print("Connecting to WiFi: ");
  Serial.println(WIFI_SSID);
  
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n✓ WiFi Connected!");
    Serial.print("ESP32 IP Address: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n✗ WiFi Connection Failed!");
    Serial.println("Check SSID and password, then restart ESP32.");
  }
}

float readTemperature() {
  float temp = dht.readTemperature();
  if (isnan(temp)) {
    Serial.println("Warning: Failed to read temperature from DHT11");
    return 0.0;
  }
  return temp;
}

float readHumidity() {
  float hum = dht.readHumidity();
  if (isnan(hum)) {
    Serial.println("Warning: Failed to read humidity from DHT11");
    return 0.0;
  }
  return hum;
}

float readSoilMoisture() {
  // Read analog value (0-4095 on ESP32)
  int rawValue = analogRead(SOIL_PIN);
  
  // Convert to percentage (0% = dry, 100% = wet)
  float percentage = map(rawValue, SOIL_DRY_VALUE, SOIL_WET_VALUE, 0, 100);
  
  // Constrain to 0-100 range
  percentage = constrain(percentage, 0, 100);
  
  return percentage;
}

float readDistance() {
  // Clear trigger
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  
  // Send 10us pulse
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);
  
  // Read echo pulse duration
  long duration = pulseIn(ECHO_PIN, HIGH, 30000); // 30ms timeout
  
  if (duration == 0) {
    Serial.println("Warning: HC-SR04 timeout (no object detected)");
    return 0.0;
  }
  
  // Calculate distance in cm (speed of sound = 343 m/s)
  float distance = duration * 0.0343 / 2;
  
  return distance;
}

void sendToBackend(float temperature, float humidity, float soilMoisture, float distance) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("✗ WiFi not connected. Skipping upload.");
    return;
  }
  
  HTTPClient http;
  http.begin(API_ENDPOINT);
  http.addHeader("Content-Type", "application/json");
  
  // Build JSON payload
  String payload = "{";
  payload += "\"soil_moisture\":" + String(soilMoisture, 1) + ",";
  payload += "\"temperature\":" + String(temperature, 1) + ",";
  payload += "\"humidity\":" + String(humidity, 1) + ",";
  payload += "\"distance\":" + String(distance, 1) + ",";
  payload += "\"source\":\"esp32\"";
  payload += "}";
  
  Serial.println("\nSending to backend...");
  Serial.println("Payload: " + payload);
  
  int httpResponseCode = http.POST(payload);
  
  if (httpResponseCode > 0) {
    String response = http.getString();
    Serial.printf("✓ HTTP Response Code: %d\n", httpResponseCode);
    Serial.println("Response: " + response);
  } else {
    Serial.printf("✗ HTTP Error: %s\n", http.errorToString(httpResponseCode).c_str());
    Serial.println("Check that your laptop IP and port are correct.");
    Serial.println("Current endpoint: " + String(API_ENDPOINT));
  }
  
  http.end();
  Serial.println("------------------------\n");
}
