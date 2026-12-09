{
  client,
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # pkgs.cf is not on nixos-26.05 yet; expose it from unstable until backport.
  nixpkgs.overlays = [
    (final: prev: {
      cf = inputs.nixpkgs-unstable.legacyPackages.${prev.system}.cf;
    })
  ];

  environment.systemPackages = with pkgs; [
    cf # official Cloudflare CLI (not pkgs.cloudflare-cli / cfcli)
    nautilus
    tailscale
    asusctl
    fzf
    yazi
    tree
    bitwarden-desktop
    pkgs.qbittorrent
    obsidian
    zed-editor
    mage
    cargo
    rustc
    gcc
    gnumake
    # python3 on PATH (+ jsonschema for archaeology review-packet scripts)
    (python3.withPackages (ps: with ps; [ jsonschema ]))
    texlive.combined.scheme-full # latex-for-resume-repo
    gh
    tio
    usbutils
    forgejo-cli
    brightnessctl
  ];

  services.power-profiles-daemon.enable = true;
  services.tailscale = {
    enable = true;
  };

  services.asusd = {
    enable = true;
  };

  # asusd's unit uses PrivateMounts and expects /etc/asusd before namespacing.
  # The NixOS module only creates that path when declarative configs are set.
  systemd.services.asusd.serviceConfig.ConfigurationDirectory = "asusd";

  # BlueZ stack (bluetoothd) + blueman GUI / bluetoothctl; separate from asusctl platform tuning.
  services.blueman.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
      Policy = {
        AutoEnable = true;
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Local website preview (personal-webpage: make preview start) uses Docker Compose.
  virtualisation.docker.enable = true;
  users.users.voyager.extraGroups = [ "docker" ];

  services.syncthing = {
    enable = true;

    # Run it as your normal user (recommended for a desktop/dev machine)
    user = "voyager";
    group = "users";

    # Where to store config + data (change if you want)
    configDir = "/home/voyager/.config/syncthing";
    dataDir = "/home/voyager/Sync"; # or wherever you want your synced folders

    # Allow you to change devices/folders from the web GUI
    overrideDevices = true;
    overrideFolders = true;

    # (Optional but nice) open the GUI only on localhost
    guiAddress = "127.0.0.1:8384";
  };

  # Use latest stable kernel for security updates and performance improvements
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Gaming support: Steam + Intel Iris Xe graphics + Proton + 32-bit multilib
  # Intel P-State active mode (default): uses HWP for efficient power management
  # In active mode, "powersave" governor ≈ schedutil (smart scaling)
  # GameMode will automatically boost to "performance" when games launch
  # services.gaming.enable comes from inventory os.modules (flake.nix)
  services.gaming = {
    enable32bit = true;
    cpuGovernor = "powersave"; # In intel_pstate active mode, powersave = smart scaling
  };

  programs.dconf.enable = true;

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "kitty";
  };

}
