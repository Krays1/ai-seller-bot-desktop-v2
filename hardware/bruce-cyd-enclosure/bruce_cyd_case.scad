// Bruce CYD Multi-Radio Enclosure — main assembly
// ---------------------------------------------------------------------------
// Open in OpenSCAD, set Customizer "part":
//   base    → print flat on bed
//   front   → print outer-face down for clean screen edge
//   lid     → print outer-face up (or down for smoother top)
//   preview → assembled translucent view
//
// Export: File → Export → Export as STL into exports/
// ---------------------------------------------------------------------------

// Default part when this file is opened directly.
// export_base/front/lid.scad assign `part` first (first assignment wins).
part = "preview"; // [base, front, lid, preview]

include <modules/params.scad>
use <modules/pockets.scad>
use <modules/front_bezel.scad>
use <modules/lid.scad>

module assembled_preview() {
    color("SteelBlue", 0.85)
        base_tray();

    color("DimGray", 0.9)
        translate([0, 0.05, 0])
            rotate([90, 0, 0])
                // bezel local Y = case height → rotate to stand on front
                // After rotate X: bezel Y→Z, bezel Z→-Y
                // Place so outer face points -Y (toward user at Y=0)
                translate([0, 0, -bezel_t])
                    front_bezel();

    color("SlateGray", 0.8)
        translate([0, 0, case_h - lid_t])
            lid();

    // Ghost modules for fit check
    color("Orange", 0.35) {
        translate([wall, bezel_t, floor_t]) {
            translate(cc1101_pos())
                cube([cc1101_w, cc1101_d, cc1101_h]);
            translate(nrf24_pos())
                cube([nrf24_w, nrf24_d, nrf24_h]);
            translate(pn532_pos())
                cube([pn532_w, pn532_d, pn532_h]);
            translate(gps_pos())
                cube([gps_w, gps_d, gps_h]);
            translate(ir_tx_pos())
                cube([ir_w, ir_d, ir_h]);
            translate(ir_rx_pos())
                cube([ir_w, ir_d, ir_h]);
        }
        // Freenove ghost
        fx = wall + freenove_pos()[0] + clearance;
        fy = bezel_t + 0.8;
        fz = floor_t + (case_h - lid_t - floor_t - freenove_h) / 2 + clearance;
        translate([fx, fy, fz])
            cube([freenove_w, freenove_t, freenove_h]);
    }
}

if (part == "base") {
    base_tray();
} else if (part == "front") {
    // Print orientation: outer face down
    translate([0, 0, bezel_t])
        rotate([180, 0, 0])
            front_bezel();
} else if (part == "lid") {
    lid();
} else {
    assembled_preview();
}
