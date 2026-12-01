{
  config,
  pkgs,
  ...
}:
let
  homeDir = config.home.homeDirectory;
in
{
  home = {
    stateVersion = "24.11";

    packages = with pkgs; [
      bat
      mpv
      ffmpeg-full
      signal-desktop
      spotify
    ];

    file."pictures/wallpapers/simonstalenhag" = {
      source = ../../../media/wallpapers/simonstalenhag;
      recursive = true;
      executable = false;
    };
  };

  custom = {
    firefox.enable = true;
    zen.enable = true;
    discord.enable = true;
  };

  # Keep the pre-26.05 profile location. Linux only: darwin's default differs.
  programs.firefox.configPath = ".mozilla/firefox";

  xdg = {
    enable = true;
    # The hyprland module already enables the portal and adds its own backend.
    portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    userDirs = {
      enable = true;
      setSessionVariables = false;
      createDirectories = true;
      desktop = "${homeDir}/desktop";
      documents = "${homeDir}/documents";
      download = "${homeDir}/downloads";
      music = "${homeDir}/music";
      pictures = "${homeDir}/pictures";
      publicShare = "${homeDir}/desktop";
      videos = "${homeDir}/videos";
      projects = null;
      templates = null;
    };
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = [ "zen-beta.desktop" ];
        "x-scheme-handler/about" = [ "zen-beta.desktop" ];
        "x-scheme-handler/http" = [ "zen-beta.desktop" ];
        "x-scheme-handler/https" = [ "zen-beta.desktop" ];
        "x-scheme-handler/unknown" = [ "zen-beta.desktop" ];
        "x-scheme-handler/msteams" = [ "teams.desktop" ];
      };
    };
  };
}
