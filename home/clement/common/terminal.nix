{ pkgs, ... }:
{
  # --- Kitty Configuration ---
  # High-performance, GPU-accelerated terminal
  programs.kitty = {
    enable = true;
    font = {
      name = "FiraCode Nerd Font";
      size = 11;
      package = pkgs.nerd-fonts.fira-code;
    };
    settings = {
      # Scrollback and performance
      scrollback_lines = 10000;
      enable_audio_bell = false;
      # I'm old
      background_opacity = "1";
      window_padding_width = 10;
      # Disable checking for updates (handled by Nix)
      update_check_interval = 0;
    };
    # Default theme (uncomment or change if you have kitty-themes)
    #theme = "Dracula";
  };

  home.packages = [ pkgs.kitty-themes ];
  # --- Foot Configuration ---
  # Lightweight, Wayland-native terminal
  # : dunno about the server client, also add 3 icons in the launcher (weak argument)
  # programs.foot = {
  #   enable = true;
  #   # Enable server mode for instant window creation
  #   server.enable = true;
  #   settings = {
  #     main = {
  #       font = "FiraCode Nerd Font:size=11";
  #       pad = "12x12";
  #       dpi-aware = "yes";
  #     };
  #     # colors = {
  #     # Default dark palette (Catppuccin-like)
  #     # background = "1e1e2e";
  #     # foreground = "cdd6f4";
  #     # };
  #   };
  # };

  # --- Ghostty Configuration ---
  # Modern terminal with GPU acceleration (Zig)
  # Note: Since home-manager modules for Ghostty are very new,
  # we use the direct configuration file approach for compatibility.

  programs.ghostty = {
    enable = true;
    settings = {
      # Font & theme
      font-size = 12;
      theme = "noctalia";

      # Window & transparency
      window-theme = "ghostty";
      window-decoration = false;
      gtk-titlebar = false;
      gtk-single-instance = true;
      window-padding-x = 12;
      window-padding-y = 12;
      window-padding-color = "extend";
      background-opacity = 0.95;
      background-opacity-cells = true;
      background-blur-radius = 32;

      # Cursor & terminal behavior
      cursor-style-blink = true;
      shell-integration-features = "no-cursor,sudo,title";
      mouse-hide-while-typing = true;
      copy-on-select = false;
      confirm-close-surface = false;
      app-notifications = false;

      # Non-default keybinds
      keybind = [
        "ctrl+t=new_tab"
        "shift+enter=text:\\n"
      ];

      # maybe
      font-family = "FiraCode Nerd Font";
    };
  };
}
