-------------------------------------------------
-- USE DEFAULT DB
-------------------------------------------------
USE mysql;

-------------------------------------------------
-- DROP & CREATE DATABASE
-------------------------------------------------
DROP DATABASE IF EXISTS iot_streaming;
CREATE DATABASE iot_streaming;
USE iot_streaming;

-------------------------------------------------
-- DEVICES TABLE
-------------------------------------------------
CREATE TABLE devices (
    device_id INT AUTO_INCREMENT PRIMARY KEY,
    device_name VARCHAR(100),
    device_type VARCHAR(50),
    status VARCHAR(20),
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-------------------------------------------------
-- SENSORS TABLE
-------------------------------------------------
CREATE TABLE sensors (
    sensor_id INT AUTO_INCREMENT PRIMARY KEY,
    sensor_name VARCHAR(100),
    sensor_type VARCHAR(50),     -- Temperature, Humidity, Pressure
    unit VARCHAR(20),            -- °C, %, ppm
    location VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-------------------------------------------------
-- SENSOR READINGS (REAL-TIME STREAMING DATA)
-------------------------------------------------
CREATE TABLE sensor_readings (
    reading_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    device_id INT,
    sensor_id INT,
    reading_value DECIMAL(10,2),
    reading_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (device_id) REFERENCES devices(device_id),
    FOREIGN KEY (sensor_id) REFERENCES sensors(sensor_id)
);

-------------------------------------------------
-- ALERTS TABLE (OPTIONAL BUT REALISTIC)
-------------------------------------------------
CREATE TABLE alerts (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    sensor_id INT,
    device_id INT,
    alert_message VARCHAR(255),
    alert_level VARCHAR(20),     -- LOW, MEDIUM, HIGH
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sensor_id) REFERENCES sensors(sensor_id),
    FOREIGN KEY (device_id) REFERENCES devices(device_id)
);

-------------------------------------------------
-- INSERT SAMPLE DATA
-------------------------------------------------

-- 1️⃣ Devices
INSERT INTO devices (device_name, device_type, status)
VALUES
('ESP32-Node-01', 'Microcontroller', 'ACTIVE'),
('RaspberryPi-Edge-01', 'Edge Device', 'ACTIVE');

-- 2️⃣ Sensors
INSERT INTO sensors (sensor_name, sensor_type, unit, location)
VALUES
('Temp Sensor A', 'Temperature', '°C', 'Factory Floor'),
('Humidity Sensor B', 'Humidity', '%', 'Warehouse'),
('Gas Sensor C', 'Gas', 'ppm', 'Chemical Lab');

-- 3️⃣ Sensor Readings (Real-Time Streaming Data)
INSERT INTO sensor_readings (device_id, sensor_id, reading_value)
VALUES
(1, 1, 36.5),
(1, 1, 37.2),
(2, 2, 65.4),
(2, 2, 67.1),
(1, 3, 410.8);

-- 4️⃣ Alerts
INSERT INTO alerts (sensor_id, device_id, alert_message, alert_level)
VALUES
(1, 1, 'Temperature exceeded safe limit', 'HIGH'),
(3, 1, 'Gas concentration rising', 'MEDIUM');

-------------------------------------------------
-- VERIFY DATA
-------------------------------------------------
SELECT * FROM devices;
SELECT * FROM sensors;
SELECT * FROM sensor_readings;
SELECT * FROM alerts;

-------------------------------------------------
-- READ OPERATIONS (IoT ANALYTICS)
-------------------------------------------------

-- 🔹 Equivalent of: SELECT * FROM reviews
SELECT * FROM sensor_readings;

-- 🔹 Latest Real-Time Sensor Data
SELECT *
FROM sensor_readings
ORDER BY reading_time DESC
LIMIT 5;

-- 🔹 Sensor Readings with Metadata
SELECT
    d.device_name,
    s.sensor_name,
    s.sensor_type,
    sr.reading_value,
    s.unit,
    sr.reading_time
FROM sensor_readings sr
JOIN sensors s ON sr.sensor_id = s.sensor_id
JOIN devices d ON sr.device_id = d.device_id;

-- 🔹 High Temperature Alerts (Real-Time Monitoring)
SELECT *
FROM sensor_readings sr
JOIN sensors s ON sr.sensor_id = s.sensor_id
WHERE s.sensor_type = 'Temperature'
  AND sr.reading_value > 35;

-------------------------------------------------
-- UPDATE OPERATIONS
-------------------------------------------------

-- Update device status
UPDATE devices
SET status = 'INACTIVE'
WHERE device_id = 2;

-- Correct a sensor reading
UPDATE sensor_readings
SET reading_value = 36.8
WHERE reading_id = 1;

-------------------------------------------------
-- DELETE OPERATIONS
-------------------------------------------------

-- Delete faulty sensor reading
DELETE FROM sensor_readings
WHERE reading_id = 5;

-- Delete resolved alert
DELETE FROM alerts
WHERE alert_id = 2;
