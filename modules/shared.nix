{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.user = lib.mkOption {
    type = lib.types.str;
    example = "branco";
    description = "Primary user, set from the flake's `username` by lib/system.";
  };

  config = {
    environment.systemPackages = with pkgs; [
      coreutils
      git
      jq
      btop
      ripgrep
      wget
      zip
      unzip
      dnsutils
      nmap
      eza
    ];

    environment.variables.EDITOR = "nvim";

    nix.channel.enable = false;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };

    nixpkgs.config.allowUnfree = true;

    # hadolint's deps reject the time/Cabal-syntax shipped with GHC 9.12.
    # Drop once https://github.com/NixOS/nixpkgs/issues/594855 is fixed.
    nixpkgs.overlays = [
      (final: prev: {
        haskellPackages = prev.haskellPackages.override (old: {
          overrides = lib.composeExtensions (old.overrides or (_: _: { })) (
            hfinal: hprev: {
              language-docker = final.haskell.lib.compose.doJailbreak hprev.language-docker;
              spdx = final.haskell.lib.compose.doJailbreak hprev.spdx;
            }
          );
        });
      })
    ];

    users.users.${config.custom.user}.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPBDTzMseGTUyf73n/To64ATwhVfp1mkkhcwzFrw4+uj branco@makboek"
    ];

    fonts.packages = with pkgs; [
      roboto
      fira-mono
      fira-code
      fira
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];

    programs.zsh = {
      enable = true;
      # home-manager's .zshrc runs compinit itself; a second system-wide run
      # only doubles startup and fights it over .zcompdump.
      enableGlobalCompInit = false;
    };
  };
}
