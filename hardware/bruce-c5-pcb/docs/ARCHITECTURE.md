# Bruce C5 Carrier PCB — Architecture

Custom carrier for **ESP32-C5-WROOM-1** as the brain, with a standard **2.8" ILI9341 SPI TFT V1.2** (red PCB, 50×86 mm) as the main display. Every peripheral uses a **female 2.54 mm socket** so modules with male headers plug straight on. Designed to flash **Bruce `esp32-c5-tft`** with minimal pin remapping.

## Goals

- One PCB houses MCU + power + **female 2.54 mm sockets** for every peripheral
- Modules keep their **male pin headers** and **plug straight onto** the carrier (no Dupont rats-nest)
- **Antennas along the top edge** (SMA for CC1101 + NRF24; C5 PCB-antenna keepout)
- **SS-12F15** on left edge gate **VCC per module** (Bruce shared CS / I2C)
- Freenove CYD **not used** — red **2.8" ILI9341 V1.2** plugs into 14-pin female
- PCBWay-orderable (4-layer preferred); new 3D case follows `mechanical/board_outline.scad`

## Block diagram

```text
 USB-C 5V ──► 3V3 LDO (1A) ──► 3V3_MAIN
                                  │
                    ┌─────────────┼──────────────────────┐
                    │             │                      │
                 ESP32-C5      TFT always-on        SS-12F15 ×5
                 WROOM-1       (VCC+LED)            │
                                                    ├─► 3V3_CC1101  → CC1101 header → SMA top
                                                    ├─► 3V3_NRF24   → NRF24 header  → SMA top
                                                    ├─► 3V3_NFC     → PN532 header
                                                    ├─► 3V3_GPS     → NEO-6M header
                                                    └─► 3V3_IR      → IR TX + RX headers

 Shared SPI: SCK6 / MOSI7 / MISO2
   ├─ TFT CS23, DC24, BL25, Touch CS1, SD CS10
   └─ CC1101 + NRF24 CS9 + CE/GDO0 8  (power-mutex via switches)

 UART/I2C pins 4/5: GPS UART XOR PN532 I2C (power-mutex via switches)

 IR: TX GPIO3, RX GPIO26
 Nav: UP→GPIO0, MID→GPIO28, DWN→GPIO27 (GPIO1 reserved for Touch CS)
```

## Board outline (locked for case redesign)

| Item | Value |
|------|--------|
| Board size | **100 × 130 mm** |
| Top edge | SMA CC1101 (left), SMA NRF24 (right), C5 antenna keepout centre-top |
| Centre-top | ESP32-C5-WROOM-1 (antenna toward top) |
| Mid | Female sockets (CC1101, NRF24, PN532, GPS, IR) |
| Left edge | 5× SS-12F15 panel switches |
| Bottom | TFT 1×14 female + USB-C + BOOT/EN buttons |
| Thickness | 1.6 mm FR4, HASL or ENIG |
| Layers | **4-layer preferred** (Sig / GND / 3V3 / Sig) for RF ground |

## Firmware target

Flash **Bruce-esp32-c5-tft** (or build `ESP32-C5-tft` board). Pin map matches [Bruce `boards/ESP32-C5-tft/connections.md`](https://github.com/BruceDevices/firmware/blob/main/boards/ESP32-C5-tft/connections.md).

## Power rules (same as old enclosure)

| Switch label | Rail | Leave OFF when |
|--------------|------|----------------|
| CC1101 | 3V3_CC1101 | NRF24 or NFC on |
| NRF24 | 3V3_NRF24 | CC1101 or NFC on |
| NFC | 3V3_NFC | either radio on |
| GPS | 3V3_GPS | (optional; shares UART pins with I2C) |
| IR | 3V3_IR | — |

NRF24+PA needs bulk capacitance (≥100 µF) on its switched rail and a stiff 3V3 source (LDO ≥1 A).

## Out of scope on this PCB

- NESDR / USB host (C5 has no USB-OTG)
- GSM SIM board
- ESP32-P4
- Freenove all-in-one CYD
