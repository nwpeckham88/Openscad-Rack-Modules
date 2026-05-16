// =============================================================================
// 10-inch rack 1U dual-cased SBC shelf
// Units: millimeters. OpenSCAD >= 2021.
//
// Target use:
// - One Rock Pi 4B in a case
// - One Orange Pi 5 in a case
// - No board-level mounting holes; retention uses bay guides + tie straps
//
// Port-orientation intent from user layout:
// - Rock Pi case: USB/Ethernet service edge + mirrored aux edge on RIGHT
// - Orange Pi case: USB/Ethernet service edge + mirrored aux edge on LEFT
//
// Print orientation:
// - Print face-down (faceplate on build plate) for clean front finish.
//
// Support policy:
// - Strong support-free bias (open-top tray, no trapped roofs, no buried bores).
// =============================================================================

part = "module"; // [module, preview, envelope]

$fa = 2;
$fs = 0.4;
eps = 0.01;

// ---- Rack standard ------------------------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;

// ---- Face / tray shell --------------------------------------------------
face_clear       = 0.5;
face_t           = 4.0;
corner_r         = 4.5;
front_chamfer    = 0.8;

tray_w           = 219.0;
tray_h           = U - 2.0;
tray_depth_min   = 140.0;
tray_wall_t      = 2.6;
tray_floor_t     = 2.8;
rear_wall_t      = 2.6;

// ---- Case envelope parameters ------------------------------------------
// These are case footprints in tray coordinates:
// - _w is left/right span across the rack (X)
// - _d is front/back span into the rack (Z)
// Adjust these to your exact case measurements.
// Defaults target typical aluminum/plastic enclosure footprints.
rock_case_w      = 72.0;
rock_case_d      = 102.0;
rock_case_h      = 31.0;

orange_case_w    = 75.0;
orange_case_d    = 105.0;
orange_case_h    = 31.0;

case_xz_clear    = 1.2;
case_y_clear     = 1.4;

// ---- Layout -------------------------------------------------------------
bay_gap          = 14.0;
case_front_gap   = 10.0;
rear_cable_clear = 14.0;

guide_wall_t     = 2.2;
guide_h          = 8.0;
front_tab_d      = 10.0;
front_tab_w      = 10.0;
guide_fillet_r   = 0.9;
spine_fillet_r   = 0.8;

// Port-side auxiliary relief depth in each bay guide.
aux_relief_d     = 34.0;

// Rock: aux edge on right, Orange: aux edge on left.
rock_aux_dir     = 1;   // 1 = +X side, -1 = -X side
orange_aux_dir   = -1;

// ---- Front service openings --------------------------------------------
service_h        = 13.0;
service_w_scale  = 0.62;
service_y_offset = 10.0;

center_aux_h     = 10.0;
center_aux_y_lift = 6.0;

// ---- Tie strap slots ----------------------------------------------------
strap_slot_len   = 14.0;
strap_slot_w     = 4.4;
strap_slot_fillet_r = 1.0;

// ---- Derived ------------------------------------------------------------
face_w           = rack_width_outer;
face_h_full      = U;
face_h           = face_h_full - face_clear;

inner_w          = tray_w - 2 * tray_wall_t;
slot_floor_y     = -tray_h / 2 + tray_floor_t;

rock_slot_w      = rock_case_w + 2 * case_xz_clear;
orange_slot_w    = orange_case_w + 2 * case_xz_clear;
rock_slot_d      = rock_case_d + 2 * case_xz_clear;
orange_slot_d    = orange_case_d + 2 * case_xz_clear;

rock_bay_w       = rock_slot_w + 2 * guide_wall_t;
orange_bay_w     = orange_slot_w + 2 * guide_wall_t;

rock_center_x    = -(bay_gap / 2 + rock_bay_w / 2);
orange_center_x  =  (bay_gap / 2 + orange_bay_w / 2);

required_depth   = case_front_gap + max(rock_slot_d, orange_slot_d) + rear_cable_clear;
tray_depth       = max(tray_depth_min, required_depth);

slot_front_z     = -face_t - case_front_gap;
rock_slot_back_z = slot_front_z - rock_slot_d;
orange_slot_back_z = slot_front_z - orange_slot_d;

service_y        = slot_floor_y + service_y_offset;
rock_service_w   = max(26.0, rock_case_w * service_w_scale);
orange_service_w = max(26.0, orange_case_w * service_w_scale);
center_aux_w     = max(8.0, bay_gap - 2.0);

