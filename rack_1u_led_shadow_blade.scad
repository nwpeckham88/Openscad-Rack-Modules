// =============================================================================
// 10-inch rack 1U LED shadow-blade module
// Units: millimeters. OpenSCAD >= 2021.
//
// Purpose:
// - Full-width 1U LED module for a 10-inch rack
// - Subtle neo-noir light composition: one primary blade plus two offset accents
// - Open-top rear light wells sized for adhesive LED strips and separate light blades
// - Light blades are intended to be bonded from the rear with thin tape or adhesive
//
// Print strategy:
// - Print the module with the front face on the bed for the cleanest visible finish
// - Print the light_blade part flat in translucent PETG/ASA or as a diffuser master
// - Rear wells are open upward to avoid support-requiring roofs
// =============================================================================

part = "all_preview"; // [module, light_blade, all_preview, envelope]

$fa = 2;
$fs = 0.4;
eps = 0.01;

// ---- Rack standard ------------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.6;
U                = 44.45;
eia_offsets_in_U = [6.35, 22.225, 38.10];

// ---- Faceplate ----------------------------------------------------------
face_clear       = 0.5;
face_t           = 4.0;
corner_r         = 5.0;
front_chamfer    = 0.8;
slot_chamfer     = 0.8;

// ---- Light field style --------------------------------------------------
primary_slot = [12.0, 4.5, 124.0, 7.0, 10.0, 4.0];
accent_slot_a = [-67.0, -7.8, 38.0, 5.0, 7.0, 3.5];
accent_slot_b = [86.0, -11.5, 16.0, 4.2, 6.0, 3.0];

slot_defs = [primary_slot, accent_slot_a, accent_slot_b];

well_depth       = 14.0;
well_wall        = 2.2;
well_margin_x    = 6.0;
blade_overlap    = 2.0;
blade_t          = 1.4;
blade_clear      = 0.40;

// ---- Derived ------------------------------------------------------------
face_w           = rack_width_outer;
face_h_full      = U;
face_h           = face_h_full - face_clear;
module_depth     = face_t + well_depth;

function slot_x(slot_def) = slot_def[0];
function slot_y(slot_def) = slot_def[1];
function slot_len(slot_def) = slot_def[2];
function slot_h(slot_def) = slot_def[3];
function slot_brow(slot_def) = slot_def[4];
function slot_skirt(slot_def) = slot_def[5];

function well_w(slot_def) = slot_len(slot_def) + 2 * well_margin_x;
function well_h(slot_def) = slot_h(slot_def) + slot_brow(slot_def) + slot_skirt(slot_def);
function well_center_y(slot_def) = slot_y(slot_def) + (slot_brow(slot_def) - slot_skirt(slot_def)) / 2;
function blade_w(slot_def) = slot_len(slot_def) + 2 * blade_overlap;
function blade_h(slot_def) = slot_h(slot_def) + 2 * blade_overlap;
function blade_center_y(slot_def) = well_center_y(slot_def);

module assert_geom() {
    for (slot_def = slot_defs) {
        assert(abs(slot_x(slot_def)) + slot_len(slot_def) / 2 < face_w / 2 - 30,
               "A light slot extends too close to the rack ear region");
        assert(abs(well_center_y(slot_def)) + well_h(slot_def) / 2 < face_h / 2 - 2.0,
               "A rear light well exceeds the 1U faceplate height");
        assert(blade_w(slot_def) < well_w(slot_def) - 2 * well_wall,
               "Blade insert is wider than the inner light well");
         assert(abs(blade_center_y(slot_def) - well_center_y(slot_def)) + blade_h(slot_def) / 2
             < (well_h(slot_def) - 2 * well_wall) / 2,
             "Blade insert is taller than the inner light well");
    }
    assert(well_depth >= 10.0,
           "well_depth is too shallow for practical LED strip access");
}

// ---- Helpers ------------------------------------------------------------
module rounded_rect_2d(w, h, r) {
    offset(r = r) offset(r = -r)
        square([w, h], center = true);
}

module rounded_plate(w, h, r, t) {
    linear_extrude(height = t)
        rounded_rect_2d(w, h, r);
}

module capsule_2d(d, len) {
    hull() {
        translate([0, len / 2 - d / 2]) circle(d = d);
        translate([0, -len / 2 + d / 2]) circle(d = d);
    }
}

module slot_shape_2d(slot_def) {
    translate([slot_x(slot_def), slot_y(slot_def)])
        rotate(90)
            capsule_2d(slot_h(slot_def), slot_len(slot_def));
}

