{
  config,
  lib,
  pkgs,
  ...
}: let
  name = "Cloudflare for Families";
  identifier = "io.github.josephkerkhof.cloudflare-family-dns";
  filename = "cloudflare-family-dns.mobileconfig";
  path = "/etc/${filename}";
  profile = {
    PayloadDisplayName = name;
    PayloadIdentifier = identifier;
    PayloadUUID = "8A8E6C8D-9B7F-4407-8EBE-B6BBBD96C63B";
    PayloadType = "Configuration";
    PayloadVersion = 1;
    PayloadScope = "System";
    PayloadRemovalDisallowed = false;
    PayloadContent = [
      {
        PayloadDisplayName = name;
        PayloadIdentifier = "${identifier}.doh";
        PayloadUUID = "0453AD08-46D7-4327-A088-06CB22A10328";
        PayloadType = "com.apple.dnsSettings.managed";
        PayloadVersion = 1;
        DNSSettings = {
          DNSProtocol = "HTTPS";
          ServerURL = "https://family.cloudflare-dns.com/dns-query";
          ServerAddresses = [
            "1.1.1.3"
            "1.0.0.3"
            "2606:4700:4700::1113"
            "2606:4700:4700::1003"
          ];
        };
      }
    ];
  };
in {
  options.services.cloudflare-family-dns.enable = lib.mkEnableOption "the Cloudflare for Families DNS profile and its installation command";

  config = lib.mkIf config.services.cloudflare-family-dns.enable {
    environment.etc.${filename}.source = pkgs.writeText filename (lib.generators.toPlist {escape = true;} profile);

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "install-cloudflare-family-dns" ''
        /usr/bin/open ${lib.escapeShellArg path} || exit "$?"
        printf '%s\n' 'Approve Cloudflare for Families in System Settings → General → Device Management.'
      '')
    ];
  };
}