// ---- Assertions ---------------------------------------------------------
module assert_geom() {
    assert(rock_bay_w + orange_bay_w + bay_gap < inner_w - 1.0,
           "Tray inner width too narrow for both cased SBC bays");
        assert(max(rock_case_h, orange_case_h) + case_y_clear < tray_h - tray_floor_t,
           "Case height exceeds 1U tray vertical allowance");
    assert(tray_depth > case_front_gap + max(rock_slot_d, orange_slot_d) + rear_wall_t,
           "Tray depth too short for case depth + rear clearance");
    assert(guide_h < max(rock_case_h, orange_case_h) * 0.55,
           "Guide walls are too tall; they may block cased connectors");
    assert(abs(service_y) + service_h / 2 < face_h / 2 - 1.0,
           "Front service windows exceed faceplate height");
    assert(rack_hole_pitch + rack_hole_dia < face_w - 8.0,
           "Rack hole pitch too large for the selected faceplate width");
        assert(guide_fillet_r < guide_wall_t / 2,
            "guide_fillet_r must be less than half the guide wall thickness");
        assert(strap_slot_fillet_r < min(strap_slot_len, strap_slot_w) / 2,
            "strap_slot_fillet_r is too large for the strap slot dimensions");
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

// Creates a prism with rounded X/Z edges and straight Y extrusion.
// Fillet radius is clamped so narrow features still render robustly.
module filleted_xz_prism(x0, y0, z0, prism_w, prism_d, prism_h, fillet_r) {
    assert(prism_w > 0.2 && prism_d > 0.2 && prism_h > 0,
           "filleted_xz_prism requires positive dimensions above 0.2 mm in X/Z");

    local_r = max(0.05, min(fillet_r, min(prism_w, prism_d) / 2 - 0.05));

    translate([x0 + prism_w / 2,
               y0,
               z0 + prism_d / 2])
        rotate([-90, 0, 0])
            linear_extrude(height = prism_h)
                rounded_rect_2d(prism_w, prism_d, local_r);
}

module faceplate_blank() {
    translate([0, 0, -face_t])
        rounded_plate(face_w, face_h, corner_r, face_t);
}

module rack_ear_holes() {
    for (sx = [-1, 1])
        translate([sx * rack_hole_pitch / 2, 0, -face_t - eps])
            cylinder(d = rack_hole_dia, h = face_t + 2 * eps);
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

module tray_shell() {
    outer_z = -face_t - tray_depth;

    difference() {
        translate([-tray_w / 2, -tray_h / 2, outer_z])
            cube([tray_w, tray_h, tray_depth]);

        translate([-inner_w / 2,
                   -tray_h / 2 + tray_floor_t,
                   outer_z + rear_wall_t])
            cube([inner_w,
                  tray_h - tray_floor_t + eps,
                  tray_depth - rear_wall_t + 2 * eps]);
    }
}

module front_service_windows() {
    local_r = 2.2;

    translate([rock_center_x, service_y, -face_t - eps])
        linear_extrude(height = face_t + 2 * eps)
            rounded_rect_2d(rock_service_w, service_h, local_r);

    translate([orange_center_x, service_y, -face_t - eps])
        linear_extrude(height = face_t + 2 * eps)
            rounded_rect_2d(orange_service_w, service_h, local_r);

    translate([0, service_y + center_aux_y_lift, -face_t - eps])
        linear_extrude(height = face_t + 2 * eps)
            rounded_rect_2d(center_aux_w, center_aux_h, 1.8);
}

module case_guides(case_center_x, slot_w, slot_d, aux_dir) {
    ix0 = case_center_x - slot_w / 2;
    ix1 = case_center_x + slot_w / 2;
    iz1 = slot_front_z;
    iz0 = slot_front_z - slot_d;

    aux_depth = min(aux_relief_d, max(12.0, slot_d - front_tab_d - 8.0));

    // Left side guide
    if (aux_dir == -1) {
        filleted_xz_prism(ix0 - guide_wall_t,
                          slot_floor_y,
                          iz0,
                          guide_wall_t,
                          slot_d - aux_depth,
                          guide_h,
                          guide_fillet_r);
    } else {
        filleted_xz_prism(ix0 - guide_wall_t,
                          slot_floor_y,
                          iz0,
                          guide_wall_t,
                          slot_d,
                          guide_h,
                          guide_fillet_r);
    }

    // Right side guide
    if (aux_dir == 1) {
        filleted_xz_prism(ix1,
                          slot_floor_y,
                          iz0,
                          guide_wall_t,
                          slot_d - aux_depth,
                          guide_h,
                          guide_fillet_r);
    } else {
        filleted_xz_prism(ix1,
                          slot_floor_y,
                          iz0,
                          guide_wall_t,
                          slot_d,
                          guide_h,
                          guide_fillet_r);
    }

