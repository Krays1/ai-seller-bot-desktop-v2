# Bruce CYD Multi-Radio Enclosure

Parametric OpenSCAD “marble tray” case for a Freenove ESP32-S3 2.8" Bruce-style multi-radio build.

## Contents of the case

- Freenove ESP32-S3 2.8" display (main MCU + screen)
- CC1101 + SMA
- NRF24L01+PA+LNA + RP-SMA
- PN532 NFC V3
- IR TX + RX
- GY-NEO6MV2 GPS + ceramic antenna
- 5-way navigation module
- 5× SS-12F15 panel slide switches (front)

## Open / export

1. Install [OpenSCAD](https://openscad.org/)
2. Preview assembly: open `bruce_cyd_case.scad` (set Customizer **part** if desired)
3. Export printables (recommended): open and render (F6) then export STL:
   - `export_base.scad` → `exports/base.stl`
   - `export_front.scad` → `exports/front.stl`
   - `export_lid.scad` → `exports/lid.stl`

CLI example:

```
openscad -o exports/base.stl export_base.scad
openscad -o exports/front.stl export_front.scad
openscad -o exports/lid.stl export_lid.scad
```

Tweaks live in `modules/params.scad` (`clearance`, pocket sizes, case outer dims, SMA hole, switch pitch).

## Print notes

| Part  | Orientation                         | Material      |
|-------|-------------------------------------|---------------|
| base  | Floor on bed                        | PETG preferred |
| front | Outer face down (clean screen edge) | PETG / PLA     |
| lid   | Outer face up                       | PETG / PLA     |

Suggested: 0.2 mm layers, 3 perimeters, 20–30% infill. Add supports only if pocket lips fail as bridges (`use_pocket_lips` can be set false in params).

Hardware: M3 screws (4) for lid/corners; M2 screws for SS-12F15 flanges.

## Wiring

See [docs/WIRING.md](docs/WIRING.md). Radios and NFC share pins — use the front VCC switches; never power CC1101 + NRF24 + NFC together.
