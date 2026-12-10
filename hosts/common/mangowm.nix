{ pkgs, ... }:
{
  # Add mango inside gdm next to other WM
  programs.mango.enable = true;

  # Install both shells without launching their systemd
  environment.systemPackages = with pkgs; [
    noctalia
    dux-shell
  ];
}
