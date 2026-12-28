self:
{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.spaceman;
  format = pkgs.formats.toml { };
  inherit (lib) types;
in
{
  options.services.spaceman = {
    enable = lib.mkEnableOption "spaceman window manager";
    package = lib.mkOption {
      description = "Spaceman package to use";
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.spaceman;
    };
    settings = lib.mkOption {
      type = types.submodule {
        freeformType = format.type;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    launchd.user.agents.spaceman = {
      command = "${cfg.package}/Applications/Spaceman.app/Contents/MacOS/spaceman-agent";
      serviceConfig = {
        RunAtLoad = true;
        KeepAlive = {
          SuccessfulExit = false;
        };
      };
    };
  };
}
