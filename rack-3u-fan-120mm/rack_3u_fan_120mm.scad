// =============================================================================
// 3U 10-inch rack module: 120 mm fan + sandwiched user-supplied metal grille
// Units: millimeters. OpenSCAD >= 2021.
//
// Stack (front -> rear, +Z is front):
//   faceplate (printed)        -- 4.0 mm
//   metal grille (your part)   -- grille_t (sits in front pocket of sleeve)
//   sleeve / duct (printed)    -- surrounds fan body
//   fan body                   -- 25 mm    (sits in rear pocket of sleeve)
//
// 4x M4x35 socket-head screws from the front clamp the stack and thread
// into the fan's own corner holes.
//
// 3U envelope: hard-clipped by intersection() so nothing can ever stick out.
// Rack holes: full EIA-310 9-per-side pattern (3 per U).
// =============================================================================

part = "module"; // [module, face, all, envelope]

$fa = 2; $fs = 0.4; eps = 0.01;

// ---- 10" rack standard --------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;
eia_offsets_in_U = [6.35, 22.225, 38.10];   // EIA-310, 3 per U

// ---- Faceplate ----------------------------------------------------------
U_count          = 3;
faceplate_w      = rack_width_outer;
faceplate_h_full = U_count * U;             // 133.35
face_clear       = 0.5;
faceplate_h      = faceplate_h_full - face_clear; // 132.85
faceplate_t      = 4.0;
corner_r         = 6.0;
front_chamfer    = 0.8;

// ---- Fan ----------------------------------------------------------------
fan_size         = 120.0;
fan_thickness    = 25.0;
fan_hole_pitch   = 105.0;
fan_hole_dia     = 4.5;          // M4 clearance
fan_bore_dia     = 116.0;        // visible aperture
fan_bore_chamfer = 1.5;

// ---- Metal grille (user-supplied, 120 mm with 105 mm M4 holes) ----------
grille_t          = 3.0;
grille_pocket_clr = 0.4;

// ---- Sleeve / duct ------------------------------------------------------
sleeve_size      = fan_size + 6.0;          // 126 mm  (fits in 132.85)
sleeve_corner_r  = 4.0;
fan_pocket_clr   = 0.6;
fan_pocket_size  = fan_size + fan_pocket_clr;
sleeve_d         = grille_t + fan_thickness; // 28 mm
bore_dia         = fan_size + 0.6;

// ---- Sanity -------------------------------------------------------------
module assert_envelope() {
    assert(sleeve_size <= faceplate_h - 2,
           str("Sleeve ", sleeve_size, " > 3U inner ", faceplate_h - 2));
    assert(fan_hole_pitch + fan_hole_dia + 2 <= sleeve_size,
           "Fan screws pierce sleeve edge");
    assert(fan_bore_dia < fan_pocket_size,
           "Bore larger than fan pocket");
}

// ---- Helpers ------------------------------------------------------------
module rounded_plate(w, h, r, t) {
    linear_extrude(height = t)
        offset(r = r) offset(r = -r)
            square([w, h], center = true);
}

function rack_hole_y_list() = [
    for (u = [0 : U_count - 1])
        for (off = eia_offsets_in_U)
            -faceplate_h_full / 2 + u * U + off
];

// ---- Faceplate features -------------------------------------------------
module faceplate_blank() {
    rounded_plate(faceplate_w, faceplate_h, corner_r, faceplate_t);
}

module rack_ear_holes() {
    for (sx = [-1, 1], y = rack_hole_y_list())
        translate([sx * rack_hole_pitch / 2, y, -eps])
            cylinder(d = rack_hole_dia, h = faceplate_t + 2 * eps);
}

module fan_screw_holes() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * fan_hole_pitch / 2,
                   sy * fan_hole_pitch / 2,
                   -sleeve_d - eps])
            cylinder(d = fan_hole_dia,
                     h = faceplate_t + sleeve_d + 2 * eps);
}

module fan_inlet_bore() {
    translate([0, 0, -eps])
        cylinder(d = fan_bore_dia, h = faceplate_t + 2 * eps);
    translate([0, 0, faceplate_t - fan_bore_chamfer])
        cylinder(d1 = fan_bore_dia,
                 d2 = fan_bore_dia + 2 * fan_bore_chamfer,
                 h  = fan_bore_chamfer + eps);
}

