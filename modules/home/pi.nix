{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.pi-coding-agent;
  mcpConfig = config.workstation.pi.mcpConfig;
  hasSharedMcp = config.programs.mcp.enable && config.programs.mcp.servers != {};

  # Pinned to the pi-voice catalog entry (catalog/catalog.json).
  voiceModel = rec {
    id = "parakeet-unified-en-0.6b";
    repo = "handy-computer/parakeet-unified-en-0.6b-gguf";
    revision = "7e948f21b7bdbac698d3318db9d350f1096f3b6c";
    file = "parakeet-unified-en-0.6b-Q8_0.gguf";
    src = pkgs.fetchurl {
      url = "https://huggingface.co/${repo}/resolve/${revision}/${file}";
      sha256 = "4b50b6dd862bf6e346929aaf4f5eaacec003bfa3f56462d6c874b41ef2f38795";
    };
    # pi-voice looks for downloaded models in the Hugging Face cache.
    cachePath = ".cache/huggingface/hub/models--${lib.replaceStrings ["/"] ["--"] repo}/snapshots/${revision}/${file}";
  };
in {
  options.workstation.pi.mcpConfig = lib.mkOption {
    type = lib.types.nullOr lib.types.path;
    default = null;
    description = "JSON configuration for MCP servers that only Pi uses.";
  };

  config = {
    programs.pi-coding-agent = {
      enable = true;
      package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi;
      context = ../../agents/AGENTS.md;

      # Pi writes its own state to settings.json, so merge the declared settings and keep the rest.
      # Pi installs a missing package when it starts.
      mutableSettings = true;
      settings = {
        packages = [
          "npm:@earendil-works/pi-voice@0.2.0"
          "npm:@opencode/console@0.1.18"
        ];
        skills = ["~/.config/agents/skills"];
        # MCP servers turn codemode on too; this keeps it on without them.
        defaultTools = ["+codemode"];
        showHardwareCursor = true;
        hideThinkingBlock = true;
      };
    };

    home = {
      file = {
        ${voiceModel.cachePath}.source = voiceModel.src;
        "${cfg.configDir}/extensions/agent-memory.ts".source = ../../pi/extensions/agent-memory.ts;

        # `/voice-settings` replaces this link with a file; activation restores it.
        "${cfg.configDir}/pi-voice.json" = {
          force = true;
          source = (pkgs.formats.json {}).generate "pi-voice.json" {
            version = 1;
            backend.type = "transcribe-cpp";
            shortcut = "ctrl+alt+z";
            preferredLanguages = ["en"];
            transcriptionLanguage = "en";
            chineseOutput = "simplified";
            microphone.type = "system-default";
            voiceActivityDetection = true;
            longformChunking = true;
            model = {
              source = "catalog";
              inherit (voiceModel) id;
              path = "${config.home.homeDirectory}/${voiceModel.cachePath}";
            };
          };
        };
      };

      # `/mcp` and `pi mcp add` write mcp.json, so keep undeclared keys.
      activation.piMcpServers = lib.mkIf (hasSharedMcp || mcpConfig != null) (
        lib.hm.dag.entryAfter ["linkGeneration"] (lib.hm.generators.mkImpureConfigMerger {
          inherit pkgs;
          format = "json";
          empty = "{}";
          mode = "600";
          path = "${cfg.configDir}/mcp.json";
          staticSettings =
            if hasSharedMcp
            then config.xdg.configFile."mcp/mcp.json".source
            else pkgs.writeText "empty-mcp.json" "{}";
          jqOperation =
            "$dynamic * $static"
            + lib.optionalString (mcpConfig != null)
            " * ${builtins.toJSON (builtins.fromJSON (builtins.readFile mcpConfig))}";
        })
      );
    };
  };
}
