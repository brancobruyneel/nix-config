{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ./graphical
  ];

  config = {
    environment.localBinInPath = true;

    i18n.defaultLocale = "en_US.UTF-8";
    time.timeZone = "Europe/Brussels";

    users.users.${config.custom.user} = {
      description = "Branco Bruyneel";
      shell = pkgs.zsh;
      isNormalUser = true;
      createHome = true;
      extraGroups = [
        "wheel"
        "audio"
        "input"
        "video"
        "dialout"
        "networkmanager"
      ];
    };

    nix = {
      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 7d";
      };
      optimise = {
        automatic = true;
        dates = [ "daily" ];
      };
    };
  };
}
