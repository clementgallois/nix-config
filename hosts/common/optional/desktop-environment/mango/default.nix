{
  lib,
  pkgs,
  inputs,
  ...
}:
let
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

  # Export MANGO_SHELL to systemd --user so only the chosen shell unit starts
  mkLauncher =
    {
      name,
      shell,
    }:
    pkgs.writeShellScript name ''
      cfg_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/mango"
      ${pkgs.coreutils}/bin/mkdir -p "$cfg_dir"
      ${pkgs.coreutils}/bin/ln -sfn "mango-${shell}.conf" "$cfg_dir/config.conf"

      cleanup() {
        ${pkgs.systemd}/bin/systemctl --user stop mango-session.target graphical-session.target || true
        ${pkgs.systemd}/bin/systemctl --user unset-environment MANGO_SHELL WAYLAND_DISPLAY DISPLAY XDG_SESSION_ID || true
      }
      trap cleanup EXIT

      ${pkgs.systemd}/bin/systemctl --user import-environment XDG_SESSION_ID
      ${pkgs.systemd}/bin/systemctl --user set-environment MANGO_SHELL=${shell}

      ${pkgs.mango}/bin/mango &
      mango_pid=$!
      trap 'kill -TERM "$mango_pid" 2>/dev/null || true' TERM INT
      wait "$mango_pid"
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

        package = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.default;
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