    // Rear stop
    filleted_xz_prism(ix0 - guide_wall_t,
                      slot_floor_y,
                      iz0 - guide_wall_t,
                      slot_w + 2 * guide_wall_t,
                      guide_wall_t,
                      guide_h,
                      guide_fillet_r);

    // Front corner retention tabs keep cases from sliding out while
    // preserving a wide center opening for USB/Ethernet access.
    tab_w = min(front_tab_w, slot_w * 0.28);
    tab_d = min(front_tab_d, slot_d * 0.33);

    filleted_xz_prism(ix0 - guide_wall_t,
                      slot_floor_y,
                      iz1 - tab_d,
                      tab_w,
                      tab_d,
                      guide_h,
                      min(guide_fillet_r, tab_d * 0.3));
    filleted_xz_prism(ix1 + guide_wall_t - tab_w,
                      slot_floor_y,
                      iz1 - tab_d,
                      tab_w,
                      tab_d,
                      guide_h,
                      min(guide_fillet_r, tab_d * 0.3));
}

module center_spine() {
    spine_t = 2.4;
    spine_front_relief = 28.0;

    z0 = slot_front_z - max(rock_slot_d, orange_slot_d);
    z1 = slot_front_z - spine_front_relief;

    if (z1 > z0)
        filleted_xz_prism(-spine_t / 2,
                          slot_floor_y,
                          z0,
                          spine_t,
                          z1 - z0,
                          guide_h,
                          spine_fillet_r);
}

module strap_slot_cuts_for_bay(case_center_x, case_w, case_d) {
    // Keep straps near quarter points to clamp each case without blocking
    // the front service edge or rear cable slack zone.
    strap_x_ratio = 0.26;
    strap_front_ratio = 0.36;
    strap_rear_ratio = 0.74;

    x_span = case_w * strap_x_ratio;
    z_a = slot_front_z - case_xz_clear - case_d * strap_front_ratio;
    z_b = slot_front_z - case_xz_clear - case_d * strap_rear_ratio;

    for (dx = [-x_span, x_span], zc = [z_a, z_b])
        filleted_xz_prism(case_center_x + dx - strap_slot_len / 2,
                          -tray_h / 2 - eps,
                          zc - strap_slot_w / 2,
                          strap_slot_len,
                          strap_slot_w,
                          tray_floor_t + 2 * eps,
                          strap_slot_fillet_r);
}

module all_strap_slot_cuts() {
    strap_slot_cuts_for_bay(rock_center_x, rock_case_w, rock_case_d);
    strap_slot_cuts_for_bay(orange_center_x, orange_case_w, orange_case_d);
}

module shelf_core() {
    union() {
        faceplate_blank();
        tray_shell();

        case_guides(rock_center_x, rock_slot_w, rock_slot_d, rock_aux_dir);
        case_guides(orange_center_x, orange_slot_w, orange_slot_d, orange_aux_dir);
        center_spine();
    }
}

module dual_cased_shelf() {
    assert_geom();

    difference() {
        shelf_core();
        rack_ear_holes();
        front_service_windows();
        all_strap_slot_cuts();
        front_chamfer_cutter();
    }
}

module ghost_case(case_center_x, case_w, case_d, case_h, ghost_color) {
    case_front_z = slot_front_z - case_xz_clear;
    case_back_z = case_front_z - case_d;

    color(ghost_color)
        translate([case_center_x - case_w / 2,
                   slot_floor_y,
                   case_back_z])
            cube([case_w, case_h, case_d]);
}

module preview_scene() {
    color([0.12, 0.13, 0.16, 1.0])
        dual_cased_shelf();

    ghost_case(rock_center_x,
               rock_case_w,
               rock_case_d,
               rock_case_h,
               [0.2, 0.6, 0.9, 0.45]);

    ghost_case(orange_center_x,
               orange_case_w,
               orange_case_d,
               orange_case_h,
               [0.9, 0.5, 0.15, 0.45]);
}

module envelope_wire() {
    color([0.9, 0.2, 0.2, 0.4])
        difference() {
            translate([0, 0, -face_t - tray_depth])
                linear_extrude(height = tray_depth + face_t)
                    rounded_rect_2d(face_w, face_h, corner_r);

            translate([0, 0, -face_t - tray_depth - eps])
                linear_extrude(height = tray_depth + face_t + 2 * eps)
                    rounded_rect_2d(face_w - 2.0,
                                    face_h - 2.0,
                                    max(0.1, corner_r - 1.0));
        }
}

// ---- Dispatch -----------------------------------------------------------
if (part == "module") {
    dual_cased_shelf();
} else if (part == "preview") {
    preview_scene();
} else if (part == "envelope") {
    envelope_wire();
} else {
    dual_cased_shelf();
}
