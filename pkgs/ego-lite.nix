{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
  python3,
}:

let
  version = "0.6.5.39";
  assets = {
    aarch64-darwin = {
      arch = "arm64";
      hash = "sha256-3scrw136adxbHpSZwR6S145CLB1xAbtNpLCKAR2Exis=";
    };
    x86_64-darwin = {
      arch = "x64";
      hash = "sha256-t6M6oIVWCxb3HrwHLBvI/IKT+x5sxeJyqTqmIcBBoCM=";
    };
  };
  inherit (stdenvNoCC.hostPlatform) system;
  asset = assets.${system} or (throw "Unsupported system: ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "ego-lite";
  inherit version;

  # The CDN URL floats. Recheck the bundle version and both hashes together.
  src = fetchurl {
    url = "https://cdn.ego.app/setup/macos/${asset.arch}/egolite-fHoqgZ74bOEM.dmg";
    inherit (asset) hash;
  };

  nativeBuildInputs = [
    _7zz
    python3
  ];
  dontUnpack = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    # Preserve the vendor's in-bundle ../Helpers/ksadmin symlink.
    7zz x -y -snld "$src" 'ego lite/ego lite.app'
    mkdir -p "$out/Applications" "$out/bin"
    cp -a 'ego lite/ego lite.app' "$out/Applications/"
    bundle="$out/Applications/ego lite.app"
    python3 - "$bundle/Contents/Info.plist" "${version}" <<'PY'
    import plistlib
    import sys

    with open(sys.argv[1], "rb") as plist_file:
        actual_version = plistlib.load(plist_file)["CFBundleShortVersionString"]
    if actual_version != sys.argv[2]:
        raise SystemExit(f"Expected bundle version {sys.argv[2]}, found {actual_version}")
    PY
    helper="$bundle/Contents/Frameworks/ego Framework.framework/Versions/Current/Helpers/ego-browser"
    test -x "$helper"
    # First use requires the user to complete onboarding in the GUI.
    ln -s "$helper" "$out/bin/ego-browser"

    runHook postInstall
  '';

  meta = {
    description = "Chromium browser with an automation CLI";
    homepage = "https://lite.ego.app/";
    license = lib.licenses.unfree;
    mainProgram = "ego-browser";
    platforms = builtins.attrNames assets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
