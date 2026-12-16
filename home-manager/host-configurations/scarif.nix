{ lib, pkgs, ... }:
let
  touchscreen = "csw1322:00-3558:14fd";
in
{
  imports = [ ../home.nix ];

  wayland.enable = true;
  wayland.windowManager.hyprland = {
    enable = true;
    monitorScale = 1.5;
    # The panel advertises HDR10 but is a 700-nit sRGB LCD without local
    # dimming. Auto-HDR only causes a modeset (black flash) on fullscreen.
    settings.config.render.cm_auto_hdr = 0;

    # The touchscreen starts disabled. The display function of the F9 key
    # sends SUPER + P, which toggles it. Bind the P keycode because 3l maps
    # that key to another symbol.
    settings.device = [
      {
        name = touchscreen;
        enabled = false;
      }
    ];
    settings.bind = [
      {
        _args = [
          "SUPER + code:33"
          (lib.generators.mkLuaInline ''
            (function()
              local enabled = false
              return function()
                enabled = not enabled
                hl.device({ name = "${touchscreen}", enabled = enabled })
                hl.exec_cmd("dms ipc call toast info 'Touchscreen "
                  .. (enabled and "enabled" or "disabled") .. "'")
              end
            end)()
          '')
        ];
      }
    ];
  };
  dms.enable = true;

  mdf.port = 1024;

  home.packages = [ pkgs.pulseaudio ];

  programs.obs-studio.enable = true;
  programs.obs-studio.plugins = with pkgs; [ obs-studio-plugins.wlrobs ];
}
