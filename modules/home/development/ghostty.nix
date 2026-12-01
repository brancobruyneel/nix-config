{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.ghostty.enable = lib.mkEnableOption "ghostty terminal";

  config = lib.mkIf config.custom.ghostty.enable {
    programs.ghostty = {
      enable = true;
      package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
      settings = {
        "font-family" = "JetBrainsMono Nerd Font";
        "font-size" = if pkgs.stdenv.hostPlatform.isDarwin then "16" else "12";
        "window-decoration" = "false";
        "theme" = "light:Base46OneLight,dark:Base46OneDark";
        "font-thicken" = "true";
        "cursor-style" = "block";
        "cursor-style-blink" = "false";
        "shell-integration-features" = "no-cursor";
        "confirm-close-surface" = "false";
        "window-padding-y" = "10";
        "window-padding-x" = "10";
      };
    };

    # Theme files mirror NvChad/base46 v3.0 (one_dark / one_light). The
    # 16-colour palette follows base46/term.lua: base01, base08, base0B,
    # base0A, base0D, base0E, base0C, base05, base03, base08, base0B,
    # base0A, base0D, base0E, base0C, base07. Background/foreground match
    # nvim's Normal highlight (bg = base00, fg = base05); selection uses
    # Visual's base02.
    xdg.configFile."ghostty/themes/Base46OneDark".text = ''
      palette = 0=#353b45
      palette = 1=#e06c75
      palette = 2=#98c379
      palette = 3=#e5c07b
      palette = 4=#61afef
      palette = 5=#c678dd
      palette = 6=#56b6c2
      palette = 7=#abb2bf
      palette = 8=#545862
      palette = 9=#e06c75
      palette = 10=#98c379
      palette = 11=#e5c07b
      palette = 12=#61afef
      palette = 13=#c678dd
      palette = 14=#56b6c2
      palette = 15=#c8ccd4
      background = #1e222a
      foreground = #abb2bf
      cursor-color = #a3b3cc
      cursor-text = #abb2bf
      selection-background = #3e4451
      selection-foreground = #abb2bf
    '';

    xdg.configFile."ghostty/themes/Base46OneLight".text = ''
      palette = 0=#f4f4f4
      palette = 1=#d84a3d
      palette = 2=#50a14f
      palette = 3=#c18401
      palette = 4=#4078f2
      palette = 5=#a626a4
      palette = 6=#0070a8
      palette = 7=#383a42
      palette = 8=#dfdfe0
      palette = 9=#d84a3d
      palette = 10=#50a14f
      palette = 11=#c18401
      palette = 12=#4078f2
      palette = 13=#a626a4
      palette = 14=#0070a8
      palette = 15=#090a0b
      background = #fafafa
      foreground = #383a42
      cursor-color = #bfceff
      cursor-text = #383a42
      selection-background = #e5e5e6
      selection-foreground = #383a42
    '';
  };
}
