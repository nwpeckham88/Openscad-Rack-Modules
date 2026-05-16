// =============================================================================
// 10-inch rack 1U cable/power management suite
// Units: millimeters. OpenSCAD >= 2021.
//
// Parts in this file:
// - front_comb: dense front cable organizer for patch/data leads
// - front_lacing: deeper front organizer for thicker or lower-density cables
// - rear_power: rear-side power loom organizer with wide lanes and strap slots
// - label_tag: flat zip-tie label tag for bundles or lane identification
//
// Print orientation:
// - Print the rack modules face-down on the build plate.
// - Print the label_tag flat on its back.
//
// Support policy:
// - Strongly biased to support-free FDM.
// - No horizontal circular bores, no blind counterbores, no closed rear loops.
// =============================================================================

part = "all_preview"; // [front_comb, front_lacing, rear_power, label_tag, all_preview, envelope]

$fa = 2;
$fs = 0.4;
eps = 0.01;

// ---- Rack standard ------------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;

// ---- Shared faceplate ---------------------------------------------------
face_clear       = 0.5;
face_t           = 4.0;
corner_r         = 4.5;
front_chamfer    = 0.8;
field_margin_x   = 33.0;
guide_margin_y   = 5.2;

// ---- Shared organizer wall / slot params -------------------------------
wall_t           = 2.8;
power_wall_t     = 3.2;
tie_slot_h       = 7.0;
tie_slot_len     = 12.0;
tie_slot_edge_z  = 16.0;
rear_tip_chamfer = 5.0;
wall_fillet_r    = 0.85;
tie_slot_fillet_r = 1.0;
service_slot_fillet_r = 1.2;
rear_bite_fillet_r = 1.0;

// ---- Front comb module --------------------------------------------------
comb_lane_count  = 6;
comb_depth       = 40.0;
comb_open_dia    = 12.0;
comb_open_len    = 26.0;
comb_wall_slot_z = [14.0, 28.0];

// ---- Front lacing module ------------------------------------------------
lacing_lane_count = 3;
lacing_depth      = 58.0;
lacing_open_h     = 17.0;
lacing_rear_bite  = 10.0;
lacing_wall_slot_z = [20.0, 42.0];

// ---- Rear power module --------------------------------------------------
power_lane_count  = 3;
power_depth       = 82.0;
power_window_h    = 22.0;
power_window_w    = 168.0;
power_wall_slot_z = [18.0, 42.0, 66.0];

// ---- QoL accessory ------------------------------------------------------
label_tag_w       = 46.0;
label_tag_h       = 18.0;
label_tag_t       = 1.8;
label_panel_depth = 0.6;
label_slot_w      = 4.0;
label_slot_len    = 12.0;
label_slot_pitch  = 28.0;

// ---- Derived ------------------------------------------------------------
face_w            = rack_width_outer;
face_h_full       = U;
face_h            = face_h_full - face_clear;
guide_h           = face_h - 2 * guide_margin_y;
usable_w          = face_w - 2 * field_margin_x;
max_depth         = max(comb_depth, lacing_depth, power_depth);

module assert_geom() {
    assert(usable_w > 120,
           "Usable field too narrow");
    assert(guide_h > 20,
           "Guide field too short");
    assert(face_t >= 3.0,
           "Faceplate too thin");
    assert(rear_tip_chamfer < guide_h * 0.45,
        "rear_tip_chamfer too large for the lane height");
    assert(lane_w(comb_lane_count, wall_t) > comb_open_dia + 3.0,
           "comb lanes too narrow for dense cable openings");
    assert(lane_w(lacing_lane_count, wall_t) > 34.0,
           "lacing lanes too narrow for thick cable management");
    assert(power_window_w < usable_w - 6.0,
           "rear power window too wide for remaining face webs");
    assert(min(comb_wall_slot_z) > tie_slot_len / 2 + 2.0 &&
        max(comb_wall_slot_z) < comb_depth - tie_slot_len / 2 - 2.0,
        "comb wall slots extend outside the wall depth");
    assert(min(lacing_wall_slot_z) > tie_slot_len / 2 + 2.0 &&
        max(lacing_wall_slot_z) < lacing_depth - tie_slot_len / 2 - 2.0,
        "lacing wall slots extend outside the wall depth");
    assert(min(power_wall_slot_z) > tie_slot_len / 2 + 2.0 &&
        max(power_wall_slot_z) < power_depth - tie_slot_len / 2 - 2.0,
        "power wall slots extend outside the wall depth");
        assert(wall_fillet_r < min(wall_t, power_wall_t) / 2,
            "wall_fillet_r too large for organizer wall thickness");
        assert(tie_slot_fillet_r < min(tie_slot_h, tie_slot_len) / 2,
            "tie_slot_fillet_r too large for tie slot size");
        assert(service_slot_fillet_r < 6.0,
            "service_slot_fillet_r too large for power service windows");
        assert(rear_bite_fillet_r < lacing_rear_bite / 2,
            "rear_bite_fillet_r too large for lacing rear bite depth");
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

// Creates a prism with rounded X/Z edges and straight Y extrusion.
module filleted_xz_prism(x0, y0, z0, prism_w, prism_d, prism_h, fillet_r) {
    assert(prism_w > 0.2 && prism_d > 0.2 && prism_h > 0.2,
           "filleted_xz_prism requires positive dimensions above 0.2 mm in X/Z/Y");

