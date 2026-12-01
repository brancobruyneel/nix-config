{
  imports = [
    ./development
    ./graphical
    ./programs
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
  };
}
