{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.discord.enable = lib.mkEnableOption "discord";

  config = lib.mkIf config.custom.discord.enable {
    home.packages = with pkgs; [
      discord
    ];
  };
}
