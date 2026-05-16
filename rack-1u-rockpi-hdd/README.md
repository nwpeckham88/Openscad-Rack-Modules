# Rack Modules (OpenSCAD)

This repository contains parametric OpenSCAD models for 10-inch rack modules:

- 1U Rock Pi 4B + 3.5" HDD + SATA-USB adapter module
- 3U 120 mm fan module

## Files
- `rack_1u_rockpi_hdd.scad` — main parametric model
- `rack_3u_fan_module.scad` — 3U fan module

## 3U Fan Module Summary

The 3U fan module is sized for a standard 120 x 120 x 30 mm fan with a 105 mm
mounting-hole pitch. It includes:

- A 3U 10-inch rack faceplate
- 120 mm fan opening with 4x mounting holes on 105 mm centers
- Rear fan chamber sized for a 30 mm-thick fan

### 3U Fan Render / Export

```bash
# 3U fan module (rack part)
openscad -o fan_module_3u.stl -D 'part="module"' rack_3u_fan_module.scad

# Assembled preview
openscad -o fan_assembly_3u.stl -D 'part="all"' rack_3u_fan_module.scad
```

## 1U Rock Pi + HDD Module

Parametric OpenSCAD model for a 1U module that mounts in a 10-inch server rack
and houses a Radxa Rock Pi 4B SBC, one 3.5" HDD, and the SATA-to-USB adapter
that connects them. The module is open-top by default; a vented lid is
available as an option.

## Reference dimensions used
| Item | Value |
|---|---|
| 10" rack faceplate width | 254.0 mm |
| 10" rack mounting hole pitch | 236.0 mm |
| 1U height | 44.45 mm |
| Internal usable width | ~219 mm |
| Rock Pi 4B PCB | 85 × 54 × 1.6 mm, M2.5 holes on 58 × 49 grid, 3.5 mm corner offset |
| 3.5" HDD (SFF‑8301) | 147 × 101.6 × 26.1 mm; bottom 6‑32 holes at x={44.45, 101.6}, y={15.24, 86.36} |

## Layout
- **HDD** sits on the left half of the tray, long axis front→back, **connector
  facing the rear**. Bottom‑mounted via 4× 6‑32 screws through the floor
  (counterbored heads on the underside).
- **SATA→USB adapter** sits in a captured pocket directly behind the HDD's
  connector face. Three short walls (left/right/rear) hold the bridge PCB in
  place; the HDD itself acts as the front stop. The rear wall has a notch
  for the USB‑A cable to exit toward the Pi side.
- **Cable channel**: two low parallel rails on the tray floor route the USB
  cable from the adapter forward to the Pi's USB ports, with two thin
  printed bridges acting as cable‑tie / strain‑relief points.
- **Rock Pi 4B** sits on the right half on 4× M2.5 self‑tapping standoffs
  (6 mm tall, 2.2 mm pilot hole), long axis front→back, USB ports facing
  the front faceplate.
- **Faceplate** has the two M6 rack‑mount holes plus ventilation slots.
- **Lid** is optional and disabled by default (`include_lid = false`).
  Side walls and the rear panel have ventilation slots; the rear has a
  centered cable / power opening.

## Rendering / exporting
Open in OpenSCAD:

```bash
openscad rack_1u_rockpi_hdd.scad
```

Switch the `part` variable at the top of the file to export individual
printable parts:

```bash
# Tray (chassis)
openscad -o tray.stl  -D 'part="tray"' rack_1u_rockpi_hdd.scad
# Faceplate
openscad -o face.stl  -D 'part="face"' rack_1u_rockpi_hdd.scad
# Optional vented lid
openscad -o lid.stl   -D 'part="lid"'  rack_1u_rockpi_hdd.scad
# Full assembly preview (with ghost components)
openscad -o assembly.stl -D 'part="all"' rack_1u_rockpi_hdd.scad
# Assembly preview WITH lid
openscad -o assembly_lid.stl -D 'part="all"' -D 'include_lid=true' rack_1u_rockpi_hdd.scad
```

## Notes
- All parameters are at the top of the SCAD file — adjust `tray_d`, wall
  thickness, standoff height, etc., to suit your rack and printer.
- The `ghost_rockpi` and `ghost_hdd` modules are visualization only; they are
  not part of the printed geometry (they're inside `assembly()` only).
- Verify your specific rack's hole pitch — 10" rack standards vary slightly
  between vendors (DeskPi, MyElectronics, etc.).
