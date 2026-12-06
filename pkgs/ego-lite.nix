{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
}:

let
  version = "0.6.4.31";
  assets = {
    aarch64-darwin = {
      arch = "arm64";
      hash = "sha256-0tNNb6RsKeRNEWCcsDsZQd3sdgsDCCVXovdMt0VyYEA=";
    };
    x86_64-darwin = {
      arch = "x64";
      hash = "sha256-Nl2jqiEXDIvoA1o+Xxlf14j465PO4EzisJrDd4/AAM4=";
    };
  };
  asset = assets.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "ego-lite";
  inherit version;

  # The CDN URL floats. Recheck the bundle version and both hashes together.
  src = fetchurl {
    url = "https://cdn.ego.app/setup/macos/${asset.arch}/egolite-fHoqgZ74bOEM.dmg";
    inherit (asset) hash;
  };

  nativeBuildInputs = [ _7zz ];
  dontUnpack = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    # Preserve the vendor's in-bundle ../Helpers/ksadmin symlink.
    7zz x -y -snld "$src" 'ego lite/ego lite.app'
    mkdir -p "$out/Applications" "$out/bin"
    cp -a 'ego lite/ego lite.app' "$out/Applications/"
    bundle="$out/Applications/ego lite.app"
    test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$bundle/Contents/Info.plist")" = "${version}"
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
