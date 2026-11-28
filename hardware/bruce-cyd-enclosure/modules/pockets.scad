// Pocket primitives + base tray for Bruce CYD enclosure
include <params.scad>

// --- primitives -----------------------------------------------------------

module pocket_cavity(w, d, h) {
    // Cutting tool only — retention lips are added separately
    pw = pocket_size(w);
    pd = pocket_size(d);
    ph = h + clearance;
    cube([pw, pd, ph + 0.2]);
}

module pocket_lips_at(w, d, h) {
    // Positive overhangs fused into pocket walls (bridge-friendly)
    if (use_pocket_lips) {
        pw = pocket_size(w);
        pd = pocket_size(d);
        ph = h + clearance;
        translate([clearance + 0.2, -0.3, ph - lip_t])
            cube([pw - 2 * clearance - 0.4, lip_overhang + 0.3, lip_t]);
        translate([clearance + 0.2, pd - lip_overhang, ph - lip_t])
            cube([pw - 2 * clearance - 0.4, lip_overhang + 0.3, lip_t]);
    }
}

module raceway(len, along_x = true) {
    if (along_x)
        cube([len, raceway_w, raceway_h]);
    else
        cube([raceway_w, len, raceway_h]);
}

module ziptie_anchor() {
    cylinder(d = ziptie_d, h = floor_t + 2, $fn = 16);
}

// Module pocket origin positions (inner tray coords: X from left inner wall,
// Y from front of tray floor area — just behind bezel plane)
// Tray usable floor: X = 0..inner_w, Y = 0..inner_d (after bezel)

// Inner floor layout (Y increases toward back wall).
// Front: IR left/right (beside Freenove foot).
// Mid: GPS left + PN532 right (side-by-side).
// Rear: CC1101 left + NRF24 right (SMA through side walls).

function freenove_pos() = [
    (inner_w - pocket_size(freenove_w)) / 2,
    0.5,
    0
];

function cc1101_pos() = [
    4,
    inner_d - pocket_size(cc1101_d) - 4,
    0
];

function nrf24_pos() = [
    inner_w - pocket_size(nrf24_w) - 4,
    inner_d - pocket_size(nrf24_d) - 4,
    0
];

function pn532_pos() = [
    inner_w - pocket_size(pn532_w) - 4,
    14,
    0
];

function gps_pos() = [
    4,
    14,
    0
];

function ir_tx_pos() = [
    4,
    2,
    0
];

function ir_rx_pos() = [
    inner_w - pocket_size(ir_w) - 4,
    2,
    0
];

// --- base tray ------------------------------------------------------------

module base_shell() {
    difference() {
        // outer body
        hull() {
            for (x = [wall, case_w - wall])
                for (y = [wall, case_d - wall])
                    translate([x, y, 0])
                        cylinder(r = wall, h = case_h - lid_t, $fn = 32);
        }

        // main cavity (open top, open for bezel recess at front)
        translate([wall, bezel_t, floor_t])
            cube([inner_w, case_d - bezel_t - wall, case_h]);

        // bezel rebate — front panel seats here
        translate([-0.1, -0.1, -0.1])
            cube([case_w + 0.2, bezel_t + 0.15, case_h - lid_t + 0.2]);

        // lid rebate
        translate([wall / 2, wall / 2, case_h - lid_t - 0.05])
            cube([case_w - wall, case_d - wall, lid_t + 1]);
    }
}

module base_corner_bosses() {
    positions = [
        [corner_inset, bezel_t + corner_inset],
        [case_w - corner_inset, bezel_t + corner_inset],
        [corner_inset, case_d - corner_inset],
        [case_w - corner_inset, case_d - corner_inset]
    ];
    for (p = positions) {
        translate([p[0], p[1], floor_t])
            difference() {
                cylinder(d = m3_boss_d, h = case_h - lid_t - floor_t - 0.5, $fn = 32);
                translate([0, 0, -0.1])
                    cylinder(
                        d = use_heatset_inserts ? m3_insert_d : m3_d,
                        h = case_h,
                        $fn = 24
                    );
            }
    }
}

module base_pockets_cut() {
    // Freenove stands against front — vertical slot parallel to bezel
    // Pocket cut as a tall recess so PCB sits behind screen window
    fx = freenove_pos()[0];
    translate([wall + fx, bezel_t + 0.8, floor_t + (case_h - lid_t - floor_t - freenove_h) / 2])
        cube([
            pocket_size(freenove_w),
            freenove_t + clearance,
            freenove_h + 2 * clearance
        ]);

    // Floor-mounted modules (marble pockets)
    translate([wall, bezel_t, floor_t]) {
        translate(cc1101_pos())
            pocket_cavity(cc1101_w, cc1101_d, cc1101_h);
        translate(nrf24_pos())
            pocket_cavity(nrf24_w, nrf24_d, nrf24_h);
        translate(pn532_pos())
            pocket_cavity(pn532_w, pn532_d, pn532_h);
        translate(gps_pos())
            pocket_cavity(gps_w, gps_d, gps_h);
        translate(ir_tx_pos())
            pocket_cavity(ir_w, ir_d, ir_h);
        translate(ir_rx_pos())
            pocket_cavity(ir_w, ir_d, ir_h);

        // wire raceways linking pockets toward Freenove / centre channel
        translate([cc1101_pos()[0] + pocket_size(cc1101_w) / 2 - raceway_w / 2,
                   12, 0])
            raceway(cc1101_pos()[1] - 10, along_x = false);

        translate([nrf24_pos()[0] + pocket_size(nrf24_w) / 2 - raceway_w / 2,
                   12, 0])
            raceway(nrf24_pos()[1] - 10, along_x = false);

        translate([8, 14, 0])
            raceway(inner_w - 16, along_x = true);

        translate([pn532_pos()[0] + pocket_size(pn532_w) / 2 - raceway_w / 2,
                   gps_pos()[1] + pocket_size(gps_d), 0])
            raceway(pn532_pos()[1] - gps_pos()[1] - pocket_size(gps_d) + 2, along_x = false);
    }
}

