/*
 * PlantRover AI - ESP32-CAM MJPEG Stream Server
 * 
 * Creates a WiFi access point and serves MJPEG video stream
 * Access stream at: http://192.168.4.1:81/stream
 * 
 * Hardware: ESP32-CAM (AI-Thinker module)
 * Camera: OV2640
 */

#include "esp_camera.h"
#include <WiFi.h>
#include <WebServer.h>

// ========== CONFIGURATION ==========
// AP Mode Configuration (Creates its own WiFi network)
const char* AP_SSID = "PlantRover_CAM";
const char* AP_PASSWORD = "plantrover123";

// Alternative: Station Mode (Connect to existing WiFi)
// Uncomment these and comment out AP mode if you want to connect to your WiFi
// const char* WIFI_SSID = "YOUR_WIFI_SSID";
// const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

// Camera Pin Definition for AI-Thinker ESP32-CAM
#define PWDN_GPIO_NUM     32
#define RESET_GPIO_NUM    -1
#define XCLK_GPIO_NUM      0
#define SIOD_GPIO_NUM     26
#define SIOC_GPIO_NUM     27

#define Y9_GPIO_NUM       35
#define Y8_GPIO_NUM       34
#define Y7_GPIO_NUM       39
#define Y6_GPIO_NUM       36
#define Y5_GPIO_NUM       21
#define Y4_GPIO_NUM       19
#define Y3_GPIO_NUM       18
#define Y2_GPIO_NUM        5
#define VSYNC_GPIO_NUM    25
#define HREF_GPIO_NUM     23
#define PCLK_GPIO_NUM     22

// Web Server
WebServer server(81);

// Stream boundary for MJPEG
#define PART_BOUNDARY "123456789000000000000987654321"
static const char* _STREAM_CONTENT_TYPE = "multipart/x-mixed-replace;boundary=" PART_BOUNDARY;
static const char* _STREAM_BOUNDARY = "\r\n--" PART_BOUNDARY "\r\n";
static const char* _STREAM_PART = "Content-Type: image/jpeg\r\nContent-Length: %u\r\n\r\n";

void setup() {
  Serial.begin(115200);
  Serial.println("\n=== PlantRover AI - ESP32-CAM Starting ===");
  
  // Initialize camera
  if (!initCamera()) {
    Serial.println("✗ Camera initialization failed!");
    Serial.println("Check camera connections and restart.");
    return;
  }
  Serial.println("✓ Camera initialized");
  
  // Start WiFi Access Point
  startAccessPoint();
  
  // Configure web server routes
  server.on("/", handleRoot);
  server.on("/stream", handleStream);
  server.onNotFound(handleNotFound);
  
  // Start server
  server.begin();
  Serial.println("✓ HTTP server started on port 81");
  Serial.println("\n=== Camera Ready ===");
  Serial.println("Stream URL: http://192.168.4.1:81/stream");
  Serial.println("Info page: http://192.168.4.1:81/");
  Serial.println("========================\n");
}

void loop() {
  server.handleClient();
}

