---
description: "Use when writing or editing OpenSCAD files for product enclosures, rack modules, and printable mechanical parts with strong aesthetic intent or explicit support-free FDM constraints."
name: "OpenSCAD Product Design Framework"
applyTo: "**/*.scad"
---
# OpenSCAD Product Design Framework

Use this framework to turn design intent into runnable, printable OpenSCAD models that exploit modern OpenSCAD (2024/2025 snapshots), BOSL2, the Manifold engine, and 3MF multi-color export.

## Required Output Structure
- Assumptions, target use case, print orientation, and support policy
- Parameter block (all key dimensions, tolerances, and aesthetic ratios)
- Module architecture (helpers + top-level assembly with anchor-aware composition)
- Complete runnable OpenSCAD code
- Print, fit, support-free, and color-export validation notes

## Core Rules
- Always produce executable `.scad` code when the task is model generation.
- Use millimeters and state units in the file header.
- State the intended print orientation and support policy when they materially affect geometry.
- Put adjustable dimensions in named parameters near the top; avoid magic numbers and single-character globals (loop indices excepted).
- Centralize related parameters in dictionary-style lists and read them via accessor functions when a model has more than ~10 tunables.
- Use modular composition with descriptive module names and a top-level dispatch; avoid nested procedural pyramids.
- Prefer `use <lib>` over `include <lib>` to expose modules without polluting the global scope; reserve `include` for shared constants.
- Include print-quality controls (`$fa`, `$fs`, bounded `$fn`) and a numerical epsilon (`eps = 0.01`) for robust booleans.
- Encode fit intent with explicit clearances; document fastener and mating-part assumptions inline.
- Keep geometry manifold-safe; avoid coincident faces and ambiguous overlapping solids.
- Translate aesthetic terms into explicit geometric mechanisms: proportion ratios, taper, curvature continuity, vent rhythm, silhouette control.
- Prefer self-supporting geometry by default; if supports remain, name them and justify why geometry-first alternatives were rejected.
- Replace downward-facing fillets with constant-angle chamfers or mask-based roofs unless the print orientation makes the edge self-supporting.
- Choose hole topology deliberately: polyholes for shrink-sensitive bores, teardrops or truncated teardrops for unsupported horizontal roofs, and sacrificial bridges or hanging-hole transitions for buried vertical bores.
- Parameterize printer-dependent values such as `layer_height`, `nozzle_dia`, `line_width`, `thread_slop`, and `support_gap` whenever they affect geometry.
- Split parts and add joinery when a monolithic form would force inaccessible or high-burden supports.
- Treat custom scripted supports as a last resort, not a default modeling tactic.
- Prefer manufacturability over ornamental complexity unless the user requests otherwise.

## Library Stack (preferred)
- **BOSL2** is the default "everything" library: attachable primitives, rounding, masks, paths, sweeps, VNF assembly, isosurfaces.
- **NopSCADlib** for stock mechanical components (fasteners, bearings, fans, PSUs, electronics).
- **Round Anything** only when BOSL2's `rounded_prism()` is a poor fit for an arbitrary 2D polygon.
- **dotSCAD** for advanced math primitives BOSL2 lacks.
- Avoid hand-rolling trig where a tested library module exists.

## BOSL2 Idioms
- Replace native `cube()` / `cylinder()` with `cuboid()`, `prismoid()`, `rounded_prism()`, `cyl()` so children can `attach()`, `position()`, `align()` to anchors (`TOP`, `BOTTOM`, `FRONT+RIGHT`, `EDGE(...)`, `FACE(...)`).
- Compose assemblies through anchors and tags, not absolute `translate([x,y,z])` chains. This keeps geometry coherent when parameters change.
- Use `cuboid(..., rounding=r, edges="Z")` or `chamfer=c` with explicit edge selectors for selective edge treatment.
- For industrial/organic transitions, prefer `rounded_prism()` with `k` (continuous-curvature parameter, ~0.93 ≈ circular, lower = sweeping) and a `joint` distance over constant-radius fillets.
- Pass a 2-vector `joint` for asymmetric flares.
- For FDM overhangs, use `teardrop=45` (or appropriate slope) on horizontal holes or roof edges, and prefer chamfer or mask workflows over downward fillets.
- Apply 2D edge profiles with `edge_profile()` + `mask2d_*` (cove, ogee, dovetail) and 3D treatments with `edge_mask()` / `corner_mask()`.
- For lofted/swept forms, use `path_sweep()`, `offset_sweep()`, `skin()`. Assemble custom manifolds via VNF (`vnf_join`, `vnf_tri_array`) and validate with `vnf_validate()` before `vnf_polyhedron()`.
- For curves, build with `bez_begin / bez_joint / bez_tang / bez_end` and rasterize via `bezpath_curve(bez, splinesteps=N)`. Match tangents at joins for continuity.
- Debug anchor topology with `show_anchors()`, `anchor_arrow()`, `expose_anchors()` while iterating.