// ---- Sleeve --------------------------------------------------------------
module sleeve_solid() {
    translate([0, 0, -sleeve_d])
        linear_extrude(height = sleeve_d)
            offset(r = sleeve_corner_r) offset(r = -sleeve_corner_r)
                square([sleeve_size, sleeve_size], center = true);
}

module sleeve_cavities() {
    // Front pocket: square recess for the metal grille (against faceplate).
    translate([0, 0, -grille_t])
        linear_extrude(height = grille_t + eps)
            square([fan_size + grille_pocket_clr,
                    fan_size + grille_pocket_clr], center = true);

    // Rear pocket: square recess for the fan body, accessed from the back.
    translate([0, 0, -sleeve_d - eps])
        linear_extrude(height = fan_thickness + eps)
            square([fan_pocket_size, fan_pocket_size], center = true);

    // Through duct bore (round opening visible from the front).
    translate([0, 0, -sleeve_d - eps])
        cylinder(d = bore_dia, h = sleeve_d + 2 * eps);
}

module sleeve() {
    difference() { sleeve_solid(); sleeve_cavities(); }
}

// ---- Front chamfer (hull-based) -----------------------------------------
module front_edge_chamfer_cutter() {
    h = front_chamfer;
    iw = faceplate_w - 2 * h;
    ih = faceplate_h - 2 * h;
    translate([0, 0, faceplate_t - h - eps])
        difference() {
            linear_extrude(height = h + 2 * eps)
                offset(r = corner_r) offset(r = -corner_r)
                    square([faceplate_w, faceplate_h], center = true);
            hull() {
                linear_extrude(height = eps)
                    offset(r = corner_r) offset(r = -corner_r)
                        square([faceplate_w, faceplate_h], center = true);
                translate([0, 0, h + eps])
                    linear_extrude(height = eps)
                        offset(r = corner_r) offset(r = -corner_r)
                            square([iw, ih], center = true);
            }
        }
}

// ---- Assembly with hard envelope clip -----------------------------------
module fan_module() {
    assert_envelope();
    intersection() {
        difference() {
            union() { faceplate_blank(); sleeve(); }
            fan_inlet_bore();
            rack_ear_holes();
            fan_screw_holes();
            front_edge_chamfer_cutter();
        }
        translate([0, 0, -sleeve_d - 1])
            linear_extrude(height = faceplate_t + sleeve_d + 2)
                offset(r = corner_r) offset(r = -corner_r)
                    square([faceplate_w, faceplate_h], center = true);
    }
}

// ---- Visuals ------------------------------------------------------------
module ghost_fan() {
    color([0.15, 0.15, 0.15, 0.45])
        translate([-fan_size / 2, -fan_size / 2, -sleeve_d])
            cube([fan_size, fan_size, fan_thickness]);
}

module ghost_metal_grille() {
    color([0.75, 0.75, 0.8, 0.6])
        translate([-fan_size / 2, -fan_size / 2, -grille_t])
            difference() {
                cube([fan_size, fan_size, grille_t]);
                translate([fan_size / 2, fan_size / 2, -eps])
                    cylinder(d = fan_bore_dia, h = grille_t + 2 * eps);
            }
}

module envelope_wire() {
    color([1, 0.2, 0.2, 0.7])
        translate([0, 0, -sleeve_d - 2])
            linear_extrude(height = 0.3)
                difference() {
                    offset(r = corner_r) offset(r = -corner_r)
                        square([faceplate_w, faceplate_h], center = true);
                    offset(r = corner_r) offset(r = -corner_r)
                        square([faceplate_w - 1, faceplate_h - 1], center = true);
                }
}

// ---- Dispatch -----------------------------------------------------------
if (part == "module") fan_module();
else if (part == "face") {
    difference() {
        faceplate_blank();
        rack_ear_holes();
        fan_inlet_bore();
        front_edge_chamfer_cutter();
    }
} else if (part == "all") {
    fan_module();
    ghost_metal_grille();
    ghost_fan();
} else if (part == "envelope") {
    fan_module();
    envelope_wire();
}
