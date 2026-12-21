{ config, ... }:
let
  # A JSON object merged into the server settings, holding the game password:
  # { "game_password": "..." }
  settingsKey = "factorio-settings.json";
in
{
  # Factorio's headless server ships the Space Age, Quality and Elevated Rails
  # content, and a new map enables all of it.
  services.factorio = {
    enable = true;
    game-name = "Panda Bears";
    description = "Factorio: Space Age";
    saveName = "panda-bears";

    # Resume from the newest autosave after a crash or desync.
    loadLatestSave = true;

    # Friends join by address through the router's port forward, so the game
    # stays out of the public server list.
    public = false;
    openFirewall = true;

    extraSettingsFile = "/run/credentials/factorio.service/settings";
  };

  # The service runs as a dynamic user, so systemd hands it a copy of the
  # root-owned key.
  systemd.services.factorio.serviceConfig.LoadCredential = [
    "settings:/var/keys/${settingsKey}"
  ];

  # Keys live on disk so the server starts after a reboot without a redeploy.
  deployment.keys.${settingsKey} = {
    keyFile = "/etc/nixos/secrets/${settingsKey}";
    destDir = "/var/keys";
  };
}
