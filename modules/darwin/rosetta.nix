{
  lib,
  pkgs,
  ...
}: {
  # Apple ships Rosetta only through softwareupdate. The Homestar console VM needs it.
  # Acceptance of Apple's license here is intentional.
  system.activationScripts.extraActivation.text = lib.mkIf pkgs.stdenv.hostPlatform.isAarch64 (lib.mkBefore ''
    if ! /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
      echo "installing Rosetta for the shared Homestar console..."
      /usr/sbin/softwareupdate --install-rosetta --agree-to-license
      if ! /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
        echo "Rosetta installation did not enable Intel execution; activation cannot continue." >&2
        exit 1
      fi
    fi
  '');
}
