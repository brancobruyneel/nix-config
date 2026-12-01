{ config, ... }:
let
  cfg = config.custom;
in
{
  imports = [ ./graphical ];

  config = {
    users.users.${cfg.user}.home = "/Users/${cfg.user}";

    nix = {
      gc = {
        automatic = true;
        interval = {
          Hour = 3;
          Minute = 15;
        };
        options = "--delete-older-than 7d";
      };
      optimise.automatic = true;
    };

    launchd.daemons.nix-gc.serviceConfig = {
      StandardOutPath = "/var/log/nix-gc.log";
      StandardErrorPath = "/var/log/nix-gc.log";
    };

    nix-homebrew = {
      enable = true;
      enableRosetta = true;
      inherit (cfg) user;
      autoMigrate = true;
    };
  };
}
