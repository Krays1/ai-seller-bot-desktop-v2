# Bruce C5 carrier — flat case

Two-piece flat case (base tray + top plate) for the 100 × 130 mm carrier in [../bruce-c5-pcb](../bruce-c5-pcb/README.md). No hinge.

**Outer size:** 105.8 × 135.8 × 28.0 mm.

## Files

| File | Print orientation |
|------|-------------------|
| `exports/base.stl` | Floor on bed |
| `exports/lid.stl` | Outer face down |
| `exports/plate.stl` | Both parts on one bed |
| `build_case.py` | Regenerate: `pip install manifold3d trimesh numpy` then `python build_case.py` |

## Layout

- **Top plate** (y up toward antenna edge): 2.8" ILI9341 window, CardKB window below it, 9 mm 5-way nav hole between them.
- **Top wall (antennas):** two 6.8 mm SMA holes (CC1101 left, NRF24 right), two 5 mm IR TX/RX windows. C5 PCB antenna sits behind plain plastic.
- **Left wall:** five 12 × 6 mm slots for the SS-12F15 switches (CC1101, NRF24, NFC, GPS, IR — bottom to top).
- **Bottom wall:** USB-C slot, BOOT and EN pinholes (3 mm).
- **PCB:** sits on four 4 mm posts at its M3 holes.

## Assembly

1. The PCB rests on the base posts. Four M3 screws (~M3×32) go up from under the base, through the posts and PCB, into the lid tubes; they hold the case shut and clamp the PCB. Heads sit in countersinks.
2. TFT: M2.5 into the four lid standoffs; connect to J_TFT with a 14-way cable.
3. CardKB: board face up against the plate, key deck through the window, pegs in its mount holes (add double-sided tape). Connect with the Grove cable (I2C GPIO4/5 — shared with PN532/GPS, power only one).

## Things to check against your parts

Positions are taken from `PLACEMENT.md` and the schematic notes, which are still a scaffold. All are variables at the top of `build_case.py`:

- SMA / IR / switch / USB / pinhole positions (PCB x/y).
- `MODULE_CLEAR` (18 mm) — lower it if your modules are shorter.
- Nav module is 25 × 41 mm and does not fit under the plate with the keyboard, so only a 9 mm stick hole is cut. Align `NAV_X/NAV_Y` with where the stick actually lands.
- TFT mount holes use the same 78.5 × 42 mm spacing as the CYD notes — verify on your V1.2 board.
