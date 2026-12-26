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
      # font-family = "FiraCode Nerd Font";
      font-family = "Maple Mono NF";
      # Maple Mono feature_freeze settings without a custom font build
      font-feature = [
        "+cv01" # Normalize special symbols (@, $, &, %, Q, ->, =>)
        "+cv34" # Plain italic k
        "+cv35" # Plain italic l
        "+cv37" # Plain italic y
        "+ss01" # Break multiple equals ligatures (==, ===, !=, !==)
        "+ss02" # Break comparison/arrow ligatures (<=, >=)
        "+ss04" # Break multi-underscore ligatures
        "+ss06" # Break connected strokes in italic letters
      ];
    };
  };
}
