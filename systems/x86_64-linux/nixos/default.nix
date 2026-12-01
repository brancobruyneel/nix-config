{ config, ... }:
{
  imports = [ ./hardware.nix ];

  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        # Otherwise anyone at the boot menu can append init=/bin/sh.
        editor = false;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };
    # Single-GPU setup: keep the AMD iGPU off; the variables below assume Nvidia.
    kernelParams = [ "module_blacklist=amdgpu" ];
  };

  environment.variables = {
    LIBVA_DRIVER_NAME = "nvidia";
    VDPAU_DRIVER = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
  };

  hardware = {
    bluetooth.enable = true;
    graphics.enable = true;
    nvidia = {
      # Preserves video memory across suspend.
      powerManagement.enable = true;
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.beta;
    };
  };

  security.rtkit.enable = true;

  services = {
    xserver.videoDrivers = [ "nvidia" ];
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    tailscale.enable = true;
    openssh = {
      enable = true;
      # Key-only, and reachable over Tailscale only.
      openFirewall = false;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
  };

  networking = {
    networkmanager.enable = true;
    firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
  };

  programs = {
    steam.enable = true;
    ssh.startAgent = true;
  };

  zramSwap.enable = true;
  # Let systemd-oomd kill a runaway user cgroup before the kernel OOM killer.
  systemd.oomd.enableUserSlices = true;

  custom.graphical.hyprland.enable = true;

  system.stateVersion = "24.11";
}
