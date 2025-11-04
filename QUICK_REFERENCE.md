# Nix Quick Reference

## Most Common Commands

```bash
# Enter default dev environment
nix develop

# Enter minimal environment
nix develop .#minimal

# Enter Python-focused environment
nix develop .#python

# Update flake inputs (get latest packages)
nix flake update

# Check what's in your flake
nix flake show

# See all available commands in your environment
nix develop -c compgen -c | grep -v '^_'
```

## Workflow Cheat Sheet

### Starting a New Project

```bash
mkdir my-project && cd my-project
nix develop ~/flake.nix
# or copy flake.nix to project:
cp ~/flake.nix .
nix develop
```

### Working with Existing Projects

```bash
cd ~/aria-vllm
nix develop ~/flake.nix
pixi shell  # Can use pixi inside Nix!
```

### Running One-Off Commands

```bash
# Run a command in Nix env without entering shell
nix develop ~/flake.nix -c python --version
nix develop ~/flake.nix -c npm install
```

## Quick Edits

### Add a Package

1. Open `~/flake.nix`
2. Find `buildInputs = with pkgs; [`
3. Add package name (search at https://search.nixos.org)
4. Run `nix develop` again

Example:
```nix
buildInputs = with pkgs; [
  # existing packages...
  neovim        # Add this
  ripgrep       # Add this
];
```

### Add a Python Package

Two ways:

**Via Nix** (in flake.nix):
```nix
python312Packages.pandas
python312Packages.numpy
```

**Via pip/uv** (inside nix develop):
```bash
nix develop
uv pip install pandas numpy
```

## Your Current Setup

### What You Already Have
- **Nix 2.32.2** installed ✓
- **pixi 0.59.0** in ~/.pixi/bin ✓
- **uv 0.9.7** in ~/.local/bin ✓
- **rustup** with stable toolchain ✓
- **Python 3.12** system-wide ✓
- **Node.js 20.x** system-wide ✓

### What the Flake Provides
All the above PLUS isolated versions you can control per-project.

## Troubleshooting Quick Fixes

### Flakes not enabled
```bash
# Check config
cat ~/.config/nix/nix.conf

# Should contain:
# experimental-features = nix-command flakes
```

### Permission issues
```bash
sudo mkdir -p /nix/var/nix/profiles/per-user/$USER
sudo chown -R $USER /nix/var/nix/profiles/per-user/$USER
```

### Slow first run
Normal! Nix downloads and caches everything. Second run is instant.

### Check Nix status
```bash
nix --version
nix flake check ~/flake.nix
nix doctor
```

## Integration with Your Tools

### With pixi
```bash
nix develop
pixi shell  # Works fine together
```

### With uv
```bash
nix develop
uv venv
source .venv/bin/activate
uv pip install ...
```

### With Docker (if you add it to flake)
```bash
nix develop
docker run ...
```

## File Locations

```
~/flake.nix                    # Your environment definition
~/NIX_SETUP.md                 # Full guide
~/QUICK_REFERENCE.md           # This file
~/.config/nix/nix.conf         # Nix settings
~/.nix-profile                 # Symlink to current Nix profile
/nix/store/                    # All Nix packages (don't touch!)
```

## Learning Path

1. **Start simple:** `nix develop` → play around → `exit`
2. **Customize:** Edit `buildInputs` in flake.nix
3. **Per-project:** Copy flake.nix to projects
4. **Share:** Commit flake.nix to git repos
5. **Advanced:** Learn about overlays, modules, NixOS

## Useful Resources

- Search packages: https://search.nixos.org/packages
- Quick intro: https://zero-to-nix.com/
- Official manual: https://nixos.org/manual/nix/stable/
- Flakes: https://nixos.wiki/wiki/Flakes

## Remember

- **Nix doesn't replace Ubuntu** - it runs on top
- **Exit the shell** with `exit` or Ctrl+D
- **Your Ubuntu packages are untouched** - Nix is isolated
- **First run downloads packages** - be patient
- **Reproducible everywhere** - same flake.nix = same environment

## One-Liners

```bash
# Check everything works
nix develop -c echo "Nix works!"

# See what packages would be installed
nix flake show

# Clean old packages (free space)
nix-collect-garbage -d

# Update all packages to latest
nix flake update && nix develop

# Create a new project with this flake
mkdir newproj && cd newproj && cp ~/flake.nix . && nix develop
```
