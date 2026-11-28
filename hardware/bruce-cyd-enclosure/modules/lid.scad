// Lid: GPS antenna well, NRF24 vents, M3 fastener holes
include <params.scad>

function lid_gps_well_xy() = [
    // Above GPS pocket (left mid): wall + gps_pos + centering on 25 mm ant
    wall + 4 + (pocket_size(gps_w) - pocket_size(gps_ant_w)) / 2,
    bezel_t + 14 + (pocket_size(gps_d) - pocket_size(gps_ant_d)) / 2
];

module lid_vent_slots(cx, cy) {
    for (i = [-2 : 2])
        translate([cx + i * 4.5, cy, -0.1])
            hull() {
                translate([0, -6, 0]) cylinder(d = 2.2, h = lid_t + 0.3, $fn = 16);
                translate([0, 6, 0]) cylinder(d = 2.2, h = lid_t + 0.3, $fn = 16);
            }
}

module lid() {
    difference() {
        // lid plate with slight rim that seats in base rebate
        union() {
            hull() {
                for (x = [wall / 2 + 1.2, case_w - wall / 2 - 1.2])
                    for (y = [wall / 2 + 1.2, case_d - wall / 2 - 1.2])
                        translate([x, y, 0])
                            cylinder(r = 1.2, h = lid_t, $fn = 28);
            }
            // locating lip into rebate
            translate([wall / 2 + 0.3, wall / 2 + 0.3, -1.2])
                cube([case_w - wall - 0.6, case_d - wall - 0.6, 1.25]);
        }

        // GPS ceramic antenna well (open to sky) — recessed from outside
        gw = lid_gps_well_xy();
        translate([gw[0], gw[1], -0.15])
            cube([
                pocket_size(gps_ant_w),
                pocket_size(gps_ant_d),
                lid_t + 1.5
            ]);

        // Thin retaining lip around GPS well (leave 0.8 mm shelf)
        // (implemented by not cutting full size on inner lip — shelf via smaller outer)
        // Outer opening slightly smaller for retention:
        // reopen centre only already full cut; add note: print well open, tape/foam retain

        // Vents above NRF24 pocket (right-rear)
        lid_vent_slots(
            wall + (inner_w - pocket_size(nrf24_w) / 2 - 4),
            bezel_t + (inner_d - pocket_size(nrf24_d) / 2 - 6)
        );

        // Lighter vents above CC1101 (left-rear)
        lid_vent_slots(
            wall + 4 + pocket_size(cc1101_w) / 2,
            bezel_t + (inner_d - pocket_size(cc1101_d) / 2 - 6)
        );

        // M3 through holes at corners
        for (x = [corner_inset, case_w - corner_inset])
            for (y = [bezel_t + corner_inset, case_d - corner_inset])
                translate([x, y, -0.2])
                    countersink_m3(lid_t + 1.5);

        // Finger notch at front edge
        translate([case_w / 2, wall / 2, lid_t / 2])
            rotate([90, 0, 0])
                cylinder(d = 8, h = wall + 2, center = true, $fn = 28);
    }

    // GPS well rim label (embossed on outer top)
    gw2 = lid_gps_well_xy();
    translate([
        case_w / 2,
        gw2[1] - 4,
        lid_t - 0.55
    ])
        linear_extrude(height = 0.55)
            text("GPS", size = 3.2, halign = "center", valign = "center",
                 font = "Liberation Sans:style=Bold");
}
