# Bruce ESP32-C5-tft Compatible Pin Map

Target firmware: **Bruce `esp32-c5-tft`**  
Source: [boards/ESP32-C5-tft/connections.md](https://github.com/BruceDevices/firmware/blob/main/boards/ESP32-C5-tft/connections.md)

MCU: **ESP32-C5-WROOM-1** (soldered). All logic **3.3 V**.

## Shared buses

| Bus | SCK | MISO | MOSI | Notes |
|-----|:---:|:----:|:----:|-------|
| SPI | GPIO6 | GPIO2 | GPIO7 | TFT, Touch, SD, CC1101, NRF24 |

## Device pins

| Device | CS / control | Other | Notes |
|--------|--------------|-------|-------|
| TFT ILI9341 | CS **23** | DC **24**, BL **25**, RST = C5 EN/RST | Always powered |
| Touch XPT2046 | CS **1** | shares SPI | |
| microSD (on TFT) | CS **10** | shares SPI | optional |
| CC1101 | CS **9** | GDO0 **8** | VCC switched; shared with NRF24 |
| NRF24 | CSN **9** | CE **8** | VCC switched; shared with CC1101 |
| GPS UART | — | RX **4**, TX **5** | VCC switched |
| PN532 I2C | — | SDA **4**, SCL **5** | VCC switched; same pins as GPS |
| IR TX | — | GPIO **3** | on 3V3_IR |
| IR RX | — | GPIO **26** | on 3V3_IR |
| Nav (recommended) | UP **0**, MID **28**, DWN **27** | LFT/RHT/SET/RST = NC | GPIO1 reserved for Touch CS |
| Status LED | — | GPIO **27** optional | Omit LED (or remap) if DWN uses 27 |

## Power-mutex rule

CC1101 / NRF24 share **CS9 + CE/GDO0 (GPIO8)**. PN532 I2C and GPS UART share **GPIO4/5**. Use SS-12F15 **VCC switches** so only one conflicting device is powered.

## Touch vs nav (GPIO1)

Bruce 3-button “Next” is GPIO1, but this board uses **GPIO1 = Touch CS**. Carrier recommendation: wire nav **UP→0, MID→28, DWN→27** (or leave DWN open); keep **T_CS on GPIO1**.

## USB

ESP32-C5 native USB: **GPIO13 = D−**, **GPIO14 = D+** → USB-C (no CH340 required).
