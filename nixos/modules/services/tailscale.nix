{
  config,
  lib,
  pkgs,
  ...
}:
{
  # The first "tailscale up" on a node replaces any preferences that
  # "tailscale set" applied before it, so apply the set flags only once the
  # node is logged in. The service waits in the background so that it holds up
  # neither boot nor activation on a node that has not logged in yet.
  systemd.services.tailscaled-set = {
    serviceConfig.Type = lib.mkForce "simple";
    path = [ pkgs.jq ];
    script = lib.mkBefore ''
      until [[ "$(${lib.getExe config.services.tailscale.package} status --json --peers=false | jq -r .BackendState)" == Running ]]; do
        sleep 2
      done
    '';
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
    # Clients loosen reverse path filtering so that they can use an exit node.
    # Exit nodes override this to "server" or "both".
    useRoutingFeatures = lib.mkDefault "client";
    # Let the desktop user switch exit nodes without sudo.
    extraSetFlags = lib.mkIf (config.hostCategory == "laptop") [ "--operator=sumner" ];
  };

  # Tailscale's MagicDNS registers the tailnet's names and search domain with
  # systemd-resolved, so bare hostnames such as "jedha" resolve on every host.
  services.resolved.enable = true;
}
