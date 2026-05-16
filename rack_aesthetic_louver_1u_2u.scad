// =============================================================================
// 10-inch rack decorative fascia: configurable 1U or 2U louver module
// Units: millimeters. OpenSCAD >= 2021.
//
// Purpose:
// - Aesthetic front panel for a 10-inch server rack
// - Optional passive airflow through diagonal louver slots
// - Tunable as either a 1U or 2U single-piece faceplate
//
// Printing:
// - Print face-down on the bed for the cleanest visible front surface
// - Designed for FDM in ABS, ASA, PETG, or PA-CF
// =============================================================================

part = "module"; // [module, face, envelope]

$fa = 2;
$fs = 0.4;
eps = 0.01;

// ---- Rack standard ------------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;
eia_offsets_in_U = [6.35, 22.225, 38.10];

// ---- Main configuration -------------------------------------------------
u_count          = 2;      // [1, 2]
face_clear       = 0.5;
face_t           = 4.0;
corner_r         = 5.0;
front_chamfer    = 0.8;

// ---- Decorative field ---------------------------------------------------
recess_t         = 1.4;
field_margin_x   = 38.0;
field_margin_y   = 8.0;
frame_web        = 4.0;
spine_w          = 12.0;
field_corner_r   = 3.0;
pocket_corner_r  = 2.4;
band_count       = 3;
band_gap         = 5.5;

slot_w           = 6.0;
slot_h           = 24.0;
slot_pitch_y     = 14.0;
slot_angle       = 18.0;
slot_chamfer     = 0.8;
slot_edge_web    = 3.2;

// ---- Optional rear light pocket ----------------------------------------
light_pocket     = false;
light_pocket_t   = 1.2;
light_pocket_clr = 2.5;

// ---- Derived ------------------------------------------------------------
face_w           = rack_width_outer;
face_h_full      = u_count * U;
face_h           = face_h_full - face_clear;
field_margin_y_eff = (u_count == 1) ? 5.5 : field_margin_y;
field_w          = face_w - 2 * field_margin_x;
field_h          = face_h - 2 * field_margin_y_eff;
spine_w_eff      = (u_count == 1) ? 10.0 : spine_w;
band_count_eff   = (u_count == 1) ? 2 : band_count;
slot_h_eff       = (u_count == 1) ? 15.5 : slot_h;
slot_pitch_y_eff = (u_count == 1) ? 10.5 : slot_pitch_y;

module assert_geom() {
    assert(u_count == 1 || u_count == 2,
           "u_count must be 1 or 2");
    assert(field_w > 2 * frame_web + spine_w_eff + 20,
           "Decorative field too narrow for spine and louvers");
    assert(field_h > 2 * frame_web + slot_h_eff + 2,
           "Decorative field too short");
    assert(recess_t < face_t - 1.0,
           "Recess too deep for face thickness");
        assert(!light_pocket || (recess_t + light_pocket_t < face_t - 1.0),
            "Combined recess and light pocket depths leave too little material");
    assert(slot_w > 2.0,
           "slot_w too small to print reliably");
    assert(band_w() > slot_w + 2 * slot_edge_web,
            "Bands too narrow for the requested slot and web sizes");
}

// ---- Helpers ------------------------------------------------------------
module rounded_plate(w, h, r, t) {
    linear_extrude(height = t)
        offset(r = r) offset(r = -r)
            square([w, h], center = true);
}

module rounded_rect_2d(w, h, r) {
    offset(r = r) offset(r = -r)
        square([w, h], center = true);
}

module capsule_2d(w, h) {
    hull() {
        translate([0, h/2 - w/2]) circle(d = w);
        translate([0, -h/2 + w/2]) circle(d = w);
    }
}

function rack_hole_y_list() = [
    for (u_index = [0 : u_count - 1])
        for (off = eia_offsets_in_U)
            -face_h_full / 2 + u_index * U + off
];

function band_x_centers() = [
    let(total_band_w = field_w / 2 - spine_w_eff / 2 - frame_web,
        band_w = (total_band_w - (band_count_eff - 1) * band_gap) / band_count_eff)
    for (band_index = [0 : band_count_eff - 1])
        spine_w_eff / 2 + frame_web + band_w / 2 +
        band_index * (band_w + band_gap)
];

function band_w() =
    (field_w / 2 - spine_w_eff / 2 - frame_web - (band_count_eff - 1) * band_gap) / band_count_eff;

function slot_count_y() =
    max(2, floor((field_h - 2 * frame_web - slot_h_eff) / slot_pitch_y_eff) + 1);

