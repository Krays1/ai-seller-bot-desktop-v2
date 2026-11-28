// Bruce CYD Multi-Radio Enclosure — shared parameters
// Units: millimetres
// Print: PETG preferred (NRF24 PA heat); PLA OK for prototype
// Clearance: bump clearance_xy for PETG (~0.5)

/* [Case outer] */
// Overall outer width (X)
case_w = 125;
// Overall outer height of front face (Z) — Freenove 86 + switch row
case_h = 118;
// Overall depth (Y) — modules behind display (GPS+PN532 mid, radios rear)
case_d = 85;

wall = 2.4;
floor_t = 2.2;
lid_t = 2.4;
bezel_t = 3.0;

// Fit allowance around modules (PLA ~0.4, PETG ~0.5)
clearance = 0.45;

/* [Fasteners] */
m3_d = 3.2;
m3_head_d = 6.2;
m3_insert_d = 4.0;      // heat-set insert OD (optional)
m3_boss_d = 8.0;
corner_inset = 6.0;

use_heatset_inserts = false;
use_pocket_lips = true;
lip_overhang = 0.6;
lip_t = 1.0;

/* [Freenove ESP32-S3 2.8"] */
freenove_w = 50.0;
freenove_h = 86.0;
freenove_t = 9.0;           // board + LCD stack allowance
freenove_hole_dx = 42.0;    // mounting hole spacing
freenove_hole_dz = 78.0;
freenove_hole_d = 3.2;
// LCD outer / active (portrait)
lcd_outer_w = 50.0;
lcd_outer_h = 69.2;
lcd_aa_w = 43.2;
lcd_aa_h = 57.6;
// USB-C on bottom edge of Freenove (approx)
usb_w = 9.5;
usb_h = 4.0;
usb_inset_from_board_bottom = 2.0;

/* [SS-12F15 panel switches] */
switch_count = 5;
switch_labels = ["CC1101", "NRF24", "NFC", "GPS", "IR"];
switch_body_w = 12.0;
switch_body_h = 6.0;
switch_mount_span = 15.0;   // M2 hole centre distance
switch_mount_d = 2.2;
switch_pitch = 22.0;        // centre-to-centre along row
switch_row_z = 10.0;        // centre height from case bottom (inside bezel coords)
switch_recess = 1.2;        // flange seat depth

/* [5-way nav] */
nav_w = 25.0;
nav_h = 41.0;
nav_t = 12.0;
nav_actuator_d = 14.0;

/* [Radio / module pockets — nominal footprints] */
cc1101_w = 40.0;
cc1101_d = 16.0;
cc1101_h = 12.0;

nrf24_w = 42.0;
nrf24_d = 16.0;
nrf24_h = 14.0;

pn532_w = 43.0;
pn532_d = 41.0;
pn532_h = 5.5;

gps_w = 25.0;
gps_d = 35.0;
gps_h = 8.0;

gps_ant_w = 25.0;
gps_ant_d = 25.0;
gps_ant_h = 8.0;

ir_w = 20.0;
ir_d = 15.0;
ir_h = 10.0;

/* [Antennas] */
sma_hole_d = 6.5;
sma_nut_clear_d = 10.0;
nfc_window_w = 38.0;
nfc_window_h = 36.0;
ir_window_w = 18.0;
ir_window_h = 10.0;

/* [Wire raceways] */
raceway_w = 5.0;
raceway_h = 3.5;
ziptie_d = 3.0;

/* [Derived helpers — do not edit casually] */
inner_w = case_w - 2 * wall;
inner_d = case_d - wall - bezel_t;   // bezel eats front
inner_h = case_h - floor_t - lid_t;

function pocket_size(nominal) = nominal + 2 * clearance;

module rounded_cube(size, r = 1.5, center = false) {
    x = size[0]; y = size[1]; z = size[2];
    translate(center ? [-x / 2, -y / 2, -z / 2] : [0, 0, 0])
        minkowski() {
            cube([max(0.01, x - 2 * r), max(0.01, y - 2 * r), max(0.01, z - 2 * r)]);
            translate([r, r, r]) sphere(r = r, $fn = 24);
        }
}

module countersink_m3(h = 10) {
    cylinder(d = m3_d, h = h, $fn = 24);
    translate([0, 0, h - 2.2])
        cylinder(d1 = m3_d, d2 = m3_head_d, h = 2.2, $fn = 24);
}
