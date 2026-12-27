{
  description = "A macOS tiling window manager with stable logical windows";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      forSelectSystems =
        systems: f: nixpkgs.lib.genAttrs systems (system: f system (import nixpkgs { inherit system; }));
    in
    {
      packages = forSelectSystems [ "aarch64-darwin" ] (
        system: pkgs: {
          spaceman = pkgs.callPackage ./package.nix { };
          default = self.packages.${system}.spaceman;
        }
      );
    };
}
