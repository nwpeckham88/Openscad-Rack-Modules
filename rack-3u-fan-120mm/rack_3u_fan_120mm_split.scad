// =============================================================================
// 3U 10-inch rack: 120 mm fan -- TWO 1U PIECES (material/time minimized)
// Units: millimeters. OpenSCAD >= 2021.
//
// Concept: no plastic sleeve. The fan body and your metal grille ARE the
// structural bridge between two thin 1U ear strips. Each strip is a flat
// faceplate with EIA rack holes on the rack-rail side and two fan-corner
// M4 through-holes on the inboard side.
//
// Stack along 4x M4 through-bolts sized to your exact hardware stack:
//   top_ear (4 mm)  ->  metal grille (~3 mm)  ->  fan (25 mm)  ->
//   bottom_ear (4 mm)  ->  washer/nut or other external retention.
// In practice this usually lands around M4x40-45, not M4x35.
//
// Each ear: 254 x 44.45 x 4 mm. Both prints fit on a 256 mm bed in parallel.
// Estimated material: ~85 cm^3 total vs ~285 cm^3 for the full 3U module.
// =============================================================================

part = "both"; // [both, top, bottom, top_assembled, frame_both, frame_top, frame_bottom, frame_assembled]

$fa = 2; $fs = 0.4; eps = 0.01;

// ---- 10" rack standard --------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;
eia_offsets_in_U = [6.35, 22.225, 38.10];   // 3 holes per U

// ---- Faceplate (per ear) ------------------------------------------------
ear_w        = rack_width_outer;
ear_h_full   = U;            // 44.45
ear_clear    = 0.5;          // 0.25 top + 0.25 bottom
ear_h        = ear_h_full - ear_clear;
ear_t        = 4.0;
corner_r     = 6.0;
front_chamfer = 0.8;

// ---- Fan ----------------------------------------------------------------
fan_size       = 120.0;
fan_thickness  = 25.0;
fan_hole_pitch = 105.0;
fan_hole_dia   = 4.5;
fan_screw_chamfer = 0.6;
fan_screw_cbore   = false;
fan_hole_cbore_d = 8.5;
fan_hole_cbore_h = 2.6;

// ---- Geometry derived from the assembled stack --------------------------
// Place the assembly origin at the geometric center of the 3U opening.
// The fan corner screws sit at +-fan_hole_pitch/2 in Y from that center.
// So their Y position relative to the *top ear's* own local origin is:
//   y_local = (fan_hole_pitch/2) - (3U_center_to_top_ear_center)
//           = (fan_hole_pitch/2) - U
// Top ear center is at +U from 3U center; bottom ear center is at -U.
fan_screw_y_in_ear  = fan_hole_pitch / 2 - U;   // = 52.5 - 44.45 = 8.05

// Visible aperture: a generous round arch in the inboard edge of each ear
// that exposes the metal grille and reduces material/print time further.
arch_r          = 50.0;     // half-width of the arched cutout
arch_drop       = 14.0;     // how far the arch dips into the ear (from inboard edge)
arch_chamfer    = 1.2;

// Minimal frame variant: keep only a narrow shell of the current shape,
// then reconnect the fan fasteners with light trussing.
frame_border    = 14.0;
frame_fan_pad_d = 18.0;
frame_truss_w   = 6.0;
frame_with_truss = true;

// ---- Sanity -------------------------------------------------------------
module assert_geom() {
    assert(fan_screw_y_in_ear + fan_hole_dia/2 < ear_h/2 - 2,
           "Fan screw too close to outer ear edge");
    if (fan_screw_cbore)
     assert(fan_screw_y_in_ear - fan_hole_cbore_d/2 > -ear_h/2 + 2,
         "Counterbore too close to inboard ear edge");
}

// ---- Helpers ------------------------------------------------------------
function ear_y_offsets() = eia_offsets_in_U;  // 3 rack holes per side per ear

function rack_hole_y_local(off) = -ear_h_full / 2 + off;

