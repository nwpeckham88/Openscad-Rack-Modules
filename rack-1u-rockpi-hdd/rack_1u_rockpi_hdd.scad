// =============================================================================
// 1U 10-inch rack module: Rock Pi 4B + 1x 3.5" HDD
// Units: millimeters
// Render with OpenSCAD (>= 2021). Use F5 preview, F6 render, then export STL.
// =============================================================================

// --------------------------- Render selector ---------------------------------
// "all"   - chassis + faceplate (assembled)
// "tray"  - chassis tray only (printable)
// "face"  - faceplate only (printable, lay flat)
// "lid"   - optional top lid only (printable)
part = "all"; // [all, tray, face, lid]

// Optional vented top lid. Off by default per design (open-top module).
include_lid = false;

// --------------------------- Quality -----------------------------------------
$fa = 2;
$fs = 0.4;
eps = 0.01;

// --------------------------- 10" rack standard -------------------------------
// 10" rack (per OpenRack-10 / common 10" rack convention):
//   Outer faceplate width : 254.0 mm
//   Mounting hole pitch   : 236.0 mm (centers)
//   Mounting hole dia     : 6.4 mm (M6 clearance / cage nut window)
//   1U height             : 44.45 mm (1.75")
//   Faceplate height (1U) : 44.45 mm (full 1U) -- leave small gap in practice
rack_width_outer   = 254.0;
rack_hole_pitch    = 236.0;
rack_hole_dia      = 6.4;
U                  = 44.45;
faceplate_h        = U - 0.5;     // leave 0.25mm top/bottom clearance
faceplate_w        = rack_width_outer;
faceplate_t        = 3.0;

// Usable internal width between rack rails (typical ~219 mm)
internal_width     = 219.0;

// --------------------------- Chassis tray ------------------------------------
tray_wall          = 2.0;
tray_floor         = 2.5;
tray_w             = internal_width - 1.0;     // small clearance
tray_h             = U - 2.0;                  // leave clearance top/bottom
tray_d             = 195.0;                    // depth (front->back) -- fits HDD + adapter + cable bend + rear wall clearance
front_lip          = 0;                        // tray sits behind faceplate

// Lid (optional)
lid_t              = 2.0;
lid_overlap        = 1.5;

// --------------------------- SATA->USB adapter --------------------------------
// Generic JMS578-class SATA-to-USB 3.0 bridge board (bare PCB style).
// Plenty of room is left so a cased adapter also fits.
adapter_w          = 65.0;   // along HDD long axis (X)
adapter_d          = 30.0;   // depth (Y) -- board width
adapter_h          = 14.0;   // total height incl. SATA connector shroud
adapter_gap        = 4.0;    // gap between HDD connector face and adapter body

// Cable channel (USB-A cable from adapter to Pi)
cable_ch_w         = 12.0;   // channel width
cable_ch_h         = 9.0;    // channel wall height (rails)
cable_ch_wall      = 1.6;    // rail thickness

// --------------------------- Rear-wall taper ---------------------------------
// Side walls (and rear wall) drop from full height down to a low rear lip.
// Taper begins behind the HDD body and runs to the back of the tray.
taper_start_y      = 152.0;             // y where wall starts dropping
tray_h_rear        = 14.0;              // wall top height at the very rear


// --------------------------- Rock Pi 4B --------------------------------------
// PCB: 85 x 54 mm, ~1.6 mm thick. Mounting holes: 4x M2.5 on 58 x 49 rectangle.
// Hole offsets from PCB corner: (3.5, 3.5) per Radxa mechanical drawing.
rpi_pcb_w          = 85.0;
rpi_pcb_d          = 54.0;
rpi_pcb_t          = 1.6;
rpi_hole_dx        = 58.0;
rpi_hole_dy        = 49.0;
rpi_hole_off_x     = 3.5;          // from PCB edge
rpi_hole_off_y     = 3.5;
rpi_standoff_h     = 6.0;
rpi_standoff_od    = 6.0;
rpi_standoff_id    = 2.2;          // self-tap for M2.5

