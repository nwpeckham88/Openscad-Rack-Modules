// =============================================================================
// 10-inch rack 1U side-mounted cable comb with latch cap
// Units: millimeters. OpenSCAD >= 2021.
//
// Intent:
// - Mount to either of two assumed vertical hole columns on a rack side member.
// - Project inward toward the rack center as a cable comb / organizer.
// - Capture cables with a removable latch cap that closes down from above.
//
// Print strategy:
// - Base prints with the comb floor on the bed.
// - Mount holes are support-free teardrop slots because they print horizontally.
// - Latch prints separately with its outer face on the bed.
// =============================================================================

part = "print_set"; // [base, latch, assembled, fit_gauge, print_set, envelope]

$fa = 2;
$fs = 0.4;
eps = 0.01;

// ---- Rack / mounting assumptions ---------------------------------------
U                  = 44.45;
face_clear         = 0.5;
eia_offsets_in_U   = [6.35, 22.225, 38.10];

mount_plate_t      = 4.0;
mount_plate_w      = 58.0;
mount_hole_dia     = 6.8;
mount_slot_len     = 0.0;  // 0 = plain teardrop holes; increase only after rack fit test
two_column_pitch   = 18.0;  // assumed spacing between inner and outer hole columns

// ---- Comb body ----------------------------------------------------------
inward_reach       = 78.0;
tray_w             = 50.0;
tray_floor_t       = 3.0;
tray_wall_t        = 2.4;
lane_count         = 4;
lane_cavity_h      = 12.0;

tray_bottom_margin = 0.0;
rear_tip_chamfer   = 8.0;

// ---- Latch cap ----------------------------------------------------------
latch_clear        = 0.50;
latch_top_t        = 2.4;
latch_skirt_t      = 2.0;
latch_skirt_h      = 8.0;
latch_finger_depth = 6.2;
latch_finger_w_pct = 0.58;

snap_bead_out      = 0.55;
snap_bead_h        = 1.6;
snap_bead_len      = 10.0;
snap_x_pos         = [mount_plate_t + 16.0, mount_plate_t + inward_reach - 16.0];

latch_relief_w     = 7.0;
latch_relief_h     = 4.2;

thumb_ridge_h      = 1.2;
thumb_ridge_len    = 10.0;

// ---- Derived ------------------------------------------------------------
face_h             = U - face_clear;
tray_bottom_y      = tray_bottom_margin;
tray_floor_top_y   = tray_bottom_y + tray_floor_t;
tray_top_y         = tray_floor_top_y + lane_cavity_h;
lane_w             = (tray_w - (lane_count + 1) * tray_wall_t) / lane_count;

function rack_hole_y_list() = [for (off = eia_offsets_in_U) off - face_clear / 2];
function mount_col_z_list() = [-two_column_pitch / 2, two_column_pitch / 2];
function lane_center_z(lane_index) =
    -tray_w / 2 + tray_wall_t + lane_w / 2 +
    lane_index * (lane_w + tray_wall_t);
function divider_center_z(divider_index) =
    -tray_w / 2 + tray_wall_t + divider_index * (lane_w + tray_wall_t) - tray_wall_t / 2;

module assert_geom() {
    assert(two_column_pitch + mount_hole_dia + 10 < mount_plate_w,
           "Mount plate too narrow for the assumed dual-column pattern");
    assert(lane_w > 8.0,
           "Cable lanes are too narrow for a useful comb");
    assert(tray_bottom_y + tray_floor_t + lane_cavity_h + latch_top_t + latch_clear < face_h - 2.0,
           "Comb and latch exceed the 1U height envelope");
    assert(rear_tip_chamfer < inward_reach * 0.35,
           "rear_tip_chamfer too deep for the comb reach");
    assert(latch_finger_depth < lane_cavity_h - 2.0,
           "Latch finger depth leaves too little cable clearance");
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

module teardrop_2d(d) {
    r = d / 2;
    hull() {
        translate([0, -r * 0.10]) circle(d = d);
        translate([0, r * 0.92]) rotate(45)
            square([eps, eps], center = true);
    }
}

module teardrop_slot_2d(d, len) {
    hull() {
        translate([0, -len / 2]) teardrop_2d(d);
        translate([0,  len / 2]) teardrop_2d(d);
    }
}

module mount_slot_x(y_center, z_center) {
    translate([mount_plate_t / 2, y_center, z_center])
        rotate([0, 90, 0])
            linear_extrude(height = mount_plate_t + 2 * eps, center = true)
                teardrop_slot_2d(mount_hole_dia, mount_slot_len);
}

module latch_bead(x_center, side_sign) {
    bead_y = tray_top_y - 3.3;
    z_face = side_sign > 0 ? tray_w / 2 : -tray_w / 2;

