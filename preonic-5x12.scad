// preonic-5x12.scad
// ---------------------------------------------------------------------------
// A 5 x 12 ortholinear case — 60 keys — arranged like the Bee Write Back:
// three printed parts.
//
//   base   full-footprint tray; the phone rests on its floor
//   plate  keyboard top: full-width panel with the 60 switch cutouts, dropped
//          into the front of the tray (it is the front half's top surface)
//   face   faceplate over the rear (phone) half only, with a window that
//          overlaps the phone's edges so it is held in, plus the cable groove
//
// The face is a separate half, as in the reference: the keyboard's top is the
// plate, not the lid.
//
// A divider wall separates the keyboard from the phone bay, with a centred
// opening at the phone's port height, so a short cable runs straight from the
// keyboard's USB-C port through the wall into the phone. Setting
// cable_channel = true instead routes the cable over the faceplate's top.
//
// Overall 238.6 x 196.45 x 18.4 mm. Export the parts separately:
//   openscad -D 'part="base"'  -o base.stl  preonic-5x12.scad
//   openscad -D 'part="plate"' -o plate.stl preonic-5x12.scad
//   openscad -D 'part="face"'  -o face.stl  preonic-5x12.scad
// ---------------------------------------------------------------------------

$fn = 64;

/* [Layout] */
cols        = 12;
rows        = 5;
pitch       = 19.05;
switch_hole = 14.0;
switch_r    = 0.8;

/* [MagSafe ring seat] */
ring_seat  = true;
ring_od    = 56.4;   // seat diameter (Apple ring is ~56 mm)
ring_depth = 1.6;    // ring thickness

/* [Case] */
bezel     = 5;
wall      = 3;
floor_th  = 3;
top_h     = 18.4;   // overall height
plate_th  = 1.5;    // keyboard plate
skirt_h   = 3;      // registration skirt on plate and face
skirt_t   = 3;
clear     = 0.3;    // skirt clearance
corner_r  = 6;

/* [Phone bay] */
phone_w    = 147.4;  // iPhone 13 = 146.7 + 0.7
phone_h    = 72.2;   // iPhone 13 = 71.5 + 0.7
phone_t    = 7.65;
bay_clear  = 0.6;   // per side
bay_edge   = 6;     // frame around the window
phone_lip  = 1.5;   // faceplate overlap holding the phone

/* [Divider wall] */
divider_wall = true;   // wall between keyboard and phone bay
wall_hole_w  = 12;     // USB-C cable opening, centred
wall_hole_h  = 6;
wall_hole_z  = floor_th + (ring_seat ? ring_depth : 0) + phone_t / 2;

/* [Cable route] */
cable_channel = false;  // over-the-top groove (off: cable uses the wall hole)
groove_w      = 5;
groove_depth  = 5;
riser_w       = 12;

/* [Screws] */
screw_pilot = 2.5;    // M3 self-tapping in PLA
screw_d     = 3.4;    // M3 clearance
head_d      = 6.0;    // fits an M3 button head (5.7 mm)
counterbore = 2.0;
screw_inset = 12;
boss_d      = 7.0;    // ~2.25 mm wall around M3

/* [Export] */
part = "assembled";  // [assembled, base, plate, face]

W        = cols * pitch + 2 * bezel;
key_d    = rows * pitch + 2 * bezel;
bay_d    = phone_h + 2 * (bay_clear + bay_edge);
D        = key_d + bay_d;
bay_front = D / 2 - bay_d;         // y where the bay starts
bay_cy    = D / 2 - bay_d / 2;     // bay centre
key_cy    = -D / 2 + key_d / 2;    // keyboard centre

pocket_w = phone_w + 2 * bay_clear;
pocket_d = phone_h + 2 * bay_clear;

// The phone sits on the ring, so the rim lands at its face.
seat_d = ring_seat ? ring_depth : 0;
base_h = floor_th + seat_d + phone_t;

skirt_w = W - 2 * (wall + clear);
r_skirt = max(corner_r - wall - clear, 0.5);

big = 1000;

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

// One child per key, centred on the key grid.
module key_positions() {
    for (c = [0 : cols - 1], r = [0 : rows - 1])
        translate([(c - (cols - 1) / 2) * pitch,
                   key_cy + (r - (rows - 1) / 2) * pitch, 0])
            children();
}

// Ring of thickness t, centred on (x0, y0), sitting on z = z0.
module ring(w, d, h, r, t, x0, y0, z0) {
    translate([x0, y0, z0])
        difference() {
            rounded_prism(w, d, h, r);
            translate([0, 0, -1])
                rounded_prism(w - 2 * t, d - 2 * t, h + 2, max(r - t, 0.5));
        }
}

screw_x  = pocket_w / 2 + screw_inset;
screw_y1 = bay_front + screw_inset;
screw_y2 = D / 2 - screw_inset;

module screw_xy() {
    for (x = [-screw_x, screw_x], y = [screw_y1, screw_y2])
        translate([x, y, 0]) children();
}

