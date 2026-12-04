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

    # Block compilation of t2 kernel if not available in cache
    pre-build-hook = pkgs.writeShellScript "block-local-t2-kernel-build" ''
      drv="$1"
      case "$drv" in
        *-initrd-*|*-modules-shrunk.drv)
          exit 0
          ;;
        *-linux-t2-*.drv|*-linux-config-*.drv)
          echo "linux t2 kernel unavaible in cache" >&2
          echo "blocked compilation" >&2
          exit 1
          ;;
      esac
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
      "@wheel"
      "clement"
    ];
  };
}
