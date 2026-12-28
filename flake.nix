{
  description = "Portable Roblox development environment for nix.xd Nix-Alpine";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-linux" "x86_64-linux" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
    in {
      packages = eachSystem (system:
        let
          pkgs = import nixpkgs { inherit system; };
          roblox-tools = pkgs.writeShellApplication {
            name = "roblox-tools";
            runtimeInputs = with pkgs; [ bash curl git jq podman ];
            text = ''
              export PATH="$HOME/.rokit/bin:$HOME/.local/bin:$PATH"
              exec "$@"
            '';
          };
        in {
          default = roblox-tools;
          toolchain = roblox-tools;
        });

      devShells = eachSystem (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            packages = with pkgs; [ bash curl git jq podman stylua selene ];
            shellHook = ''
              export PATH="$HOME/.rokit/bin:$HOME/.local/bin:$PATH"
              echo "Roblox Nix-Alpine shell: use 'make rokit-install', 'make serve', or 'make ci'"
            '';
          };
        });

      checks = eachSystem (system: {
        flake = self.packages.${system}.default;
      });
    };
}
