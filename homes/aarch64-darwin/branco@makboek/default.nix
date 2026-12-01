{
  pkgs,
  ...
}:
{
  home.stateVersion = "24.11";

  targets.darwin = {
    linkApps.enable = false;
    copyApps.enable = true;
  };

  custom = {
    firefox.enable = true;
    zen.enable = true;
    ssh.enable = false;
  };

  home.packages = with pkgs; [
    _1password-cli
    agenix
    colima
    docker
    docker-compose
    ffmpeg
    keycastr
    obsidian
  ];
}
