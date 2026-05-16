# Repo Smoke Tests

Use the existing rack models in this workspace as the final environment check after the standalone toolchain verifier passes.

## Commands

From the repository root:

```bash
openscad -q -D 'part="companion"' \
  -o /tmp/rack_hdd_1u_companion_doccheck.stl \
  rack-hdd-1u/rack_hdd_1u.scad

openscad -q -D 'part="top"' \
  -o /tmp/rack_3u_fan_top_doccheck.stl \
  rack-3u-fan-120mm/rack_3u_fan_120mm_split.scad
```

## What Success Looks Like

- both commands exit cleanly
- both STL files are created
- there is no missing-include or parser error output
- this repo has historically validated those two exports successfully

## Notes

- The current rack models in this repository do not use BOSL2 or NopSCADlib directly.
- BOSL2 and NopSCADlib still matter for a broader OpenSCAD workflow, so verify them independently before assuming the whole toolchain is ready.
- Repo memory for this workspace notes that CGAL `Volumes: 2` is normal for a validated single-part export here, while `both` layouts with two separate printable parts report `Volumes: 3`.