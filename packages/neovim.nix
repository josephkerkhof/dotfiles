{pkgs}: let
  inherit (pkgs) lib vimPlugins;

  neovim = pkgs.neovim-unwrapped.overrideAttrs (finalAttrs: _: {
    version = "0.12.7";
    src = pkgs.fetchFromGitHub {
      owner = "neovim";
      repo = "neovim";
      tag = "v${finalAttrs.version}";
      hash = "sha256-KdOBWinLiOjmcWnHe6/3/1Uvz6OEX1c6DmoVNJ5NWDg=";
    };
  });

  configPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "joseph-neovim-config";
    version = "1";
    # These modules configure sibling plugins and cannot be required in isolation.
    nvimSkipModules = [
      "custom.plugins.init"
      "custom.plugins.autopairs"
      "custom.plugins.dap"
      "custom.plugins.gitsigns"
      "custom.plugins.neo-tree"
      "custom.plugins.neotest"
      "custom.plugins.render-markdown"
      "custom.plugins.rust"
      "custom.plugins.vim-test"
    ];
    src = lib.fileset.toSource {
      root = ../nvim/.config/nvim;
      fileset = lib.fileset.unions [
        ../nvim/.config/nvim/colors
        ../nvim/.config/nvim/lua
        ../nvim/.config/nvim/spell
      ];
    };
  };

  php-debug-adapter = pkgs.writeShellScriptBin "php-debug-adapter" ''
    exec ${pkgs.nodejs}/bin/node ${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js "$@"
  '';

  # codelldb needs Apple's signed debugserver, from Xcode or from the Command Line Tools.
  codelldb = pkgs.writeShellScriptBin "codelldb" ''
    developer_dir=$(/usr/bin/xcode-select -p)
    for server in \
      "$developer_dir/../SharedFrameworks/LLDB.framework/Versions/A/Resources/debugserver" \
      "$developer_dir/Library/PrivateFrameworks/LLDB.framework/Versions/A/Resources/debugserver"; do
      if [ -x "$server" ]; then
        export LLDB_DEBUGSERVER_PATH="''${LLDB_DEBUGSERVER_PATH:-$server}"
        break
      fi
    done
    exec ${pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter}/bin/codelldb "$@"
  '';

  # Neovim's own integrations. These come first on PATH.
  pinnedTools = with pkgs; [
    codelldb
    php-debug-adapter
    vscode-js-debug
  ];

  # Fallbacks. The current project's devenv tools come before these on PATH.
  editorTools = with pkgs; [
    curl
    delve
    git
    go
    golangci-lint-langserver
    gomodifytags
    gopls
    gotests
    gotools
    impl
    lazygit
    lsof
    lua-language-server
    nixfmt
    phpantom-lsp
    prettier
    pyright
    ripgrep
    ruff
    rust-analyzer
    sql-formatter
    stylua
    tree-sitter
    vtsls
    vue-language-server
    yaml-language-server
  ];

  treesitter = vimPlugins.nvim-treesitter.withPlugins (grammars:
    with grammars; [
      bash
      blade
      c
      diff
      go
      gomod
      gosum
      gowork
      html
      json
      lua
      luadoc
      markdown
      markdown_inline
      nix
      php
      phpdoc
      query
      rust
      toml
      vim
      vimdoc
      yaml
    ]);
in
  pkgs.wrapNeovimUnstable neovim {
    autoconfigure = false;
    wrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath pinnedTools)
      "--suffix"
      "PATH"
      ":"
      (lib.makeBinPath editorTools)
    ];
    plugins = with vimPlugins; [
      configPlugin
      guess-indent-nvim
      which-key-nvim
      plenary-nvim
      telescope-nvim
      telescope-fzf-native-nvim
      telescope-ui-select-nvim
      nvim-web-devicons
      nvim-lspconfig
      fidget-nvim
      conform-nvim
      blink-cmp
      luasnip
      tokyonight-nvim
      todo-comments-nvim
      mini-nvim
      treesitter
      auto-session
      toggleterm-nvim
      nvim-autopairs
      nvim-dap
      nvim-nio
      nvim-dap-ui
      nvim-dap-virtual-text
      nvim-dap-go
      gitsigns-nvim
      neo-tree-nvim
      nui-nvim
      neotest
      FixCursorHold-nvim
      neotest-golang
      render-markdown-nvim
      rustaceanvim
      vim-test
    ];
    luaRcContent = ''
      vim.g.nix_nvim_config = '${configPlugin}'
      vim.g.js_debug_adapter = 'js-debug'
      vim.g.vue_typescript_plugin_path = '${pkgs.vue-language-server}/lib/language-tools/packages/typescript-plugin'
      ${builtins.readFile ../nvim/.config/nvim/init.lua}
    '';
  }
