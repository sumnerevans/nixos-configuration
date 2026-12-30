{ config, lib, ... }:
{
  config = lib.mkIf (config.hostCategory == "server") {
    services.journald.settings.Journal = {
      SystemMaxUse = "2G";
      MaxRetentionSec = "1week";
    };

    nix.gc = {
      automatic = true;
      randomizedDelaySec = "45min";
      options = "--delete-older-than 30d";
    };

    services.healthcheck.enable = true;
  };
}
