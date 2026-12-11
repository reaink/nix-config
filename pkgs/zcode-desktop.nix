{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

let
  version = "4.2.0"; # Updated by update-hashes.sh (zcode-desktop)

  assets = {
    aarch64-darwin = {
      dir = "macos-arm64";
      name = "ZCode-${version}-mac-arm64.zip";
      # SHA-512 from the release's latest.yml on the same CDN.
      hash = "sha512-xwc7e1Qbx8niKPjFBi2wmKGbMS3tpIfIrvJnneoJpARMLRpGSpiYLavWOswdjJQNIK50aOPUEZC04Dl6ws0eyg=="; # Updated by update-hashes.sh (zcode-desktop aarch64-darwin)
    };
  };

  inherit (stdenvNoCC.hostPlatform) system;
  asset = assets.${system} or (throw "zcode-desktop: unsupported platform ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "zcode-desktop";
  inherit version;

  src = fetchurl {
    url = "https://cdn-zcode.z.ai/zcode/electron/releases/${version}/${asset.dir}/${asset.name}";
    inherit (asset) hash;
  };

  sourceRoot = ".";
  # ZCode.app ships Developer ID signed with hardened runtime; rewriting anything
  # inside the bundle invalidates the signature and macOS refuses to launch it.
  dontFixup = true;

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    cp -a ZCode.app "$out/Applications/"

    runHook postInstall
  '';

  meta = {
    description = "Z.ai's coding agent desktop app";
    homepage = "https://zcode.z.ai/";
    changelog = "https://zcode.z.ai/cn/changelog";
    # First-party ZCode source is Apache-2.0; bundled third-party content keeps its own terms.
    license = lib.licenses.asl20;
    platforms = builtins.attrNames assets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
