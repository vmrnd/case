// preonic-5x12.scad
// ---------------------------------------------------------------------------
// A 5 x 12 ortholinear case — 60 keys, Preonic footprint.
//
// Built from scratch (the STLs in this repo are not 4x12: they contain no
// switch cutouts and are 194 x 92.6 mm, which is 10 columns at 19.05 mm
// pitch, not 12 — 12 columns need 228.6 mm). The case here is a one-piece
// tray: hollow walls with the switch plate printed as the top surface.
//
// The USB-C opening matches basic.scad: a 9.5 mm wide cut through the +Y
// (back) wall, 9 mm high. basic.scad uses a 9.5 x 10 x 18 cube centred on
// z = 0, so against a shell spanning z = 0..18.4 the effective opening is
// the bottom 9 mm only; that is what is reproduced here.
//
// Command line:
//   openscad -o preonic-5x12.stl preonic-5x12.scad
// ---------------------------------------------------------------------------

$fn = 64;

/* [Layout] */
cols        = 12;      // [1:1:16]
rows        = 5;       // [1:1:8]
pitch       = 19.05;   // 1u = 19.05 mm (MX)
switch_hole = 14.0;    // MX cutout is 14 x 14
switch_r    = 0.8;     // corner radius of the cutout

/* [Case] */
bezel     = 5;         // margin around the key area
wall      = 3;         // wall thickness
floor_th  = 3;         // floor thickness
wall_h    = 18.4;      // total height (matches basic-bottom.stl)
plate_th  = 1.5;       // switch plate = top surface
corner_r  = 6;         // outer corner radius

/* [USB-C opening] */
usb_cutout = true;
usb_w      = 9.5;      // width, from basic.scad
usb_h      = 9;        // effective height, from basic.scad
usb_z      = 5;        // centre height above the floor

case_w = cols * pitch + 2 * bezel;
case_d = rows * pitch + 2 * bezel;

// Rounded rectangular block, centred on X/Y, sitting on z = z0.
module rounded_prism(w, d, h, r, z0 = 0) {
    translate([0, 0, z0])
        hull()
            for (x = [-w / 2 + r, w / 2 - r], y = [-d / 2 + r, d / 2 - r])
                translate([x, y, 0]) cylinder(r = r, h = h);
}

// Rounded square block of side s, height h, sitting on z = 0.
module rounded_square(s, r, h = 1) {
    hull()
        for (x = [-s / 2 + r, s / 2 - r], y = [-s / 2 + r, s / 2 - r])
            translate([x, y, 0]) cylinder(r = r, h = h);
}

// One child per key, centred on the origin.
module key_positions() {
    for (c = [0 : cols - 1], r = [0 : rows - 1])
        translate([(c - (cols - 1) / 2) * pitch,
                   (r - (rows - 1) / 2) * pitch, 0])
            children();
}

module case_shell() {
    difference() {
        // outer shell
        rounded_prism(case_w, case_d, wall_h, corner_r);

        // cavity, leaving floor_th at the bottom and plate_th at the top
        translate([0, 0, floor_th])
            rounded_prism(case_w - 2 * wall, case_d - 2 * wall,
                          wall_h - plate_th - floor_th + 0.05,
                          max(corner_r - wall, 0.5));

        // switch openings through the top plate
        key_positions()
            translate([0, 0, wall_h - plate_th])
                rounded_square(switch_hole, switch_r, plate_th + 0.5);

        // USB-C slot in the back (+Y) wall
        if (usb_cutout)
            translate([0, case_d / 2 - wall / 2, usb_z])
                cube([usb_w, wall + 2, usb_h], center = true);
    }
}

case_shell();