function arch_center_y(inboard_dir) =
    let(inboard_y = inboard_dir * (ear_h / 2))
        inboard_y - inboard_dir * (arch_r + arch_drop);

function inboard_rack_y(inboard_dir) =
    inboard_dir * (ear_h_full / 2 - eia_offsets_in_U[0]);

module rounded_profile(w, h, r) {
    offset(r = r) offset(r = -r)
        square([w, h], center = true);
}

module rounded_plate(w, h, r, t) {
    linear_extrude(height = t)
        rounded_profile(w, h, r);
}

module truss_between_2d(x1, y1, x2, y2, width) {
    hull() {
        translate([x1, y1]) circle(r = width / 2);
        translate([x2, y2]) circle(r = width / 2);
    }
}

// ---- Ear feature modules ------------------------------------------------
module ear_blank() {
    rounded_plate(ear_w, ear_h, corner_r, ear_t);
}

module ear_arch_cutout_2d(inboard_dir) {
    translate([0, arch_center_y(inboard_dir)])
        circle(r = arch_r);
}

module ear_shell_2d(inboard_dir) {
    difference() {
        rounded_profile(ear_w, ear_h, corner_r);
        ear_arch_cutout_2d(inboard_dir);
    }
}

module ear_frame_shell_2d(inboard_dir) {
    difference() {
        ear_shell_2d(inboard_dir);
        offset(delta = -frame_border)
            ear_shell_2d(inboard_dir);
    }
}

module ear_frame_profile_2d(inboard_dir) {
    y_fan = inboard_dir * fan_screw_y_in_ear;
    y_rack = inboard_rack_y(inboard_dir);

    union() {
        ear_frame_shell_2d(inboard_dir);

        for (sx = [-1, 1])
            translate([sx * fan_hole_pitch / 2, y_fan])
                circle(d = frame_fan_pad_d);

        if (frame_with_truss) {
            truss_between_2d(-fan_hole_pitch / 2, y_fan,
                             fan_hole_pitch / 2, y_fan,
                             frame_truss_w);

            for (sx = [-1, 1]) {
                truss_between_2d(sx * fan_hole_pitch / 2, y_fan,
                                 sx * rack_hole_pitch / 2, 0,
                                 frame_truss_w);
                truss_between_2d(sx * fan_hole_pitch / 2, y_fan,
                                 sx * rack_hole_pitch / 2, y_rack,
                                 frame_truss_w);
            }
        }
    }
}

module ear_frame_blank(inboard_dir) {
    linear_extrude(height = ear_t)
        ear_frame_profile_2d(inboard_dir);
}

// `inboard_dir` = -1 for top ear (arch dips downward toward 3U center)
//               = +1 for bottom ear (arch dips upward toward 3U center)
module ear_arch_cutout(inboard_dir) {
    cy = arch_center_y(inboard_dir);

    translate([0, cy, -eps])
        cylinder(r = arch_r, h = ear_t + 2 * eps);

    // Soft front chamfer on the arch lip
    translate([0, cy, ear_t - arch_chamfer])
        cylinder(r1 = arch_r,
                 r2 = arch_r + arch_chamfer,
                 h  = arch_chamfer + eps);
}

module ear_rack_holes() {
    // Local Y: ear is centered, full height ear_h. EIA offsets are measured
    // from the U bottom; the U bottom in local coords is at -ear_h_full/2.
    for (sx = [-1, 1], off = ear_y_offsets()) {
        y = rack_hole_y_local(off);
        translate([sx * rack_hole_pitch / 2, y, -eps])
            cylinder(d = rack_hole_dia, h = ear_t + 2 * eps);
    }
}

