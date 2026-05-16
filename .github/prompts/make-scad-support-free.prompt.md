---
description: "Inspect an existing OpenSCAD model and make it support-free or lower-support for FDM printing while preserving fit and design intent."
name: "Make SCAD Support-Free"
argument-hint: "Specify one or more .scad files, intended print orientation or material if known, and whether supports are forbidden or merely discouraged"
---
Inspect the existing OpenSCAD model and make the smallest set of geometry changes needed to reduce or eliminate support material without breaking fit, assembly intent, or the overall silhouette.

Use this framework as guidance: [OpenSCAD Product Design Framework](../instructions/seductive-product-design.instructions.md)
Use this workflow when support-free geometry choices matter: [OpenSCAD Support-Free FDM](../skills/openscad-support-free-fdm/SKILL.md)

Workflow requirements:

1. State the assumed print orientation, material, layer height, nozzle size, and support policy before changing geometry.
2. Identify the first 1 to 3 features that currently force supports, risky bridges, or unreliable horizontal holes.
3. Prefer this fix order:
- orientation change
- teardrops or polyholes
- sacrificial bridges or hanging-hole transitions
- chamfers instead of downward fillets
- part splitting with joinery
- custom scripted supports only as a last resort
4. Edit the referenced `.scad` file directly when a clear local improvement exists. Do not stop at critique if a focused fix is available.
5. Preserve tunability. Any new tolerance, slop, or print-process parameters must be named near the parameter block.
6. After editing, run at least one focused validation step such as an OpenSCAD render, preview export, or other narrow printability check.

Return the result in this exact structure.

1. Assumptions
- Bullet list of inferred print constraints and support policy.

2. Changes Made
- Short bullets naming the file edits and why they improve support-free printing.

3. Remaining Risks
- Bullet list of any features that still depend on bridging, orientation, or calibration.

4. Validation
- Bullet list of renders, previews, or checks that were run.

If the model is already support-free in a realistic print orientation, say so explicitly and avoid unnecessary edits.