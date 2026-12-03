{
  lib,
  pkgs,
  ...
}: let
  islandsDark = builtins.head (lib.importJSON ../../rex/themes.json);
  write = "$DRY_RUN_CMD /usr/bin/defaults write com.superlogical.rex";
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

  # Rex.app keeps its font and theme in user defaults, not in init.lua.
  home.activation.rexAppearance = lib.hm.dag.entryAfter ["writeBoundary"] ''
    ${write} Workspace.terminalFontName -string "Berkeley Mono"
    ${write} Workspace.terminalFontPointSize -float 16
    ${write} Workspace.customThemes -data "$(/usr/bin/xxd -p ${../../rex/themes.json} | /usr/bin/tr -d '\n')"
    ${write} Workspace.darkThemeID -string ${islandsDark.id}
  '';
}
