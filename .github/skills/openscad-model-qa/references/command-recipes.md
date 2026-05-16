# Command Recipes

Use these as starting points and adjust file paths, selectors, and cameras to match the model.

## STL Smoke Export

```bash
openscad -q -D 'part="top"' -o /tmp/model_top.stl model.scad
```

## Manifold STL Smoke Export

```bash
openscad --backend=manifold -q -D 'part="top"' -o /tmp/model_top.stl model.scad
```

## Deterministic PNG Render

```bash
openscad \
  --imgsize=1600,900 \
  --camera=0,25,-120,55,0,25,420 \
  --colorscheme=Tomorrow \
  -D 'part="assembled"' \
  -o /tmp/model_assembled.png \
  model.scad
```

## Quick Preview Parse Check

```bash
openscad --preview=thrown-together -o /tmp/model_preview.png model.scad
```

## Workspace Examples

```bash
openscad -q -D 'part="companion"' \
  -o /tmp/rack_hdd_1u_companion_doccheck.stl \
  rack-hdd-1u/rack_hdd_1u.scad

openscad -q -D 'part="top"' \
  -o /tmp/rack_3u_fan_top_doccheck.stl \
  rack-3u-fan-120mm/rack_3u_fan_120mm_split.scad

openscad \
  --imgsize=1600,900 \
  --camera=0,25,-120,55,0,25,420 \
  --colorscheme=Tomorrow \
  -D 'part="hdd_module_xray"' \
  -o /tmp/rack_hdd_1u_xray.png \
  rack-hdd-1u/rack_hdd_1u.scad
```