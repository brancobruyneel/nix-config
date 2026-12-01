{
  config,
  lib,
  ...
}:
{
  options.custom.btop.enable = lib.mkEnableOption "btop theme";

  config = lib.mkIf config.custom.btop.enable {
    programs.btop = {
      enable = true;
      # Installed system-wide in modules/shared.nix.
      package = null;
      settings = {
        # Uses the terminal's 16-colour palette, so it follows ghostty's
        # light/dark Base46 themes.
        color_theme = "TTY";
        theme_background = false;
        # btop.conf is a read-only store symlink now.
        save_config_on_exit = false;
      };
    };
  };
}
