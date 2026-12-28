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

  # Copy, not link: ~/Documents syncs to iCloud, and MuseScore runs the plugins from there.
  home.activation.museScoreMcpPlugin = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run mkdir -p "$HOME/Documents/MuseScore4/Plugins"
    run rm -f "$HOME/Documents/MuseScore4/Plugins/musescore-mcp-websocket.qml"
    run install -m 644 ${inputs.mcp-musescore}/musescore-mcp-websocket.qml \
      "$HOME/Documents/MuseScore4/Plugins/musescore-mcp-multi.qml"
    run install -m 644 ${inputs.mcp-musescore}/MuseScoreBridgeState.js \
      "$HOME/Documents/MuseScore4/Plugins/MuseScoreBridgeState.js"
    run install -m 644 ${inputs.mcp-musescore}/mcp-dock-panel.qml \
      "$HOME/Documents/MuseScore4/Plugins/mcp-dock-panel.qml"
  '';
}
