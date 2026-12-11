{
  lib,
  buildNpmPackage,
  makeWrapper,
  nodejs,
}:

buildNpmPackage rec {
  pname = "zcode-cli";
  version = "4.1.2-52";

  src = ./zcode-cli;
  npmDepsHash = "sha256-NRJPf8/fXrqPH53NlvnctRrWrZbsiNteJ3FyuQqJVAc=";

  nativeBuildInputs = [ makeWrapper ];

  dontNpmBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/zcode-cli" "$out/bin"
    cp -R package.json package-lock.json node_modules "$out/lib/zcode-cli"
    # npm-sourced plugin marketplaces shell out to npm, so keep a Node on PATH.
    makeWrapper "${nodejs}/bin/node" "$out/bin/zcode" \
      --add-flags "$out/lib/zcode-cli/node_modules/zcode-app-cli/bin/zcode.js" \
      --suffix PATH : "${nodejs}/bin"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/zcode" --version | grep -q "zcode-app-cli ${version}"
  '';

  meta = with lib; {
    description = "Unofficial terminal client for the ZCode agent runtime";
    homepage = "https://github.com/kingsword09/zcode-cli";
    license = licenses.mit;
    mainProgram = "zcode";
    platforms = platforms.unix;
  };
}
