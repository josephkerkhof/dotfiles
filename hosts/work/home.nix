{
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../../modules/home/browse.nix
    ../../modules/home/claude-code.nix
  ];

  home = {
    packages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mov2web
      pkgs.awscli2
      pkgs.bun
      pkgs.git-filter-repo
      pkgs.gitleaks
      pkgs.ipmitool
      # Its mysql* binaries take priority over the shared MySQL 8.4 ones.
      (lib.hiPrio pkgs.mariadb.client)
      pkgs.pnpm
      pkgs.rclone
      pkgs.wrangler
    ];
  };

  programs = {
    # Credentials come from ~/.secrets, which only interactive zsh loads.
    mcp.servers = {
      github = {
        url = "https://api.githubcopilot.com/mcp";
        headers.Authorization = "Bearer \${GITHUB_TOKEN}";
      };
      context7 = {
        url = "https://mcp.context7.com/mcp";
        headers.CONTEXT7_API_KEY = "\${CONTEXT7_API_KEY}";
      };
      guru.url = "https://mcp.api.getguru.com/mcp";
      linear.url = "https://mcp.linear.app/mcp";
      playwright.command = lib.getExe pkgs.playwright-mcp;
      tableplus.command = "/Applications/TablePlus.app/Contents/MacOS/tableplus-mcp";
    };

    pi-coding-agent.settings = {
      packages = [
        "npm:@opencode/console@0.1.18"
        # Only this Mac has Claude Code, which pi-claude-subscription needs.
        "npm:pi-claude-subscription@0.2.5"
      ];
      defaultProvider = "opencode-go";
      defaultModel = "deepseek-v4.1-flash";
      modelThinkingLevels."claude-sdk/claude-opus-5-5" = "xhigh";
    };

    zsh.shellAliases = {
      ae = "cd ~/code/ae";
      sail = "sh $([ -f sail ] && echo sail || echo vendor/bin/sail)";
    };
  };

  workstation.obs = {
    display = "B9513351-D18D-4F08-B10C-64FDA5708EFD";
    camera = "544FF7BF-5F9F-4376-B3D1-B69A00000001";
  };
}
