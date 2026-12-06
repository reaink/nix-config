{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  libx11,
  libxi,
  libxkbcommon,
  pipewire,
}:

let
  version = "0.73.1";
  assets = {
    aarch64-darwin = {
      target = "darwin-arm64";
      hash = "sha256-bbKEETHo2SLas7DYBgw0c/OpECHZWUnJKGeidnUGUlM=";
    };
    x86_64-linux = {
      target = "linux-x86_64";
      hash = "sha256-uH8b6zNlr0Em4tBgjsu4GMiwSougpCwyW9KNwVeKrvI=";
    };
  };
  inherit (stdenvNoCC.hostPlatform) isDarwin isLinux system;
  asset = assets.${system} or (throw "Unsupported system: ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "cua-driver";
  inherit version;

  src = fetchurl {
    url = "https://github.com/trycua/cua/releases/download/cua-driver-rs-v${version}/cua-driver-rs-${version}-${asset.target}.tar.gz";
    inherit (asset) hash;
  };

  nativeBuildInputs = lib.optional isLinux autoPatchelfHook;
  buildInputs = lib.optionals isLinux [
    stdenv.cc.cc.lib
    libx11
    libxi
    libxkbcommon
  ];
  # The Wayland capture backend loads PipeWire at runtime.
  runtimeDependencies = lib.optional isLinux (lib.getLib pipewire);
  # Preserve the vendor-signed CuaDriver.app and its TCC identity.
  dontFixup = isDarwin;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/cua-driver"
    cp LICENSE THIRD_PARTY_NOTICES.md "$out/share/doc/cua-driver/"
  ''
  + (
    if isDarwin then
      ''
        mkdir -p "$out/Applications"
        cp -a CuaDriver.app "$out/Applications/"
        ln -s "$out/Applications/CuaDriver.app/Contents/MacOS/cua-driver" "$out/bin/cua-driver"
        ln -s "$out/Applications/CuaDriver.app/Contents/MacOS/cua-cursor-theme" "$out/bin/cua-cursor-theme"
      ''
    else
      ''
        install -m755 cua-driver cua-cursor-theme "$out/bin/"
      ''
  )
  + ''
    runHook postInstall
  '';

  meta = {
    description = "MCP server and CLI for desktop automation";
    homepage = "https://github.com/trycua/cua";
    license = lib.licenses.mit;
    mainProgram = "cua-driver";
    platforms = builtins.attrNames assets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
