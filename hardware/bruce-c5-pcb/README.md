# Bruce ESP32-C5 Carrier PCB

Plug-in carrier for a Bruce-style multi-radio handheld: **ESP32-C5-WROOM-1** soldered, **2.8" ILI9341 V1.2** + radios/sensors on **female 2.54 mm sockets** (modules keep male headers and plug straight on).

## Directory

| Path | Purpose |
|------|---------|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | System blocks, board size, power rules |
| [docs/PINMAP.md](docs/PINMAP.md) | Bruce `esp32-c5-tft` GPIO map |
| [docs/SCHEMATIC.md](docs/SCHEMATIC.md) | Exact female-socket pin tables per module |
| [bom/BOM.csv](bom/BOM.csv) | PCBWay / JLCPCB-oriented BOM |
| [mechanical/board_outline.scad](mechanical/board_outline.scad) | 100×130 mm placement preview |
| [kicad/bruce_c5_carrier.kicad_pro](kicad/bruce_c5_carrier.kicad_pro) | KiCad 9 project |
| [kicad/PLACEMENT.md](kicad/PLACEMENT.md) | Footprint XY guide for sockets |

## Female sockets on carrier (male modules plug in)

| Ref | Female footprint | Module |
|-----|------------------|--------|
| J_TFT | 1×14 | 2.8" ILI9341 V1.2 red (+touch) |
| J_CC1101 | 1×8 | CC1101 SMA |
| J_NRF24 | 2×4 | NRF24L01+PA+LNA |
| J_PN532 | 1×4 | PN532 NFC V3 (I2C) |
| J_GPS | 1×4 | GY-NEO6MV2 |
| J_IRTX / J_IRRX | 1×3 each | IR TX + RX |
| J_NAV | 1×8 | 5-way nav |
| SW1–SW5 | SS-12F15 panel | VCC rails (CC1101/NRF24/NFC/GPS/IR) |

Pin-by-pin nets: [docs/SCHEMATIC.md](docs/SCHEMATIC.md).

## PCBWay next steps

1. Open `kicad/bruce_c5_carrier.kicad_pro` in **KiCad 9**.
2. Place footprints from `kicad/PLACEMENT.md` + `bom/BOM.csv`; assign nets from `docs/SCHEMATIC.md`.
3. Route (4-layer: Sig / GND / 3V3 / Sig). Keepout under C5 antenna.
4. Export Gerber + drill + BOM (+ CPL if SMT).
5. Order: 100×130 mm, 1.6 mm, ENIG, 4-layer.
6. Flash **Bruce-esp32-c5-tft.bin**; only one of CC1101 / NRF24 / NFC powered at a time.
7. Redesign 3D case around `mechanical/board_outline.scad`.

**Status:** design **scaffold** (docs + outline + BOM) — **not** Gerber/order-ready until schematic symbols are placed and the board is routed.

## Defaults locked

- MCU: ESP32-C5-WROOM-1 soldered  
- Firmware pins: Bruce ESP32-C5-tft  
- No Freenove CYD  
- Antennas / RF toward **top** of board  
- Board: **100 × 130 mm**  
- Nav: UP→0, MID→28, DWN→27 (GPIO1 = Touch CS)
