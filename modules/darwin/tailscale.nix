{
  services.tailscale.enable = true;

  # tailscaled writes /etc/resolver/ts.net itself and fails on the nix-darwin symlink.
  environment.etc."resolver/ts.net".enable = false;
}
