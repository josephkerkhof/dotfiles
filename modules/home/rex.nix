{
  lib,
  pkgs,
  ...
}: let
  islandsDark = builtins.head (lib.importJSON ../../rex/themes.json);
  rexDmg = pkgs.fetchurl {
    url = "https://blob.superlogical.com/public/rex-app/stable-arm64/Rex-1.0.0-2275.dmg";
    hash = "sha256-w0t06YzNvrMYlFU08jy0kzDZpFo+xNfl1x9dsSR5q2I=";
  };
in {
  xdg.configFile."rex/init.lua".source = ../../rex/init.lua;

  # Rex prepends REX_BIN_DIR to PATH, but nix-darwin's /etc/zshenv resets PATH.
  programs.zsh.envExtra = ''
    [[ -n $REX_BIN_DIR ]] && path=("$REX_BIN_DIR" $path)
  '';

  # Install Rex.app only when it is missing; Sparkle updates it after that.
  home.activation.rexApp = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [[ ! -e /Applications/Rex.app ]]; then
      rexMount=$(mktemp -d)
      $DRY_RUN_CMD /usr/bin/hdiutil attach -quiet -nobrowse -readonly -noautoopen -mountpoint "$rexMount" ${rexDmg}
      $DRY_RUN_CMD /usr/bin/ditto "$rexMount/Rex.app" /Applications/Rex.app
      $DRY_RUN_CMD /usr/bin/hdiutil detach -quiet "$rexMount"
      rmdir "$rexMount"
    fi
  '';

  # Rex.app keeps its settings in user defaults, not in init.lua.
  targets.darwin.defaults."com.superlogical.rex" = {
    "Workspace.terminalFontName" = "Berkeley Mono";
    "Workspace.terminalFontPointSize" = 13.0;
    "Workspace.darkThemeID" = islandsDark.id;
    "Workspace.lightThemeID" = "merino-light";
    "Workspace.interfaceStyle" = "blendTheme";
    "Workspace.experiments.isAdvancedAppearanceEnabled" = true;
    "Workspace.experiments.reflectsHighlightedEdges" = false;
    "Workspace.usesAdvancedCustomization" = true;
    "Workspace.windowTransparencyPercent" = 50;
    "Workspace.windowBlurPercent" = 100;
    "Workspace.usesInactiveWindowStyles" = true;
    "Workspace.usesStandardInactiveWindowPaneStyles" = true;
    "Workspace.paneDensity" = "compact";
    "Workspace.inactivePaneFadeMode" = "both";
    "Workspace.activityGrouping" = "priority";
    "Workspace.sidebarPosition" = "left";
    "Workspace.tabStyle" = "vertical";
    "Workspace.tabBarEdge" = "top";
    "Workspace.tabIconTintMode" = "off";
    "rex.agents.names-sessions" = true;
    "rex.client.remoteControl" = true;
    "rex.server.run-mode" = "bundled";
    "rex.server.automatic-restart-enabled" = true;
    "rex.server.block-plugin-reload-enabled" = false;
    "rex.server.web-client-origin-patterns" = ["https://rex.superlogical.com"];
    SUEnableAutomaticChecks = true;
    SUAutomaticallyUpdate = true;
    SUScheduledCheckInterval = 86400.0;
  };

  # The plist generator has no data type, so the themes go in as raw bytes.
  home.activation.rexThemes = lib.hm.dag.entryAfter ["writeBoundary"] ''
    $DRY_RUN_CMD /usr/bin/defaults write com.superlogical.rex Workspace.customThemes -data "$(/usr/bin/xxd -p ${../../rex/themes.json} | /usr/bin/tr -d '\n')"
  '';
}
