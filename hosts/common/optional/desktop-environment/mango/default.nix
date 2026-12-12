{ pkgs, ... }:
let
  defaultMangoConfig = ./mango-default.conf;

  # Session config for Mango (Noctalia) only;
  # Mango (Dux) uses the default ~/.config/mango/config.conf directly
  noctaliaConfig = pkgs.writeText "mango-noctalia.conf" ''
    # 1. Upstream Mango defaults straight from the Nix package
    source=${defaultMangoConfig}

    # 2. Nix-managed validated overrides (immutable)
    source=/etc/mango/common.conf

    # 3. Noctalia session launcher and autostart
    bind=Alt,space,spawn,noctalia msg panel-toggle launcher
    exec_once=noctalia

    # handled by dux by default
    # --- Keybinds ---
    bind=Alt,Return,spawn,ghostty --gtk-single-instance=false
    bind=SUPER,Return,spawn,ghostty --gtk-single-instance=false
    # --- Gestures ---
    gesturebind=none,left,3,viewtoright,0
    gesturebind=none,right,3,viewtoleft,0

    # Noctalia theme config
    source_optional=~/.config/mango/noctalia.conf

    # 4. Optional mutable scratchpad for live experiments (ignored if absent)
    source_optional=~/.config/mango/local.conf
  '';

  mkSession =
    {
      name,
      displayName,
      execCmd,
    }:
    pkgs.writeTextFile {
      inherit name;
      destination = "/share/wayland-sessions/${name}.desktop";
      text = ''
        [Desktop Entry]
        Encoding=UTF-8
        Name=${displayName}
        Comment=Mango WM with ${displayName}
        Exec=${execCmd}
        DesktopNames=mango;wlroots
        Icon=mango
        Type=Application
      '';
      derivationArgs = {
        passthru.providedSessions = [ name ];
      };
    };
in
{
  programs.mango.enable = true;

  # Stable immutable path for validated overrides shared by both sessions
  environment.etc."mango/common.conf".text = ''
    # --- Display ---
    monitor_rule=name:^eDP-1$,scale:1.333333
    #other possible scaling
    #monitor_rule=name:^eDP-1$,scale:1.25
    #monitor_rule=name:^eDP-1$,scale:1.6

    # --- Trackpad ---
    trackpad_natural_scrolling=1
    tap_to_click=1
    trackpad_click_method=2

    # --- Steam & Gaming ---
    tag_rule=id:9,layout_name:tile
    window_rule=tags:9,app_id:^steam$
    window_rule=is_floating:1,width:400,height:750,app_id:^steam$,title:^Friends List$
    window_rule=tags:9,is_fullscreen:1,app_id:^steam_app_.*
  '';

  # Expose upstream Mango default config at a stable path for Dux's config.conf too
  environment.etc."mango/default.conf".source = defaultMangoConfig;

  # Keep systemd autostart disabled ONLY while testing both shells side by side
  programs.noctalia = {
    enable = true;
    systemd.enable = false;
  };

  programs.dux-shell = {
    enable = true;
    systemd.enable = false;
  };

  services.displayManager.sessionPackages = [
    (mkSession {
      name = "mango-noctalia";
      displayName = "Mango (Noctalia)";
      execCmd = "${pkgs.mango}/bin/mango -c ${noctaliaConfig}";
    })
    (mkSession {
      name = "mango-dux";
      displayName = "Mango (Dux)";
      # No wrapper script needed: mango reads ~/.config/mango/config.conf natively
      execCmd = "${pkgs.mango}/bin/mango";
    })
  ];
}
