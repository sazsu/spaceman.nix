# spaceman.nix

This is a nix flake providing stable and dev packages of [spaceman](https://github.com/anomalyco/spaceman) as well as a home-manager module.

## Usage

### Add input 

#### tack

```sh
tack add spaceman github:sazsu/spaceman.nix
```

#### Vanilla flakes

```nix
inputs = {
  nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  spaceman = {
    url = "github:sazsu/spaceman.nix";
    nixpkgs.follows = "nixpkgs";
  };
};
```

### Use home-manager module

```nix
{ inputs, pkgs, ... }: let
  inherit (pkgs.stdenv.hostPlatform) system;
in {
  home-manager.users.<you> = {
    imports = [ inputs.spaceman.homeManagerModules.default ];
    programs.spaceman = {
      package = inputs.spaceman.packages.${system}.stable;
      # or inputs.spaceman.packages.${system}.dev for dev channel
      enable = true;
      launchd.enable = true;
      settings = {
        settings = {
          hud_position = "top";
        };
        labs = {
          scratchpad = true;
          activity = true;
        };
      };
    };
  };
}
```

## Patches

If you are on a machine running macOS version <26 and have an error similar to this:
```sh
Failed to start agent 'gui/<uid>/org.nix-community.home.spaceman' with I/O error (code 5)
This typically happens when the agent wasn't unloaded before attempting to bootstrap the new agent.
Restoring previous agent 'gui/<uid>/org.nix-community.home.spaceman'
Failed to start agent 'gui/<uid>/org.nix-community.home.spaceman' with I/O error (code 5)
This typically happens when the agent wasn't unloaded before attempting to bootstrap the new agent.
Failed to activate one or more LaunchAgents
```
Try applying a patch to home-manager:

### tack

```sh
tack patch add home-manager https://github.com/sazsu/spaceman.nix/raw/3724b00ffd6c604dd65a8738c17b36f66f883a39/patches/macos-pre-26-unload.patch
```

This assumes you have a `home-manager` input.

For more info see:
- https://github.com/nix-community/home-manager/issues/10177
- https://github.com/nix-community/home-manager/pull/9586

### How this works

Packaging is set up similar to [aerospace](https://github.com/NixOS/nixpkgs/blob/08188e72276848880a783b2a36619fe3766f3173/pkgs/by-name/ae/aerospace/package.nix).

As per
[releasing.md](https://github.com/anomalyco/spaceman/blob/22e1f4d59db973f13f4396918da25ca3458550eb/docs/releasing.md), upstream publishes new releases to
`https://anoma.ly` and provides a handy `https://anoma.ly/release/spaceman/desktop/<channel>.json`. Channels are fetched into [`./channels/<channel>.json`](./channels).

ci is set up to fetch new channel versions every 15 minutes. If it's stuck or the versions are stale you can fork the repo and either trigger the workflow manually or run
```nix
nix run .#update
```
locally and push changes to your fork.

[`./packages/package.nix`](./packages/package.nix) fetches a zip containing `Spaceman.app` from `https://anoma.ly` using the `url` from [`./channels/<channel>.json`](./channels).