    hull() {
        translate([x_center - snap_bead_len / 2,
                   bead_y,
                   side_sign > 0 ? z_face - eps : z_face])
            cube([snap_bead_len, snap_bead_h, eps]);

        translate([x_center - snap_bead_len / 2,
                   bead_y + snap_bead_h,
                   side_sign > 0 ? z_face + snap_bead_out - eps : z_face - snap_bead_out])
            cube([snap_bead_len, eps, eps]);
    }
}

module latch_nub_local(x_center, side_sign) {
    nub_y = latch_top_t + 3.4;
    z_inner = side_sign > 0 ? tray_w / 2 + latch_clear : -tray_w / 2 - latch_clear;

    hull() {
        translate([x_center - snap_bead_len / 2,
                   nub_y,
                   side_sign > 0 ? z_inner - eps : z_inner])
            cube([snap_bead_len, snap_bead_h, eps]);

        translate([x_center - snap_bead_len / 2,
                   nub_y + snap_bead_h,
                   side_sign > 0 ? z_inner - snap_bead_out : z_inner + snap_bead_out - eps])
            cube([snap_bead_len, eps, eps]);
    }
}

// ---- Base geometry ------------------------------------------------------
module mount_plate() {
    translate([0, 0, -mount_plate_w / 2])
        cube([mount_plate_t, face_h, mount_plate_w]);
}

module tray_floor() {
    translate([mount_plate_t,
               tray_bottom_y,
               -tray_w / 2])
        cube([inward_reach, tray_floor_t, tray_w]);
}

module tray_wall(z_start, wall_w) {
    translate([mount_plate_t,
               tray_floor_top_y,
               z_start])
        cube([inward_reach, lane_cavity_h, wall_w]);
}

module tray_side_and_dividers() {
    tray_wall(-tray_w / 2, tray_wall_t);
    tray_wall(tray_w / 2 - tray_wall_t, tray_wall_t);

    for (divider_index = [1 : lane_count - 1])
        tray_wall(divider_center_z(divider_index), tray_wall_t);
}

module tray_root_cheeks() {
    cheek_len = 12.0;
    cheek_rise = tray_top_y - tray_bottom_y;
    for (side_sign = [-1, 1])
        hull() {
            translate([mount_plate_t,
                       tray_bottom_y,
                       side_sign > 0 ? tray_w / 2 - tray_wall_t : -tray_w / 2])
                cube([eps, cheek_rise, tray_wall_t]);

            translate([mount_plate_t + cheek_len,
                       tray_bottom_y,
                       side_sign > 0 ? tray_w / 2 - tray_wall_t : -tray_w / 2])
                cube([eps, max(cheek_rise - rear_tip_chamfer, cheek_rise * 0.55), tray_wall_t]);
        }
}

module tray_tip_chamfer_cuts() {
    cut_len = rear_tip_chamfer;
    for (z_center = concat([-tray_w / 2 + tray_wall_t / 2,
                            tray_w / 2 - tray_wall_t / 2],
                           [for (divider_index = [1 : lane_count - 1]) divider_center_z(divider_index) + tray_wall_t / 2]))
        translate([mount_plate_t + inward_reach - cut_len - eps,
                   tray_floor_top_y + lane_cavity_h - cut_len,
                   z_center - tray_wall_t / 2 - eps])
            rotate([0, 90, 0])
                linear_extrude(height = cut_len + 2 * eps)
                    polygon(points = [[0, 0], [cut_len + eps, 0], [cut_len + eps, cut_len + eps]]);
}

module base_core() {
    assert_geom();
    difference() {
        union() {
            mount_plate();
            tray_floor();
            tray_side_and_dividers();
            tray_root_cheeks();

            for (x_center = snap_x_pos, side_sign = [-1, 1])
                latch_bead(x_center, side_sign);
        }

        for (y_center = rack_hole_y_list(), z_center = mount_col_z_list())
            mount_slot_x(y_center, z_center);

        tray_tip_chamfer_cuts();
    }
}

// ---- Latch geometry -----------------------------------------------------
module latch_local() {
    latch_x0 = mount_plate_t - 1.0;
    latch_len = inward_reach + 2.0;
    outer_w = tray_w + 2 * (latch_clear + latch_skirt_t);

