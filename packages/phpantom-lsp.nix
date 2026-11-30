{pkgs}:
# nixpkgs still ships 0.11.1. Remove this override when it ships 1.1.0 or later.
pkgs.phpantom-lsp.overrideAttrs (finalAttrs: old: {
  version = "1.1.0";

  src = pkgs.fetchFromGitHub {
    owner = "PHPantom-dev";
    repo = "phpantom_lsp";
    tag = finalAttrs.version;
    hash = "sha256-YP+tkWJwuacDz3K0cLviWMIuUjmt1FHOdYda39wYa3I=";
  };

  cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-19HR5WlN9AMSZ90QRuCfo9NZMSyZzYao+cAhR0crTtM=";
  };

  passthru =
    old.passthru
    // {
      stubsSrc = pkgs.fetchFromGitHub {
        owner = "JetBrains";
        repo = "phpstorm-stubs";
        rev = "2049ca3cfa1feabf52db074108fe776a5713cf02";
        hash = "sha256-6mPZjMg0NBB55MUIbJIPGVIZCdiDQO79/MEiIzJDH24=";
      };
    };
})
