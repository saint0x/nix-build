{
  description = "Ubuntu system reproduction - development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          name = "ubuntu-repro-env";

          buildInputs = with pkgs; [
            # ========================================
            # PACKAGE MANAGERS & ENVIRONMENT TOOLS
            # ========================================
            pixi              # Conda-based package manager (you're using this!)
            uv                # Fast Python package installer

            # ========================================
            # PROGRAMMING LANGUAGES & RUNTIMES
            # ========================================
            # Python
            python312
            python312Packages.pip
            python312Packages.virtualenv

            # Node.js ecosystem
            nodejs_22         # Latest LTS
            corepack          # npm/yarn/pnpm manager

            # Rust
            rustup            # Rust toolchain manager
            cargo
            rustc
            rust-analyzer

            # C/C++ toolchain
            gcc
            clang_18
            cmake
            ninja
            pkg-config

            # ========================================
            # VERSION CONTROL & COLLABORATION
            # ========================================
            git
            gh                # GitHub CLI

            # ========================================
            # CLI UTILITIES & TOOLS
            # ========================================
            # Network tools
            curl
            wget
            grpcurl

            # JSON/Data processing
            jq

            # Terminal multiplexers & editors
            tmux
            screen
            vim

            # System monitoring
            htop
            lsof
            strace

            # Build tools
            gnumake

            # ========================================
            # OPTIONAL: Uncomment if needed
            # ========================================
            # docker            # Container runtime
            # kubectl           # Kubernetes CLI
            # terraform         # Infrastructure as code
            # awscli2           # AWS CLI

            # ========================================
            # Python packages (common ones)
            # ========================================
            # Uncomment if you want these in the Nix env
            # python312Packages.boto3
            # python312Packages.requests
            # python312Packages.click
            # python312Packages.cryptography
            # python312Packages.pyyaml
          ];

          shellHook = ''
            echo "=========================================="
            echo "  Ubuntu Reproduction Environment"
            echo "=========================================="
            echo ""
            echo "Available tools:"
            echo "  - Python: $(python --version 2>&1)"
            echo "  - Node: $(node --version)"
            echo "  - Rust: $(rustc --version)"
            echo "  - pixi: $(pixi --version)"
            echo "  - uv: $(uv --version)"
            echo ""
            echo "This environment includes:"
            echo "  ✓ All your CLI tools (gh, grpcurl, jq, etc)"
            echo "  ✓ Build toolchains (gcc, clang, cmake)"
            echo "  ✓ Package managers (pixi, uv, cargo, npm)"
            echo ""
            echo "Note: This doesn't replace your Ubuntu packages,"
            echo "      it provides an isolated reproducible environment."
            echo "=========================================="

            # Set up Rust toolchain via rustup
            export RUSTUP_HOME="$PWD/.rustup"
            export CARGO_HOME="$PWD/.cargo"

            # Python virtual environment location
            export VIRTUAL_ENV="$PWD/.venv"

            # Add local bin to PATH for uv/pip installs
            export PATH="$PWD/.venv/bin:$PATH"
          '';

          # Environment variables
          env = {
            # Prevent Python from writing bytecode
            PYTHONDONTWRITEBYTECODE = "1";
            # Force Python to use UTF-8 encoding
            PYTHONIOENCODING = "utf-8";
          };
        };

        # Alternative: minimal shell for quick tasks
        devShells.minimal = pkgs.mkShell {
          name = "minimal-env";
          buildInputs = with pkgs; [
            python312
            nodejs_22
            git
            jq
          ];
        };

        # Alternative: Python-focused shell
        devShells.python = pkgs.mkShell {
          name = "python-env";
          buildInputs = with pkgs; [
            python312
            python312Packages.pip
            python312Packages.virtualenv
            uv
            pixi
          ];
        };
      }
    );
}