// --------------------------- 3.5" HDD -----------------------------------------
// SFF-8301: 147.0 x 101.6 x 26.1 mm.
// Side-mount holes: 6x 6-32, three per side at x = 41.61, 76.6, 118.49 from
// connector-end face; vertical center at 6.35 mm above bottom.
hdd_w              = 147.0;        // length (long axis)
hdd_d              = 101.6;        // width
hdd_h              = 26.1;
hdd_side_hole_dia  = 3.6;          // 6-32 clearance
hdd_side_hole_z    = 6.35;
hdd_side_holes_x   = [41.61, 76.60, 118.49];
hdd_clearance_side = 1.0;
hdd_screw_head_d   = 7.5;

// --------------------------- Layout ------------------------------------------
// Origin: tray inner front-left-bottom corner at (0,0,0). +X = right, +Y = rear.
//
// HDD long axis runs front->back (along Y). SATA connector faces the REAR.
// Behind the HDD sits the SATA->USB adapter. The Rock Pi 4B sits to the
// right of the HDD, long axis also front->back. A cable channel runs from
// the adapter (rear-left) forward along the right side of the HDD into the
// USB-port area of the Pi.
//
// SFF-8301 bottom holes (mirrored for connector-end-toward-rear orientation):
//   x (from one long side): 15.24, 86.36
//   y (from connector end): 44.45, 101.60   --> from front edge: 147 - {44.45, 101.60}
hdd_bot_holes_local_x = [15.24, 86.36];           // along HDD short axis
hdd_bot_holes_local_y = [44.45, 101.60];          // measured from connector end

inner_w = tray_w - 2*tray_wall;
inner_d = tray_d - 2*tray_wall;

front_margin = 5;
side_margin  = 4;

// HDD: footprint hdd_d (X) x hdd_w (Y). Connector at +Y (rear).
hdd_x0 = side_margin;                              // from left inner wall
hdd_y0 = front_margin;                             // from front inner wall
hdd_z0 = 0;

// SATA->USB adapter: directly behind HDD's connector face.
adapter_x0 = hdd_x0 + (hdd_d - adapter_w) / 2;     // centered on HDD width
adapter_y0 = hdd_y0 + hdd_w + adapter_gap;
adapter_z0 = 0;

// Rock Pi 4B: to the right of HDD, long axis along Y.
// PCB footprint: rpi_pcb_d (X) x rpi_pcb_w (Y).
rpi_gap_x  = 14;                                   // leaves room for cable channel
rpi_x0     = hdd_x0 + hdd_d + rpi_gap_x;
rpi_y0     = front_margin + 5;
rpi_z0     = rpi_standoff_h;

// Cable channel: runs along the right side of the HDD, from the adapter
// (rear) forward to the Pi's USB-port edge.
cable_ch_x0 = hdd_x0 + hdd_d + 1;                  // just right of HDD
cable_ch_y0 = front_margin + 10;                   // start near Pi USB area
cable_ch_y1 = adapter_y0 + adapter_d;              // end at rear of adapter

// Sanity echos
echo(str("Inner width:  ", inner_w, "  used: ", rpi_x0 + rpi_pcb_d));
echo(str("Inner depth:  ", inner_d, "  used: ", adapter_y0 + adapter_d));

// =============================================================================
// Modules
// =============================================================================

module rounded_rect(w, h, r=2) {
    hull() {
        for (sx=[r, w-r], sy=[r, h-r]) translate([sx, sy]) circle(r=r);
    }
}

// ------------- Rack faceplate (front wall vent pattern, applied to tray) -----
// The tray's own front wall serves as the faceplate; rack ears (see
// `rack_ears`) provide the M6 mounting holes. This module returns the
// 2D vent-slot footprint (centered on x=0) that gets cut from the front
// wall by `tray()`.
module front_vent_slots_2d() {
    vent_count = 8;
    vent_w     = 4;
    vent_h     = faceplate_h - 14;
    vent_span  = 70;
    vent_x0    = -90;
    for (i=[0:vent_count-1])
        translate([vent_x0 + i*(vent_span/(vent_count-1)) - vent_w/2,
                   (faceplate_h - vent_h)/2])
            square([vent_w, vent_h]);
    vent2_x0 = 25;
    for (i=[0:6])
        translate([vent2_x0 + i*9, (faceplate_h - vent_h)/2])
            square([4, vent_h]);
}

