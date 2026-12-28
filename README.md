# spaceman.nix

This is a nix flake providing stable and dev packages of [spaceman](https://github.com/anomalyco/spaceman) as well as a home-manager module.


## Usage

<details>
<summary>tack</summary>

```sh
tack add spaceman github:sazsu/spaceman.nix
```

</details>

### Vanilla flakes

Add input 
```nix
inputs = {
  nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  spaceman = {
    url = "github:sazsu/spaceman.nix";
    nixpkgs.follows = "nixpkgs";
  };
};
```

Use home-manager module

```nix
{ inputs, ... }: {
  home-manager.users.<you> = {
    imports = [ inputs.spaceman.homeManagerModules.default ];
    programs.spaceman = {
      package = inputs.spaceman.packages.stable;
      # or inputs.spaceman.packages.dev for dev channel
      enable = true;
      launchd.enable = true;
    };
  };
}
```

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

[`./packages/package.nix`](./packages/package.nix) fetches a zip containing `Spaceman.app` from anoma.ly using the `url` from [`./channels/<channel>.json`](./channels).



