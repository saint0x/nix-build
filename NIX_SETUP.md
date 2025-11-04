# Nix Setup Guide - Ubuntu System Reproduction

## What Is This?

This flake captures your current Ubuntu development environment so you can reproduce it anywhere. Think of it as a recipe for your exact dev setup.

## Important: You Already Have Nix Installed! ✓

Good news: **Nix 2.32.2 is already installed** on your system. You don't need to reinstall anything.

I've configured it to enable **flakes** (modern Nix feature) via `~/.config/nix/nix.conf`.

## What vs. How

### NixOS vs. Nix Package Manager

You asked if you need to "reset your system to run nix" - **NO!** Here's the difference:

1. **NixOS** (full operating system)
   - Requires wiping Ubuntu and doing a fresh OS install
   - Your entire system is configured via `/etc/nixos/configuration.nix`
   - Immutable and fully reproducible
   - **NOT what you're doing**

2. **Nix Package Manager** (what you have)
   - Installed ON TOP of Ubuntu
   - Lives in `/nix/store` directory
   - Coexists peacefully with your Ubuntu packages
   - Can be uninstalled anytime
   - **THIS is what you're using**

Your Ubuntu system stays exactly as-is. Nix just adds extra capabilities.

## How Nix Works (Quick Overview)

```
Traditional:                    With Nix:
┌─────────────────┐            ┌─────────────────┐
│ System-wide     │            │ Your Ubuntu     │
│ /usr/bin/python │            │ packages        │
│ /usr/bin/node   │            │ /usr/bin/*      │
└─────────────────┘            └─────────────────┘
                                        │
                               ┌────────┴─────────┐
                               │ Nix isolated env │
                               │ /nix/store/*     │
                               │ (when you enter) │
                               └──────────────────┘
```

When you run `nix develop`, you enter an isolated environment with specific tool versions. When you exit, you're back to normal Ubuntu.

## Using Your Flake

### Quick Start

```bash
# Enter the development environment
cd ~
nix develop

# You're now in a Nix shell with all your tools!
# Try: python --version, node --version, pixi --version

# Exit back to Ubuntu
exit
```

### Available Shells

The flake provides multiple environments:

```bash
# Full development environment (default)
nix develop

# Minimal environment (just Python, Node, git, jq)
nix develop .#minimal

# Python-focused environment
nix develop .#python
```

### Making It Reproducible Elsewhere

The beauty of Nix: copy `flake.nix` to another machine (Mac, another Linux distro, etc.) and run:

```bash
nix develop
```

Boom - same environment, guaranteed.

## What's Included

Your `flake.nix` captures:

