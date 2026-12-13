{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.mango;

  # Derive upstream defaults from pkgs.mango, stripping only bindings that
  # conflict with the shell launcher, terminal, and 3-finger swipe overrides
  defaultMangoConfig = pkgs.runCommand "mango-default.conf" { } ''
    grep -v -F \
      -e 'bind=Alt,space,spawn,rofi -show drun' \
      -e 'bind=Alt,Return,spawn,foot' \
      -e 'gesturebind=none,left,3,focusdir,left' \
      -e 'gesturebind=none,right,3,focusdir,right' \
      ${pkgs.mango}/etc/mango/config.conf > "$out"
  '';

  # Session config for Mango (Noctalia) only;
  # Mango (Dux) reads ~/.config/mango/config.conf natively so Dux GUI edits work
  noctaliaConfig = pkgs.writeText "mango-noctalia.conf" ''
    # 1. Upstream Mango defaults derived from the Nix package
    source=${defaultMangoConfig}

    # 2. Nix-managed validated overrides (immutable)
    source=/etc/mango/common.conf

    # 3. Noctalia session launcher (Noctalia itself is managed by systemd)
    bind=Alt,space,spawn,noctalia msg panel-toggle launcher

    # Handled by Dux by default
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

  # Export MANGO_SHELL to systemd --user so only the chosen shell unit starts
  mkLauncher =
    {
      name,
      shell,
      extraArgs ? "",
    }:
    pkgs.writeShellScript name ''
      ${pkgs.systemd}/bin/systemctl --user set-environment MANGO_SHELL=${shell}
      exec ${pkgs.mango}/bin/mango ${extraArgs}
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
  options.my.mango.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Host-specific Mango configuration appended to /etc/mango/common.conf.";
  };

  config = {
    programs = {
      mango.enable = true;
      # Wayland plumbing required even when GNOME is not imported alongside Mango
      xwayland.enable = lib.mkDefault true;

      # Manage both shells via systemd user services scoped to mango-session.target
      # (never started in GNOME) and isolated per GDM session via MANGO_SHELL
      noctalia = {
        enable = true;
        recommendedServices.enable = true;
        systemd = {
          enable = true;
          target = "mango-session.target";
        };
      };

      dux-shell = {
        enable = true;
        systemd = {
          enable = true;
          target = "mango-session.target";
        };
      };
    };

    security.polkit.enable = lib.mkDefault true;

    # Let browsers use native Wayland idle-inhibit instead of gtk portal's no-op
    xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ "none" ];

    systemd.user = {
      # Mango starts mango-session.target natively, but nixpkgs' mango module
      # does not install the unit yet
      targets.mango-session = {
        description = "Mango compositor session";
        documentation = [ "man:systemd.special(7)" ];
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" ];
      };

      services = {
        noctalia.unitConfig.ConditionEnvironment = "MANGO_SHELL=noctalia";
        dms.unitConfig.ConditionEnvironment = "MANGO_SHELL=dux";
      };
    };

    environment.etc = {
      # Stable immutable path for validated overrides shared by both sessions
      "mango/common.conf".text = ''
        # --- Behavior ---
        idle_inhibit_when_fullscreen=1

        # --- Trackpad ---
        trackpad_natural_scrolling=1
        tap_to_click=1
        trackpad_click_method=2

        # --- Browser Picture-in-Picture (Firefox, Zen, Chromium, etc.) ---
        window_rule=is_floating:1,is_global:1,is_overlay:1,title:^(Picture-in-Picture|Picture in picture)$

        # --- Steam & Gaming ---
        tag_rule=id:9,layout_name:tile
        window_rule=tags:9,app_id:^steam$
        window_rule=is_floating:1,width:400,height:750,app_id:^steam$,title:^Friends List$
        window_rule=tags:9,is_fullscreen:1,app_id:^steam_app_.*
        window_rule=tags:9,is_fullscreen:1,app_id:^gamescope$
      ''
      + lib.optionalString (cfg.extraConfig != "") "\n${cfg.extraConfig}\n";

      # Expose upstream Mango default config at a stable path for Dux's config.conf too
      "mango/default.conf".source = defaultMangoConfig;
    };

    services = {
      gnome.gnome-keyring.enable = lib.mkDefault true;
      gvfs.enable = lib.mkDefault true;
      xserver.desktopManager.runXdgAutostartIfNone = lib.mkDefault true;

      displayManager.sessionPackages = [
        (mkSession {
          name = "mango-noctalia";
          displayName = "Mango (Noctalia)";
          execCmd = "${mkLauncher {
            name = "mango-noctalia-session";
            shell = "noctalia";
            extraArgs = "-c ${noctaliaConfig}";
          }}";
        })
        (mkSession {
          name = "mango-dux";
          displayName = "Mango (Dux)";
          # Mango reads ~/.config/mango/config.conf natively
          execCmd = "${mkLauncher {
            name = "mango-dux-session";
            shell = "dux";
          }}";
        })
      ];
    };
  };
}
