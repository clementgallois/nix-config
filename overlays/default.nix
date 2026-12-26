# overlays/default.nix
{ ... }:
{
  # Temporary fixes for upstream nixpkgs Python metadata checks
  python-metadata-fixes = import ./python-metadata-fixes.nix;

  # Example for future overlays needing flake inputs:
  # custom-packages = import ./custom-packages.nix { inherit inputs; };
}
