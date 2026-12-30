{ config, lib, ... }:
let
  nginxCfg = config.services.nginx;
in
{
  config = lib.mkIf nginxCfg.enable {
    services.nginx = {
      enableReload = true;
      clientMaxBodySize = "250m";
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;

      eventsConfig = ''
        worker_connections 8192;
      '';
      # gixy requires at least twice worker_connections.
      appendConfig = ''
        worker_rlimit_nofile 16384;
      '';
    };

    # Open up the ports
    networking.firewall.allowedTCPPorts = lib.mkIf (config.hostCategory == "server") [
      80
      443
    ];
  };
}
