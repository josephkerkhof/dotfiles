{
  inputs,
  pkgs,
  ...
}: {
  xdg.configFile.agents.source = ../../agents;

  # Private copy of ASD-STE100 for the technical-english skill.
  xdg.dataFile.asd-ste100.source = "${inputs.private-assets.packages.${pkgs.stdenv.hostPlatform.system}.asd-ste100}/share/asd-ste100";
}
