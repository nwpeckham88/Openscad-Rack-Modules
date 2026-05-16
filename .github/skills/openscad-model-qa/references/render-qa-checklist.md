# Render QA Checklist

Use this checklist when reviewing an OpenSCAD model before sharing, documenting, or printing it.

## 1. Entry Points

- identify the main SCAD file
- locate the `part` selector and enumerate its documented values
- separate printable selectors from preview-only selectors

## 2. Export Validation

- export at least one printable selector to STL
- prefer the smallest representative printable part first
- if the model is split, export one piece and then the paired layout if needed
- if CGAL struggles, retry with `--backend=manifold`

## 3. Visual Validation

- render at least one deterministic PNG when screenshots matter
- use fixed `--imgsize`, `--camera`, and `--colorscheme` values
- use xray or assembly views only for inspection, not as the sole validation path

## 4. Log Review

- parser errors: immediate fail
- missing include or library errors: hand off to toolchain setup
- warnings: record and assess whether they affect the exported geometry
- volume counts: compare against the intended number of printed bodies, not a generic expectation

## 5. Printability Review

- state the intended build-plate orientation
- inspect for overhangs, trapped roofs, horizontal holes, thin tabs, and inaccessible internal support regions
- note whether the part is printable as-is, printable with orientation constraints, or blocked pending redesign

## 6. Closeout

- list exact commands used
- list selectors checked
- summarize pass or fail status
- capture any remaining risks and the next action