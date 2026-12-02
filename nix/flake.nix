{
  description = "Linux Terminal Environment";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      nixpkgsFor = forAllSystems (system: import nixpkgs { inherit system; config.allowUnfree = true; });

      apps = pkgs: with pkgs; [
        # Terminal Tools
        age
        bat
        btop
        curl
        delta
        eza
        fd
        ffmpeg
        fzf
        gemini-cli
        gh
        git
        glow
        imagemagick
        jq
        micro
        ripgrep
        tmux
        tree
        uv
        wget
        zoxide
        superfile

        # Upstream binary releases, always the latest (needs --impure)
        (callPackage ./chatgpt-desktop.nix { })
        (callPackage ./t3.nix { })
        (callPackage ./claude-code.nix { })

        # Containers
        docker
      ];
    in {
      devShells = forAllSystems (system: {
        default = nixpkgsFor.${system}.mkShell { packages = apps nixpkgsFor.${system}; };
      });

      packages = forAllSystems (system: {
        default = nixpkgsFor.${system}.buildEnv {
          name = "terminal-apps";
          paths = apps nixpkgsFor.${system};
        };
      });
    };
}
