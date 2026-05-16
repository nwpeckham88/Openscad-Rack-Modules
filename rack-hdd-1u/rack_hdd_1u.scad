// =============================================================================
// 10" 1U rack: dual 3.5" HDD tray + Wavlink USB-SATA adapter shelves
// Companion 1U: 2x 80mm fan + square USB hub mount
// Units: mm. Material: ABS or PA6-CF. OpenSCAD >= 2021.
// Recommended print orientation for the HDD module: faceplate down on the bed.
//
// Place HDD module + companion module adjacent (companion above OR below).
// Companion fans blow through the HDD module's open top/bottom.
// =============================================================================

part = "hdd_module";
// [hdd_module, hdd_module_xray, companion, companion_xray, both_stacked]

$fa = 2; $fs = 0.4; eps = 0.01;

// ------------------ Rack / global ----------------------------------------
rack_width_outer = 254.0;
rack_hole_pitch  = 236.0;
rack_hole_dia    = 6.4;
U                = 44.45;
eia_offsets_in_U = [6.35, 22.225, 38.10];

face_w        = rack_width_outer;
face_h_full   = U;
face_clear    = 0.5;
face_h        = face_h_full - face_clear;          // 43.95
face_t        = 4.0;
corner_r      = 4.0;
front_chamfer = 0.8;

internal_w    = 220.0;

// ------------------ HDD module -------------------------------------------
tray_wall   = 2.4;
floor_t     = 2.5;
tray_d      = 195.0;
tray_w      = internal_w - 1.0;      // 219
tray_h      = U - 2.0;               // 42.45

hdd_w       = 101.6;
hdd_h       = 26.1;
hdd_d       = 147.0;
hdd_air_gap = 0.5;
divider_t   = 3.0;

hdd_side_hole_dia = 3.5;
hdd_side_holes_y  = [28.5, 76.6, 101.6];
hdd_side_hole_z   = 6.35;

adapter_w           = 45.0;
adapter_d           = 38.0;
adapter_h           = 15.0;
adapter_gap         = 5.0;
adapter_mount_dia   = 3.4;
adapter_mount_slot_len = 6.0;
adapter_mount_max_from_hdd = 21.0;
adapter_shelf_t     = 2.5;
adapter_shelf_wall  = 2.0;

vent_count  = 5;
vent_w      = 70.0;
vent_h      = 3.0;
vent_gap    = 2.5;

label_slot_w = 50.0;
label_slot_h = 6.0;

// ------------------ Companion module -------------------------------------
fan_size         = 80.0;
fan_thickness    = 25.0;
fan_hole_pitch   = 71.5;
fan_hole_dia     = 4.5;
fan_bore_dia     = 76.0;
fan_bore_chamfer = 1.2;
fan_gap_x        = 8.0;

hub_size         = 70.0;
hub_hole_pitch   = 65.0;
hub_hole_dia     = 3.4;
hub_body_h       = 10.0;

comp_plate_t     = 3.0;

// ------------------ Fit / material ---------------------------------------
slip_clr        = 0.30;
xy_shrink_comp  = 0.0;
teardrop_angle  = 45;

// ------------------ Helpers ----------------------------------------------
module rounded_plate(w, h, r, t) {
    linear_extrude(height = t)
        offset(r = r) offset(r = -r)
            square([w, h], center = true);
}

function rack_y_list() = [for (off = eia_offsets_in_U) -face_h_full/2 + off];

module faceplate_blank() {
    translate([0, 0, -face_t - eps])
        rounded_plate(face_w, face_h, corner_r, face_t + eps);
}

module rack_ear_holes() {
    for (sx = [-1, 1], y = rack_y_list())
        translate([sx * rack_hole_pitch/2, y, -face_t - eps])
            cylinder(d = rack_hole_dia, h = face_t + 2*eps);
}

module front_chamfer_cutter() {
    h = front_chamfer;
    iw = face_w - 2*h; ih = face_h - 2*h;
    translate([0, 0, -h - eps])
        difference() {
            linear_extrude(height = h + 2*eps)
                offset(r=corner_r) offset(r=-corner_r)
                    square([face_w, face_h], center=true);
            hull() {
                translate([0, 0, h + eps])
                    linear_extrude(height = eps)
                        offset(r=corner_r) offset(r=-corner_r)
                            square([iw, ih], center=true);
                linear_extrude(height = eps)
                    offset(r=corner_r) offset(r=-corner_r)
                        square([face_w, face_h], center=true);
            }
        }
}

module clip_1U() {
    intersection() {
        children();
        translate([0, 0, -tray_d - 10])
            linear_extrude(height = tray_d + 20)
                offset(r=corner_r) offset(r=-corner_r)
                    square([face_w, face_h], center=true);
    }
}

