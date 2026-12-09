# https://github.com/soopyc/nixos-t2-flake/blob/7d9e3dee4e3ddf8f97c544e076a4f9d9a883d403/nix/substituter.nix#L1
{ pkgs, ... }:
let
  substituters = [
    "https://my-t2-kernel.cachix.org?priority=45"
    # "https://cache.soopy.moe?priority=60"
  ];
in
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Block local compilation of the T2 kernel if missing from cache
    # Example: /nix/store/<32-char-hash>-linux-t2-6.18.55.drv
    # Matches only the kernel and config builds, not wrappers like initrd or modulesTree
    pre-build-hook = pkgs.writeShellScript "block-local-t2-kernel-build" ''
      drv="$1"

      hash='[a-z0-9]{32}'
      blacklisted_pkg='(linux-t2|linux-config)'
      version='[0-9.]+(-rc[0-9]+)?'
      pattern="^/nix/store/$hash-$blacklisted_pkg-$version\.drv$"

      if [[ "$drv" =~ $pattern ]]; then
        echo "t2 kernel or config unavailable in cache: $drv" >&2
        exit 1
      fi
    '';

    # nixos adds cache.nixos.org at the very end so specifying that is not needed.
    # on other systems please use extra-substituters to not overwrite that.
    inherit substituters;
    trusted-substituters = substituters;
    trusted-public-keys = [
      "my-t2-kernel.cachix.org-1:2lF9GtJxeFcRou6cYb3EOE4/VtBvUCSTOgdmYM43jPo="
      # "cache.soopy.moe-1:0RZVsQeR+GOh0VQI9rvnHz55nVXkFardDqfm4+afjPo="
    ];
    # extra-trusted-substituters = substituters;
    trusted-users = [
      "root"
    ];
  };
}
