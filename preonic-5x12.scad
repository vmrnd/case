// preonic-5x12.scad
// ---------------------------------------------------------------------------
// A 5 x 12 ortholinear case — 60 keys, Preonic footprint — with an optional
// bay behind the keyboard that the phone drops into flat.
//
// Layout follows the Bee Write Back base (reference/bee-write-back-cad):
// components sit in recessed pockets rather than on top of the case, so the
// keyboard and the phone share one flat deck. The phone lies face-up in the
// bay, sunk to just below the deck surface.
//
// Built from scratch (the STLs in this repo are not 4x12: they contain no
// switch cutouts and are 194 x 92.6 mm, which is 10 columns at 19.05 mm
// pitch, not 12 — 12 columns need 228.6 mm). The case is a one-piece print:
// hollow keyboard tray plus a solid deck behind it with the bay cut in.
//
// The USB-C opening matches basic.scad: 9.5 mm wide, 9 mm high, in the back
// (+Y) wall. With the bay fitted the opening continues as a tunnel under the
// bay floor, so the keyboard cable still exits at the back.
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

/* [Phone bay] */
phone_bay   = true;
phone_w     = 160;     // across the case, landscape
phone_h     = 78;      // front to back
phone_t     = 9;       // thickness; set to phone + case
bay_clear   = 0.6;     // clearance per side
bay_edge    = 6;       // deck around the pocket
bay_proud   = 1.5;     // how far the phone sits above the deck
bay_chamfer = 1.2;     // lead-in at the pocket rim
cable_slot  = true;    // notch through the back of the bay
slot_w      = 14;

case_w = cols * pitch + 2 * bezel;
case_d = rows * pitch + 2 * bezel;

// Deck behind the keyboard and the pocket cut into it.
bay_d        = phone_h + 2 * (bay_clear + bay_edge);
pocket_w     = phone_w + 2 * bay_clear;
pocket_d     = phone_h + 2 * bay_clear;
pocket_floor = wall_h - (phone_t - bay_proud);

usb_depth = phone_bay ? bay_d + wall + 2 : wall + 2;

if (phone_w + 2 * bay_clear > case_w - 2 * wall)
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

// The keyboard tray: hollow, with the switches cut through the top plate.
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

// The deck behind the keyboard, before the bay is cut into it. Square rear
// corners; only the front corners of the case are rounded.
module bay_body() {
    translate([-case_w / 2, case_d / 2, 0])
        cube([case_w, bay_d, wall_h]);
}

// Pocket for the phone: sunk so the face sits bay_proud above the deck, with
// a chamfered lead-in at the rim.
module phone_pocket() {
    translate([0, case_d / 2 + bay_d / 2, pocket_floor])
        rounded_prism(pocket_w, pocket_d, wall_h - pocket_floor + 1, 3);

    translate([0, case_d / 2 + bay_d / 2, wall_h - bay_chamfer])
        rounded_prism(pocket_w + 2 * bay_chamfer, pocket_d + 2 * bay_chamfer,
                      bay_chamfer + 0.5, 3 + bay_chamfer);
}

// Notch through the back wall of the bay, for a charging cable.
module cable_slot_cut() {
    translate([-slot_w / 2,
               case_d / 2 + bay_d - bay_edge - bay_clear - 1,
               pocket_floor - 1])
        cube([slot_w, bay_edge + bay_clear + 2, wall_h - pocket_floor + 2]);
}

// USB-C opening, extended under the bay when it is fitted.
module usb_slot() {
    translate([0, case_d / 2 + usb_depth / 2 - wall, usb_z])
        cube([usb_w, usb_depth, usb_h], center = true);
}

difference() {
    union() {
        case_body();
        if (phone_bay) bay_body();
    }

    if (usb_cutout) usb_slot();
    if (phone_bay) {
        phone_pocket();
        if (cable_slot) cable_slot_cut();
    }
}
