
# Standalone Zigbee Thermostat for Heated Water Dish

TL;DR: An ESPHome-based Zigbee thermostat that automatically controls up to four outlets based on ambient temperature without relying on Home Assistant being online, intended to control outdoor heated water dishes for my chickens.

<p align="center">
  <a href="images/bucket-waterer.webp"><img src="images/bucket-waterer.webp" width="48%" alt="Chickens gathered around the regular bucket waterer"></a>
  <a href="images/flock.webp"><img src="images/flock.webp" width="48%" alt="Chickens drinking from the heated water dish in the run"></a>
  <br>
  <em>Chickens suffering the indignity of illiquid water in their regular waterer vs happy chickens drinking liquid water from their heated dish.</em>
 </p>

## Background

I live in a place that experiences mild winters. Used to be that I worked from home and could just bring my chickens warm liquid water in the mornings and replenish it later in the day if needed, but that's no longer the case. Last winter I got them some cheap heated water dishes (Amazon [B0FKMJJ2VB](https://link.amazon/B05LcxhxC)) which lack any thermostatic control. They get the job done but often it's unnecessary to heat the water all day.

An automation in Home Assistant using a temperature sensor and smart outlet is the obvious solution but building automations that are robust against real-world conditions involves a ton of trial-and-error. Have you ever had a power outage and when Home Assistant comes back, Zigbee2MQTT doesn't work without a subsequent restart? I have. 

With my Christmas staycation this year I decided to whip something up that works autonomously using _parts I already had on hand._ 

