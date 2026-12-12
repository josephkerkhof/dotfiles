{
  inputs,
  pkgs,
  ...
}: {
  xdg.configFile.agents.source = ../../agents;

  programs.mcp = {
    enable = true;
    servers.exa.url = "https://mcp.exa.ai/mcp";
  };

  # Private copy of ASD-STE100 for the technical-english skill.
  xdg.dataFile.asd-ste100.source = "${inputs.private-assets.packages.${pkgs.stdenv.hostPlatform.system}.asd-ste100}/share/asd-ste100";
}
