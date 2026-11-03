{
  description = "Nix packaging for Microsoft's tui-test CLI (https://github.com/microsoft/tui-test)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    shell-use = {
      url = "github:microsoft/tui-test/0.1.1";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      shell-use,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;

      packageFor = pkgs: pkgs.callPackage ./package.nix { src = shell-use; };
    in
    {
      packages = forAllSystems (
        system:
        let
          shell-use = packageFor nixpkgs.legacyPackages.${system};
        in
        {
          inherit shell-use;
          default = shell-use;
        }
      );

      overlays = {
        default = final: _prev: {
          shell-use = packageFor final;
        };
      };

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          shell-use = packageFor pkgs;
        in
        {
          inherit shell-use;
          default = pkgs.runCommand "tui-test-smoke-test" {
            nativeBuildInputs = [ shell-use ];
          } ''
            tui-test usage > $out
          '';
        }
      );
    };
}