module sma_side_holes() {
    // Align to CC1101 / NRF24 pocket centres on left / right walls
    cc = cc1101_pos();
    nr = nrf24_pos();
    z_sma = floor_t + cc1101_h / 2 + 2;

    // Left wall — CC1101 SMA
    translate([-0.1, bezel_t + cc[1] + pocket_size(cc1101_d) / 2, z_sma])
        rotate([0, 90, 0])
            cylinder(d = sma_hole_d, h = wall + 0.3, $fn = 32);

    // Right wall — NRF24 RP-SMA
    translate([case_w - wall - 0.1, bezel_t + nr[1] + pocket_size(nrf24_d) / 2, z_sma])
        rotate([0, 90, 0])
            cylinder(d = sma_hole_d, h = wall + 0.3, $fn = 32);
}

module nfc_side_window() {
    // Access window on right wall next to PN532 (tap cards from the side)
    pn = pn532_pos();
    translate([
        case_w - wall - 0.1,
        bezel_t + pn[1] + (pocket_size(pn532_d) - nfc_window_h) / 2,
        floor_t + 2
    ])
        cube([wall + 0.3, nfc_window_h, nfc_window_w]);
}

module ir_front_windows() {
    // IR ports through bezel plane area of base front rebate (cut in bezel too)
    // Extra side IR ports near front corners of base side walls
    z_ir = floor_t + ir_h / 2 + 1;
    translate([-0.1, bezel_t + ir_tx_pos()[1] + pocket_size(ir_d) / 2, z_ir])
        rotate([0, 90, 0])
            cylinder(d = 8, h = wall + 0.3, $fn = 24);
    translate([case_w - wall - 0.1, bezel_t + ir_rx_pos()[1] + pocket_size(ir_d) / 2, z_ir])
        rotate([0, 90, 0])
            cylinder(d = 8, h = wall + 0.3, $fn = 24);
}

module base_ziptie_holes() {
    translate([wall, bezel_t, 0]) {
        for (p = [
            [inner_w / 2, 16],
            [cc1101_pos()[0] + 8, cc1101_pos()[1] - 4],
            [nrf24_pos()[0] + 8, nrf24_pos()[1] - 4]
        ]) {
            translate([p[0], p[1], -0.1])
                ziptie_anchor();
        }
    }
}

module freenove_standoffs() {
    // Posts rising from floor, behind Freenove board plane, with M3 holes
    fx = wall + freenove_pos()[0] + clearance;
    fy = bezel_t + 0.8 + freenove_t + clearance;
    fz0 = floor_t;
    board_z0 = floor_t + (case_h - lid_t - floor_t - freenove_h) / 2 + clearance;
    ox = (freenove_w - freenove_hole_dx) / 2;
    oz = (freenove_h - freenove_hole_dz) / 2;
    for (dx = [ox, ox + freenove_hole_dx])
        for (dz = [oz, oz + freenove_hole_dz]) {
            hz = board_z0 + dz;
            translate([fx + dx, fy, fz0])
                difference() {
                    // column from floor up to hole centre + boss
                    hull() {
                        cylinder(d = 7, h = 1, $fn = 24);
                        translate([0, 0, max(1, hz - fz0)])
                            rotate([90, 0, 0])
                                cylinder(d = 7, h = 3.5, $fn = 24);
                    }
                    translate([0, 0.1, hz - fz0])
                        rotate([90, 0, 0])
                            cylinder(d = freenove_hole_d, h = 5, $fn = 20);
                }
        }
}

module base_pocket_lips() {
    translate([wall, bezel_t, floor_t]) {
        translate(cc1101_pos()) pocket_lips_at(cc1101_w, cc1101_d, cc1101_h);
        translate(nrf24_pos())  pocket_lips_at(nrf24_w, nrf24_d, nrf24_h);
        translate(pn532_pos())  pocket_lips_at(pn532_w, pn532_d, pn532_h);
        translate(gps_pos())    pocket_lips_at(gps_w, gps_d, gps_h);
        translate(ir_tx_pos())  pocket_lips_at(ir_w, ir_d, ir_h);
        translate(ir_rx_pos())  pocket_lips_at(ir_w, ir_d, ir_h);
    }
}

module base_tray() {
    difference() {
        union() {
            base_shell();
            base_corner_bosses();
            freenove_standoffs();
        }
        base_pockets_cut();
        sma_side_holes();
        nfc_side_window();
        ir_front_windows();
        base_ziptie_holes();

        // USB-C access on bottom (case Z=0 edge) centered under Freenove
        translate([
            case_w / 2 - usb_w / 2,
            bezel_t + 0.5,
            -0.1
        ])
            cube([usb_w + 1, freenove_t + 4, floor_t + usb_h + 2]);
    }
    base_pocket_lips();
}
