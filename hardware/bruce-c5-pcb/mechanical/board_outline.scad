// Bruce C5 carrier — mechanical outline & socket placement (mm)
// Open in OpenSCAD for case redesign reference. Origin = bottom-left of PCB.

board_w = 100;
board_h = 130;
board_t = 1.6;
m3 = 3.2;
corner = 3.5;

module pcb() {
    difference() {
        square([board_w, board_h]);
        for (x = [corner, board_w - corner])
            for (y = [corner, board_h - corner])
                translate([x, y]) circle(d = m3, $fn = 24);
    }
}

module hdr_1x(n, pitch = 2.54) {
    for (i = [0 : n - 1])
        translate([i * pitch, 0]) square([1.0, 1.0], center = true);
}

module hdr_2x4(pitch = 2.54) {
    for (r = [0, 1])
        for (c = [0 : 3])
            translate([c * pitch, r * pitch]) square([1.0, 1.0], center = true);
}

module placement_preview() {
    color("ForestGreen") linear_extrude(board_t) pcb();

    // Top: antenna zone
    color("Gold", 0.4)
        translate([5, board_h - 12, board_t])
            cube([board_w - 10, 10, 0.2]);

    // ESP32-C5-WROOM-1 ~18x27.5, antenna toward top
    color("DimGray")
        translate([board_w / 2 - 9, board_h - 45, board_t])
            cube([18, 27.5, 3.3]);

    // CC1101 1x8 socket — top left
    color("Black")
        translate([8, board_h - 55, board_t])
            linear_extrude(2.5) hdr_1x(8);

    // NRF24 2x4 socket — top right
    color("Black")
        translate([board_w - 8 - 3 * 2.54, board_h - 58, board_t])
            linear_extrude(2.5) hdr_2x4();

    // PN532 1x4
    color("Black")
        translate([8, 70, board_t])
            linear_extrude(2.5) hdr_1x(4);

    // GPS 1x4
    color("Black")
        translate([board_w - 8 - 3 * 2.54, 70, board_t])
            linear_extrude(2.5) hdr_1x(4);

    // IR TX / RX 1x3
    color("Black") {
        translate([8, 50, board_t]) linear_extrude(2.5) hdr_1x(3);
        translate([25, 50, board_t]) linear_extrude(2.5) hdr_1x(3);
    }

    // Nav 1x8
    color("Black")
        translate([board_w / 2 - 3.5 * 2.54, 35, board_t])
            linear_extrude(2.5) hdr_1x(8);

    // TFT 1x14 along bottom (screen hangs off / stands above)
    color("Black")
        translate([board_w / 2 - 6.5 * 2.54, 8, board_t])
            linear_extrude(2.5) hdr_1x(14);

    // SS-12F15 row left edge (panel mount toward -X)
    color("Silver")
        for (i = [0 : 4])
            translate([-1, 40 + i * 14, board_t])
                cube([12, 6, 5]);

    // USB-C bottom centre
    color("Silver")
        translate([board_w / 2 - 4.5, -1, board_t])
            cube([9, 7, 3.2]);
}

placement_preview();
