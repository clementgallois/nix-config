{ ... }:
{
  # --- Ghostty Configuration ---
  # Modern terminal with GPU acceleration (Zig)
  # Note: Since home-manager modules for Ghostty are very new,
  # we use the direct configuration file approach for compatibility.

  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      # Font & theme
      font-size = 12;
      theme = "dankcolors";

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
