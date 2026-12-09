# Minecraft — Prism Launcher on PATH.
# Instances, modpacks, and worlds stay in ~/.local/share/PrismLauncher (not managed here).
# Imported by modules/gaming/flake.nix via importDir ./games.

{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.gaming or { };
  mcCfg = cfg.minecraft or { };
in
{
  options.services.gaming.minecraft = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Install Prism Launcher (Minecraft). Enabled by default when the gaming module is on.
      '';
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.prismlauncher;
      description = ''
        Prism Launcher package. Override for a custom { msaClientID = "…"; } build if Microsoft sign-in fails.
      '';
    };
  };

  config = lib.mkIf (cfg.enable && mcCfg.enable) {
    environment.systemPackages = [ mcCfg.package ];
  };
}