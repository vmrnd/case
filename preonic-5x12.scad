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
// pitch, not 12 — 12 columns need 228.6 mm). The case prints in two parts,
// like the Bee Write Back base/faceplate: a base tray that everything sits
// in, and a faceplate carrying the switch plate and the phone window, joined
// with four M2.5 screws.
//
// Export the halves separately:
//   openscad -D 'part="base"' -o base.stl preonic-5x12.scad
//   openscad -D 'part="face"' -o face.stl preonic-5x12.scad
// Drop "part" to preview the two halves assembled.
//
// The USB-C opening matches basic.scad: 9.5 mm wide, 9 mm high, in the back
// (+Y) wall. From there the keyboard cable rises through the deck and runs
// in an open groove to the right-hand side of the phone bay, so a short cable
// plugs straight into the phone's port while it sits in the pocket.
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

/* [Cable route] */
cable_channel = true;   // groove from the keyboard's USB to the phone
groove_w      = 5;      // channel width (fits a ~3-4 mm cable)
groove_depth  = 5;      // cut down from the deck surface
riser_w       = 12;     // opening above the keyboard's USB port

/* [Split] */
part        = "assembled";  // [assembled, base, face]
screw_pilot = 2.2;           // M2.5 self-tapping
screw_d     = 2.8;           // clearance in the faceplate
head_d      = 6.0;           // counterbore
counterbore = 2.0;
screw_inset = 12;            // from the pocket edge

/* [Phone bay] */
phone_bay   = true;
phone_w     = 160;     // across the case, landscape
phone_h     = 78;      // front to back
phone_t     = 9;       // thickness; set to phone + case
bay_clear   = 0.6;     // clearance per side
bay_edge    = 6;       // deck around the pocket
phone_lip   = 1.5;     // faceplate overlap that retains the phone
cable_slot  = false;   // optional notch through the back of the bay
slot_w      = 14;

case_w = cols * pitch + 2 * bezel;
case_d = rows * pitch + 2 * bezel;

// Deck behind the keyboard and the pocket cut into it.
bay_d        = phone_h + 2 * (bay_clear + bay_edge);
pocket_w     = phone_w + 2 * bay_clear;
pocket_d     = phone_h + 2 * bay_clear;
// Phone face sits phone_lip below the deck, so the faceplate lip can overlap
// its edges and hold it in.
pocket_floor = wall_h - phone_t - phone_lip;

usb_depth = wall + 2;

// The split runs at the pocket floor, so the phone rests on the base and the
// faceplate's window walls surround it.
split_z = pocket_floor;

big = 1000;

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

// Pocket for the phone: straight sides up to the faceplate lip, then a taper
// that narrows over the phone's edges so the faceplate retains it.
module phone_pocket() {
    cz  = case_d / 2 + bay_d / 2;
    rim = wall_h - phone_lip;

    translate([0, cz, pocket_floor])
        rounded_prism(pocket_w, pocket_d, rim - pocket_floor + 0.05, 3);

    hull() {
        translate([0, cz, rim])
            rounded_prism(pocket_w, pocket_d, 0.01, 3);
        translate([0, cz, wall_h + 0.5])
            rounded_prism(pocket_w - 2 * phone_lip, pocket_d - 2 * phone_lip,
                          0.01, max(3 - phone_lip, 0.5));
    }
}

// Notch through the back wall of the bay, for a charging cable.
module cable_slot_cut() {
    translate([-slot_w / 2,
               case_d / 2 + bay_d - bay_edge - bay_clear - 1,
               pocket_floor - 1])
        cube([slot_w, bay_edge + bay_clear + 2, wall_h - pocket_floor + 2]);
}

// USB-C opening in the keyboard's back wall.
module usb_slot() {
    translate([0, case_d / 2 + usb_depth / 2 - wall, usb_z])
        cube([usb_w, usb_depth, usb_h], center = true);
}

// Route for the keyboard cable: a riser from the USB port up through the
// deck's front rim, then a groove along the rim and up the right-hand side
// of the bay, ending at the phone's right edge so the plug reaches the port.
module cable_channel_cuts() {
    rim_y  = case_d / 2 + (bay_edge + bay_clear) / 2;  // centre of the front rim
    side_x = pocket_w / 2 + 1 + groove_w / 2;          // clear of the pocket
    mid_y  = case_d / 2 + bay_d / 2;                   // along the phone's edge
    z0     = wall_h - groove_depth;

    // Riser: opens the keyboard's USB through the top of the deck's front rim.
    translate([-riser_w / 2, case_d / 2 - wall - 1, 0])
        cube([riser_w, wall + (bay_edge + bay_clear) / 2 + 2, wall_h + 1]);

    // Along the front rim, from the riser to the right-hand side.
    translate([0, rim_y - groove_w / 2, z0])
        cube([side_x, groove_w, groove_depth + 1]);

    // Up the right-hand side of the bay.
    translate([side_x - groove_w / 2, rim_y - groove_w / 2, z0])
        cube([groove_w, mid_y - rim_y + groove_w / 2, groove_depth + 1]);

    // Into the pocket, at the middle of the phone's right edge.
    translate([pocket_w / 2 - 1, mid_y - groove_w / 2, z0])
        cube([side_x - pocket_w / 2 + 1, groove_w, groove_depth + 1]);
}

module full_case() {
    difference() {
        union() {
            case_body();
            if (phone_bay) bay_body();
        }

        if (usb_cutout) usb_slot();
        if (phone_bay) {
            phone_pocket();
            if (cable_slot) cable_slot_cut();
            if (cable_channel) cable_channel_cuts();
        }
    }
}

// --- Base / faceplate split ------------------------------------------------

screw_x  = pocket_w / 2 + screw_inset;
screw_y1 = case_d / 2 + screw_inset;
screw_y2 = case_d / 2 + bay_d - screw_inset;

module screw_xy() {
    for (x = [-screw_x, screw_x], y = [screw_y1, screw_y2])
        translate([x, y, 0]) children();
}

// The base: everything below the pocket floor, with pilot holes drilled down
// into the solid deck.
module base_part() {
    difference() {
        intersection() {
            full_case();
            translate([-big / 2, -big / 2, -big])
                cube([big, big, split_z + big]);
        }
        screw_xy()
            translate([0, 0, 1])
                cylinder(d = screw_pilot, h = split_z - 1);
    }
}

// The faceplate: everything above the pocket floor, with clearance holes and
// counterbores for the screws.
module face_part() {
    difference() {
        intersection() {
            full_case();
            translate([-big / 2, -big / 2, split_z])
                cube([big, big, big]);
        }
        screw_xy() {
            translate([0, 0, split_z - 1])
                cylinder(d = screw_d, h = wall_h - split_z + 3);
            translate([0, 0, wall_h - counterbore])
                cylinder(d = head_d, h = counterbore + 1);
        }
    }
}

if (part == "base") base_part();
else if (part == "face") face_part();
else {
    base_part();
    face_part();
}
