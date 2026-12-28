{
  description = "Portable Roblox development toolchain image for nix.xd Nix-Alpine";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-linux" "x86_64-linux" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
    in {
      packages = eachSystem (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = false;
          };

          runtime = with pkgs; [
            bashInteractive
            cacert
            coreutils
            curl
            git
            jq
            unzip
          ];

          image = pkgs.dockerTools.buildLayeredImage {
            name = "localhost/roblo.xd-dev";
            tag = if system == "aarch64-linux" then "arm64" else "x86_64";
            contents = runtime ++ (with pkgs; [ rojo wally stylua selene ]);
            config = {
              WorkingDir = "/workspace";
              Entrypoint = [ "/bin/bash" ];
              Env = [
                "HOME=/workspace"
                "PATH=/bin:/usr/bin:/workspace/.rokit/bin"
              ];
            };
          };
        in {
          container = image;
          default = image;
        });

      checks = eachSystem (system: {
        container = self.packages.${system}.container;
      });
    };
}
