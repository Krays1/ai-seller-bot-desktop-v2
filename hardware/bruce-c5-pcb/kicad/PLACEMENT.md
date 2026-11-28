# KiCad 9 — what to place next

Open `bruce_c5_carrier.kicad_pro`. Edge.Cuts and M3 holes are already on the PCB.

Add **female** pin-socket footprints (Connector_PinSocket_2.54mm) + Espressif module + switches:

| Ref | Footprint | Approx XY (mm, origin BL) |
|-----|-----------|---------------------------|
| U1 | ESP32-C5-WROOM-1 | 41, 95 (antenna toward Y=130) |
| J_TFT | PinSocket_1x14_P2.54mm | 33, 8 |
| J_CC1101 | PinSocket_1x08_P2.54mm | 8, 75 |
| J_NRF24 | PinSocket_2x04_P2.54mm | 78, 72 |
| J_PN532 | PinSocket_1x04_P2.54mm | 8, 52 |
| J_GPS | PinSocket_1x04_P2.54mm | 78, 52 |
| J_IRTX | PinSocket_1x03_P2.54mm | 8, 38 |
| J_IRRX | PinSocket_1x03_P2.54mm | 22, 38 |
| J_NAV | PinSocket_1x08_P2.54mm | 40, 25 |
| SW1–SW5 | custom SS-12F15 panel | X≈0–6, Y=40..96 step 14 |
| J_USB | USB_C_Receptacle | 45.5, 0 |

Assign nets from `../docs/SCHEMATIC.md` and `../docs/PINMAP.md`.
