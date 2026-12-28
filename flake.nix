{
  description = "A macOS tiling window manager with stable logical windows";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      system = "aarch64-darwin";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system} = rec {
        spaceman = pkgs.callPackage ./package.nix { };
        default = spaceman;
      };
      darwinModules.default = import ./module.nix self;
    };

}
