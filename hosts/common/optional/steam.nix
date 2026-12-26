{ pkgs, ... }:
{
  # Required for proprietary Steam packages (can also be centralized in common/default.nix)
  nixpkgs.config.allowUnfree = true;

  # 32-bit graphics libraries for Steam UI and older games
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;

    # Add Proton-GE directly into Steam
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };

  # System daemon for CPU/GPU scheduling optimizations during gameplay
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        softrealtime = "on";
        inhibit_screensaver = 1;
      };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
        amd_performance_level = "high";
      };
    };
  };

  # Micro-compositor for resolution/scaling fixes on Wayland
  programs.gamescope.enable = true;

  # Should be moved to home manager
  environment.systemPackages = with pkgs; [
    mangohud
    heroic
    protontricks
  ];

}
