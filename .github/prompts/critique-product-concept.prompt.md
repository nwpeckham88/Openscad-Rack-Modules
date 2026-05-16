---
description: "Critique one or more OpenSCAD files using a structured geometry, support-free printability, and fit rubric."
name: "Critique OpenSCAD Part"
argument-hint: "Paste SCAD code or specify .scad files to review, plus print orientation/material details if known"
agent: "industrial-design-critic"
---
Review the provided material using the standards from:
- [OpenSCAD Product Design Framework](../instructions/seductive-product-design.instructions.md)
- [OpenSCAD Support-Free FDM](../skills/openscad-support-free-fdm/SKILL.md)

Return:
1. Findings by severity, including whether the part is support-free in the intended orientation and which features currently force support or risky bridging
2. Scorecard by review dimension
3. Fast improvement plan, ordered by the edits that remove the most support burden first
4. Open questions

If the input is incomplete, state assumptions about orientation, material, layer height, nozzle size, and support policy before reviewing.
