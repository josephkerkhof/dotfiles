{inputs, ...}: {
  imports = [inputs.private-assets.darwinModules.homestar];

  # Chrome's sandbox cannot read this /nix/store symlink. Local dev sites use
  # *.localhost, which macOS and Chrome resolve without a DNS server.
  environment.etc.hosts.text = ''
    ##
    # Host Database
    #
    # localhost is used to configure the loopback interface
    # when the system is booting.  Do not change this entry.
    ##
    127.0.0.1 localhost
    255.255.255.255 broadcasthost
    ::1 localhost
  '';
}