// ------------- Rack ears -----------------------------------------------------
module rack_ears() {
    // Flat flanges that extend left and right beyond the tray's outer side
    // walls, coplanar with the tray's front wall. Each ear carries one
    // M6 rack-mount hole. Ears span the full 1U faceplate height.
    ear_w  = (rack_width_outer - tray_w) / 2;
    ear_z0 = (tray_h - faceplate_h) / 2;     // small overhang above/below tray
    cx     = (tray_w - 2*tray_wall) / 2;     // tray X-center in local coords
    hole_x = [cx - rack_hole_pitch/2, cx + rack_hole_pitch/2];
    ear_x0 = [-tray_wall - ear_w, tray_w - tray_wall];

    for (i = [0:1]) {
        difference() {
            translate([ear_x0[i], -tray_wall, ear_z0])
                cube([ear_w, tray_wall, faceplate_h]);
            translate([hole_x[i], -tray_wall - eps,
                       ear_z0 + faceplate_h/2])
                rotate([-90, 0, 0])
                    cylinder(h = tray_wall + 2*eps, d = rack_hole_dia);
        }
    }
}


// ------------- Chassis tray --------------------------------------------------
module tray_shell() {
    difference() {
        // outer
        translate([-tray_wall, -tray_wall, 0])
            cube([tray_w, tray_d, tray_h]);
        // inner pocket
        translate([0, 0, tray_floor])
            cube([tray_w - 2*tray_wall, tray_d - 2*tray_wall, tray_h]);
        // open top
        translate([0, 0, tray_h - eps])
            cube([tray_w - 2*tray_wall, tray_d - 2*tray_wall, tray_h]);
    }
}

module rpi_standoffs() {
    // PCB rotated so its long axis is along Y (depth).
    // Footprint: rpi_pcb_d (X) x rpi_pcb_w (Y).
    // Hole spacing in X = 49 (was rpi_hole_dy), in Y = 58 (was rpi_hole_dx).
    for (hx=[rpi_hole_off_y, rpi_pcb_d - rpi_hole_off_y],
         hy=[rpi_hole_off_x, rpi_pcb_w - rpi_hole_off_x])
        translate([rpi_x0 + hx, rpi_y0 + hy, tray_floor])
            difference() {
                cylinder(h=rpi_standoff_h, d=rpi_standoff_od);
                translate([0, 0, 1])
                    cylinder(h=rpi_standoff_h, d=rpi_standoff_id);
            }
}

// Convert HDD-local hole coords to tray coords. HDD long axis along Y,
// connector at +Y end (rear).
function hdd_hole_xy(local_x, local_y) =
    [hdd_x0 + local_x, hdd_y0 + (hdd_w - local_y)];

module hdd_bottom_screw_holes() {
    // Pass-through holes in tray floor for HDD bottom-mount 6-32 screws,
    // with countersink recess on underside.
    for (lx = hdd_bot_holes_local_x, ly = hdd_bot_holes_local_y) {
        p = hdd_hole_xy(lx, ly);
        translate([p[0], p[1], -eps]) {
            cylinder(h=tray_floor + 2*eps, d=hdd_side_hole_dia);
            // counterbore on underside
            translate([0, 0, -eps])
                cylinder(h=1.6, d=hdd_screw_head_d);
        }
    }
}

module hdd_pads() {
    // Small raised pads under the HDD to ensure clean seating + airflow gap.
    pad_h = 1.0;
    for (lx = hdd_bot_holes_local_x, ly = hdd_bot_holes_local_y) {
        p = hdd_hole_xy(lx, ly);
        translate([p[0], p[1], tray_floor])
            cylinder(h=pad_h, d=12);
    }
}

