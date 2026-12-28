{
  description = "A macOS tiling window manager with stable logical windows";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      forSelectSystems =
        systems: f: lib.genAttrs systems (system: f system (import nixpkgs { inherit system; }));
    in
    {
      packages =
        lib.recursiveUpdate
          (forSelectSystems [ "aarch64-darwin" ] (
            system: pkgs: rec {
              spacemanStable = pkgs.callPackage ./packages/package.nix { channelFile = ./channels/stable.json; };
              spacemanDev = pkgs.callPackage ./packages/package.nix { channelFile = ./channels/dev.json; };
              default = spacemanStable;
            }
          ))
          (
            forSelectSystems
              [
                "aarch64-darwin"
                "x86_64-linux"
              ]
              (
                _: pkgs: {
                  update = pkgs.writeScriptBin "update" /* nu */ ''
                    #!${lib.meta.getExe pkgs.nushell}

                    def fetch [channel: string]: nothing -> any {
                      http get $"https://anoma.ly/release/spaceman/desktop/($channel).json"
                    }

                    def main [directory] {
                      let dev = fetch dev;
                      let stable = fetch stable;
                      $dev | save $'($directory)/dev.json' --force
                      $stable | save $'($directory)/stable.json' --force
                    }
                  '';
                }
              )
          );
      darwinModules.default = import ./modules/darwin.nix self;
      homeManagerModules = {
        spaceman = import ./modules/home-manager.nix self;
        default = self.homeManagerModules.spaceman;
      };
    };

}
