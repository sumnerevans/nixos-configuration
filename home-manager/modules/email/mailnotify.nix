{
  config,
  lib,
  pkgs,
  ...
}:
let
  hasGui = config.wayland.enable || config.xorg.enable;
in
{
  systemd.user.services.mailnotify = lib.mkIf hasGui {
    Unit = {
      Description = "mailnotify daemon";
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = ''
        ${pkgs.mailnotify}/bin/mailnotify ${config.accounts.email.maildirBasePath} ${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64/apps/gmail-notify-icon.svg
      '';
      Restart = "always";
      RestartSec = 5;
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