    difference() {
        union() {
            translate([latch_x0,
                       0,
                       -outer_w / 2])
                cube([latch_len, latch_top_t, outer_w]);

            for (side_sign = [-1, 1])
                translate([latch_x0,
                           latch_top_t,
                           side_sign > 0 ? tray_w / 2 + latch_clear : -tray_w / 2 - latch_clear - latch_skirt_t])
                    cube([latch_len, latch_skirt_h, latch_skirt_t]);

            for (lane_index = [0 : lane_count - 1])
                translate([mount_plate_t + 2.0,
                           latch_top_t,
                           lane_center_z(lane_index) - lane_w * latch_finger_w_pct / 2])
                    cube([inward_reach - 4.0,
                          latch_finger_depth,
                          lane_w * latch_finger_w_pct]);

            for (x_center = snap_x_pos, side_sign = [-1, 1])
                latch_nub_local(x_center, side_sign);

            translate([mount_plate_t + inward_reach - thumb_ridge_len,
                       latch_top_t,
                       -outer_w / 2])
                cube([thumb_ridge_len, thumb_ridge_h, outer_w]);
        }

        for (x_center = snap_x_pos, side_sign = [-1, 1])
            translate([x_center - latch_relief_w / 2,
                       latch_top_t + 1.0,
                       side_sign > 0
                           ? tray_w / 2 + latch_clear - eps
                           : -tray_w / 2 - latch_clear - latch_skirt_t - eps])
                cube([latch_relief_w,
                      latch_relief_h,
                      latch_skirt_t + 2 * eps]);
    }
}

module latch_assembled() {
    translate([0,
               tray_top_y + latch_clear + latch_top_t,
               0])
        rotate([180, 0, 0])
            latch_local();
}

// ---- Utility parts ------------------------------------------------------
module fit_gauge() {
    gauge_depth = 12.0;
    difference() {
        translate([0, 0, -mount_plate_w / 2])
            cube([gauge_depth, face_h, mount_plate_w]);

        for (y_center = rack_hole_y_list(), z_center = mount_col_z_list())
            translate([gauge_depth / 2, y_center, z_center])
                rotate([0, 90, 0])
                    linear_extrude(height = gauge_depth + 2 * eps, center = true)
                        teardrop_slot_2d(mount_hole_dia, mount_slot_len);
    }
}

module assembled_view() {
    color([0.70, 0.72, 0.76, 1.0])
        base_core();

    color([0.18, 0.20, 0.22, 0.92])
        latch_assembled();
}

module print_set() {
    base_core();

    translate([0,
               0,
               tray_w + 26.0])
        latch_local();

    translate([mount_plate_t + inward_reach + 24.0,
               0,
               0])
        fit_gauge();
}

module envelope_wire() {
    color([0.9, 0.2, 0.2, 0.3])
        difference() {
            translate([0, 0, -mount_plate_w / 2])
                cube([mount_plate_t + inward_reach, face_h, mount_plate_w]);
            translate([1.2, 1.2, -mount_plate_w / 2 + 1.2])
                cube([mount_plate_t + inward_reach - 2.4,
                      face_h - 2.4,
                      mount_plate_w - 2.4]);
        }
}

// ---- Dispatch -----------------------------------------------------------
if (part == "base") {
    base_core();
} else if (part == "latch") {
    latch_local();
} else if (part == "assembled") {
    assembled_view();
} else if (part == "fit_gauge") {
    fit_gauge();
} else if (part == "print_set") {
    print_set();
} else if (part == "envelope") {
    envelope_wire();
} else {
    print_set();
}