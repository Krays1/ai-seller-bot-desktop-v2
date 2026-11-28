// Front bezel: screen window, SS-12F15 switches, nav, USB, IR windows
include <params.scad>

function bezel_screen_cx() = case_w / 2;
function bezel_screen_cy() = (case_h - lid_t) / 2 + 10;
function bezel_sw_y() = switch_row_z + 4;
function bezel_sw_start_x() = case_w / 2 - (switch_count - 1) * switch_pitch / 2;

module switch_cutout() {
    cube([switch_body_w, switch_body_h, bezel_t + 1], center = true);
    for (s = [-1, 1])
        translate([s * switch_mount_span / 2, 0, 0])
            cylinder(d = switch_mount_d, h = bezel_t + 1, center = true, $fn = 20);
    translate([0, 0, bezel_t / 2 - switch_recess / 2 + 0.01])
        cube([
            switch_mount_span + 6,
            switch_body_h + 3,
            switch_recess
        ], center = true);
}

module switch_label(txt) {
    linear_extrude(height = 0.6)
        text(txt, size = 2.6, halign = "center", valign = "center",
             font = "Liberation Sans:style=Bold");
}

module screen_window() {
    cube([lcd_outer_w + 1.0, lcd_outer_h + 1.0, bezel_t + 1], center = true);
}

module nav_cutout() {
    cube([
        pocket_size(nav_w),
        pocket_size(nav_h),
        bezel_t + 1
    ], center = true);
    translate([0, nav_h / 2 - 12, 0])
        cylinder(d = nav_actuator_d + 1, h = bezel_t + 1, center = true, $fn = 32);
}

module bezel_mount_holes() {
    for (x = [corner_inset, case_w - corner_inset])
        for (z = [corner_inset, case_h - lid_t - corner_inset])
            translate([x, z, 0])
                cylinder(d = m3_d, h = bezel_t + 1, center = true, $fn = 24);
}

module front_bezel() {
    // Local: X = case width, Y = case height, Z = panel thickness
    // Inner face at Z=0 (against base rebate); outer face at Z=bezel_t
    difference() {
        hull() {
            for (x = [1.5, case_w - 1.5])
                for (y = [1.5, case_h - lid_t - 1.5])
                    translate([x, y, 0])
                        cylinder(r = 1.5, h = bezel_t, $fn = 24);
        }

        translate([bezel_screen_cx(), bezel_screen_cy(), bezel_t / 2])
            screen_window();

        // Inner board clearance recess
        translate([
            bezel_screen_cx() - (freenove_w + 1) / 2,
            bezel_screen_cy() - (freenove_h + 1) / 2,
            -0.1
        ])
            cube([freenove_w + 1, freenove_h + 1, 1.2]);

        for (i = [0 : switch_count - 1]) {
            translate([
                bezel_sw_start_x() + i * switch_pitch,
                bezel_sw_y(),
                bezel_t / 2
            ])
                switch_cutout();
        }

        for (i = [0 : switch_count - 1]) {
            translate([
                bezel_sw_start_x() + i * switch_pitch,
                bezel_sw_y() + switch_body_h / 2 + 4.5,
                bezel_t - 0.55
            ])
                switch_label(switch_labels[i]);
        }

        translate([
            case_w - pocket_size(nav_w) / 2 - 10,
            bezel_sw_y() + 28,
            bezel_t / 2
        ])
            nav_cutout();

        translate([case_w / 2, usb_h / 2 + 1.5, bezel_t / 2])
            cube([usb_w + 1.5, usb_h + 1.5, bezel_t + 1], center = true);

        translate([8, case_h - lid_t - 28, bezel_t / 2])
            cube([ir_window_w, ir_window_h, bezel_t + 1], center = true);
        translate([case_w - 8, case_h - lid_t - 28, bezel_t / 2])
            cube([ir_window_w, ir_window_h, bezel_t + 1], center = true);

        // NFC tap strip (keep clear of metal paint)
        translate([18, bezel_screen_cy(), bezel_t / 2])
            cube([12, 28, bezel_t + 1], center = true);

        bezel_mount_holes();
    }

    // Lower shelf lip under Freenove (inner face)
    translate([
        bezel_screen_cx() - freenove_w / 2 - 1,
        bezel_screen_cy() - freenove_h / 2 - 2,
        0
    ])
        cube([freenove_w + 2, 2.5, 1.6]);
}
