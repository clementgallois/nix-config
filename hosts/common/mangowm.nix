{ pkgs, ... }:
let
  noctaliaConfig = pkgs.writeText "mango-noctalia.conf" ''
    # Include the shared base Mango configuration (isolated from Dux)
    source=~/.config/mango/common.conf

    # Export Wayland variables to user systemd/D-Bus once at startup
    exec_once=dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=mango

    # Bind Option (Alt) + Space to Noctalia launcher
    bind=Alt,space,spawn,noctalia msg panel-toggle launcher

    # Start Noctalia once
    exec_once=noctalia
  '';

  mangoDuxLauncher = pkgs.writeShellScript "mango-dux-session" ''
    # Run inside ~/.config/mango so relative ./dms/*.conf includes always resolve
    cd "$HOME/.config/mango"
    exec ${pkgs.mango}/bin/mango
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

  # Add mango inside gdm next to other WM
  programs.mango.enable = true;

  # Install both desktop shells via their NixOS modules while keeping
  # their systemd user services disabled so GDM sessions remain isolated
  programs.noctalia = {
    enable = true;
    systemd.enable = false;
    # Enable once you remove gnome.nix (NetworkManager, Bluetooth, UPower, power profiles)
    # recommendedServices.enable = true;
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
      execCmd = "${mangoDuxLauncher}";
    })
  ];
}