bool initCamera() {
  camera_config_t config;
  config.ledc_channel = LEDC_CHANNEL_0;
  config.ledc_timer = LEDC_TIMER_0;
  config.pin_d0 = Y2_GPIO_NUM;
  config.pin_d1 = Y3_GPIO_NUM;
  config.pin_d2 = Y4_GPIO_NUM;
  config.pin_d3 = Y5_GPIO_NUM;
  config.pin_d4 = Y6_GPIO_NUM;
  config.pin_d5 = Y7_GPIO_NUM;
  config.pin_d6 = Y8_GPIO_NUM;
  config.pin_d7 = Y9_GPIO_NUM;
  config.pin_xclk = XCLK_GPIO_NUM;
  config.pin_pclk = PCLK_GPIO_NUM;
  config.pin_vsync = VSYNC_GPIO_NUM;
  config.pin_href = HREF_GPIO_NUM;
  config.pin_sscb_sda = SIOD_GPIO_NUM;
  config.pin_sscb_scl = SIOC_GPIO_NUM;
  config.pin_pwdn = PWDN_GPIO_NUM;
  config.pin_reset = RESET_GPIO_NUM;
  config.xclk_freq_hz = 20000000;
  config.pixel_format = PIXFORMAT_JPEG;
  
  // Frame size and quality settings
  if(psramFound()){
    config.frame_size = FRAMESIZE_VGA;  // 640x480
    config.jpeg_quality = 10;           // 0-63 (lower = better quality)
    config.fb_count = 2;
  } else {
    config.frame_size = FRAMESIZE_SVGA;
    config.jpeg_quality = 12;
    config.fb_count = 1;
  }
  
  // Initialize camera
  esp_err_t err = esp_camera_init(&config);
  if (err != ESP_OK) {
    Serial.printf("Camera init failed with error 0x%x\n", err);
    return false;
  }
  
  // Adjust sensor settings
  sensor_t * s = esp_camera_sensor_get();
  if (s != NULL) {
    s->set_brightness(s, 0);     // -2 to 2
    s->set_contrast(s, 0);       // -2 to 2
    s->set_saturation(s, 0);     // -2 to 2
    s->set_special_effect(s, 0); // 0 = no effect
    s->set_whitebal(s, 1);       // 0 = disable, 1 = enable
    s->set_awb_gain(s, 1);       // 0 = disable, 1 = enable
    s->set_wb_mode(s, 0);        // 0 = auto
    s->set_exposure_ctrl(s, 1);  // 0 = disable, 1 = enable
    s->set_aec2(s, 0);           // 0 = disable, 1 = enable
    s->set_ae_level(s, 0);       // -2 to 2
    s->set_aec_value(s, 300);    // 0 to 1200
    s->set_gain_ctrl(s, 1);      // 0 = disable, 1 = enable
    s->set_agc_gain(s, 0);       // 0 to 30
    s->set_gainceiling(s, (gainceiling_t)0); // 0 to 6
    s->set_bpc(s, 0);            // 0 = disable, 1 = enable
    s->set_wpc(s, 1);            // 0 = disable, 1 = enable
    s->set_raw_gma(s, 1);        // 0 = disable, 1 = enable
    s->set_lenc(s, 1);           // 0 = disable, 1 = enable
    s->set_hmirror(s, 0);        // 0 = disable, 1 = enable
    s->set_vflip(s, 0);          // 0 = disable, 1 = enable
    s->set_dcw(s, 1);            // 0 = disable, 1 = enable
    s->set_colorbar(s, 0);       // 0 = disable, 1 = enable
  }
  
  return true;
}

void startAccessPoint() {
  Serial.println("\nStarting WiFi Access Point...");
  Serial.printf("SSID: %s\n", AP_SSID);
  Serial.printf("Password: %s\n", AP_PASSWORD);
  
  WiFi.softAP(AP_SSID, AP_PASSWORD);
  
  IPAddress IP = WiFi.softAPIP();
  Serial.print("✓ AP IP address: ");
  Serial.println(IP);
  
  // Alternative: Connect to existing WiFi (uncomment if needed)
  /*
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting to WiFi");
  
  int attempts = 0;
  while (WiFi.status() != WL_CONNECTED && attempts < 30) {
    delay(500);
    Serial.print(".");
    attempts++;
  }
  
  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\n✓ WiFi Connected!");
    Serial.print("IP address: ");
    Serial.println(WiFi.localIP());
  } else {
    Serial.println("\n✗ WiFi Connection Failed!");
  }
  */
}

void handleRoot() {
  String html = "<!DOCTYPE html><html><head><title>PlantRover CAM</title>";
  html += "<meta name='viewport' content='width=device-width,initial-scale=1'>";
  html += "<style>body{font-family:Arial;margin:20px;background:#0a1f14;color:#eee}";
  html += "h1{color:#9be36c}a{color:#53d7a2;text-decoration:none}";
  html += "img{max-width:100%;border:2px solid #254432;border-radius:8px}</style></head>";
  html += "<body><h1>🌿 PlantRover AI Camera</h1>";
  html += "<p>ESP32-CAM MJPEG Stream Server</p>";
  html += "<p><strong>Stream URL:</strong> <a href='/stream'>/stream</a></p>";
  html += "<p><strong>Direct access:</strong> http://192.168.4.1:81/stream</p>";
  html += "<hr><h2>Live Preview</h2>";
  html += "<img src='/stream' alt='Camera Stream'>";
  html += "<hr><p><small>PlantRover AI · IoT Plant Monitoring System</small></p>";
  html += "</body></html>";
  
  server.send(200, "text/html", html);
}

void handleStream() {
  Serial.println("Stream client connected");
  
  WiFiClient client = server.client();
  
  camera_fb_t * fb = NULL;
  
  client.println("HTTP/1.1 200 OK");
  client.printf("Content-Type: %s\r\n", _STREAM_CONTENT_TYPE);
  client.println("Connection: close");
  client.println();
  
  while (client.connected()) {
    fb = esp_camera_fb_get();
    if (!fb) {
      Serial.println("Camera capture failed");
      break;
    }
    
    client.print(_STREAM_BOUNDARY);
    client.printf(_STREAM_PART, fb->len);
    client.write(fb->buf, fb->len);
    
    esp_camera_fb_return(fb);
    
    if (!client.connected()) {
      break;
    }
  }
  
  Serial.println("Stream client disconnected");
}

void handleNotFound() {
  server.send(404, "text/plain", "404: Not Found");
}
