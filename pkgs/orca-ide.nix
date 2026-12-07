{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
  dpkg,
  gobject-introspection,
  wrapGAppsHook3,
  at-spi2-core,
  bashNonInteractive,
  coreutils,
  electron_43,
  gdk-pixbuf,
  git,
  glib,
  gtk3,
  libayatana-appindicator,
  libnotify,
  libsecret,
  openssh,
  pango,
  python3,
  vulkan-loader,
  wayland,
  which,
  wl-clipboard,
  xclip,
  xdg-utils,
  xdotool,
  xvfb,
}:

let
  pname = "orca-ide";
  version = "1.4.293"; # Updated by update-hashes.sh (orca-ide)

  assets = {
    aarch64-darwin = {
      name = "Orca-${version}-arm64-mac.zip";
      sha256 = "2666e0b7462d636d24efe007cc4cad18a6c8874da3af0b96cd715157a8e734af"; # Updated by update-hashes.sh (orca-ide aarch64-darwin)
    };
    x86_64-linux = {
      name = "orca-ide_${version}_amd64.deb";
      sha256 = "bacce82ab753dfc836ce7a485eed25e96e418b7996667fd3d14361cd7ecd4c44"; # Updated by update-hashes.sh (orca-ide x86_64-linux)
    };
  };

  inherit (stdenvNoCC.hostPlatform) isDarwin system;
  asset = assets.${system} or (throw "orca-ide: unsupported platform ${system}");

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/${asset.name}";
    inherit (asset) sha256;
  };

  meta = {
    description = "IDE for running coding agents in parallel git worktrees";
    homepage = "https://onorca.dev";
    changelog = "https://github.com/stablyai/orca/releases/tag/v${version}";
    # Orca itself is MIT; the bundled @anthropic-ai/claude-agent-sdk is proprietary.
    license = with lib.licenses; [
      mit
      unfree
    ];
    mainProgram = "orca-ide";
    platforms = builtins.attrNames assets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
in
if isDarwin then
  stdenvNoCC.mkDerivation {
    inherit
      pname
      version
      src
      meta
      ;

    sourceRoot = ".";
    # Orca.app ships signed and notarized; rewriting anything inside the bundle
    # invalidates the signature and macOS refuses to launch it.
    dontFixup = true;

    nativeBuildInputs = [ unzip ];

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/Applications" "$out/bin"
      cp -a Orca.app "$out/Applications/"
      ln -s "$out/Applications/Orca.app/Contents/Resources/bin/orca" "$out/bin/orca-ide"
      ln -s "$out/Applications/Orca.app/Contents/Resources/bin/orca" "$out/bin/orca"

      runHook postInstall
    '';
  }
else
  let
    electron = electron_43;
    computerUsePython = python3.withPackages (ps: [ ps.pygobject3 ]);
  in
  stdenv.mkDerivation {
    inherit
      pname
      version
      src
      meta
      ;

    strictDeps = true;
    __structuredAttrs = true;

    nativeBuildInputs = [
      autoPatchelfHook
      dpkg
      gobject-introspection
      wrapGAppsHook3
    ];

    buildInputs = [
      at-spi2-core
      bashNonInteractive
      gdk-pixbuf
      glib
      gtk3
      pango
      stdenv.cc.cc.lib
      vulkan-loader
    ];

    runtimeDependencies = [
      gtk3
      libayatana-appindicator
      libnotify
      libsecret
      wayland
    ];

    # Leave the copied nixpkgs Electron and resources/orcad-template (verified by
    # sha256 when Orca deploys its daemon over SSH) untouched during fixup.
    dontAutoPatchelf = true;
    dontPatchELF = true;
    dontPatchShebangs = true;
    dontStrip = true;
    dontWrapGApps = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/lib"
      cp -r ${electron.dist} "$out/lib/orca-ide"
      chmod -R u+w "$out/lib/orca-ide"
      mv "$out/lib/orca-ide/electron" "$out/lib/orca-ide/orca-ide"
      rm -r "$out/lib/orca-ide/resources"
      cp -r opt/Orca/resources "$out/lib/orca-ide/resources"
      rm -rf "$out/lib/orca-ide/resources/node_modules/@koromix/koffi-linux-"*/musl_*
      cp -r usr/share "$out/share"

      mkdir -p "$out/libexec/orca-ide/orcad"
      cp opt/Orca/resources/agent-browser-linux-* "$out/libexec/orca-ide/orcad/"
      ln -s "$out/lib/orca-ide/resources/"{orcad-template,ripgrep} "$out/libexec/orca-ide/orcad/"

      substituteInPlace "$out/share/applications/orca-ide.desktop" \
        --replace-fail 'Exec=/opt/Orca/orca-ide' "Exec=$out/lib/orca-ide/orca-ide"

      runHook postInstall
    '';

    postFixup = ''
      autoPatchelf -- $(find "$out/lib/orca-ide/resources" -mindepth 1 -maxdepth 1 ! -name orcad-template)

      patchShebangs "$out/lib/orca-ide/resources/bin/orca-ide"
      makeWrapper "$out/lib/orca-ide/resources/bin/orca-ide" "$out/bin/orca-ide" \
        --suffix PATH : ${lib.makeBinPath [ coreutils ]}

      makeWrapper ${lib.getExe computerUsePython} "$out/libexec/orca-ide/computer-use" \
        "''${gappsWrapperArgs[@]}" \
        --add-flags "$out/lib/orca-ide/resources/computer-use-linux/runtime.py"
      cat > "$out/libexec/orca-ide/computer-use.py" <<EOF
      import os
      import sys
      os.execv("$out/libexec/orca-ide/computer-use", ["computer-use", *sys.argv[1:]])
      EOF

      wrapProgram "$out/lib/orca-ide/orca-ide" \
        "''${gappsWrapperArgs[@]}" \
        --set CHROME_DEVEL_SANDBOX "$out/lib/orca-ide/chrome-sandbox" \
        --suffix PATH : ${
          lib.makeBinPath [
            computerUsePython
            coreutils
            git
            glib
            openssh
            which
            wl-clipboard
            xclip
            xdg-utils
            xdotool
            xvfb
          ]
        } \
        --set-default ORCA_COMPUTER_DESKTOP_SCRIPT_PROVIDER_PATH "$out/libexec/orca-ide/computer-use.py" \
        --set-default ORCA_SERVE_RUNTIME electron \
        --set-default ORCA_ORCAD_TEMPLATE_PATH "$out/libexec/orca-ide/orcad/orcad-template"
    '';
  }
