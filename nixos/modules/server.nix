{ config, lib, ... }:
{
  config = lib.mkIf (config.hostCategory == "server") {
    services.journald.settings.Journal = {
      SystemMaxUse = "2G";
      MaxRetentionSec = "1week";
    };

    # Servers with a public domain get a TLS status page at their hostname.
    services.nginx = lib.mkIf (config.networking.domain != null) {
      enable = true;
      virtualHosts = {
        "${config.networking.hostName}.${config.networking.domain}" = {
          forceSSL = true;
          enableACME = true;

          # Enable a status page and expose it.
          locations."/status".extraConfig = ''
            stub_status on;
            access_log off;
          '';
        };
      };
    };

    nix.gc = {
      automatic = true;
      randomizedDelaySec = "45min";
      options = "--delete-older-than 30d";
    };

    services.healthcheck.enable = true;
  };
}
