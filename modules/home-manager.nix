self:
{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.programs.spaceman;
  format = pkgs.formats.toml { };
  inherit (lib) types;

  spacemanConfig = format.generate "spaceman-config.toml" cfg.settings;
in
{
  options.programs.spaceman = {
    enable = lib.mkEnableOption "spaceman window manager";

    launchd = {
      enable = lib.mkEnableOption "Configure launchd agent to manage spaceman process.";
    };
    package = lib.mkOption {
      description = "Spaceman package to use";
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.stable;
    };
    settings = lib.mkOption {
      type = types.submodule {
        freeformType = format.type;
        example = {
          settings = {
            hud_position = "top";
          };
          labs = {
            scratchpad = true;
            activity = true;
          };
        };

        options.version = lib.mkOption {
          description = "Spaceman configuration schema version. Only version 1 is accepted.";
          default = 1;
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    home.file."Library/Application Support/Spaceman/config.toml" = {
      source = spacemanConfig;
    };

    launchd.agents.spaceman = {
      inherit (cfg.launchd) enable;
      restartTriggers = [ spacemanConfig ];
      config = {
        Program = "${cfg.package}/Applications/Spaceman.app/Contents/MacOS/spaceman-agent";
        RunAtLoad = true; # TODO: read from settings
        KeepAlive.SuccessfulExit = false;
      };
    };
  };
}
