{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.graphical.hyprland;
in
{
  options.custom.graphical.hyprland.enable = lib.mkEnableOption "Hyprland desktop";

  config = lib.mkIf cfg.enable {
    programs.hyprland = {
      enable = true;
      withUWSM = true;
    };

    # hyprlock comes from home-manager but needs a system PAM service to unlock.
    security.pam.services.hyprlock = { };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    fonts = {
      fontDir.enable = true;
      fontconfig.defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font" ];
        serif = [ "Source Serif Pro" ];
      };
      # The fonts both hosts share live in modules/shared.nix.
      packages = with pkgs; [
        orbitron
        roboto-mono
        roboto-slab
        source-serif
        source-sans-pro
        source-serif-pro
        source-code-pro
        symbola
        comic-relief
        open-sans
      ];
    };
  };
}
