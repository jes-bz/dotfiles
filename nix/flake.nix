{
  description = "Linux Terminal Environment";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      nixpkgsFor = forAllSystems (system: import nixpkgs { inherit system; config.allowUnfree = true; });

      terminalApps = pkgs: with pkgs; [
        # Terminal Tools
        age
        bat
        btop
        curl
        delta
        eza
        fd
        fzf
        gh
        git
        glow
        jq
        micro
        ripgrep
        tmux
        tree
        uv
        wget
        zoxide
      ];

      apps = pkgs: terminalApps pkgs ++ (with pkgs; [
        ffmpeg
        gemini-cli
        imagemagick
        superfile

        # Upstream binary releases, always the latest (needs --impure)
        (callPackage ./chatgpt-desktop.nix { })
        (callPackage ./t3.nix { })
        (callPackage ./claude-code.nix { })

        # Containers
        docker
      ]);

      androidApps = pkgs: terminalApps pkgs ++ (with pkgs; [
        antigravity-cli
        claude-code
        codex
        (callPackage ./t3.nix {
          pinnedRelease = {
            version = "0.1.8";
            hash = "sha256-K/+/YI7vc2xcNeNDGn5SYdDJCeM9io/rg+8mo3R8+PQ=";
          };
        })
      ]);
    in {
      devShells = forAllSystems (system: {
        default = nixpkgsFor.${system}.mkShell { packages = apps nixpkgsFor.${system}; };
      });

      packages = forAllSystems (system: {
        default = nixpkgsFor.${system}.buildEnv {
          name = "terminal-apps";
          paths = apps nixpkgsFor.${system};
        };
      } // nixpkgs.lib.optionalAttrs (system == "aarch64-linux") {
        android-agent = nixpkgsFor.${system}.buildEnv {
          name = "android-agent-tools";
          paths = androidApps nixpkgsFor.${system};
        };
      });
    };
}
