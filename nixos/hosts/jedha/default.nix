{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix

    # Services
    ./factorio.nix
  ];

  hostCategory = "server";
  ramSize = 32;

  # Jedha was installed with NixOS 26.11.
  system.stateVersion = lib.mkForce "26.11";

  networking.hostName = "jedha";

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # NetworkManager runs the wired connection and keeps Wi-Fi available.
  networking.networkmanager.enable = true;

  # Jedha is the tailnet's exit node, so traffic can leave through home.
  services.tailscale = {
    useRoutingFeatures = "server";
    extraSetFlags = [ "--advertise-exit-node" ];
  };

  # Jedha has no healthchecks.io check.
  services.healthcheck.enable = lib.mkForce false;

  ####################
  # Laptop as server #
  ####################
  # Keep running with the lid closed and never sleep.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  # Turn the console off after five minutes.
  boot.kernelParams = [ "consoleblank=300" ];

  # Manage the CPU's thermal limits under sustained load.
  services.thermald.enable = true;

  # Jedha is always on AC, so hold both batteries between 75% and 80%.
  systemd.tmpfiles.rules =
    lib.concatMap
      (bat: [
        "w /sys/class/power_supply/${bat}/charge_control_start_threshold - - - - 75"
        "w /sys/class/power_supply/${bat}/charge_control_end_threshold - - - - 80"
      ])
      [
        "BAT0"
        "BAT1"
      ];
}
