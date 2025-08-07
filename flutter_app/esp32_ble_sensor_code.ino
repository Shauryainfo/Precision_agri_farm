/*
 * ESP32 BLE Sensor Code for Precision Agri Farm Flutter App
 * 
 * This code provides BLE connectivity for various agricultural sensors:
 * - Temperature & Humidity (DHT22)
 * - Soil Moisture
 * - pH Sensor
 * - NPK Sensor
 * 
 * Hardware Requirements:
 * - ESP32 Development Board
 * - DHT22 Temperature & Humidity Sensor
 * - Soil Moisture Sensor (Analog)
 * - pH Sensor (Analog)
 * - NPK Sensor (Analog)
 * 
 * Wiring:
 * DHT22: GPIO 4
 * Soil Moisture: GPIO 34 (ADC1_CH6)
 * pH Sensor: GPIO 35 (ADC1_CH7)
 * NPK Sensor: GPIO 36 (ADC1_CH0)
 */

#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <DHT.h>

// Sensor pins
#define DHT_PIN 4
#define SOIL_MOISTURE_PIN 34
#define PH_PIN 35
#define NPK_PIN 36

// BLE Service and Characteristic UUIDs
#define SERVICE_UUID        "180C"
#define TEMPERATURE_UUID    "2A56"
#define HUMIDITY_UUID       "2A57"
#define SOIL_MOISTURE_UUID  "2A58"
#define PH_UUID            "2A59"
#define NPK_UUID           "2A5A"
#define BATTERY_UUID       "2A19"

// DHT sensor
DHT dht(DHT_PIN, DHT22);

// BLE objects
BLEServer* pServer = NULL;
BLEService* pService = NULL;
BLECharacteristic* pTemperatureCharacteristic = NULL;
BLECharacteristic* pHumidityCharacteristic = NULL;
BLECharacteristic* pSoilMoistureCharacteristic = NULL;
BLECharacteristic* pPHCharacteristic = NULL;
BLECharacteristic* pNPKCharacteristic = NULL;
BLECharacteristic* pBatteryCharacteristic = NULL;

bool deviceConnected = false;
bool oldDeviceConnected = false;

// Sensor data
float temperature = 0;
float humidity = 0;
int soilMoisture = 0;
float phValue = 0;
int npkValue = 0;
int batteryLevel = 100;

// Update interval
unsigned long lastUpdate = 0;
const long updateInterval = 5000; // 5 seconds

// Callback for device connection
class MyServerCallbacks: public BLEServerCallbacks {
    void onConnect(BLEServer* pServer) {
      deviceConnected = true;
      Serial.println("Device connected");
    };

    void onDisconnect(BLEServer* pServer) {
      deviceConnected = false;
      Serial.println("Device disconnected");
    }
};

// Callback for characteristic writes
class MyCallbacks: public BLECharacteristicCallbacks {
    void onWrite(BLECharacteristic *pCharacteristic) {
      std::string rxValue = pCharacteristic->getValue();
      if (rxValue.length() > 0) {
        Serial.println("Received command: " + String(rxValue.c_str()));
        // Handle commands here
      }
    }
};

