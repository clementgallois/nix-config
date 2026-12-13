{
  config,
  lib,
  pkgs,
  ...
}:
let
  defaultUserMangoConfig = pkgs.writeText "mango-user-config.conf" ''
    # 1. Upstream Mango defaults managed by Nix
    source=/etc/mango/default.conf

    # 2. Shared Nix-managed overrides (immutable)
    source=/etc/mango/common.conf

    # 3. Optional mutable scratchpad for live experiments
    source_optional=~/.config/mango/local.conf
  '';
in
{
  # Consistent cursor size (24, matching Mango) across Wayland and XWayland
  # without touching GTK settings.ini so Noctalia/Dux dynamic theming keeps working
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    x11.enable = true;
  };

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

  # Bootstrap a writable ~/.config/mango/config.conf on fresh hosts so Dux GUI
  # can freely append ./dms/*.conf imports without Nix overwriting live edits
  home.activation.bootstrapMangoConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mango_dir="${config.xdg.configHome}/mango"
    mango_conf="$mango_dir/config.conf"
    if [[ ! -e "$mango_conf" ]]; then
      mkdir -p "$mango_dir"
      install -m 644 ${defaultUserMangoConfig} "$mango_conf"
    fi
  '';
}
