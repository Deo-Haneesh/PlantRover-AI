/*
 * PlantRover AI - ESP32 Sensor Node (Serial Bridge Mode)
 * 
 * Sends sensor data via USB Serial to Python bridge
 * Python bridge forwards data to FastAPI backend
 * 
 * Hardware Connections:
 * - DHT11: Data pin -> GPIO 4
 * - Soil Moisture: Analog out -> GPIO 34
 * - HC-SR04 Trig: GPIO 18
 * - HC-SR04 Echo: GPIO 19
 */

#include <DHT.h>

#define DHT_PIN 4
#define DHT_TYPE DHT11

#define SOIL_PIN 34
#define TRIG_PIN 18
#define ECHO_PIN 19

DHT dht(DHT_PIN, DHT_TYPE);

float readDistance() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);

  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  long duration = pulseIn(ECHO_PIN, HIGH, 30000);

  if (duration == 0) return -1;

  return duration * 0.0343 / 2.0;
}

void setup() {
  Serial.begin(115200);

  dht.begin();

  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);

  analogReadResolution(12);
  
  // Wait for serial connection
  delay(2000);
  Serial.println("ESP32 Sensor Node Ready");
}

void loop() {
  float temperature = dht.readTemperature();
  float humidity = dht.readHumidity();

  int soilRaw = analogRead(SOIL_PIN);

  // Calibrate using your actual sensor values
  int soilMoisture = constrain(
    map(soilRaw, 3000, 1300, 0, 100), 0, 100
  );

  float distance = readDistance();

  if (!isnan(temperature) && !isnan(humidity)) {
    Serial.print("{\"temperature\":");
    Serial.print(temperature, 1);

    Serial.print(",\"humidity\":");
    Serial.print(humidity, 1);

    Serial.print(",\"soil_moisture\":");
    Serial.print(soilMoisture);

    Serial.print(",\"distance\":");
    Serial.print(distance, 1);

    Serial.println(",\"source\":\"esp32_live\"}");
  }

  delay(2000);  // Send data every 2 seconds
}
