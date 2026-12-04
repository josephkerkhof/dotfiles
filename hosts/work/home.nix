{
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [../../modules/home/claude-code.nix];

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

  programs.zsh = {
    shellAliases = {
      ae = "cd ~/code/ae";
      sail = "sh $([ -f sail ] && echo sail || echo vendor/bin/sail)";
    };

    # Laravel Herd (work only) maintains ~/.zshrc with its PATH and per-PHP-version
    # ini vars. ZDOTDIR bypasses that file, so source it here.
    initContent = ''
      [ -f "$HOME/.zshrc" ] && source "$HOME/.zshrc"
    '';
  };

  workstation.obs = {
    display = "B9513351-D18D-4F08-B10C-64FDA5708EFD";
    camera = "544FF7BF-5F9F-4376-B3D1-B69A00000001";
  };
}