module ear_fan_screw_holes(inboard_dir) {
    // Two corner holes per ear, at +-fan_hole_pitch/2 in X and at the
    // inboard-side row in Y. inboard_dir flips top vs bottom ear.
    y = inboard_dir * fan_screw_y_in_ear;
    for (sx = [-1, 1]) {
        translate([sx * fan_hole_pitch / 2, y, -eps]) {
            cylinder(d = fan_hole_dia, h = ear_t + 2 * eps);
            translate([0, 0, ear_t - fan_screw_chamfer])
                cylinder(d1 = fan_hole_dia,
                         d2 = fan_hole_dia + 2 * fan_screw_chamfer,
                         h = fan_screw_chamfer + eps);
            if (fan_screw_cbore)
                translate([0, 0, ear_t - fan_hole_cbore_h])
                    cylinder(d = fan_hole_cbore_d, h = fan_hole_cbore_h + eps);
        }
    }
}

module ear_front_chamfer() {
    h = front_chamfer;
    iw = ear_w - 2 * h;
    ih = ear_h - 2 * h;
    translate([0, 0, ear_t - h - eps])
        difference() {
            linear_extrude(height = h + 2 * eps)
                offset(r = corner_r) offset(r = -corner_r)
                    square([ear_w, ear_h], center = true);
            hull() {
                linear_extrude(height = eps)
                    offset(r = corner_r) offset(r = -corner_r)
                        square([ear_w, ear_h], center = true);
                translate([0, 0, h + eps])
                    linear_extrude(height = eps)
                        offset(r = corner_r) offset(r = -corner_r)
                            square([iw, ih], center = true);
            }
        }
}

// `inboard_dir`: -1 = top ear (inboard side is the bottom edge in local
// coords), +1 = bottom ear (inboard side is the top edge).
module ear(inboard_dir, frame_variant = false) {
    assert_geom();
    intersection() {
        difference() {
            if (frame_variant)
                ear_frame_blank(inboard_dir);
            else
                ear_blank();
            ear_arch_cutout(inboard_dir);
            ear_rack_holes();
            ear_fan_screw_holes(inboard_dir);
            ear_front_chamfer();
        }
        // Hard-clip to ear footprint (defense in depth).
        translate([0, 0, -1])
            linear_extrude(height = ear_t + 2)
                rounded_profile(ear_w, ear_h, corner_r);
    }
}

// ---- Assembled view (top + grille + fan + bottom in 3U position) --------
module top_in_place(frame_variant = false) {
    translate([0, +U, 0]) ear(-1, frame_variant);
}

module bottom_in_place(frame_variant = false) {
    translate([0, -U, 0]) ear(+1, frame_variant);
}

module ghost_fan() {
    color([0.15, 0.15, 0.15, 0.45])
        translate([-fan_size/2, -fan_size/2, -fan_thickness])
            cube([fan_size, fan_size, fan_thickness]);
}

module ghost_metal_grille() {
    color([0.75, 0.75, 0.8, 0.55])
        translate([-fan_size/2, -fan_size/2, 0])
            difference() {
                cube([fan_size, fan_size, 3]);
                translate([fan_size/2, fan_size/2, -eps])
                    cylinder(d = 116, h = 3 + 2*eps);
            }
}

// ---- Dispatch -----------------------------------------------------------
if (part == "top") {
    ear(-1);
} else if (part == "bottom") {
    ear(+1);
} else if (part == "both") {
    // Lay both ears flat side by side as they would print on the bed.
    translate([0, +ear_h/2 + 4, 0]) ear(-1);
    translate([0, -ear_h/2 - 4, 0]) ear(+1);
} else if (part == "top_assembled") {
    // Show how the two ears bracket the fan + grille in 3U position.
    top_in_place();
    bottom_in_place();
    translate([0, 0, -3]) ghost_metal_grille();
    translate([0, 0, -3]) ghost_fan();
} else if (part == "frame_top") {
    ear(-1, true);
} else if (part == "frame_bottom") {
    ear(+1, true);
} else if (part == "frame_both") {
    translate([0, +ear_h/2 + 4, 0]) ear(-1, true);
    translate([0, -ear_h/2 - 4, 0]) ear(+1, true);
} else if (part == "frame_assembled") {
    top_in_place(true);
    bottom_in_place(true);
    translate([0, 0, -3]) ghost_metal_grille();
    translate([0, 0, -3]) ghost_fan();
}