// ------------- SATA->USB adapter holder --------------------------------------
// Open three-sided pocket on the tray floor that captures the adapter PCB
// against the HDD's connector face. Side walls keep it from sliding;
// the HDD itself acts as the front stop. Top is open for cable access.
module adapter_holder() {
    wall = 2.0;
    h    = 6.0;            // low rails -- enough to capture PCB edge
    // Left wall
    translate([adapter_x0 - wall, adapter_y0 - wall, tray_floor])
        cube([wall, adapter_d + wall, h]);
    // Right wall
    translate([adapter_x0 + adapter_w, adapter_y0 - wall, tray_floor])
        cube([wall, adapter_d + wall, h]);
    // Rear wall (with cutout for USB cable exit toward Pi)
    difference() {
        translate([adapter_x0 - wall, adapter_y0 + adapter_d, tray_floor])
            cube([adapter_w + 2*wall, wall, h]);
        // notch for USB cable on right side
        translate([adapter_x0 + adapter_w - 12, adapter_y0 + adapter_d - eps,
                   tray_floor + 1])
            cube([14 + wall, wall + 2*eps, h]);
    }
    // Two small bumps on the floor to lift the adapter PCB off the tray
    for (sx=[adapter_x0 + 6, adapter_x0 + adapter_w - 6])
        translate([sx, adapter_y0 + adapter_d/2, tray_floor])
            cylinder(h=1.2, d=5);
}

// ------------- Cable channel (adapter -> Pi USB) -----------------------------
// Two low parallel rails on the floor that constrain the USB cable so it
// doesn't drift into the HDD or fan path. Open top for easy cable insertion.
module cable_channel() {
    rail_t = cable_ch_wall;
    rail_h = cable_ch_h;
    len    = cable_ch_y1 - cable_ch_y0;
    // Inner rail (closer to HDD)
    translate([cable_ch_x0, cable_ch_y0, tray_floor])
        cube([rail_t, len, rail_h]);
    // Outer rail (closer to Pi)
    translate([cable_ch_x0 + cable_ch_w - rail_t, cable_ch_y0, tray_floor])
        cube([rail_t, len, rail_h]);
    // Two short cable-tie / strain-relief crossbars (printed bridges)
    for (yc = [cable_ch_y0 + len*0.33, cable_ch_y0 + len*0.66])
        translate([cable_ch_x0, yc, tray_floor + rail_h - 1])
            cube([cable_ch_w, 2, 1]);
}

module faceplate_mount_tabs() {
    // Standard 1U rack ears, integrated with the tray. The tray's own
    // front wall serves as the faceplate.
    rack_ears();
}

// Wedge that removes everything above the slanted line z_top(y),
// where z_top runs from tray_h at y=taper_start_y down to tray_h_rear
// at y=tray_d_outer. Spans the full outer X of the tray, so it trims
// both side walls and the top of the rear wall in one pass.
module rear_taper_cut() {
    x0 = -tray_wall - eps;
    x1 = tray_w - tray_wall + eps;
    yA = taper_start_y;
    yB = tray_d - tray_wall + eps;
    zTop = tray_h + 5;
    pts = [
        [x0, yA, tray_h],     // 0
        [x1, yA, tray_h],     // 1
        [x1, yA, zTop],       // 2
        [x0, yA, zTop],       // 3
        [x0, yB, tray_h_rear],// 4
        [x1, yB, tray_h_rear],// 5
        [x1, yB, zTop],       // 6
        [x0, yB, zTop],       // 7
    ];
    faces = [
        [0,1,2,3],   // y=yA face
        [4,7,6,5],   // y=yB face (reverse winding)
        [0,3,7,4],   // x=x0 face
        [1,5,6,2],   // x=x1 face
        [3,2,6,7],   // top
        [0,4,5,1],   // slanted bottom
    ];
    polyhedron(points = pts, faces = faces, convexity = 4);
}


