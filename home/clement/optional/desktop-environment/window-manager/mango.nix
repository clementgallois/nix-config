{
  config,
  lib,
  pkgs,
  osConfig ? null,
  ...
}:
let
  hostExtraConfig =
    if osConfig != null then lib.attrByPath [ "my" "mango" "extraConfig" ] "" osConfig else "";
  # Use xdg.configfile once stable and files can be read only
  noctaliaConfig = pkgs.writeText "mango-noctalia.conf" ''
    # 1. Upstream Mango defaults managed by Nix
    source=/etc/mango/default.conf

    # 2. Shared Nix-managed overrides (immutable)
    source=${config.xdg.configHome}/mango/common.conf

    # 3. Noctalia session launcher and overrides
    bind=Alt,space,spawn,noctalia msg panel-toggle launcher
    bind=Alt,Return,spawn,ghostty --gtk-single-instance=false
    bind=SUPER,Return,spawn,ghostty --gtk-single-instance=false
    gesturebind=none,left,3,viewtoright,0
    gesturebind=none,right,3,viewtoleft,0

    # 4. Noctalia theme and mutable local config (for testing)
    source_optional=${config.xdg.configHome}/mango/noctalia.conf
    source_optional=${config.xdg.configHome}/mango/local.conf
  '';
  duxConfig = pkgs.writeText "mango-dux.conf" ''
    # 1. Upstream Mango defaults managed by Nix
    # source=/etc/mango/default.conf

    # 2. Shared Nix-managed overrides (immutable)
    source=${config.xdg.configHome}/mango/common.conf

    # Handled by Dux by default
    # --- Keybinds ---
    # bind=Alt,Return,spawn,ghostty --gtk-single-instance=false
    # bind=SUPER,Return,spawn,ghostty --gtk-single-instance=false
    # 3. Keyboard brightness
    bind=NONE,XF86KbdBrightnessUp,spawn,dms ipc call brightness increment 10 "leds::white:kbd_backlight"
    bind=NONE,XF86KbdBrightnessDown,spawn,dms ipc call brightness decrement 10 "leds::white:kbd_backlight"

    # 4. Mutable local config for testing
    source_optional=${config.xdg.configHome}/mango/local.conf

    # 5. Dux overrides (use explicit home paths so symlinks into /nix/store resolve cleanly)
    # Maybe need relative string here for dux
    source_optional=${config.xdg.configHome}/mango/dms/colors.conf
    source_optional=${config.xdg.configHome}/mango/dms/layout.conf
    source_optional=${config.xdg.configHome}/mango/dms/cursor.conf
    source_optional=${config.xdg.configHome}/mango/dms/input.conf
    source_optional=${config.xdg.configHome}/mango/dms/outputs.conf
    source_optional=${config.xdg.configHome}/mango/dms/windowrules.conf
    source_optional=${config.xdg.configHome}/mango/dms/binds.conf
  '';
in
{
  xdg.configFile."mango/common.conf".text = ''
    # --- Behavior ---
    idle_inhibit_when_fullscreen=1

    # --- Trackpad ---
    trackpad_natural_scrolling=1
    tap_to_click=1
    trackpad_click_method=2

    # --- Browser Picture-in-Picture (Firefox, Zen, Chromium, etc.) ---
    window_rule=is_floating:1,is_global:1,is_overlay:1,title:^(Picture-in-Picture|Picture in picture)$

    # --- Steam & Gaming ---
    # Use monocle layout on tag 9 so games fill the screen without X11 fullscreen input bugs
    tag_rule=id:9,layout_name:monocle
    window_rule=tags:9,app_id:^steam$
    window_rule=is_floating:1,width:400,height:750,app_id:^steam$,title:^Friends List$
    window_rule=tags:9,app_id:^steam_app_.*
    window_rule=tags:9,is_fullscreen:1,app_id:^gamescope$
  ''
  + lib.optionalString (hostExtraConfig != "") "\n${hostExtraConfig}\n";
  # Consistent cursor size (24, matching Mango) across Wayland and XWayland
  # without touching GTK settings.ini so Noctalia/Dux dynamic theming keeps working
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    x11.enable = true;
  };

  home.packages = with pkgs; [
    # used to set scaling in xwayland windows (steam, some electron app, etc...) and avoid some blur
    xrdb # Use xorg.xrdb if you are still on NixOS 25.11
  ];

  # Default applications outside GNOME
  xdg.mimeApps.defaultApplications = {
    "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
    "application/pdf" = [ "org.gnome.Papers.desktop" ];
    "image/png" = [ "org.gnome.Loupe.desktop" ];
    "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
    "image/webp" = [ "org.gnome.Loupe.desktop" ];
    "image/gif" = [ "org.gnome.Loupe.desktop" ];
    "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
  };

  home.activation.syncMangoConfigs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -Dm644 "${noctaliaConfig}" "${config.xdg.configHome}/mango/mango-noctalia.conf"
    run install -Dm644 "${duxConfig}" "${config.xdg.configHome}/mango/mango-dux.conf"
  '';
}
