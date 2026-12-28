{pkgs}:
pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "browse";
  version = "0.5.2";

  # The hash is dist.integrity from https://registry.npmjs.org/@opencode/browse-darwin-arm64/<version>.
  src = pkgs.fetchurl {
    url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${finalAttrs.version}.tgz";
    hash = "sha512-lh3VX2mter+z9w5kTDw40vUw3qEFaYvqtja5EPkjG7YqCVvTrcyS3vbSrVniLcP5V17vHgaM3iC8ElUYUA8pjg==";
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