// --- base ------------------------------------------------------------------

module base_part() {
    difference() {
        union() {
            // outer tray, hollowed
            difference() {
                rounded_prism(W, D, base_h, corner_r);
                translate([0, 0, floor_th])
                    rounded_prism(W - 2 * wall, D - 2 * wall,
                                  base_h - floor_th + 1, corner_r - wall);
            }
            // screw bosses standing on the floor
            screw_xy()
                translate([0, 0, floor_th])
                    cylinder(d = boss_d, h = base_h - floor_th);
            // divider between the keyboard and the phone bay
            if (divider_wall)
                translate([-(W - 2 * wall) / 2, bay_front - wall, floor_th])
                    cube([W - 2 * wall, wall, base_h - floor_th]);
        }
        // pilot holes
        screw_xy()
            translate([0, 0, base_h - 8])
                cylinder(d = screw_pilot, h = 9);
        // USB-C cable opening through the divider
        if (divider_wall)
            translate([-wall_hole_w / 2, bay_front - wall - 1, wall_hole_z - wall_hole_h / 2])
                cube([wall_hole_w, wall + 2, wall_hole_h]);
        // shallow seat for an adhesive MagSafe ring, sunk into the floor
        if (ring_seat)
            translate([0, bay_cy, floor_th - ring_depth])
                cylinder(d = ring_od, h = ring_depth + 0.01);
    }
}

// --- keyboard plate --------------------------------------------------------

module plate_part() {
    difference() {
        union() {
            // top panel, full width
            translate([0, key_cy, base_h])
                rounded_prism(W, key_d, plate_th, corner_r);
            // registration skirt into the tray
            ring(W - 2 * (wall + clear), key_d - 2 * (wall + clear),
                 skirt_h, r_skirt, skirt_t, 0, key_cy, base_h - skirt_h);
        }
        // switch openings
        key_positions()
            translate([0, 0, base_h - 0.5])
                rounded_square(switch_hole, switch_r, plate_th + 1);
        // notch in the back edge: the keyboard cable comes up here
        if (cable_channel)
            translate([-riser_w / 2, 0, base_h - 1])
                cube([riser_w, bay_front + 2, plate_th + 2]);
    }
}

// --- faceplate -------------------------------------------------------------

// Phone window: clearance at the underside, then a 45 degree ring that
// overlaps the phone's edges, then a straight opening.
module phone_window() {
    hull() {
        translate([0, bay_cy, base_h])
            rounded_prism(pocket_w, pocket_d, 0.01, 3);
        translate([0, bay_cy, base_h + phone_lip])
            rounded_prism(pocket_w - 2 * phone_lip, pocket_d - 2 * phone_lip,
                          0.01, max(3 - phone_lip, 0.5));
    }
    translate([0, bay_cy, base_h + phone_lip - 0.01])
        rounded_prism(pocket_w - 2 * phone_lip, pocket_d - 2 * phone_lip,
                      5.52, max(3 - phone_lip, 0.5));
}

// Groove carrying the keyboard cable to the phone's right edge.
module cable_groove() {
    rim_y  = bay_front + (bay_edge + bay_clear) / 2;
    side_x = pocket_w / 2 + 1 + groove_w / 2;
    z0     = top_h - groove_depth;

    // opens the face's front edge so the cable enters from the plate
    translate([-groove_w / 2, bay_front - 1, z0])
        cube([groove_w, rim_y - bay_front + 1, groove_depth + 1]);
    // along the front rim
    translate([0, rim_y - groove_w / 2, z0])
        cube([side_x, groove_w, groove_depth + 1]);
    // up the right-hand side
    translate([side_x - groove_w / 2, rim_y - groove_w / 2, z0])
        cube([groove_w, bay_cy - rim_y + groove_w / 2, groove_depth + 1]);
    // into the window at the phone's right edge
    translate([pocket_w / 2 - 1, bay_cy - groove_w / 2, z0])
        cube([side_x - pocket_w / 2 + 1, groove_w, groove_depth + 1]);
}

module face_part() {
    difference() {
        union() {
            intersection() {
                translate([0, bay_cy, base_h])
                    rounded_prism(W, bay_d, top_h - base_h, corner_r);
                translate([-big / 2, bay_front, -big])
                    cube([big, big, 2 * big]);
            }
            ring(W - 2 * (wall + clear), bay_d - 2 * (wall + clear),
                 skirt_h, r_skirt, skirt_t, 0, bay_cy, base_h - skirt_h);
        }
        phone_window();
        if (cable_channel) cable_groove();
        screw_xy() {
            translate([0, 0, base_h - 1])
                cylinder(d = screw_d, h = top_h - base_h + 3);
            translate([0, 0, top_h - counterbore])
                cylinder(d = head_d, h = counterbore + 1);
        }
    }
}

// --- output ----------------------------------------------------------------

if (part == "base") base_part();
else if (part == "plate") plate_part();
else if (part == "face") face_part();
else {
    base_part();
    plate_part();
    face_part();
}
