{
  inputs,
  pkgs,
  ...
}: {
  xdg.configFile.agents.source = ../../agents;

  # Codex follows directory links and requires regular SKILL.md files.
  home.file.".agents/skills".source = ../../agents/skills;

  # Private copy of ASD-STE100 for the technical-english skill.
  xdg.dataFile.asd-ste100.source = "${inputs.private-assets.packages.${pkgs.stdenv.hostPlatform.system}.asd-ste100}/share/asd-ste100";
}
