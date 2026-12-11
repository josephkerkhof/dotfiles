{
  inputs,
  lib,
  pkgs,
  ...
}: let
  steDir = "${inputs.private-assets.packages.${pkgs.stdenv.hostPlatform.system}.asd-ste100}/share/asd-ste100";
in {
  programs.opencode = {
    enable = true;
    package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.opencode-v2;

    extraPackages = with pkgs; [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.openai-usage
      bash-language-server
      gopls
      gotools
      lua-language-server
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.phpantom-lsp
      prettier
      pyright
      ruff
      stylua
      vue-language-server
      yaml-language-server
    ];

    context = ../../agents/AGENTS.md;

    settings = {
      # Read access to the ASD-STE100 link and its Nix store target.
      permissions =
        lib.concatMap (resource: [
          {
            action = "external_directory";
            inherit resource;
            effect = "allow";
          }
          {
            action = "read";
            inherit resource;
            effect = "allow";
          }
        ]) [
          "~/.local/share/asd-ste100/*"
          "${steDir}/*"
        ];

      lsp = {
        bash.command = [
          "bash-language-server"
          "start"
        ];
        gopls.command = ["gopls"];
        lua-ls.command = ["lua-language-server"];
        "php intelephense".disabled = true;
        phpantom = {
          extensions = [".php"];
          command = ["phpantom_lsp"];
        };
        pyright.command = [
          "pyright-langserver"
          "--stdio"
        ];
        vue.command = [
          "vue-language-server"
          "--stdio"
        ];
        yaml-ls.command = [
          "yaml-language-server"
          "--stdio"
        ];
      };

      formatter = {
        gofmt.command = [
          "goimports"
          "-w"
          "$FILE"
        ];
        prettier.command = [
          "prettier"
          "--write"
          "$FILE"
        ];
        ruff.disabled = true;
        ruff-organize-imports = {
          command = [
            "ruff"
            "check"
            "--select"
            "I"
            "--fix"
            "$FILE"
          ];
          extensions = [
            ".py"
            ".pyi"
          ];
        };
        ruff-format = {
          command = [
            "ruff"
            "format"
            "$FILE"
          ];
          extensions = [
            ".py"
            ".pyi"
          ];
        };
        stylua = {
          command = [
            "stylua"
            "$FILE"
          ];
          extensions = [".lua"];
        };
        clang-format.disabled = true;
      };
    };

    commands.openai-usage = ../../opencode/.config/opencode/commands/openai-usage.md;
    themes.islands-dark = ../../opencode/.config/opencode/themes/islands-dark.json;
  };

  xdg.configFile."opencode/cli.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/v2/cli.json";
    theme = {
      name = "islands-dark";
      mode = "dark";
    };
    leader.timeout = 300;
    mouse = true;
    attention = {
      notifications = true;
      sound = false;
    };
  };
}