module well_outer_2d(slot_def) {
    translate([slot_x(slot_def), well_center_y(slot_def)])
        rounded_rect_2d(well_w(slot_def), well_h(slot_def), 2.6);
}

module well_inner_2d(slot_def) {
    translate([slot_x(slot_def), well_center_y(slot_def)])
        rounded_rect_2d(well_w(slot_def) - 2 * well_wall,
                        well_h(slot_def) - 2 * well_wall,
                        1.8);
}

function rack_hole_y_list() = [for (off = eia_offsets_in_U) -face_h_full / 2 + off];

module faceplate_blank() {
    rounded_plate(face_w, face_h, corner_r, face_t);
}

module rack_ear_holes() {
    for (sx = [-1, 1], y = rack_hole_y_list())
        translate([sx * rack_hole_pitch / 2, y, -eps])
            cylinder(d = rack_hole_dia, h = face_t + 2 * eps);
}

module front_chamfer_cutter() {
    h = front_chamfer;
    iw = face_w - 2 * h;
    ih = face_h - 2 * h;
    translate([0, 0, -eps])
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

module slot_field_2d() {
    union() {
        for (slot_def = slot_defs)
            slot_shape_2d(slot_def);
    }
}

module slot_field_cut() {
    translate([0, 0, -eps])
        linear_extrude(height = face_t + 2 * eps)
            slot_field_2d();
}

module slot_front_chamfer() {
    translate([0, 0, -eps])
        linear_extrude(height = slot_chamfer + eps)
            union() {
                for (slot_def = slot_defs)
                    offset(r = slot_chamfer * 0.55)
                        slot_shape_2d(slot_def);
            }
}

module rear_light_wells() {
    for (slot_def = slot_defs)
        translate([0, 0, face_t])
            linear_extrude(height = well_depth)
                difference() {
                    well_outer_2d(slot_def);
                    well_inner_2d(slot_def);
                }
}

module led_wire_relief() {
    for (slot_def = slot_defs) {
        notch_w = min(8.0, slot_len(slot_def) * 0.35);
        x_pos = slot_x(slot_def) + slot_len(slot_def) / 2 - notch_w / 2 - 3.0;
        y_pos = well_center_y(slot_def) + well_h(slot_def) / 2 - well_wall / 2;

        translate([x_pos, y_pos, face_t + well_depth / 2])
            cube([notch_w, well_wall + 2 * eps, well_depth + 2 * eps], center = true);
    }
}

module module_core() {
    assert_geom();
    intersection() {
        difference() {
            union() {
                faceplate_blank();
                rear_light_wells();
            }
            rack_ear_holes();
            slot_field_cut();
            slot_front_chamfer();
            front_chamfer_cutter();
            led_wire_relief();
        }

        linear_extrude(height = module_depth + 1.0)
            rounded_rect_2d(face_w, face_h, corner_r);
    }
}

// ---- Light blades -------------------------------------------------------
module blade_piece_2d(slot_def) {
    translate([0, blade_center_y(slot_def) - slot_y(slot_def)])
        offset(r = blade_overlap)
            slot_shape_2d(slot_def);
}

module light_blade_set() {
    translate([0, 0, 0])
        linear_extrude(height = blade_t)
            union() {
                translate([0, 0]) blade_piece_2d(primary_slot);
                translate([0, -20.0]) blade_piece_2d(accent_slot_a);
                translate([0, 20.0]) blade_piece_2d(accent_slot_b);
            }
}

module installed_blades_preview() {
    color([0.70, 0.92, 0.98, 0.55])
        translate([0, 0, face_t + blade_clear])
            linear_extrude(height = blade_t)
                union() {
                    blade_piece_2d(primary_slot);
                    blade_piece_2d(accent_slot_a);
                    blade_piece_2d(accent_slot_b);
                }
}

module envelope_wire() {
    color([0.9, 0.2, 0.2, 0.3])
        translate([-face_w / 2, -face_h / 2, 0])
            difference() {
                cube([face_w, face_h, module_depth], center = false);
                translate([1.2, 1.2, 1.2])
                    cube([face_w - 2.4, face_h - 2.4, module_depth - 2.4], center = false);
            }
}

module all_preview() {
    color([0.10, 0.11, 0.13, 1.0])
        module_core();
    installed_blades_preview();
}

// ---- Dispatch -----------------------------------------------------------
if (part == "module") {
    module_core();
} else if (part == "light_blade") {
    light_blade_set();
} else if (part == "all_preview") {
    all_preview();
} else if (part == "envelope") {
    envelope_wire();
} else {
    all_preview();
}