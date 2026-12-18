{
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (inputs.self.packages.${pkgs.stdenv.hostPlatform.system}) browse;
in {
  home = {
    packages = [browse];

    # At its next start, Chrome shows a prompt to enable the extension from the Web Store.
    file."Library/Application Support/Google/Chrome/External Extensions/mfnicocicmmlkpjnaffgihfjhdgjkdjg.json".text = builtins.toJSON {
      external_update_url = "https://clients2.google.com/service/update2/crx";
    };
  };

  programs.mcp.servers.browse = {
    command = lib.getExe browse;
    args = ["mcp"];
  };
}
