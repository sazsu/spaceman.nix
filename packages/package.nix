{
  lib,
  stdenvNoCC,
  fetchurl,
  pkgs,

  channelFile,
}:
let
  channelJson = lib.importJSON channelFile;
  inherit (channelJson) release;
  inherit (release) version;
  inherit (release.targets.macos-arm64) url sha256;

  appName = "Spaceman.app";
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "spaceman";
  version = version;

  src = fetchurl {
    name = "Spaceman.zip";
    url = "https://anoma.ly${url}";
    inherit sha256;
  };

  dontFixup = true;

  nativeBuildInputs = [
    pkgs.unzip
    pkgs.makeBinaryWrapper
  ];

  installPhase = /* bash */ ''
    runHook preInstall

    mkdir -p "$out/Applications"
    cp -R . "$out/Applications/${appName}"

    mkdir -p "$out/bin"
    makeBinaryWrapper "$out/Applications/${appName}/Contents/MacOS/spaceman" "$out/bin/spaceman"

    runHook postInstall
  '';

  meta = {
    description = "A macOS tiling window manager with stable logical windows";
    license = lib.licenses.mit;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "spaceman";
  };
})
