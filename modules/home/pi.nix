{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.pi-coding-agent;
in {
  programs.pi-coding-agent = {
    enable = true;
    package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi;

    # Pi writes its own state to settings.json, so merge the declared settings and keep the rest.
    # Pi installs a missing package when it starts.
    mutableSettings = true;
    settings = {
      packages = ["npm:pi-claude-subscription"];
      defaultProvider = "claude-sdk";
      defaultModel = "claude-opus-5-5";
      modelThinkingLevels."claude-sdk/claude-opus-5-5" = "xhigh";
      skills = ["~/.config/agents/skills"];
      # MCP servers turn codemode on too; this keeps it on without them.
      defaultTools = ["+codemode"];
      showHardwareCursor = true;
    };
  };

  # `/mcp` and `pi mcp add` write mcp.json, so merge the shared servers and keep the rest.
  home.activation.piMcpServers = lib.mkIf (config.programs.mcp.enable && config.programs.mcp.servers != {}) (
    lib.hm.dag.entryAfter ["linkGeneration"] (lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      mode = "600";
      path = "${cfg.configDir}/mcp.json";
      staticSettings = config.xdg.configFile."mcp/mcp.json".source;
      jqOperation = "$dynamic * $static";
    })
  );
}
