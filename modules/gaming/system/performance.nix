# Gaming performance optimizations for NixOS.
# Provides: auto-cpufreq load-based scaling, optional GameMode, microcode, kernel tuning.
# Imported by modules/gaming/flake.nix nixosModules.default.

{
  config,
  pkgs,
  lib,
  primaryUser ? null,
  ...
}:

let
  cfg = config.services.gaming or { };
in
lib.mkIf cfg.enable {
  # Load-based governor scaling (historical pluto-config behavior).
  # Raises performance when the system is busy; no gamemoderun required per title.
  services.auto-cpufreq.enable = lib.mkDefault cfg.enableAutoCpufreq;

  # NixOS asserts auto-cpufreq and power-profiles-daemon are mutually exclusive.
  services.power-profiles-daemon.enable = lib.mkIf cfg.enableAutoCpufreq (lib.mkForce false);

  # Only pin a static governor when auto-cpufreq is off.
  powerManagement.cpuFreqGovernor = lib.mkIf (!cfg.enableAutoCpufreq) (lib.mkDefault cfg.cpuGovernor);

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  programs.gamemode = lib.mkIf cfg.enableGameMode {
    enable = true;
    enableRenice = true;

    settings = {
      general = {
        renice = 10;
        desiredgov = "performance";
        defaultgov = cfg.cpuGovernor;
        desiredprof = "performance";
        # Always use desiredgov for GameMode clients; do not downclock CPU for iGPU load.
        igpu_power_threshold = -1;
        inhibit_screensaver = 1;
      };

      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
      };

      cpu = {
        park_cores = "no";
        pin_cores = "no";
      };
    };
  };

  users.users = lib.mkIf (cfg.enableGameMode && primaryUser != null) {
    ${primaryUser}.extraGroups = [ "gamemode" ];
  };

  boot.kernelParams = lib.optionals cfg.enablePerformanceKernelParams [
    "preempt=full"
  ];

  environment.systemPackages = with pkgs; [
    gamemode
    libnotify
  ];
}