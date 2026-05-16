# Linux Install Guidance

Prefer the distro package when it is recent enough for the requested workflow. If the required feature depends on a newer OpenSCAD build than the distro provides, prefer an official AppImage or newer packaged build rather than bending the model to an older renderer.

## Baseline Packages

Install at least:

- `openscad`
- `git`
- one download tool such as `curl` or `wget`
- `unzip` if the user prefers release archives over git clones

Examples:

```bash
# Debian / Ubuntu
sudo apt update
sudo apt install openscad git curl unzip

# Fedora
sudo dnf install openscad git curl unzip

# Arch
sudo pacman -S openscad git curl unzip
```

If the distro package is too old, install a newer official OpenSCAD build and re-run the verifier before changing any repo code.

## User Library Path

Default Linux user library path:

```bash
mkdir -p "$HOME/.local/share/OpenSCAD/libraries"
```

If the user already centralizes libraries elsewhere, use `OPENSCADPATH` instead of duplicating clones:

```bash
export OPENSCADPATH="$HOME/src/openscad-libraries"
mkdir -p "$OPENSCADPATH"
```

## BOSL2 And NopSCADlib

Install with exact folder names expected by OpenSCAD include statements:

```bash
git clone https://github.com/BelfrySCAD/BOSL2.git \
  "$HOME/.local/share/OpenSCAD/libraries/BOSL2"

git clone https://github.com/nophead/NopSCADlib.git \
  "$HOME/.local/share/OpenSCAD/libraries/NopSCADlib"
```

Update existing clones without rewriting history:

```bash
git -C "$HOME/.local/share/OpenSCAD/libraries/BOSL2" pull --ff-only
git -C "$HOME/.local/share/OpenSCAD/libraries/NopSCADlib" pull --ff-only
```

If the clone contains local edits, stop and confirm before updating it.

## Verification Order

After installation or upgrade:

1. `openscad --version`
2. run [verify-openscad-toolchain.sh](../scripts/verify-openscad-toolchain.sh)
3. run the repo smoke renders in [project-smoke-tests.md](./project-smoke-tests.md)
4. record the resulting OpenSCAD version and library paths in the final report