// =========================================================================
// HDD MODULE
// =========================================================================
// Origin = center of faceplate front face. +Z forward, +Y up, +X right.
// Tray extends -Z behind the faceplate. HDD connectors at deepest -Z.

hdd_pitch_x = hdd_w + divider_t + 2*hdd_air_gap;
hdd_bay_x   = [-hdd_pitch_x/2, +hdd_pitch_x/2];

hdd_z_front = -face_t - 0.5;
hdd_z_back  = hdd_z_front - hdd_d;

hdd_y_bot = -tray_h/2 + floor_t;

module tray_shell() {
    difference() {
        translate([0, 0, -face_t - tray_d])
            linear_extrude(height = tray_d)
                offset(r=2) offset(r=-2)
                    square([tray_w, tray_h], center=true);
        translate([0, floor_t / 2 + 5,
                   -face_t - tray_d - eps])
            linear_extrude(height = tray_d + 2*eps)
                square([tray_w - 2*tray_wall,
                        tray_h - floor_t + 10], center=true);
    }
}

// Teardrop holes keep horizontal bores support-free in the documented print orientation.
module teardrop_2d(dia, angle = teardrop_angle) {
    radius = dia / 2;
    peak_y = radius * tan(angle);

    union() {
        intersection() {
            circle(r = radius);
            translate([0, -radius / 2])
                square([2 * radius, radius], center = true);
        }

        polygon(points = [
            [-radius, 0],
            [0, peak_y],
            [radius, 0]
        ]);
    }
}

module x_axis_teardrop_hole(dia, length, angle = teardrop_angle) {
    rotate([0, 90, 0])
        linear_extrude(height = length, center = true)
            teardrop_2d(dia, angle);
}

module hdd_side_screw_holes() {
    for (bx = hdd_bay_x) {
        for (sx = [-1, +1]) {
            x_face = bx + sx * (hdd_w/2 + hdd_air_gap);
            for (off = hdd_side_holes_y) {
                y = hdd_y_bot + hdd_side_hole_z;
                z = hdd_z_front - off;
                translate([x_face - sx*0.1, y, z])
                    x_axis_teardrop_hole(hdd_side_hole_dia,
                                         tray_wall + divider_t + 1);
            }
        }
    }
}

module divider_wall() {
    translate([0, 0, -face_t - tray_d/2])
        cube([divider_t, tray_h - 1.0, tray_d], center=true);
}

module xz_slot_prism(slot_len, slot_dia, height) {
    rotate([-90, 0, 0])
        linear_extrude(height = height)
            hull() {
                translate([0, -slot_len / 2])
                    circle(d = slot_dia);
                translate([0, slot_len / 2])
                    circle(d = slot_dia);
            }
}

module adapter_shelf(bx) {
    shelf_z_front = hdd_z_back - adapter_gap;
    shelf_z_back  = shelf_z_front - adapter_d - 4;
    shelf_y       = hdd_y_bot - 0.6;
    shelf_w_local = hdd_w;
    slot_x        = bx;
    slot_z_max    = hdd_z_back - adapter_mount_max_from_hdd;
    slot_z        = slot_z_max + adapter_mount_slot_len / 2;

    difference() {
        union() {
            translate([bx - shelf_w_local/2, shelf_y, shelf_z_back])
                cube([shelf_w_local, adapter_shelf_t, shelf_z_front - shelf_z_back]);

            translate([bx - shelf_w_local/2, shelf_y, shelf_z_back])
                cube([shelf_w_local, adapter_h + adapter_shelf_wall,
                      adapter_shelf_wall]);
        }

        translate([slot_x, shelf_y - eps, slot_z])
            xz_slot_prism(adapter_mount_slot_len,
                          adapter_mount_dia,
                          adapter_shelf_t + 2 * eps);
    }
}

module faceplate_vents() {
    total_h = vent_count * vent_h + (vent_count - 1) * vent_gap;
    y0 = -total_h/2 + vent_h/2;
    for (i = [0 : vent_count - 1]) {
        y = y0 + i * (vent_h + vent_gap);
        translate([0, y, -face_t - eps])
            linear_extrude(height = face_t + 2*eps)
                offset(r = vent_h/2 - eps)
                    square([vent_w - vent_h, eps], center=true);
    }
}

module faceplate_label_slots() {
    for (bx = hdd_bay_x) {
        translate([bx, 0, -face_t - eps])
            linear_extrude(height = face_t + 2*eps)
                offset(r = label_slot_h/2 - eps)
                    square([label_slot_w - label_slot_h, eps], center=true);
    }
}

