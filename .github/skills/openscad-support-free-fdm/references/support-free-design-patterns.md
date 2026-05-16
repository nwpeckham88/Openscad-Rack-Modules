# Support-Free OpenSCAD Design Patterns

This reference condenses the main support-avoidance patterns that should inform OpenSCAD geometry for FDM printing.

## 1. Overhang Detection By Layer Comparison

The core rule is simple: each new layer must remain supported by the previous one within the printer's safe horizontal offset.

- `offset_max = layer_height / tan(max_overhang_angle)`
- At a 45 degree overhang limit, `offset_max` is approximately equal to the layer height.

OpenSCAD diagnostic pattern:

1. Slice the model at `Z_n` with `projection(cut=true)`.
2. Slice again at `Z_(n-1)`.
3. Dilate the lower slice with `offset(r=offset_max)`.
4. Subtract the dilated lower slice from the upper slice.
5. Any remaining region is an unsupported overhang candidate.

Practical guidance:

- Use `color([1, 0, 0, 0.8])` to overlay violations in preview.
- Use `#` to debug the subtractive geometry.
- Use `%` to ghost the main body and reveal internal failures.
- Use `!` to isolate one diagnostic branch.
- Use `*` to disable expensive diagnostic loops before the final render.

## 2. Horizontal Hole Strategy Matrix

| Strategy | Use when | Tradeoff |
| --- | --- | --- |
| Circular cylinder | Supports are acceptable or the hole prints vertically | Sagging apex and hole shrinkage when printed horizontally |
| Polyhole | Diameter accuracy matters but slight apex imperfection is acceptable | Still leaves some unsupported roof on larger diameters |
| Teardrop | The hole must be support-free and the roof must stay crisp | Consumes more vertical clearance |
| Truncated teardrop | Support-free behavior is needed but headroom is limited | Introduces a small flat bridge or notch |

Polyhole rule of thumb:

- `segments = max(round(2 * diameter), 3)`
- `adjusted_radius = (diameter / 2) / cos(180 / segments)`

The adjusted polygon keeps the effective inscribed diameter close to nominal after FDM shrinkage.

## 3. Vertical Counterbores And Buried Hardware

The failure case is a smaller circular wall starting above a larger empty cavity. A slicer can bridge straight lines well; it cannot draw a floating inner circle cleanly.

Preferred fixes:

- Sacrificial bridge: add a one or two layer-thick membrane where the large cavity ends so the next circular wall has a floor.
- Hanging hole: step the transition down over multiple layers so each new layer anchors to the previous one.

When scripting these features:

- parameterize bridge thickness by `layer_height`
- keep the bridge intentionally thin enough to puncture after printing
- use sequential geometry, not slicer support, when the gap is large or inaccessible

## 4. Downward Edges: Chamfers Beat Fillets

Downward-facing fillets eventually approach horizontal tangency, which creates severe overhangs. Replace them with constant-angle chamfers unless the part orientation makes the edge self-supporting.

Preferred implementations:

- BOSL2 chamfers and edge masks
- cone or prismoid subtraction to shear sharp edges into printable slopes
- explicit polyhedron or mask geometry for predictable performance

Avoid using `minkowski()` as a default chamfer or fillet tool for complex parts. It is expensive and often unnecessary when faster mask or intersection methods exist.

## 5. Threads Need Slop

FDM threads are not nominally exact. Their undersides behave like a continuous helical overhang.

Recommended defaults:

- start near `0.15` to `0.20` mm of thread slop for FDM mating threads
- orient threaded features to reduce unsupported roofs where possible
- prefer explicit library parameters over implicit slicer compensation

For BOSL2 and similar libraries, make the slop a first-class parameter rather than a hidden constant.

## 6. Split Parts When Geometry Fights The Process

If support-free local edits become awkward, split the part into flat-printing sections and add joinery.

Good support-free joinery:

- tapered dovetails
- snap pins and sockets
- rabbit clips

Starting clearance ranges:

- interference fit: `0.00-0.15` mm
- transition fit: `0.20-0.30` mm
- clearance fit: `0.40-0.50+` mm

These are starting bands, not guarantees. Calibrated printer behavior still determines final fit.

## 7. Scripted Custom Supports As A Last Resort

If support is truly unavoidable, model it yourself so its contact is minimal and accessible.

Guidelines:

- wide base for bed adhesion
- trunk roughly two extrusion widths wide so the slicer emits simple walls
- tapered tip that stops about `0.15-0.20` mm below the supported face
- array or vector-driven placement for repeatability

Use this only when changing the part topology would damage function, tolerance, or appearance.

## 8. Manifold Backend Matters

Dense boolean trees, chamfer masks, joinery arrays, and diagnostic geometry all benefit from the Manifold backend.

Prefer a toolchain that can run:

- `openscad --backend=manifold ...`

Use Manifold-backed renders for:

- complex support-free redesigns
- dense part splits and joiners
- boolean-heavy diagnostic overlays
- large patterned vent fields or repeated hole arrays

Treat CGAL-only success as a fallback, not the preferred end state, when the workflow depends on deep boolean composition.