{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.displayManager.regreet;
in
{
  services.displayManager.regreet.enable = true;

  # surchage greetd command to hide logs from the tty
  # origin: https://github.com/NixOS/nixpkgs/blob/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6/nixos/modules/services/display-managers/regreet.nix#L169
  # LIBSEAT -> is loaded by default, but we're using logind
  # MESA -> greetd can't write to .cache, silence this warning
  # GTK/GDK -> https://github.com/rharish101/regreet#startup-delays also show some warnings
  services.greetd.settings.default_session.command = lib.concatStringsSep " " [
    "${pkgs.coreutils}/bin/env"
    "LIBSEAT_BACKEND=logind"
    "MESA_SHADER_CACHE_DISABLE=true"
    "GTK_USE_PORTAL=0"
    "GDK_DEBUG=no-portals"
    "${pkgs.systemd}/bin/systemd-cat -t regreet --"
    "${pkgs.dbus}/bin/dbus-run-session"
    (lib.getExe pkgs.cage)
    (lib.escapeShellArgs cfg.cageArgs)
    "--"
    (lib.getExe cfg.package)
  ];
}
