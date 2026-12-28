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

  spacemanConfig = format.generate "spaceman-config.toml" cfg.settings;
in
{
  options.services.spaceman = {
    enable = lib.mkEnableOption "spaceman window manager";
    package = lib.mkOption {
      description = "Spaceman package to use";
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.spacemanStable;
    };
    settings = lib.mkOption {
      type = types.submodule {
        freeformType = format.type;
        options.version = lib.mkOption {
          description = "Spaceman configuration schema version. Only version 1 is accepted.";
          default = 1;
        };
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
        EnvironmentVariables.SPACEMAN_CONFIG = "${spacemanConfig}"; # as per https://github.com/anomalyco/spaceman/blob/22e1f4d59db973f13f4396918da25ca3458550eb/docs/configuration.md#configuration
      };
    };
  };
}
