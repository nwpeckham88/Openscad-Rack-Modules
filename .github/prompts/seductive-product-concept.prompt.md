---
description: "Generate a complete, parameterized OpenSCAD file for a product part or enclosure with support-free FDM, printability, and fit constraints."
name: "Generate OpenSCAD Product Part"
argument-hint: "Part type, envelope size, mounts/holes, print orientation, material, nozzle, layer height, support policy, and style intent"
---
Generate one complete OpenSCAD file from the user-provided arguments.

Use this framework as guidance: [OpenSCAD Product Design Framework](../instructions/seductive-product-design.instructions.md)
Use this skill when support-free geometry choices matter: [OpenSCAD Support-Free FDM](../skills/openscad-support-free-fdm/SKILL.md)

If the input is incomplete, state assumptions and proceed with the most plausible defaults. If support policy is not specified, strongly prefer self-supporting geometry.

Return the result in this exact structure.

1. Assumptions
- Bullet list of inferred constraints, units, tolerances, print orientation, and support policy.

2. Parameter Table
- Concise table of key dimensions and clearances used in code.

3. OpenSCAD File
- Output exactly one fenced `scad` code block.
- Include at minimum:
	- Header comments with purpose and units
	- Tunable parameter section
	- Render/part selector when appropriate
	- Helper and feature modules
	- Top-level dispatch or final assembly call
	- Robust boolean operations with `eps` where needed

4. Validation Checklist
- 3 to 6 checks for fit, support-free printability, hole strategy, thread or joinery tolerance, and likely failure points.

Do not output prose-only concept notes in place of code.