    local_r = max(0.05, min(fillet_r, min(prism_w, prism_d) / 2 - 0.05));

    translate([x0 + prism_w / 2,
               y0,
               z0 + prism_d / 2])
        rotate([-90, 0, 0])
            linear_extrude(height = prism_h)
                rounded_rect_2d(prism_w, prism_d, local_r);
}

module capsule_2d(d, len) {
    hull() {
        translate([0, len / 2 - d / 2]) circle(d = d);
        translate([0, -len / 2 + d / 2]) circle(d = d);
    }
}

function lane_w(count, wall_width) =
    (usable_w - (count + 1) * wall_width) / count;

function lane_center(count, wall_width, lane_index) =
    -usable_w / 2 + wall_width + lane_w(count, wall_width) / 2 +
    lane_index * (lane_w(count, wall_width) + wall_width);

function wall_center(count, wall_width, wall_index) =
    -usable_w / 2 + wall_width / 2 +
    wall_index * (lane_w(count, wall_width) + wall_width);

module faceplate_blank() {
    translate([0, 0, -face_t - eps])
        rounded_plate(face_w, face_h, corner_r, face_t + eps);
}

module rack_ear_holes() {
    for (sx = [-1, 1])
        translate([sx * rack_hole_pitch / 2, 0, -face_t - 2 * eps])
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

module clip_1u_envelope(depth) {
    translate([0, 0, -face_t - depth - 1])
        linear_extrude(height = face_t + depth + 2)
            rounded_rect_2d(face_w, face_h, corner_r);
}

module envelope_wire(depth = max_depth) {
    color([0.9, 0.2, 0.2, 0.3])
        difference() {
            translate([0, 0, -face_t - depth])
                linear_extrude(height = face_t + depth)
                    rounded_rect_2d(face_w, face_h, corner_r);
            translate([0, 0, -face_t - depth - eps])
                linear_extrude(height = face_t + depth + 2 * eps)
                    rounded_rect_2d(face_w - 2.0, face_h - 2.0, max(0.1, corner_r - 1.0));
        }
}

module organizer_wall(x_center, local_wall_t, depth, slot_positions = []) {
    difference() {
        union() {
            filleted_xz_prism(x_center - local_wall_t / 2,
                              -guide_h / 2,
                              -face_t - depth,
                              local_wall_t,
                              depth + eps,
                              guide_h,
                              wall_fillet_r);
            // A shallow rear taper softens the cable exit and stays well inside
            // conservative support-free FDM overhang limits.
            hull() {
                filleted_xz_prism(x_center - local_wall_t / 2,
                                  -guide_h / 2,
                                  -face_t - rear_tip_chamfer,
                                  local_wall_t,
                                  rear_tip_chamfer + eps,
                                  guide_h,
                                  wall_fillet_r);
                filleted_xz_prism(x_center - local_wall_t / 2,
                                  -guide_h / 2,
                                  -face_t - depth,
                                  local_wall_t,
                                  eps,
                                  max(guide_h - 2 * rear_tip_chamfer, guide_h * 0.55),
                                  wall_fillet_r);
            }
        }

        for (slot_z = slot_positions)
            translate([x_center,
                       0,
                       -face_t - slot_z])
                rotate([0, 90, 0])
                    linear_extrude(height = local_wall_t + 2 * eps, center = true)
                        rounded_rect_2d(tie_slot_len,
                                        tie_slot_h,
                                        tie_slot_fillet_r);
    }
}

module wall_pack(lane_count, local_wall_t, depth, slot_positions = []) {
    for (wall_index = [0 : lane_count])
        organizer_wall(wall_center(lane_count, local_wall_t, wall_index),
                       local_wall_t,
                       depth,
                       slot_positions);
}

module front_comb_openings() {
    open_len = min(comb_open_len, guide_h - 3.5);
    for (lane_index = [0 : comb_lane_count - 1])
        translate([lane_center(comb_lane_count, wall_t, lane_index),
                   0,
                   -face_t - 2 * eps])
            linear_extrude(height = face_t + 4 * eps)
                capsule_2d(comb_open_dia, open_len);
}

module front_lacing_openings() {
    lane_width = lane_w(lacing_lane_count, wall_t);
    open_w = min(lane_width - 4.0, lane_width * 0.82);