module hdd_module() {
    clip_1U() difference() {
        union() {
            faceplate_blank();
            tray_shell();
            divider_wall();
            for (bx = hdd_bay_x) adapter_shelf(bx);
        }
        rack_ear_holes();
        faceplate_vents();
        faceplate_label_slots();
        hdd_side_screw_holes();
        front_chamfer_cutter();
    }
}

module ghost_hdd(bx) {
    color([0.15, 0.15, 0.18, 0.45])
        translate([bx - hdd_w/2, hdd_y_bot, hdd_z_back])
            cube([hdd_w, hdd_h, hdd_d]);
}
module ghost_adapter(bx) {
    color([0.2, 0.4, 0.8, 0.6])
        translate([bx - adapter_w/2,
                   hdd_y_bot + 1.0 + adapter_shelf_t,
                   hdd_z_back - adapter_gap - adapter_d])
            cube([adapter_w, adapter_h, adapter_d]);
}

// =========================================================================
// COMPANION MODULE (fans + USB hub)
// =========================================================================
comp_d           = 150.0;
comp_tray_w      = internal_w - 1.0;
comp_tray_h      = U - 2.0;

plate_y          = face_h/2 - 1.0 - hub_body_h - comp_plate_t;

fan_pitch_x      = fan_size + fan_gap_x;
fan_x            = [-fan_pitch_x/2, +fan_pitch_x/2];

fan_z            = -face_t - fan_bore_dia/2 - 2.0;
hub_z            = -face_t - comp_d + hub_size/2;

module comp_shell() {
    translate([-comp_tray_w/2, plate_y, -face_t - comp_d])
        cube([comp_tray_w, comp_plate_t, comp_d]);
}

module fan_bore_and_screws(cx) {
    plate_top_y = plate_y + comp_plate_t;
    translate([cx, plate_y - eps, fan_z])
        rotate([-90, 0, 0])
            cylinder(d = fan_bore_dia, h = comp_plate_t + 2*eps);
    translate([cx, plate_top_y - fan_bore_chamfer, fan_z])
        rotate([-90, 0, 0])
            cylinder(d1 = fan_bore_dia,
                     d2 = fan_bore_dia + 2*fan_bore_chamfer,
                     h  = fan_bore_chamfer + eps);
    for (sx = [-1, +1], sz = [-1, +1])
        translate([cx + sx*fan_hole_pitch/2,
                   plate_y - eps,
                   fan_z + sz*fan_hole_pitch/2])
            rotate([-90, 0, 0])
                cylinder(d = fan_hole_dia, h = comp_plate_t + 2*eps);
}

module hub_screw_holes() {
    for (sx = [-1, +1], sz = [-1, +1])
        translate([sx*hub_hole_pitch/2,
                   plate_y - eps,
                   hub_z + sz*hub_hole_pitch/2])
            rotate([-90, 0, 0])
                cylinder(d = hub_hole_dia, h = comp_plate_t + 2*eps);
}

module hub_pocket() {
    pocket_depth = 1.2;
    translate([0, plate_y + comp_plate_t - pocket_depth, hub_z])
        rotate([-90, 0, 0])
            linear_extrude(height = pocket_depth + eps)
                offset(r=2) offset(r=-2)
                    square([hub_size + slip_clr,
                            hub_size + slip_clr], center=true);
}

module companion_module() {
    // Default orientation is the companion mounted above the HDD tray so the
    // fans blow downward into the drives with the hub captured on top.
    clip_1U() difference() {
        union() {
            faceplate_blank();
            comp_shell();
        }
        rack_ear_holes();
        for (cx = fan_x) fan_bore_and_screws(cx);
        hub_screw_holes();
        hub_pocket();
        front_chamfer_cutter();
    }
}

module ghost_fan(cx) {
    color([0.15,0.15,0.15,0.5])
        translate([cx - fan_size/2,
                   plate_y - fan_thickness,
                   fan_z - fan_size/2])
            cube([fan_size, fan_thickness, fan_size]);
}
module ghost_hub() {
    color([0.2,0.6,0.3,0.5])
        translate([-hub_size/2, plate_y + comp_plate_t,
                   hub_z - hub_size/2])
            cube([hub_size, hub_body_h, hub_size]);
}

// =========================================================================
// DISPATCH
// =========================================================================
if (part == "hdd_module") {
    hdd_module();
} else if (part == "hdd_module_xray") {
    hdd_module();
    for (bx = hdd_bay_x) { ghost_hdd(bx); ghost_adapter(bx); }
} else if (part == "companion") {
    companion_module();
} else if (part == "companion_xray") {
    companion_module();
    for (cx = fan_x) ghost_fan(cx);
    ghost_hub();
} else if (part == "both_stacked") {
    hdd_module();
    for (bx = hdd_bay_x) { ghost_hdd(bx); ghost_adapter(bx); }
    translate([0, U, 0])
        companion_module();
}
