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

  services.tailscale = {
    enable = true;
    # Subnet routers (ts-services-gw, ts-admin-gw) advertise home-lab 192.168.50.x hosts.
    # extraSetFlags is reapplied on boot; extraUpFlags only runs during auth-key bootstrap.
    extraSetFlags = [ "--accept-routes" ];
    useRoutingFeatures = "client";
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

  # Gaming: Steam + graphics + auto-cpufreq load scaling (services.gaming.enable from inventory)
  services.gaming = {
    enable32bit = true;
    enableAutoCpufreq = true;
  };

  programs.dconf.enable = true;

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "kitty";
  };

}
