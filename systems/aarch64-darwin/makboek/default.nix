{ config, ... }:
{
  networking.computerName = "makboek";

  custom.graphical.aerospace.enable = true;

  age.secrets.nix-access-tokens = {
    file = ../../../secrets/nix/access-tokens.age;
    owner = config.custom.user;
  };

  # Authenticate tarball fetches so GitHub applies the higher rate limit.
  # `!include` tolerates a missing file, so nix keeps working before agenix
  # has decrypted the secret on a fresh machine.
  nix.extraOptions = ''
    !include ${config.age.secrets.nix-access-tokens.path}
  '';

  security.pam.services.sudo_local.touchIdAuth = true;
  security.pam.services.sudo_local.reattach = true;

  services = {
    # Key-only on every network. Tailnet port 22 is Tailscale SSH rather than
    # this sshd, which depends on the imperative `tailscale set --ssh`.
    openssh = {
      enable = true;
      extraConfig = ''
        PasswordAuthentication no
        KbdInteractiveAuthentication no
      '';
    };
    tailscale.enable = true;
  };

  # launchd never restarts tailscaled after an exit without this. The switch
  # that adds it restarts tailscaled, so don't apply it over Tailscale SSH.
  launchd.daemons.tailscaled.serviceConfig.KeepAlive = true;

  homebrew = {
    enable = true;
    casks = [
      "1password"
      "discord"
      "figma"
      "philips-hue-sync"
      "raycast"
      "zoom"
      "spotify"
    ];
    onActivation.cleanup = "zap";
  };

  system = {
    stateVersion = 5;
    primaryUser = config.custom.user;
    defaults = {
      dock = {
        appswitcher-all-displays = true;
        autohide = true;
        launchanim = false;
        minimize-to-application = true;
        show-recents = false;
      };

      finder = {
        AppleShowAllExtensions = true;
        FXEnableExtensionChangeWarning = false;
        FXPreferredViewStyle = "Nlsv";
        ShowPathbar = true;
      };

      loginwindow.GuestEnabled = false;
      menuExtraClock.ShowSeconds = true;

      WindowManager.EnableStandardClickToShowDesktop = false;

      trackpad = {
        Clicking = true;
        Dragging = true;
      };

      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        ApplePressAndHoldEnabled = false;

        KeyRepeat = 2;
        InitialKeyRepeat = 15;
      };
    };
    startup.chime = false;
  };
}
