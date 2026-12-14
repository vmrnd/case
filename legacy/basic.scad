// basic-openscad.scad
// ---------------------------------------------------------------------------
// Load basic-bottom.stl and stretch it along X and Y. Z is left untouched.
//
//   X : the material outside +/-x_cutoff is stretched by scale_x, outward
//       from the planes x = +/-x_cutoff (the band |x| <= x_cutoff keeps its
//       size).
//
//   Y : the material inside +/-y_cutoff is stretched by scale_y, outward
//       from y = 0 (the middle grows). The two outer bands are carried
//       outward by the same amount so they stay flush and keep their shape.
//
// Set a scale to 1 to disable it. A *_cutoff of 0 falls back to stretching
// that whole axis about 0.
//
// Command line:
//   OpenSCAD -o out.stl basic-openscad.scad
// ---------------------------------------------------------------------------

/* [Scale] */
scale_x  = 1.38;    // [1:0.05:3]   X stretch factor, applied where |x| > x_cutoff
x_cutoff = 50;   // [0:0.5:100]  |x| where the X stretch begins, on each side
scale_y  = 1.25; // [1:0.05:3]   Y stretch factor, applied where |y| < y_cutoff
y_cutoff = 20;   // [0:0.5:100]  |y| bounding the stretched inner band

/* [USB-C cutout] */
usbc_cutout = true;          // subtract the opening from the +Y wall
usbc_pos    = [0, 48, 0];    // [x,y,z] centre of the cutout (stretched coords)
usbc_size   = [9.5, 10, 18]; // [x,y,z] size of the cutout cube

// A cube large enough to fully contain the model; used as a cutting tool.
big = 1000;

// The source model, in its original position and orientation.
module source() {
    import("basic-bottom.stl", convexity = 10);
}

// X: stretch everything with |x| > x_cutoff outward from the planes
// x = +/-x_cutoff; the central band |x| <= x_cutoff is left alone.
module x_stretch() {
    if (scale_x == 1 || x_cutoff <= 0) {
        scale([scale_x, 1, 1]) children();
    } else {
        union() {
            // central band, untouched
            intersection() {
                children();
                translate([-x_cutoff, -big, -big])
                    cube([2 * x_cutoff, 2 * big, 2 * big]);
            }
            // +X side, re-anchored on x = +x_cutoff
            translate([x_cutoff, 0, 0])
                scale([scale_x, 1, 1])
                    translate([-x_cutoff, 0, 0])
                        intersection() {
                            children();
                            translate([x_cutoff, -big, -big])
                                cube([big, 2 * big, 2 * big]);
                        }
            // -X side, re-anchored on x = -x_cutoff
            translate([-x_cutoff, 0, 0])
                scale([scale_x, 1, 1])
                    translate([x_cutoff, 0, 0])
                        intersection() {
                            children();
                            translate([-x_cutoff - big, -big, -big])
                                cube([big, 2 * big, 2 * big]);
                        }
        }
    }
}

// Y: stretch the inner band |y| < y_cutoff outward from y = 0; carry the two
// outer bands outward by the same amount so everything stays flush.
module y_stretch() {
    if (scale_y == 1 || y_cutoff <= 0) {
        scale([1, scale_y, 1]) children();
    } else {
        union() {
            // inner band, stretched outward from the centre
            scale([1, scale_y, 1])
                intersection() {
                    children();
                    translate([-big, -y_cutoff, -big])
                        cube([2 * big, 2 * y_cutoff, 2 * big]);
                }
            // +Y outer band, carried outward
            translate([0, y_cutoff * (scale_y - 1), 0])
                intersection() {
                    children();
                    translate([-big, y_cutoff, -big])
                        cube([2 * big, big, 2 * big]);
                }
            // -Y outer band, carried outward
            translate([0, -y_cutoff * (scale_y - 1), 0])
                intersection() {
                    children();
                    translate([-big, -y_cutoff - big, -big])
                        cube([2 * big, big, 2 * big]);
                }
        }
    }
}

// The whole model, stretched in X (outer regions) and Y (inner region),
// with the USB-C opening cut out of the +Y wall.
difference() {
    y_stretch()
        x_stretch()
            source();

    if (usbc_cutout)
        translate(usbc_pos)
            cube(usbc_size, center = true);
}
