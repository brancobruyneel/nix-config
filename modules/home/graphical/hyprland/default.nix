{
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  enabled = osConfig.custom.graphical.hyprland.enable or false;
  wallpaper = "~/pictures/wallpapers/simonstalenhag/svema/svema_26_big.jpg";
in
{
  config = lib.mkIf enabled {
    home.packages = with pkgs; [
      pamixer
      playerctl
      wl-clipboard
      adwaita-icon-theme
      adwaita-qt
      gnome-bluetooth
      libnotify
      networkmanagerapplet
      hyprpaper
      hyprshot
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      systemd.enable = true;
      # Pinned to the legacy default (the default moved to "lua" at 26.05).
      configType = "hyprlang";
      settings = import ./hyprland.nix;
    };

    services = {
      gnome-keyring = {
        enable = true;
        components = [ "secrets" ];
      };

      dunst.enable = true;

      hyprpaper = {
        enable = true;
        settings.wallpaper = [
          {
            monitor = "DP-1";
            path = wallpaper;
          }
          {
            monitor = "DP-2";
            path = wallpaper;
          }
        ];
      };

      # The PAM service hyprlock needs is in modules/nixos/graphical/hyprland.
      hypridle = {
        enable = true;
        settings = {
          general = {
            lock_cmd = "pidof hyprlock || hyprlock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch dpms on";
          };
          listener = [
            {
              timeout = 600;
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = 900;
              on-timeout = "hyprctl dispatch dpms off";
              on-resume = "hyprctl dispatch dpms on";
            }
          ];
        };
      };

      hyprpolkitagent.enable = true;
    };

    programs = {
      hyprlock.enable = true;

      waybar = {
        enable = true;
        systemd.enable = true;
        settings = import ./waybar.nix;
      };

      wofi = import ./wofi.nix;

      zsh.profileExtra = ''
        if uwsm check may-start -q; then
          exec uwsm start hyprland-uwsm.desktop
        fi
      '';
    };
  };
}