function slot_y_center(slot_index) =
    -((slot_count_y() - 1) * slot_pitch_y_eff) / 2 + slot_index * slot_pitch_y_eff;

module faceplate_blank() {
    translate([0, 0, -face_t - eps])
        rounded_plate(face_w, face_h, corner_r, face_t + eps);
}

module rack_ear_holes() {
    for (sx = [-1, 1], y = rack_hole_y_list())
        translate([sx * rack_hole_pitch / 2, y, -face_t - 2 * eps])
            cylinder(d = rack_hole_dia, h = face_t + 4 * eps);
}

module front_chamfer_cutter() {
    h = front_chamfer;
    iw = face_w - 2 * h;
    ih = face_h - 2 * h;
    translate([0, 0, -h - eps])
        difference() {
            linear_extrude(height = h + 2 * eps)
                rounded_rect_2d(face_w, face_h, corner_r);
            hull() {
                linear_extrude(height = eps)
                    rounded_rect_2d(face_w, face_h, corner_r);
                translate([0, 0, h + eps])
                    linear_extrude(height = eps)
                        rounded_rect_2d(iw, ih, max(0.1, corner_r - h * 0.5));
            }
        }
}

module field_recess() {
    translate([0, 0, -recess_t - eps])
        linear_extrude(height = recess_t + 2 * eps)
            rounded_rect_2d(field_w, field_h, field_corner_r);
}

module rear_light_pocket() {
    if (light_pocket)
        translate([0, 0, -face_t - eps])
            linear_extrude(height = light_pocket_t + eps)
                rounded_rect_2d(field_w - 2 * light_pocket_clr,
                                field_h - 2 * light_pocket_clr,
                                pocket_corner_r);
}

module louver_slot_2d() {
    rotate(slot_angle)
        capsule_2d(slot_w, slot_h_eff);
}

module louver_band_2d(x_center, mirror_x = false) {
    local_band_w = band_w();
    clip_w = local_band_w - 2 * slot_edge_web;
    clip_h = field_h - 2 * frame_web;

    intersection() {
        translate([mirror_x ? -x_center : x_center, 0])
            square([clip_w, clip_h], center = true);
        union() {
            for (slot_index = [0 : slot_count_y() - 1]) {
                y = slot_y_center(slot_index);
                x_skew = ((slot_index % 2 == 0) ? -1 : 1) * 1.6;
                translate([mirror_x ? -(x_center + x_skew) : (x_center + x_skew), y])
                    mirror([mirror_x ? 1 : 0, 0, 0])
                        louver_slot_2d();
            }
        }
    }
}

module decorative_cutouts() {
    linear_extrude(height = face_t + 2 * eps)
        union() {
            for (x_center = band_x_centers()) {
                louver_band_2d(x_center, false);
                louver_band_2d(x_center, true);
            }
        }
}

module decorative_slot_chamfers() {
    translate([0, 0, -slot_chamfer])
        linear_extrude(height = slot_chamfer + eps, scale = 1.08)
            union() {
                for (x_center = band_x_centers()) {
                    louver_band_2d(x_center, false);
                    louver_band_2d(x_center, true);
                }
            }
}

module clip_envelope() {
    translate([0, 0, -face_t - 1])
        linear_extrude(height = face_t + 2)
            rounded_rect_2d(face_w, face_h, corner_r);
}

module envelope_wire() {
    color([0.9, 0.2, 0.2, 0.3])
        difference() {
            translate([0, 0, -face_t])
                rounded_plate(face_w, face_h, corner_r, face_t);
            translate([0, 0, -face_t - eps])
                linear_extrude(height = face_t + 2 * eps)
                    rounded_rect_2d(face_w - 2.0, face_h - 2.0, max(0.1, corner_r - 1.0));
        }
}

module decor_module() {
    assert_geom();
    intersection() {
        difference() {
            faceplate_blank();
            rack_ear_holes();
            field_recess();
            rear_light_pocket();
            translate([0, 0, -face_t - eps]) decorative_cutouts();
            decorative_slot_chamfers();
            front_chamfer_cutter();
        }
        clip_envelope();
    }
}

// ---- Dispatch -----------------------------------------------------------
if (part == "module") {
    decor_module();
} else if (part == "face") {
    difference() {
        faceplate_blank();
        rack_ear_holes();
        front_chamfer_cutter();
    }
} else if (part == "envelope") {
    envelope_wire();
} else {
    decor_module();
}