### Package Managers & Environment Tools
- **pixi** (you're using this in aria-vllm project!)
- **uv** (fast Python package installer)

### Programming Languages
- **Python 3.12** (matches your system)
- **Node.js 22** (latest LTS)
- **Rust toolchain** (via rustup)
- **C/C++ toolchain** (gcc, clang-18, cmake, ninja)

### CLI Tools
- **git, gh** (GitHub CLI)
- **grpcurl** (gRPC testing)
- **jq** (JSON processing)
- **tmux, screen, vim** (terminal tools)
- **htop, lsof, strace** (system monitoring)
- **curl, wget** (network tools)

### Build Tools
- cmake, ninja, make, pkg-config

## Customizing Your Flake

The `flake.nix` is well-commented. To add/remove packages:

1. Open `~/flake.nix`
2. Edit the `buildInputs` list
3. Run `nix develop` again (it will rebuild)

### Example: Adding Docker

```nix
buildInputs = with pkgs; [
  # ... existing packages ...
  docker
  docker-compose
];
```

### Example: Adding Python Packages

You have two options:

**Option 1: Add to Nix** (for system-level tools)
```nix
python312Packages.boto3
python312Packages.requests
python312Packages.pandas
```

**Option 2: Use pip/uv inside the Nix shell** (recommended for project deps)
```bash
nix develop
uv pip install boto3 requests pandas
```

## What About Your Existing Tools?

### pixi
You're already using **pixi** for project environments (I saw your `aria-vllm/pixi.toml` with MAX dependencies). This is perfect:

- Use **Nix** for system-level dev tools
- Use **pixi** for project-specific dependencies (especially MAX/Modular stuff)

They work together beautifully!

### uv (Python package manager)
Already in your `~/.local/bin/uv`. The flake includes it too, so it's available in your Nix environments.

### Your Existing Ubuntu Packages
Nothing changes! Your 779 apt packages stay exactly as-is. Nix environments are isolated and temporary.

## Understanding the Workflow

### Typical Usage Pattern

```bash
# 1. Start a new project
mkdir my-project
cd my-project

# 2. Enter Nix environment
nix develop ~/flake.nix

# 3. Use tools as normal
python --version
node --version
uv venv .venv
source .venv/bin/activate
uv pip install ...

# 4. Do your work
# (all tools available, isolated from system)

# 5. Exit when done
exit

# You're back to regular Ubuntu
```

### For Existing Projects (like aria-vllm)

```bash
cd ~/aria-vllm

# Option A: Use pixi as you've been doing
pixi shell

# Option B: Use Nix for base tools, then pixi
nix develop ~/flake.nix
pixi shell

# Option C: Create a project-specific flake
# (copy ~/flake.nix to ~/aria-vllm/flake.nix and customize)
```

## Advanced: Project-Specific Flakes

You can create a `flake.nix` in each project directory:

```bash
cd ~/aria-vllm
cp ~/flake.nix .
# Edit to add project-specific tools
nix develop  # Uses local flake
```

Then anyone who clones your project can:
```bash
git clone <your-repo>
cd <your-repo>
nix develop
# Exact environment, ready to go
```

## Troubleshooting

### "experimental Nix feature 'flakes' is disabled"

Already fixed! I created `~/.config/nix/nix.conf` with:
```
experimental-features = nix-command flakes
```

If you still see this, run:
```bash
nix --extra-experimental-features 'nix-command flakes' develop
```

### "error: getting status of '/nix/var/nix/profiles/per-user/...'

Nix needs to create user profiles. Run:
```bash
sudo mkdir -p /nix/var/nix/profiles/per-user/$USER
sudo chown -R $USER /nix/var/nix/profiles/per-user/$USER
```

### Nix is Slow / Downloads Everything

First run downloads packages to `/nix/store`. After that, it's instant because Nix caches everything.

### How to Uninstall Nix

If you ever want to remove Nix completely:

```bash
# Remove Nix
sudo rm -rf /nix
rm -rf ~/.nix-profile ~/.nix-defexpr ~/.nix-channels ~/.config/nix

# Remove from PATH (edit ~/.bashrc, remove Nix lines)
```

Your Ubuntu system will be completely unaffected.

## Common Questions

### Will this conflict with my Ubuntu packages?

No! Nix environments are isolated. Your Ubuntu packages are untouched. When you `exit` the Nix shell, you're back to regular Ubuntu.

### What about my pixi environments?

pixi and Nix work together perfectly:
- **Nix**: System-level tools (git, gh, base Python/Node)
- **pixi**: Project-specific dependencies (MAX, transformers, etc.)

You can run `pixi` inside a Nix shell without issues.

### Should I put ALL my tools in Nix?

Up to you! Common pattern:
- **Nix**: Core dev tools you use across projects
- **pixi/uv/pip**: Project-specific dependencies
- **apt**: System-level Ubuntu packages

### Can I use this on other machines?

YES! That's the point of Nix. Copy `flake.nix` to any machine with Nix installed and run `nix develop` - identical environment.

### What about my ~/.bashrc customizations?

They're preserved. Nix shells run on top of your normal shell, so aliases, functions, etc. still work.

## Next Steps

1. **Test it:**
   ```bash
   cd ~
   nix develop
   # Play around, test tools
   exit
   ```

2. **Customize:**
   - Edit `~/flake.nix` to add/remove tools
   - Try different shells: `nix develop .#minimal`

3. **Use it:**
   - Start new projects with `nix develop`
   - Create project-specific flakes
   - Share with team members for reproducibility

4. **Learn more:**
   - https://nixos.org/manual/nix/stable/
   - https://zero-to-nix.com/
   - https://nix.dev/

## Files Created

- `~/flake.nix` - Your environment definition
- `~/.config/nix/nix.conf` - Nix configuration (enables flakes)
- This guide: `~/NIX_SETUP.md`

## TL;DR

```bash
# Enter reproducible dev environment
nix develop

# All your tools are available
python --version
node --version
pixi --version
uv --version
gh --version

# Do work

# Exit back to Ubuntu
exit
```

That's it! Nix runs on Ubuntu, doesn't replace it. You now have reproducible development environments. 🎉
