{
  lib,
  stdenvNoCC,
  fetchurl,
  buildFHSEnv,
  makeDesktopItem,
}:

let
  pname = "horizon-launcher";
  version = "0.2.114";

  # Official release binary (rather than building from source via upstream flake)
  # so Microsoft sign-in works out of the box — per Horizon's docs/nix.md,
  # source builds do not include Horizon's Mojang-approved Azure client ID.
  unwrapped = stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://github.com/horizon-rust/horizon/releases/download/launcher%40${version}/horizon-launcher-linux-x86_64.tar.gz";
      hash = "sha256-o4gcsAy/7KHit3I9j3uZk1iUlghVEEMuvgvEBKdZ5fw=";
    };

    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 horizon-launcher "$out/bin/horizon-launcher"
      runHook postInstall
    '';
  };

  icon = fetchurl {
    url = "https://raw.githubusercontent.com/horizon-rust/horizon/launcher%40${version}/packaging/icons/hicolor/scalable/apps/horizon.svg";
    hash = "sha256-KowIca6KH8TTvkfIzhh+5UEdlVPaJBQR3dfnXGE3PrM=";
  };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Horizon";
    genericName = "Game launcher";
    comment = "Install, prepare and play Horizon, Minecraft: Java Edition rewritten in Rust";
    exec = pname;
    icon = "horizon";
    categories = [ "Game" ];
    startupWMClass = "horizon-launcher";
  };
in
buildFHSEnv {
  inherit pname version;

  # Match upstream Horizon flake.nix FHS environment so the launcher, downloaded
  # Horizon client builds, and native Rust mod builds all work on NixOS.
  targetPkgs =
    pkgs: with pkgs; [
      vulkan-loader
      libglvnd
      wayland
      libxkbcommon
      libx11
      libxcb
      libxcursor
      libxext
      libxi
      libxrandr
      libxrender
      libxxf86vm

      udev
      udev.dev
      alsa-lib
      alsa-lib.dev

      fontconfig
      freetype
      dbus
      libsecret
      xdg-utils
      procps

      zlib
      libxtst
      stdenv.cc.cc.lib

      gamemode

      gcc
      glibc.dev
      pkg-config
    ];

  runScript = "${unwrapped}/bin/horizon-launcher";

  profile = ''
    export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
    export HORIZON_LAUNCHER_DESKTOP_EXEC="''${HORIZON_LAUNCHER_DESKTOP_EXEC:-${pname}}"
    export PKG_CONFIG_PATH="/usr/lib/pkgconfig:/usr/share/pkgconfig:''${PKG_CONFIG_PATH:-}"
  '';

  extraInstallCommands = ''
    install -Dm444 ${desktopItem}/share/applications/${pname}.desktop -t "$out/share/applications"
    install -Dm444 ${icon} "$out/share/icons/hicolor/scalable/apps/horizon.svg"
  '';

  passthru = {
    inherit unwrapped;
  };

  meta = {
    description = "Official launcher for Horizon, Minecraft: Java Edition rewritten in Rust";
    homepage = "https://playhorizon.dev";
    license = lib.licenses.lgpl3Plus;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = pname;
  };
}