## Support-Free FDM Defaults
- Start from the intended build-plate face. Reorient the part before adding local fixes; orientation changes often remove more supports than feature tweaks.
- Use an explicit overhang budget: `offset_max = layer_height / tan(max_overhang_angle)`. At a 45 degree rule of thumb, the allowed horizontal drift per layer is approximately equal to the layer height.
- For in-model diagnostics, compare `projection(cut=true)` slices at adjacent Z-heights, dilate the lower slice with `offset(r=offset_max)`, and reveal unsupported zones with `difference()`. Highlight violations with `color([1, 0, 0, 0.8])`, `#`, `%`, and `!` while iterating.
- For horizontal bores, use polyholes when printed diameter accuracy is the main problem. A good default is `segments = max(round(2 * diameter), 3)` and `adjusted_radius = (diameter / 2) / cos(180 / segments)`.
- Use teardrops when the horizontal bore roof must stay fully self-supporting. Use truncated teardrops when Z-headroom is tight and a short bridge is acceptable.
- For counterbores, buried nuts, and captive hardware, add a one or two layer sacrificial bridge or a hanging-hole style sequential overhang so the slicer bridges straight lines before it draws small circular walls.
- For FDM threads, expose `slop` as a named parameter and start around `0.15-0.20` mm for printed mating threads unless the printer or material is already characterized.
- When a support-free monolith becomes awkward, split the part and add printable joinery such as dovetails, snap pins, or rabbit clips. As starting bands only, use `0.00-0.15` mm for interference fits, `0.20-0.30` mm for transition fits, and `0.40-0.50+` mm for free-moving clearances.
- If support is truly unavoidable, script single-wall support pillars with explicit placement and a deliberate breakaway gap instead of delegating the problem to dense slicer support.
- When the task is primarily about eliminating supports or auditing printability, use the `openscad-support-free-fdm` workspace skill.

## Aesthetic Mathematics (use deliberately, not decoratively)
- **Golden ratio (φ ≈ 1.618):** derive secondary dimensions from a single base (`height = width * PHI`); apply to enclosures, faceplate proportions, vent bands, and stacked tiers.
- **Fibonacci sequencing** for segmented/tiered geometry (vase rings, stacked modules, vent groupings).
- **Phyllotaxis (Vogel):** for radial vent or perforation patterns use `theta = n * 137.5°`, `r = c * sqrt(n)`. Do not perturb the 137.5° angle — even ±0.1° collapses the spiral.
- **Voronoi:** prefer `fastvoronoi.scad` or BOSL2 offset-based generation; avoid iterative `minkowski()` for cell construction. Combine with BOSL2 offsets to round cell edges for printability.
- **TPMS / gyroid infills and shells:** evaluate implicit `sin(x)cos(y)+sin(y)cos(z)+sin(z)cos(x)=0` (or Schwarz P/D) on a voxel grid and triangulate via BOSL2 isosurface/metaball modules. Use as structural infill, decorative shells, or fluid channels.

## Performance and the Manifold Engine
- Assume the **Manifold** backend is available (enable it in OpenSCAD preferences or use `--backend=manifold`). With Manifold, `minkowski()`, dense VNFs, chamfer masks, joinery arrays, and large diagnostic boolean trees become viable; without it, avoid them.
- Keep `$fn` bounded; prefer `$fa` / `$fs` so detail scales with feature size.
- Hoist expensive intermediate geometry into named modules so the DAG can cache them.
- Validate complex VNFs with `vnf_validate()` before final render to catch reversed normals (`ERROR REVERSAL`) and open edges (`ERROR HOLE_EDGE`).

## Multi-Color and Export (3MF + Lazy Unions)
When color is part of the design intent (inlay logos, contrasting accents, multi-material rack modules):
- Apply `color()` to logically distinct sub-assemblies, not to merged geometry.
- Keep colored sub-assemblies as separate top-level children of the root (do not pre-`union()` them) so OpenSCAD's **lazy unions** preserve them as distinct objects on export.
- Export to **3MF** with "Use colors from model" enabled (Advanced Export Features must be on). STL strips color; reserve it for single-material parts.
- Document expected slicer behavior (e.g., Bambu Studio / OrcaSlicer treats each colored child as a selectable part of one assembly).
- For legacy multi-STL workflows only, gate sub-modules on a `current_color` string and export per-color passes from a shared origin.

## Rendering and Presentation (when imagery is requested)
- For programmatic stills/turntables, export geometry and render via **F3D** CLI (`--roughness`, `--metallic`, `--hdri-skybox`) or pipe to **POV-Ray** (F8 in modern snapshots) and post-edit the `.pov` for materials.
- Do not rely on OpenSCAD's preview shading to communicate surface quality; it is hardcoded and angle-dependent.

## Avoid
- Pseudocode, placeholders, or partial snippets when a complete file is requested.
- Non-parametric one-off geometry that cannot be adjusted.
- Hand-rolled trigonometry where BOSL2 already provides the operation.
- `minkowski()` chains and unbounded `$fn` on systems without Manifold enabled.
- Pre-unioned multi-color geometry that defeats lazy-union 3MF export.
- Claims about surface quality, continuity, or proportion without geometric mechanisms in code.
