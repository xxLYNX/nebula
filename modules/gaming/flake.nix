{
  description = "Gaming module: Steam + Intel graphics + Proton + 32-bit support + performance optimizations";

  inputs = {
    nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;

      importDir =
        dir:
        builtins.map (name: dir + "/${name}") (
          builtins.filter (name: builtins.match ".*\.nix$" name != null) (
            builtins.attrNames (lib.filterAttrs (_: type: type == "regular") (builtins.readDir dir))
          )
        );
    in
    {

      # ── System NixOS module ────────────────────────────────────────────────
      # Configures: graphics drivers, 32-bit support, Steam, Proton, CPU frequency scaling, gamemode.
      # All configuration is system-level; Steam doesn't require home-manager.
      nixosModules.default =
        {
          config,
          pkgs,
          lib,
          ...
        }:
        let
          cfg = config.services.gaming or { };
        in
        {
          imports = (importDir ./system) ++ (importDir ./games);

          options.services.gaming = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Enable gaming support (Steam, Proton, graphics drivers, 32-bit libraries).";
            };
            enable32bit = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable 32-bit library support for Steam games.";
            };
            enableAutoCpufreq = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = ''
                Use auto-cpufreq to scale the CPU governor from system load (no per-game launch options required).
                Conflicts with power-profiles-daemon; the gaming module does not enable both.
              '';
            };
            cpuGovernor = lib.mkOption {
              type = lib.types.str;
              default = "powersave";
              description = ''
                Static CPU governor when enableAutoCpufreq is false.
                Also used as GameMode defaultgov when GameMode is enabled.

                When enableAutoCpufreq is true (default), the auto-cpufreq daemon adjusts governors
                from load; you normally do not need to set this on the host.
              '';
            };
            enableGameMode = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = ''
                Enable Feral GameMode: renice and optional extra boost for processes started with gamemoderun.
                CPU scaling is primarily handled by auto-cpufreq when enableAutoCpufreq is true.
              '';
            };
            enablePerformanceKernelParams = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = ''
                Enable performance-oriented kernel parameters (e.g., preempt=full for lower latency).
                May slightly reduce security for better gaming performance.
              '';
            };
            enableMangoHud = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = ''
                Enable MangoHud performance overlay for monitoring FPS, CPU/GPU stats, and GameMode status.
                Add "mangohud %command%" to Steam launch options to use.
              '';
            };
          };

        };
    };
}
