# Schematic & Female Socket Pin Tables

All modules ship with **male 2.54 mm headers**. The carrier provides matching **female sockets** so each part plugs straight on. Verify silkscreen on your exact modules before soldering sockets (clone boards sometimes reverse a row).

Power nets:
- `3V3_MAIN` — always on (C5, TFT VCC/LED)
- `3V3_CC1101`, `3V3_NRF24`, `3V3_NFC`, `3V3_GPS`, `3V3_IR` — each via SS-12F15

---

## 1. TFT — 2.8" SPI 240×320 V1.2 red ILI9341 (+ touch)

| Item | Spec |
|------|------|
| Module size | 50 × 86 mm |
| Pitch | 2.54 mm single row |
| Carrier socket | **1×14 female** (Conn_01x14_Female) |
| Orientation | Pin 1 = VCC toward board edge marked `TFT1` |

| Pin # | Module label | Net → C5 / power |
|------:|--------------|------------------|
| 1 | VCC | `3V3_MAIN` |
| 2 | GND | `GND` |
| 3 | CS | `GPIO23` (TFT_CS) |
| 4 | RESET | `EN` (shared chip reset; 0Ω option to GPIO if remapped) |
| 5 | DC/RS | `GPIO24` (TFT_DC) |
| 6 | SDI (MOSI) | `GPIO7` (SPI MOSI) |
| 7 | SCK | `GPIO6` (SPI SCK) |
| 8 | LED | `GPIO25` (TFT_BL) via 2N7002 or direct 3V3 |
| 9 | SDO (MISO) | `GPIO2` (SPI MISO) |
| 10 | T_CLK | `GPIO6` (SPI SCK) |
| 11 | T_CS | `GPIO1` (TOUCH_CS) |
| 12 | T_DIN | `GPIO7` (SPI MOSI) |
| 13 | T_DO | `GPIO2` (SPI MISO) |
| 14 | T_IRQ | NC or spare (optional) |

On-module SD (if used): wire SD_CS → `GPIO10` on a separate 4-pin optional header or jumper pads.

---

## 2. CC1101 SMA module — 8-pin 2.54 mm

**Primary footprint (common SMA / “blue board” single-row):** pin 1 = VCC.

| Pin # | Module label | Net |
|------:|--------------|-----|
| 1 | VCC | `3V3_CC1101` (switched) |
| 2 | GND | `GND` |
| 3 | MOSI | `GPIO7` |
| 4 | CLK / SCK | `GPIO6` |
| 5 | MISO | `GPIO2` |
| 6 | GDO2 | NC (pad only) |
| 7 | GDO0 | `GPIO8` |
| 8 | CSN | `GPIO9` |

Carrier socket: **1×8 female**. Place at top-left so module SMA faces **top board edge** (or use board-edge SMA + short pigtail).

> Variant note: Ebyte E07-style **2×4** uses different order (1 GND, 2 VCC, 3 GDO0, 4 CSN, 5 SCK, 6 MOSI, 7 MISO, 8 GDO2). Silk-check your board; omit solder-bridge jumpers if you stock the E07 variant.

---

## 3. NRF24L01+PA+LNA — 2×4 2.54 mm

Standard long-range module (SMA opposite header). Viewed from top, header at board edge:

| Pin # | Label | Net |
|------:|-------|-----|
| 1 | GND | `GND` |
| 2 | VCC | `3V3_NRF24` (switched) + **100 µF** local |
| 3 | CE | `GPIO8` (shared with CC1101 GDO0) |
| 4 | CSN | `GPIO9` (shared with CC1101 CSN) |
| 5 | SCK | `GPIO6` |
| 6 | MOSI | `GPIO7` |
| 7 | MISO | `GPIO2` |
| 8 | IRQ | NC (optional) |

Carrier socket: **2×4 female** (Conn_02x04_Female). Place top-right; SMA toward top edge.

---

## 4. PN532 NFC V3 — I2C 4-pin (+ optional SPI)

Bruce C5-tft uses **I2C** on GPIO4/5. Set module DIP: **I2C = S1 ON, S2 OFF**.

### Primary: I2C / HSU header (4-pin 2.54 mm)

| Pin # | Label (front silk) | Net |
|------:|--------------------|-----|
| 1 | GND | `GND` |
| 2 | VCC | `3V3_NFC` (switched) |
| 3 | SDA (TXD in HSU) | `GPIO4` |
| 4 | SCL (RXD in HSU) | `GPIO5` |