    for (lane_index = [0 : lacing_lane_count - 1])
        translate([lane_center(lacing_lane_count, wall_t, lane_index),
                   0,
                   -face_t - 2 * eps])
            linear_extrude(height = face_t + 4 * eps)
                rotate(90)
                    capsule_2d(lacing_open_h, open_w);
}

module rear_power_opening() {
    translate([0, 0, -face_t - 2 * eps])
        linear_extrude(height = face_t + 4 * eps)
            rotate(90)
                capsule_2d(power_window_h, power_window_w);
}

module comb_module() {
    assert_geom();
    intersection() {
        difference() {
            union() {
                faceplate_blank();
                wall_pack(comb_lane_count, wall_t, comb_depth, comb_wall_slot_z);
            }
            rack_ear_holes();
            front_comb_openings();
            front_chamfer_cutter();
        }
        clip_1u_envelope(comb_depth);
    }
}

module lacing_module() {
    assert_geom();
    intersection() {
        difference() {
            union() {
                faceplate_blank();
                wall_pack(lacing_lane_count, wall_t, lacing_depth, lacing_wall_slot_z);
            }
            rack_ear_holes();
            front_lacing_openings();
            front_chamfer_cutter();

            // Shallow rear bite lightens the module and leaves more finger room
            // for thick bundles while keeping every underside at 45 degrees or less.
            for (lane_index = [0 : lacing_lane_count - 1]) {
                lane_width = lane_w(lacing_lane_count, wall_t);
                bite_w = lane_width - 6.0;
                bite_h = guide_h - 8.0;

                filleted_xz_prism(lane_center(lacing_lane_count, wall_t, lane_index) - bite_w / 2,
                                  -bite_h / 2,
                                  -face_t - lacing_depth,
                                  bite_w,
                                  lacing_rear_bite + eps,
                                  bite_h,
                                  rear_bite_fillet_r);
            }
        }
        clip_1u_envelope(lacing_depth);
    }
}

module rear_power_module() {
    assert_geom();
    intersection() {
        difference() {
            union() {
                faceplate_blank();
                wall_pack(power_lane_count, power_wall_t, power_depth, power_wall_slot_z);
            }
            rack_ear_holes();
            rear_power_opening();
            front_chamfer_cutter();

            // Larger service windows near the front keep AC cords from scraping.
            for (wall_index = [0 : power_lane_count])
                translate([wall_center(power_lane_count, power_wall_t, wall_index),
                           0,
                           -face_t - tie_slot_edge_z])
                    rotate([0, 90, 0])
                        linear_extrude(height = power_wall_t + 2 * eps, center = true)
                            rounded_rect_2d(18.0,
                                            12.0,
                                            service_slot_fillet_r);
        }
        clip_1u_envelope(power_depth);
    }
}

module label_tag() {
    difference() {
        rounded_plate(label_tag_w, label_tag_h, 2.5, label_tag_t);

        translate([0, 0, label_tag_t - label_panel_depth])
            linear_extrude(height = label_panel_depth + eps)
                rounded_rect_2d(label_tag_w - 8.0,
                                label_tag_h - 6.0,
                                1.4);

        for (sx = [-1, 1])
            translate([sx * label_slot_pitch / 2,
                       0,
                       -eps])
                linear_extrude(height = label_tag_t + 2 * eps)
                    capsule_2d(label_slot_w, label_slot_len);
    }
}

module print_oriented() {
    // Face-down export: front face on the build plate, organizers grow upward.
    rotate([180, 0, 0]) children();
}

module all_preview() {
    translate([0, 64, 0]) comb_module();
    lacing_module();
    translate([0, -64, 0]) rear_power_module();
    translate([0, -106, 0]) label_tag();
}

// ---- Dispatch -----------------------------------------------------------
if (part == "front_comb") {
    print_oriented() comb_module();
} else if (part == "front_lacing") {
    print_oriented() lacing_module();
} else if (part == "rear_power") {
    print_oriented() rear_power_module();
} else if (part == "label_tag") {
    label_tag();
} else if (part == "all_preview") {
    all_preview();
} else if (part == "envelope") {
    envelope_wire();
} else {
    all_preview();
}