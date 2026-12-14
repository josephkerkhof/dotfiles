{pkgs}:
pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "browse";
  version = "0.4.0";

  # The hash is dist.integrity from https://registry.npmjs.org/@opencode/browse-darwin-arm64/<version>.
  src = pkgs.fetchurl {
    url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${finalAttrs.version}.tgz";
    hash = "sha512-mRve/mC5Y1HORgX9TmyZB0nrfG5dlWQwRnmauxt4Ovpr7AcGg+wRPDLX8tCKLYu22tVI270r8XkSn/l6aUEVsA==";
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/browse $out/bin/browse
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$($out/bin/browse --version)" = ${finalAttrs.version}
    runHook postInstallCheck
  '';

  meta = {
    description = "MCP server and CLI that let AI agents use a real browser";
    homepage = "https://github.com/anomalyco/browse";
    license = pkgs.lib.licenses.mit;
    sourceProvenance = [pkgs.lib.sourceTypes.binaryNativeCode];
    platforms = ["aarch64-darwin"];
    mainProgram = "browse";
  };
})