void setup() {
  Serial.begin(115200);
  Serial.println("Starting ESP32 BLE Sensor...");

  // Initialize sensors
  dht.begin();
  pinMode(SOIL_MOISTURE_PIN, INPUT);
  pinMode(PH_PIN, INPUT);
  pinMode(NPK_PIN, INPUT);

  // Create BLE device
  BLEDevice::init("ESP32-AgriSensor");
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  // Create BLE service
  pService = pServer->createService(SERVICE_UUID);

  // Create characteristics
  pTemperatureCharacteristic = pService->createCharacteristic(
                      TEMPERATURE_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pTemperatureCharacteristic->addDescriptor(new BLE2902());

  pHumidityCharacteristic = pService->createCharacteristic(
                      HUMIDITY_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pHumidityCharacteristic->addDescriptor(new BLE2902());

  pSoilMoistureCharacteristic = pService->createCharacteristic(
                      SOIL_MOISTURE_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pSoilMoistureCharacteristic->addDescriptor(new BLE2902());

  pPHCharacteristic = pService->createCharacteristic(
                      PH_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pPHCharacteristic->addDescriptor(new BLE2902());

  pNPKCharacteristic = pService->createCharacteristic(
                      NPK_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pNPKCharacteristic->addDescriptor(new BLE2902());

  pBatteryCharacteristic = pService->createCharacteristic(
                      BATTERY_UUID,
                      BLECharacteristic::PROPERTY_READ |
                      BLECharacteristic::PROPERTY_NOTIFY
                    );
  pBatteryCharacteristic->addDescriptor(new BLE2902());

  // Start service
  pService->start();

  // Start advertising
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(false);
  pAdvertising->setMinPreferred(0x0);
  BLEDevice::startAdvertising();
  
  Serial.println("BLE Advertising started");
  Serial.println("Waiting for Flutter app to connect...");
}

void loop() {
  // Handle BLE connection
  if (!deviceConnected && oldDeviceConnected) {
    delay(500);
    pServer->startAdvertising();
    Serial.println("Start advertising");
    oldDeviceConnected = deviceConnected;
  }
  
  if (deviceConnected && !oldDeviceConnected) {
    oldDeviceConnected = deviceConnected;
  }

  // Update sensor data every 5 seconds
  if (millis() - lastUpdate >= updateInterval) {
    readSensors();
    updateBLEData();
    lastUpdate = millis();
  }
}

void readSensors() {
  // Read DHT22
  temperature = dht.readTemperature();
  humidity = dht.readHumidity();
  
  // Read soil moisture (0-4095, higher = drier)
  soilMoisture = analogRead(SOIL_MOISTURE_PIN);
  
  // Read pH sensor (0-4095, needs calibration)
  int phRaw = analogRead(PH_PIN);
  phValue = map(phRaw, 0, 4095, 0, 14); // Basic mapping, needs calibration
  
  // Read NPK sensor (0-4095, needs calibration)
  npkValue = analogRead(NPK_PIN);
  
  // Simulate battery level (replace with actual battery monitoring)
  batteryLevel = random(80, 100);
  
  // Print sensor data
  Serial.println("=== Sensor Readings ===");
  Serial.println("Temperature: " + String(temperature) + "°C");
  Serial.println("Humidity: " + String(humidity) + "%");
  Serial.println("Soil Moisture: " + String(soilMoisture));
  Serial.println("pH: " + String(phValue));
  Serial.println("NPK: " + String(npkValue));
  Serial.println("Battery: " + String(batteryLevel) + "%");
  Serial.println("======================");
}

void updateBLEData() {
  if (deviceConnected) {
    // Update temperature
    if (!isnan(temperature)) {
      String tempData = createSensorData("temperature", temperature, "°C");
      pTemperatureCharacteristic->setValue(tempData.c_str());
      pTemperatureCharacteristic->notify();
    }
    
    // Update humidity
    if (!isnan(humidity)) {
      String humData = createSensorData("humidity", humidity, "%");
      pHumidityCharacteristic->setValue(humData.c_str());
      pHumidityCharacteristic->notify();
    }
    
    // Update soil moisture
    String soilData = createSensorData("soil_moisture", soilMoisture, "raw");
    pSoilMoistureCharacteristic->setValue(soilData.c_str());
    pSoilMoistureCharacteristic->notify();
    
    // Update pH
    String phData = createSensorData("ph", phValue, "pH");
    pPHCharacteristic->setValue(phData.c_str());
    pPHCharacteristic->notify();
    
    // Update NPK
    String npkData = createSensorData("npk", npkValue, "raw");
    pNPKCharacteristic->setValue(npkData.c_str());
    pNPKCharacteristic->notify();
    
    // Update battery
    String batteryData = createSensorData("battery", batteryLevel, "%");
    pBatteryCharacteristic->setValue(batteryData.c_str());
    pBatteryCharacteristic->notify();
  }
}

String createSensorData(String type, float value, String unit) {
  // Create JSON-like data structure
  String data = "{";
  data += "\"type\":\"" + type + "\",";
  data += "\"value\":" + String(value) + ",";
  data += "\"unit\":\"" + unit + "\",";
  data += "\"timestamp\":\"" + String(millis()) + "\"";
  data += "}";
  return data;
}

/*
 * Calibration Functions (uncomment and modify as needed)
 */

// Calibrate pH sensor
float calibratePH(int rawValue) {
  // Replace with your calibration values
  // pH 4.0 = low voltage, pH 9.0 = high voltage
  float voltage = (rawValue / 4095.0) * 3.3;
  float ph = 7.0 - ((voltage - 1.65) * 2.5); // Basic calibration
  return constrain(ph, 0, 14);
}

// Calibrate soil moisture sensor
int calibrateSoilMoisture(int rawValue) {
  // Convert raw ADC value to percentage
  // Higher ADC value = drier soil
  int percentage = map(rawValue, 4095, 0, 0, 100);
  return constrain(percentage, 0, 100);
}

// Calibrate NPK sensor
float calibrateNPK(int rawValue) {
  // Replace with your NPK sensor calibration
  float voltage = (rawValue / 4095.0) * 3.3;
  // Add your specific NPK calibration formula here
  return voltage;
} 