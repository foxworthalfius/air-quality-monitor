/*
 * Air-quality monitor — M5StickS3 + Unit ENV-Pro (BME688) + Unit CO2L (SCD41),
 * both sensors behind a 1-to-3 HUB unit (passive splitter).
 *
 * Hardware facts this firmware depends on (all verified against M5Stack's own
 * documentation — see ../README.md):
 *
 *  1. The StickS3's Grove 5 V rail is OFF by default. M5.Power.setExtOutput(true)
 *     must run BEFORE either sensor is probed, or nothing answers on the bus and
 *     it looks exactly like a miswire.
 *  2. Grove I2C on the StickS3 is SDA = GPIO 9, SCL = GPIO 10. GPIO 47/48 are the
 *     board's INTERNAL bus (BMI270, ES8311, LCD) — never wire the Grove port to them.
 *  3. The BME688 address depends on SDO. M5's text says 0x77; their schematic ties
 *     SDO to GND, which is 0x76. So probe both rather than trusting either.
 *  4. The SCD41 self-heats. Its reported temperature is its die temperature; set the
 *     offset from a measured value or it reads several degrees high.
 *
 * This sketch reports RAW gas resistance. A calibrated IAQ / CO2-equivalent / breath-VOC
 * index requires Bosch's BSEC2 library, which has its own licence acceptance and a
 * multi-week stabilisation period. See ../README.md before assuming IAQ numbers.
 */

#include <M5Unified.h>
#include <Wire.h>
#include <SensirionI2CScd4x.h>
#include <bme68xLibrary.h>

namespace cfg {
  // Measure this against a reference thermometer; do not guess. See README "Calibration".
  constexpr float    SCD41_TEMP_OFFSET_C = 4.0f;
  // ASC assumes the sensor periodically sees fresh outdoor air (~400 ppm). If this
  // unit lives in a room that is never ventilated, set false and recalibrate by hand.
  constexpr bool     SCD41_ASC_ENABLED   = true;
  constexpr uint32_t SAMPLE_MS           = 5000;
  constexpr uint8_t  BME_HEATER_TEMP_C   = 300;
  constexpr uint16_t BME_HEATER_MS       = 100;
}

SensirionI2CScd4x scd4x;
Bme68x            bme;

static bool     scdOk = false, bmeOk = false;
static uint8_t  bmeAddr = 0;

static uint16_t co2 = 0;
static float    scdTemp = NAN, scdRh = NAN;
static float    bmeTemp = NAN, bmeRh = NAN, bmePres = NAN, gasRes = NAN;

static uint32_t lastSample = 0;

// ---------------------------------------------------------------- helpers

static void i2cScan() {
  Serial.println(F("[i2c] scanning external Grove bus..."));
  for (uint8_t a = 1; a < 127; ++a) {
    Wire.beginTransmission(a);
    if (Wire.endTransmission() == 0) {
      Serial.printf("[i2c]   found 0x%02X\n", a);
      if (a == 0x76 || a == 0x77) bmeAddr = a;
    }
  }
  if (!bmeAddr) Serial.println(F("[i2c]   no BME688 at 0x76/0x77"));
}

static bool initScd41() {
  scd4x.begin(Wire);
  uint16_t err = scd4x.stopPeriodicMeasurement();   // clear any previous state
  if (err) { Serial.printf("[scd41] stopPeriodicMeasurement: %u\n", err); return false; }
  delay(500);

  err = scd4x.setTemperatureOffset(cfg::SCD41_TEMP_OFFSET_C);
  if (err) Serial.printf("[scd41] setTemperatureOffset: %u\n", err);

  err = scd4x.setAutomaticSelfCalibration(cfg::SCD41_ASC_ENABLED ? 1 : 0);
  if (err) Serial.printf("[scd41] setAutomaticSelfCalibration: %u\n", err);

  err = scd4x.startPeriodicMeasurement();
  if (err) { Serial.printf("[scd41] startPeriodicMeasurement: %u\n", err); return false; }

  Serial.printf("[scd41] ok, temperature offset %.1f C, ASC %s\n",
                cfg::SCD41_TEMP_OFFSET_C, cfg::SCD41_ASC_ENABLED ? "on" : "off");
  return true;
}

