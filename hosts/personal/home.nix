{
  inputs,
  lib,
  pkgs,
  ...
}: let
  mcp-musescore = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mcp-musescore;
in {
  programs.mcp.servers.musescore.command = lib.getExe mcp-musescore;
  programs.pi-coding-agent.settings.packages = ["npm:pi-openai-toolkit@0.25.2"];
  workstation.pi.mcpConfig = ../../pi/mcp.json;

  # Copy, not link: ~/Documents syncs to iCloud, and MuseScore runs the plugin from there.
  home.activation.museScoreMcpPlugin = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run mkdir -p "$HOME/Documents/MuseScore4/Plugins"
    run install -m 644 ${inputs.mcp-musescore}/musescore-mcp-websocket.qml \
      "$HOME/Documents/MuseScore4/Plugins/musescore-mcp-websocket.qml"
  '';
}
