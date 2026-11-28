include <modules/params.scad>
use <modules/front_bezel.scad>
translate([0, 0, bezel_t])
    rotate([180, 0, 0])
        front_bezel();
