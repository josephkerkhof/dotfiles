{
  inputs,
  lib,
  pkgs,
  ...
}: let
  piPackages = ["npm:pi-claude-subscription"];
in {
  home = {
    packages = [inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.pi];

    # Pi writes its own state to settings.json, so add the packages and keep the rest.
    # Pi installs a missing package when it starts.
    activation.piPackages = lib.hm.dag.entryAfter ["writeBoundary"] ''
      piSettings="$HOME/.pi/agent/settings.json"
      piMerged=$({ [[ -s $piSettings ]] && cat "$piSettings" || echo '{}'; } |
        ${lib.getExe pkgs.jq} --argjson declared ${lib.escapeShellArg (builtins.toJSON piPackages)} \
          '.packages = ((.packages // []) as $p | $p + ($declared - $p))')
      if [[ ! -v DRY_RUN ]]; then
        mkdir -p "$(dirname "$piSettings")"
        printf '%s\n' "$piMerged" > "$piSettings"
      fi
    '';
  };
}
