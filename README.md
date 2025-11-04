# Nix Environment Setup

## What This Is
Reproducible development environment using Nix flakes. Runs on top of Ubuntu without replacing it.

## Files
- `flake.nix` - Environment definition with all dev tools
- `NIX_SETUP.md` - Detailed documentation
- `QUICK_REFERENCE.md` - Command reference

## System Config
- `~/.config/nix/nix.conf` - Enables flakes (already configured)

## Usage

```bash
# Enter environment
cd ~/nix-build
nix develop

# Verify tools
python --version
node --version
pixi --version

# Exit
exit
```

## Available Shells
```bash
nix develop                    # Default: all tools
nix develop .#minimal          # Minimal: git, gh, jq
nix develop .#python           # Python-focused
```

## Validate
```bash
nix flake check
```

## Edit Environment
Modify `flake.nix` packages list, then re-enter with `nix develop`.

## Integration
- Works alongside pixi, uv, apt
- Does not modify Ubuntu packages
- Completely isolated in `/nix/store`
