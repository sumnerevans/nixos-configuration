{ lib, pkgs, ... }:
let
  touchscreen = "csw1322:00-3558:14fd";

  speakerSink = "alsa_output.pci-0000_00_1f.3.analog-stereo";
  speakerRoute = "Speakers";
  speakerPreset = "framework-13-pro";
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

  # Correct the built-in speakers' sound. EasyEffects processes whichever output
  # is the default, so load the speaker tuning only for the speaker route and
  # fall back to an empty preset for headphones, HDMI, USB, and Bluetooth.
  services.easyeffects = {
    enable = true;
    extraPresets.passthrough.output = {
      blocklist = [ ];
      plugins_order = [ ];
    };
    settings.Window = {
      outputAutoloadingUsesFallback = true;
      outputAutoloadingFallbackPreset = "passthrough";
    };
  };
  xdg.dataFile = {
    "easyeffects/output/${speakerPreset}.json".source = pkgs.fetchurl {
      name = "${speakerPreset}.json";
      url = "https://raw.githubusercontent.com/danielkiv/fw13-full-and-steady/fd4dfc883a6e95bf88ed498cd1836c9a81c03e5f/FW13%20Pro%20-%20Full%20and%20Steady.json";
      hash = "sha256-enEZz0OkXP9wIan/eRvH2H2Oi1VqOLUtKWT45MROpQw=";
    };
    # EasyEffects looks this file up by "<sink name>:<route description>".
    "easyeffects/autoload/output/${speakerSink}:${speakerRoute}.json".text = builtins.toJSON {
      device = speakerSink;
      device-description = "Framework 13 Pro";
      device-profile = speakerRoute;
      preset-name = speakerPreset;
    };
  };

  programs.obs-studio.enable = true;
  programs.obs-studio.plugins = with pkgs; [ obs-studio-plugins.wlrobs ];
}
