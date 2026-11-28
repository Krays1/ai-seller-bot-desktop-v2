# Bruce CYD Multi-Radio Wiring

Power-gate each module with an **SS-12F15** on **VCC**. Leave data lines paralleled on the shared bus. Only one conflicting device should be ON at a time.

Freenove ESP32-S3 2.8" pin numbers can differ slightly from classic ESP32 CYD-2432S028. Confirm with your board silkscreen / Bruce `brucePins.conf` if a module is not detected. The table below is the **stock Bruce CYD-class** shared-bus pattern this enclosure is built around.

## Switch panel (front bezel)

| Label  | Switches VCC of | Leave OFF when using        |
|--------|-----------------|-----------------------------|
| CC1101 | CC1101 module   | NRF24, NFC (shared CS/I2C)  |
| NRF24  | NRF24+PA+LNA    | CC1101, NFC                 |
| NFC    | PN532           | CC1101, NRF24               |
| GPS    | GY-NEO6MV2      | (no bus conflict; optional) |
| IR     | IR TX + IR RX   | (shared rail for both)      |

**SS-12F15 wiring (per switch)**

- Common (centre pin) → module `VCC`
- One throw → case `3V3` rail
- Other throw → open (OFF)
- All module `GND` → common ground (never switch ground)

NRF24+PA+LNA peaks ~115 mA on TX. Feed the 3V3 rail from a regulator that can supply that — do not rely on a weak ESP 3V3 pin alone.

## Shared SPI (CC1101 / NRF24)

Typical Bruce CYD mapping (classic ESP32 CYD; remap if your Freenove differs):

| Signal     | GPIO | Modules        |
|------------|------|----------------|
| SCK        | 18   | CC1101, NRF24  |
| MISO       | 19   | CC1101, NRF24  |
| MOSI       | 23   | CC1101, NRF24  |
| CS / CSN   | 27   | shared         |
| GDO0 / CE  | 22   | shared         |

Wire both radios to the same pins. **Power only one** via its front switch.

In Bruce: RF → Config → select CC1101 or NRF24 after enabling that module’s switch.

## PN532 (NFC)

Often I2C on the same pins used as radio CS/GDO0 on CYD builds:

| Signal | GPIO |
|--------|------|
| SDA    | 27   |
| SCL    | 22   |

Set PN532 mode jumpers to **I2C**. Power NFC only when CC1101 and NRF24 are OFF.

## GPS (GY-NEO6MV2)

| Signal | Notes                          |
|--------|--------------------------------|
| VCC    | via GPS switch → 3V3 (or 5V if your breakout expects it — check board) |
| GND    | common                         |
| TX     | → ESP RX (UART)                |
| RX     | → ESP TX (UART)                |

Default baud 9600. Ceramic antenna sits in the lid well (sky view).

## IR TX / RX

| Module | Notes                                      |
|--------|--------------------------------------------|
| IR TX  | GPIO out (Bruce IR TX pin for your board)  |
| IR RX  | GPIO in (TSOP / 38 kHz receiver)           |
| VCC    | both on the single **IR** switch rail      |

Front bezel has IR windows; base also has side IR ports near the pockets.

## 5-way navigation

Passive switches. Tie `COM` to GND; UP/DWN/LFT/RHT/MID (and optional SET/RST) to GPIOs with internal pull-ups. **No power switch.**

## Screen / Freenove

Always powered via USB-C (bottom) or the board’s BAT connector. No front switch.

## Antenna / RF notes

- CC1101 SMA → left side hole  
- NRF24 RP-SMA → right side hole  
- Keep jumper wires short on SPI  
- Do not paint / foil near the PN532 coil or the right-wall NFC window  

## Safe bring-up order

1. Assemble Freenove only; flash Bruce; confirm display/touch.  
2. Add nav (optional).  
3. Wire one radio + its switch; test. Power OFF.  
4. Wire second radio in parallel; never power both.  
5. Add NFC; never with a radio powered.  
6. Add GPS and IR last.
