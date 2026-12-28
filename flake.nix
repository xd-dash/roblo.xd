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
          pkgs = import nixpkgs { inherit system; config.allowUnfree = false; };
          runtime = with pkgs; [ bashInteractive cacert coreutils curl git jq unzip glibc patchelf findutils ];
          entrypoint = pkgs.writeShellScriptBin "roblo-entrypoint" (builtins.readFile ./bin/roblo-entrypoint);
          image = pkgs.dockerTools.streamLayeredImage {
            name = "localhost/roblo.xd-rokit-base";
            tag = if system == "aarch64-linux" then "arm64" else "x86_64";
            contents = runtime ++ [ entrypoint ];
            config = {
              WorkingDir = "/workspace";
              Entrypoint = [ "/bin/roblo-entrypoint" ];
              Env = [ "HOME=/workspace" "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt" "ROKIT_VERSION=1.2.0" "ROKIT_INTERPRETER=${pkgs.glibc}/lib/ld-linux-aarch64.so.1" "ROKIT_RPATH=${pkgs.glibc}/lib" "PATH=/workspace/.rokit/bin:/workspace/.local/bin:/bin:/usr/bin" ];
            };
          };
        in { rokit-base = image; container = image; default = image; });
      checks = eachSystem (system: { container = self.packages.${system}.container; });
    };
}