Carrier socket: **1×4 female**.

### Optional: SPI header (8-pin) — leave unpopulated unless remapping firmware

| Pin # | Label | Net (if used) |
|------:|-------|---------------|
| 1 | SCK | GPIO6 |
| 2 | MISO | GPIO2 |
| 3 | MOSI | GPIO7 |
| 4 | SS | spare CS |
| 5 | VCC | 3V3_NFC |
| 6 | GND | GND |
| 7 | IRQ | NC |
| 8 | RSTO | NC |

---

## 5. GY-NEO6MV2 GPS — 4-pin 2.54 mm

| Pin # | Label | Net |
|------:|-------|-----|
| 1 | VCC | `3V3_GPS` (switched) — *some clones want 5 V; check silk / AMS1117 on module* |
| 2 | GND | `GND` |
| 3 | TX | → C5 `GPIO4` (GPS_RX) |
| 4 | RX | → C5 `GPIO5` (GPS_TX) |

Carrier socket: **1×4 female**. Ceramic antenna sits off-board or in lid well; keep clear of metal.

> Pin order on cheap clones is sometimes VCC-RX-TX-GND. Prefer **silkscreen labels** over pin numbers when stuffing.

---

## 6. IR TX + IR RX — 3-pin each (HX-53 / HX-M121 style)

### IR TX (HX-53 / KY-005 style)

| Pin # | Label | Net |
|------:|-------|-----|
| 1 | DAT / S | `GPIO3` (IR TX) |
| 2 | VCC | `3V3_IR` or `5V` (module often 5 V; use 5V net if required) |
| 3 | GND | `GND` |

### IR RX (HX-M121 / KY-022 style)

| Pin # | Label | Net |
|------:|-------|-----|
| 1 | DAT / OUT / S | `GPIO26` (IR RX) |
| 2 | VCC | same IR rail |
| 3 | GND | `GND` |

Carrier sockets: **2× (1×3 female)**. Silk order varies (`- + S` vs `S + -`); use 3-pin keyed silk matching your kit.

---

## 7. 5-way navigation — 8-pin 2.54 mm (25×41 mm module)

| Pin # | Label | Net (locked recommendation) |
|------:|-------|-----------------------------|
| 1 | COM | `GND` (active-low; MCU internal pull-ups) |
| 2 | UP | `GPIO0` |
| 3 | DWN | `GPIO27` (or NC if status LED kept on 27) |
| 4 | LFT | NC (pad only) |
| 5 | RHT | NC (pad only) |
| 6 | MID | `GPIO28` |
| 7 | SET | NC |
| 8 | RST | NC |

> **GPIO1 is Touch CS** — do not wire nav MID/Next to GPIO1. See `PINMAP.md`.

Carrier socket: **1×8 female**.

---

## 8. SS-12F15 switches ×5 (board left edge)

Panel-mount footprints, body cutout **12×6 mm**, M2 holes **15 mm** apart.

| SW | Silk | Common → | Throw A | Throw B |
|----|------|----------|---------|---------|
| SW1 | CC1101 | module `3V3_CC1101` | `3V3_MAIN` | open (OFF) |
| SW2 | NRF24 | `3V3_NRF24` | `3V3_MAIN` | open |
| SW3 | NFC | `3V3_NFC` | `3V3_MAIN` | open |
| SW4 | GPS | `3V3_GPS` | `3V3_MAIN` | open |
| SW5 | IR | `3V3_IR` | `3V3_MAIN` (or 5V) | open |

---

## Power section (on-carrier)

| Ref | Part | Function |
|-----|------|----------|
| U1 | ESP32-C5-WROOM-1 | MCU |
| U2 | AP2112K-3.3 or AMS1117-3.3 (≥1 A) | USB 5V → 3V3_MAIN |
| J_USB | USB-C 16P | 5V + D+/D− to GPIO14/13 |
| C_bulk | 100 µF + 10 µF | at LDO out; **100 µF at NRF24 socket** |
| R_EN | 10k pull-up EN to 3V3 | BOOT button to GND on GPIO0 |

## Top-edge antennas

| Port | Type | Connects to |
|------|------|-------------|
| J_SMA1 | SMA edge / through-hole | CC1101 antenna (or module SMA sticks up) |
| J_SMA2 | SMA edge / through-hole | NRF24 antenna |
| — | Keepout | C5 PCB antenna (module top, no copper/ground pour) |
