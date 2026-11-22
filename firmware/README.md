# Firmware

Arduino/PlatformIO sketch for the monitor: M5StickS3 + Unit ENV-Pro (BME688) +
Unit CO2L (SCD41) on a 1-to-3 HUB.

**Status: written against M5Stack's and the sensor vendors' documented APIs, but not
compiled or run on hardware here** — this machine has no ESP32 toolchain and no
StickS3. Treat the first flash as a bring-up, not a deployment.

## Build

PlatformIO (recommended — it pins the toolchain and the libraries):

```bash
cd firmware
pio run                 # compile
pio run -t upload       # flash over USB-C
pio device monitor -b 115200
```

Arduino IDE alternative: add the M5Stack board package, select the StickS3, and
install `M5Unified`, `Sensirion I2C SCD4x` and `BME68x Sensor Library` from the
Library Manager. If the StickS3 is not listed, pick an ESP32-S3 board with 8 MB
flash and enable PSRAM.

## What it does

- Enables the Grove 5 V rail first (`M5.Power.setExtOutput(true)`) — without this the
  sensors are invisible and it looks like a wiring fault.
- Scans the external I2C bus and accepts the BME688 at **0x76 or 0x77**.
- SCD41 in periodic mode, temperature offset applied, ASC configurable.
- BME688 in forced mode with a 300 °C / 100 ms heater profile; raw gas resistance.
- Shows CO2 / temp / RH / pressure on the LCD, and emits one JSON object per line on
  serial for logging.

## Calibration — do this before trusting the temperature

The SCD41 measures its own die temperature, and the BME688's heater warms it too, so
both read high inside the enclosure. Expect a 2–5 °C bias out of the box.

1. Put a reference thermometer next to the assembled unit, in still air, away from
   sunlight and radiators. Leave both for 24 h at a steady temperature.
2. Compute `reference − measured` per sensor.
3. Put the SCD41 figure into `cfg::SCD41_TEMP_OFFSET_C` and re-flash.
4. For the BME688, subtract its offset at display/report time — the library has no
   offset register, so store the correction in your logger or in `drawScreen()`.

Recheck seasonally; the bias moves with ambient temperature.

## What this firmware does NOT give you

**IAQ and CO2-equivalent.** Those are BSEC2 virtual-sensor outputs, not raw readings.
BSEC2 needs Bosch's library, licence acceptance, a 4-day minimum burn-in and weeks to
stabilise — and a freshly printed enclosure outgasses VOCs onto the sensor, which
skews the baseline. Until then, `gas_res_ohm` is a *relative* trend, not an index.

The SCD41's CO2 is a real NDIR measurement and can be trusted on its own.

## CO2 baseline

ASC assumes the sensor periodically sees fresh air (~400 ppm). If the unit lives in a
sealed bedroom, ASC will drag the baseline toward whatever it usually sees. Either
ventilate daily or set `cfg::SCD41_ASC_ENABLED = false` and recalibrate manually
against outdoor air with `performForcedRecalibration(400)`.