static bool initBme() {
  if (!bmeAddr) return false;
  bme.begin(bmeAddr, Wire);
  if (bme.checkStatus() != 0) { Serial.printf("[bme688] init failed at 0x%02X\n", bmeAddr); return false; }
  bme.setTPH();
  bme.setHeaterProf(cfg::BME_HEATER_TEMP_C, cfg::BME_HEATER_MS);
  bme.setOpMode(BME68X_FORCED_MODE);
  Serial.printf("[bme688] ok at 0x%02X\n", bmeAddr);
  return true;
}

static void readScd41() {
  bool ready = false;
  if (scd4x.getDataReadyFlag(ready) != 0 || !ready) return;
  uint16_t c = 0; float t = 0, rh = 0;
  if (scd4x.readMeasurement(c, t, rh) == 0 && c != 0) {
    co2 = c; scdTemp = t; scdRh = rh;
  }
}

static void readBme() {
  uint32_t dur = bme.getMeasDur();
  bme.setOpMode(BME68X_FORCED_MODE);
  delayMicroseconds(dur ? dur : 5000);
  bme68xData d = bme.getSensorData();
  if ((d.status & BME68X_NEW_DATA_MSK) == 0) return;
  bmeTemp = d.temperature;
  bmePres = d.pressure;
  bmeRh   = d.humidity;
  gasRes  = d.gas_resistance;
}

static void drawScreen() {
  M5.Display.startWrite();
  M5.Display.fillScreen(TFT_BLACK);
  M5.Display.setTextColor(TFT_WHITE);
  M5.Display.setTextSize(1);
  M5.Display.setCursor(4, 4);
  M5.Display.printf("CO2  %4u ppm\n", co2);
  M5.Display.printf("T %.1f C  RH %.0f%%\n", bmeTemp, bmeRh);
  M5.Display.printf("P %.1f hPa\n", bmePres);
  M5.Display.printf("gas %.0f kOhm\n", gasRes / 1000.0f);
  M5.Display.setCursor(4, M5.Display.height() - 12);
  M5.Display.printf("scd %.1fC/%s %s", scdTemp,
                    scdOk ? "ok" : "--", bmeOk ? "bme ok" : "bme --");
  M5.Display.endWrite();
}

static void emitJson() {
  // One JSON object per line — easy to log, pipe or feed into Home Assistant.
  Serial.printf(
    "{\"co2_ppm\":%u,\"scd_temp_c\":%.2f,\"scd_rh_pct\":%.2f,"
    "\"bme_temp_c\":%.2f,\"bme_rh_pct\":%.2f,\"bme_press_hpa\":%.2f,"
    "\"gas_res_ohm\":%.0f,\"scd_ok\":%s,\"bme_ok\":%s}\n",
    co2, scdTemp, scdRh, bmeTemp, bmeRh, bmePres, gasRes,
    scdOk ? "true" : "false", bmeOk ? "true" : "false");
}

// ---------------------------------------------------------------- lifecycle

void setup() {
  auto c = M5.config();
  M5.begin(c);
  Serial.begin(115200);
  delay(200);

  // Must come before any sensor probe — the Grove rail is off by default.
  M5.Power.setExtOutput(true);
  delay(300);

  Wire.begin(9, 10, 100000);   // SDA = GPIO 9, SCL = GPIO 10
  Wire.setTimeOut(50);

  i2cScan();
  scdOk = initScd41();
  bmeOk = initBme();

  M5.Display.fillScreen(TFT_BLACK);
  lastSample = millis();
}

void loop() {
  M5.update();
  readScd41();

  if (millis() - lastSample >= cfg::SAMPLE_MS) {
    lastSample = millis();
    if (bmeOk) readBme();
    drawScreen();
    emitJson();
  }
  delay(50);
}