module tray() {
    cx = (tray_w - 2*tray_wall) / 2;     // tray X-center in local coords
    ear_z0 = (tray_h - faceplate_h) / 2;
    difference() {
        union() {
            tray_shell();
            rpi_standoffs();
            hdd_pads();
            adapter_holder();
            cable_channel();
            faceplate_mount_tabs();
        }
        hdd_bottom_screw_holes();
        // Front-wall ventilation slots (replaces the old separate faceplate).
        translate([cx, -tray_wall - eps, ear_z0])
            rotate([90, 0, 0])
                linear_extrude(tray_wall + 2*eps)
                    front_vent_slots_2d();
        // Side ventilation slots on the left wall (HDD side)
        for (i=[0:7])
            translate([-tray_wall - eps, 15 + i*18, tray_floor + 4])
                cube([tray_wall + 2*eps, 10, tray_h - tray_floor - 8]);
        // Side ventilation slots on the right wall (Pi side)
        for (i=[0:7])
            translate([tray_w - 2*tray_wall - eps, 15 + i*18, tray_floor + 4])
                cube([tray_wall + 2*eps, 10, tray_h - tray_floor - 8]);
        // Rear cable / power opening (centered on rear wall)
        translate([(tray_w - 2*tray_wall)/2 - 35, tray_d - 2*tray_wall - eps,
                   tray_floor + 3])
            cube([70, tray_wall + 2*eps, tray_h - tray_floor - 6]);
        // Taper the rear half of the side walls (and rear-wall top) down.
        rear_taper_cut();
    }
}

// ------------- Lid -----------------------------------------------------------
module lid() {
    difference() {
        translate([-tray_wall, -tray_wall, 0])
            cube([tray_w, tray_d, lid_t]);
        // vent grid above HDD and CPU
        for (xi=[0:14], yi=[0:8]) {
            x = 6 + xi*14;
            y = 6 + yi*10;
            if (x < tray_w - 10 && y < tray_d - 10)
                translate([x - tray_wall, y - tray_wall, -eps])
                    cube([8, 4, lid_t + 2*eps]);
        }
    }
}

// =============================================================================
// Visualization-only "ghost" components (not exported)
// =============================================================================
module ghost_rockpi() {
    // PCB long axis along Y; footprint rpi_pcb_d (X) x rpi_pcb_w (Y).
    color("DarkGreen", 0.85)
        translate([rpi_x0, rpi_y0, rpi_z0])
            cube([rpi_pcb_d, rpi_pcb_w, rpi_pcb_t]);
    // USB-A port cluster on the front (low-Y) edge of the Pi.
    color("Silver", 0.85)
        translate([rpi_x0 + 4, rpi_y0 - 1, rpi_z0])
            cube([rpi_pcb_d - 8, 17, 16]);
}

module ghost_hdd() {
    color("DimGray", 0.9)
        translate([hdd_x0, hdd_y0, hdd_z0 + 1.0])  // sits on pads
            cube([hdd_d, hdd_w, hdd_h]);
}

module ghost_adapter() {
    // SATA->USB bridge PCB (bare-board style)
    color("#1a4a8a", 0.9)
        translate([adapter_x0, adapter_y0, tray_floor + 1.2])
            cube([adapter_w, adapter_d, 1.6]);
    // SATA connector plug (mating to HDD)
    color("Black", 0.9)
        translate([adapter_x0 + 8, adapter_y0 - adapter_gap, tray_floor + 2.8])
            cube([adapter_w - 16, adapter_gap + 1, 4]);
    // USB-A receptacle on rear-right of adapter
    color("Silver", 0.9)
        translate([adapter_x0 + adapter_w - 14, adapter_y0 + adapter_d - 2,
                   tray_floor + 2.8])
            cube([13, 16, 7]);
}

// =============================================================================
// Assembly
// =============================================================================
module assembly() {
    // The tray now includes integrated rack ears as its faceplate,
    // so no separate faceplate part is needed. Center the assembly
    // on the rack center line.
    cx = (tray_w - 2*tray_wall) / 2;
    translate([-cx, 0, 0]) {
        color("DarkSlateGray") tray();
        ghost_rockpi();
        ghost_hdd();
        ghost_adapter();
        if (include_lid)
            color("LightGray", 0.5)
                translate([0, 0, tray_h - lid_t])
                    lid();
    }
}

// =============================================================================
// Top-level dispatch
// =============================================================================
if (part == "all")  assembly();
else if (part == "tray") tray();
else if (part == "face") tray();   // faceplate is now integral to the tray
else if (part == "lid")  lid();