(An even more robust solution could be made with different choices, such as a hardwired sensor and relays, but this solution doesn't require soldering, breadboards, or messing with mains wiring)

## The Recipe

- ESP32-C6 development board with 8 MB flash.
- Zigbee temperature sensor supporting periodic temperature reports through direct binding.
- One to four Zigbee outlets supporting standard On/Off commands.

The firmware runs the ESP32-C6 as a Zigbee device/router that exposes standard Zigbee properties. Once joined to the Zigbee network and bound to the sensor and outlets, communication _should_ survive the Zigbee Coordinator going offline — assuming you have a _stable_ Zigbee mesh network. If you frequently have Zigbee devices becoming unavailable/non-responsive you should get that sorted before depending on three Zigbee devices being able to keep in communication with each other.

In theory, being a standard Zigbee device, it should work with any smart home platform that supports Zigbee and allows for creating Zigbee bindings and adjusting reporting settings. Home Assistant w/ Zigbee2MQTT is what I run and have tested, no special device handling was added to either.

<p align="center">
  <a href="images/zigbee-mesh.webp"><img src="images/zigbee-mesh.webp" width="580" alt="Zigbee2MQTT network map showing the controller, both dual outlets and the outdoor temperature sensor linked through a coop light"></a>
  <br>
  <em>What a decent Zigbee mesh should look like for this application. </em>
</p>

### Validated devices

| Device | Model |
|---|---|
| Controller | DORHEA 30-pin ESP32-C6 development board (Amazon [B0DKF4NQHC](https://link.amazon/B0iw7tHTj)) |
| Temperature sensor | Xiaomi LYWSD03MMC running [ZigbeeTLc](https://github.com/pvvx/ZigbeeTLc) firmware |
| Outlet | ThirdReality Smart Dual Plug ZP1 aka 3RDP01072Z (Amazon [B0FCFQHJ6H](https://link.amazon/B09ngYBMy)) |

<p align="center">
  <a href="images/board-and-case.webp"><img src="images/board-and-case.webp" width="32%" alt="ESP32-C6 board and case"></a>
  <a href="images/temperature-sensor.webp"><img src="images/temperature-sensor.webp" width="32%" alt="LYWSD03MMC temperature sensor mounted outside the coop, reading 34.9 °F"></a>
  <a href="images/dual-plug.webp"><img src="images/dual-plug.webp" width="32%" alt="ThirdReality Smart Dual Plug ZP1 with one receptacle in use"></a>
  <br>
  <em>My collection of parts.</em>
</p>

Literally any ESP32-**C6** board should do but note the GPIO expectations below. If you need to buy one, the Waveshare ESP32-C6-GEEK (Amazon [B0GTLN5WDC](https://link.amazon/B0htZnmck)) would be great for this application, tho it lacks an RGB LED and this firmware as-written wouldn't do anything with the LCD screen. Whatever you use, be sure it's an ESP32-**C6**; the C3, S2/S3, and original ESP32 do not support Zigbee.

Any Zigbee sensor and outlet(s) should work. I purchased my LYWSD03MMCs years ago and they've been rock solid for me as BLE devices but this is my first time converting one to Zigbee and it's my understanding that has become more complicated to do with newer hardware revisions. If I were buying new I'd look to SONOFF, the SNZB-02LD (Amazon [B0FCG8N5NC](https://link.amazon/B05I28jgC)) looks appealing to me for this purpose and I've had good experiences with other Zigbee sensors and outlets from them. 

### Optional 3D-printed case

This case fits the 30-pin DORHEA board listed above, without GPIO headers. If you use a different board, check the PCB dimensions (roughly 52.4 × 28.2 mm) and the USB port and LED positions before printing.

<p align="center">
  <a href="enclosure/ESP32-C6-Thermostat-V3-Preview.png"><img src="enclosure/ESP32-C6-Thermostat-V3-Preview.png" width="620" alt="V3 case with the lid fitted on the left and the open base showing the board clips, mounting tab and cable-tie shelf on the right"></a>
</p>

The [3MF file](enclosure/ESP32-C6-Thermostat-V3-Print.3mf) includes the standard base with a cable-tie shelf and a snap-on lid that leaves both USB ports accessible. Select your printer and filament in the slicer. For PLA, start with 0.20 mm layers, three walls and no supports.

Follow the [illustrated assembly guide](enclosure/ESP32-C6-Thermostat-V3-Guide.pdf) to fit the board and secure the cable. Mount the case with one screw, USB ports down, in a dry, sheltered spot. Remove the lid to reach the BOOT button.

The [enclosure folder](enclosure/) also includes individual STLs, a compact base without the shelf, lids that expose just one USB port and the [OpenSCAD source](enclosure/Source/ESP32-C6-Thermostat-V3.scad).

## Setup

[Zigbee2MQTT](https://www.zigbee2mqtt.io/) is tested. [ZHA](https://www.home-assistant.io/integrations/zha/) should also work but has not been tested.

### 1. Install firmware

Choose one method. Both install the thermostat as a Zigbee router. Connect the ESP32-C6 to your computer with a USB data cable.

#### Option A — Install the compiled binary with ESPHome Web

Use this for an ESP32-C6 with 8 MB flash, an RGB LED on GPIO8 and a BOOT button on GPIO9. No local ESPHome installation is required.

1. Download [zigbee-thermostat.bin](zigbee-thermostat.bin) or extract it from the ZIP.
2. Open [ESPHome Web](https://web.esphome.io/) in desktop Chrome or Edge. Select **Connect**, choose the board’s serial port and confirm.
3. Select **Install**. Skip **Prepare for first use**.
4. Select **Choose File**, open `zigbee-thermostat.bin` and select **Install**. Wait for flashing to finish before disconnecting the board.

#### Option B — Build from YAML with ESPHome Device Builder

Use this method to change the GPIO assignments or initial settings before flashing, or if you prefer to build from source.

1. Create a device in ESPHome Device Builder. Open **Edit** and replace the entire configuration with the contents of [zigbee-thermostat.yaml](zigbee-thermostat.yaml).
2. Check `led_pin` and `reset_pin` under `substitutions` against your board. Leave outlet timers at zero unless the outlets support timed shutoff.
3. Save and **Validate** the configuration. Select **Install**, choose the USB option for the computer connected to the board and select its serial port. Wait for the build and upload to finish.

The v0.1.8 binary was built with ESPHome 2026.12.2 and ESP-IDF 5.5.2. The YAML pins the [zigbee_esphome](https://github.com/luar123/zigbee_esphome) component.

### 2. Join the Zigbee network

1. In Zigbee2MQTT, select **Permit join**.
2. Power on or restart the controller. Wait for Zigbee2MQTT to complete the device interview.
3. Pair any sensors or outlets that have not already joined the same network using the manufacturer’s instructions.
4. Confirm the controller, sensor and outlets appear under **Devices**, then disable **Permit join**.

### 3. Bind the temperature sensor

In Zigbee2MQTT, open the temperature sensor's **Bind** tab. Bind its temperature measurement endpoint to controller endpoint **9**, using `msTemperatureMeasurement`.

On the sensor's **Reporting** tab, configure `msTemperatureMeasurement` / `measuredValue`, for example:

| Minimum interval | Maximum interval | Minimum change |
|---:|---:|---:|
| 10 seconds | 30 seconds | 10 (0.1 °C) |

When making changes you may need to wake the sensor by removing and re-inserting the battery. Make sure it reports even when temperature is unchanged.

### 4. Bind the outlets

On the controller's **Bind** tab, bind each required source endpoint to the desired outlet's relay endpoint using `genOnOff`. Leave unused channels unbound.

| Channel | Controller source endpoint | Auto-off setting endpoint |
|---|---:|---:|
| Outlet 1 | 1 | 5 |
| Outlet 2 | 2 | 6 |
| Outlet 3 | 3 | 7 |
| Outlet 4 | 4 | 8 |

Select the destination endpoint corresponding to the physical receptacle you want to control.

For optional relay feedback, bind the outlet's relay endpoint back to its corresponding controller source endpoint using `genOnOff`. Enable reporting of `onOff` on the outlet with a maximum interval of 300 seconds.

## Settings

Settings can be adjusted in Zigbee2MQTT or Home Assistant and are retained across restarts. Saved settings take precedence over the defaults below after an upgrade.

| Setting | Default | Range | Purpose |
|---| --- |---|---|
| Target Temperature | 3 °C | 0–8 °C | Temperature target |
| Temperature Hysteresis | 1 °C | 0.5–3 °C | Difference above and below target |
| Outlet 1–4 | 0 min (disabled) | 0–109 min | Optional outlet auto-off timers |
| Sensor Warning | 2 min | 1–60 min | Warn when temperature reports are overdue |
| Sensor Timeout | 30 min | 2–1440 min | Stop heating when temperature reports cease |
| LED Brightness | 12% | 0–100% | Status LED brightness |

The default target of 3 °C with 1 °C hysteresis turns heating on at 2 °C and off at 4 °C. Adjust for actual conditions. The upper threshold must not exceed 10 °C, and Sensor Warning must be shorter than Sensor Timeout.

An outlet auto-off timer allows a compatible outlet to switch itself off if communication with the controller is lost. The controller renews the timer while heating is needed, capped by the remaining sensor timeout. Set it to zero for ordinary On/Off control. Verify timed shutoff support before enabling it.

Heating Active reports automatically. Do not add a binding or reporting configuration for endpoint 15.

<p align="center">
  <a href="images/home-assistant.webp"><img src="images/home-assistant.webp" width="455" alt="Home Assistant showing Heating Active on at −3.5 °C, a 2 °C target and 60-minute timers on outlets 1 and 2"></a>
  <br>
  <em>My Home Assistant settings. At −3.5 °C, the controller is requesting heat.</em>
</p>

## Status LED

| LED behavior | Meaning |
|---|---|
| Flashing blue | Zigbee not connected |
| Solid blue | Waiting for a valid temperature reading |
| Solid green | Heating idle |
| Solid orange | Heating requested |
| Brief cyan flash | Temperature reading received |
| Yellow alternating with normal color | Temperature reports overdue |
| Purple alternating with normal color | Reported outlet state disagrees with heating demand |
| Flashing red | Invalid temperature or sensor timeout |
| Flashing white | Zigbee network reset pending |
| Alternating blue and white | Identify active |

LED brightness is adjustable from 0% (off) to 100%. Depending on the LED, distinguishing Red from Orange may be difficult below 10%. Identify temporarily uses 100% brightness, then restores the configured level. 

## Verify operation

- Confirm the controller receives temperature reports in its USB serial log.
- Adjust the target to test both ON and OFF thresholds. Verify the physical outlets switch as expected. Heating Active indicates heat demand, not confirmed heater operation.
- Test sensor loss and, if enabled, automatic outlet shutoff.
- Verify operation with Home Assistant and the coordinator offline before relying on standalone control.

## Reset the controller and join another Zigbee network

1. If moving to another network, disable **Permit join** on the old network and enable it on the new one.
2. With the controller running, hold **BOOT** (GPIO9) for at least 5 seconds, then release it. The controller stops requesting heat and flashes white if the LED is enabled. Verify that each outlet turns off.
3. Leave the controller powered. It resets its Zigbee connection 6 seconds after the long press registers. Wait for the new coordinator to complete the device interview.
4. Pair the sensor and outlets to the new network if needed, then disable **Permit join**. Repeat setup steps 3 and 4 to restore the bindings and verify operation.

To rejoin the same network, enable **Permit join** on that network and follow steps 2-4 above.

## Use of AI

This project was developed with assistance from ChatGPT for firmware development, troubleshooting, and documentation. Hardware testing and validation were performed by the author.
