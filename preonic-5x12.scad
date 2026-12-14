// preonic-5x12.scad
// ---------------------------------------------------------------------------
// A 5 x 12 ortholinear case — 60 keys, Preonic footprint — with an optional
// fixed-angle phone rest behind the keyboard.
//
// Built from scratch (the STLs in this repo are not 4x12: they contain no
// switch cutouts and are 194 x 92.6 mm, which is 10 columns at 19.05 mm
// pitch, not 12 — 12 columns need 228.6 mm). The case is a one-piece tray:
// hollow walls with the switch plate printed as the top surface.
//
// The USB-C opening matches basic.scad: 9.5 mm wide, 9 mm high, in the back
// (+Y) wall. With the phone rest fitted the opening continues as a tunnel
// under the rest so the cable still exits at the back.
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

/* [Phone rest] */
phone_rest  = true;
phone_w     = 160;     // across the case, landscape
phone_h     = 78;      // up the slope
phone_t     = 9;       // thickness; the lip is sized from this
rest_angle  = 30;      // degrees above horizontal
rest_lip_t  = 5;       // lip thickness (front-to-back)
rest_margin = 4;       // extra slope beyond the top of the phone
cable_notch = true;    // slot in the lip for a charging cable
notch_w     = 14;

case_w = cols * pitch + 2 * bezel;
case_d = rows * pitch + 2 * bezel;

// Distance along the slope: lip + phone + a little spare at the top.
rest_run  = (rest_lip_t + phone_h + rest_margin) * cos(rest_angle);
rest_rise = (rest_lip_t + phone_h + rest_margin) * sin(rest_angle);

// Lip stands this far above the floor; it ends up ~phone_t above the slope
// at the point where the phone's bottom edge sits.
lip_h = wall_h + phone_t + 3;

usb_depth = phone_rest ? rest_run + wall + 2 : wall + 2;

if (phone_w + 2 * wall > case_w)
    echo("WARNING: the phone is wider than the case");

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

module switches() {
    key_positions()
        translate([0, 0, wall_h - plate_th])
            rounded_square(switch_hole, switch_r, plate_th + 0.5);
}

// The tray: hollow, with the switches cut through the top plate.
module case_body() {
    difference() {
        rounded_prism(case_w, case_d, wall_h, corner_r);

        // cavity, leaving floor_th at the bottom and plate_th at the top
        translate([0, 0, floor_th])
            rounded_prism(case_w - 2 * wall, case_d - 2 * wall,
                          wall_h - plate_th - floor_th + 0.05,
                          max(corner_r - wall, 0.5));

        switches();
    }
}

// The phone rest: a wedge behind the case whose top face is the slope, plus
// a lip along the low edge that stops the phone sliding towards the keys.
module phone_rest_body() {
    translate([0, case_d / 2, 0]) {
        // Slope, from the top of the back wall up to rest_rise.
        hull() {
            translate([-case_w / 2, 0, 0])
                cube([case_w, 0.01, wall_h]);
            translate([-case_w / 2, rest_run, 0])
                cube([case_w, 0.01, wall_h + rest_rise]);
        }
        // Lip. Its back face is where the phone's bottom edge sits.
        translate([-case_w / 2, 0, 0])
            cube([case_w, rest_lip_t, lip_h]);
    }
}

// Slot through the lip so a cable can reach the phone's port.
module cable_notch_cut() {
    translate([-notch_w / 2, case_d / 2 - 1, wall_h - 2])
        cube([notch_w, rest_lip_t + 2, lip_h + 2]);
}

// USB-C opening, extended through the phone rest when it is fitted.
module usb_slot() {
    translate([0, case_d / 2 + usb_depth / 2 - wall, usb_z])
        cube([usb_w, usb_depth, usb_h], center = true);
}

difference() {
    union() {
        case_body();
        if (phone_rest) phone_rest_body();
    }

    if (usb_cutout) usb_slot();
    if (phone_rest && cable_notch) cable_notch_cut();
}
