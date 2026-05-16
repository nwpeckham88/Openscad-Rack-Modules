# Workspace QA Notes

This workspace consistently uses `part` selectors with comment lists that describe printable and preview modes. Discover that selector list before choosing a QA command.

Representative patterns in the current repo:

- printable selectors such as `tray`, `face`, `top`, `bottom`, `module`, `base`, `latch`, and `print_set`
- preview selectors such as `all`, `all_preview`, `assembled`, `xray`, and `envelope`

Known heuristics already validated in this workspace:

- CGAL `Volumes: 2` is normal for validated single-part exports here
- `both`-style layouts with two separate printable bodies commonly report `Volumes: 3`
- `rack_hdd_1u.scad` companion orientation is intended above the HDD tray with fans blowing downward

Use these as workspace-specific expectations, not universal OpenSCAD rules.