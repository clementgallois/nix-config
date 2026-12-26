{ config, ... }:
let
  nvimTemplate = ./noctalia-custom-matugen-theme-template.lua;
  nvimOutput = "${config.xdg.configHome}/nvim/colors/noctalia_custom_matugen_theme.lua";
in
{
  programs.noctalia = {
    enable = true;
    settings = {
      theme.templates = {
        user.neovim_custom = {
          input_path = "${nvimTemplate}";
          output_path = nvimOutput;
          post_hook = "pkill -SIGUSR1 nvim || true";
        };
      };
    };
  };
  xdg.configFile."matugen/config.toml".text = ''
    [config]

    [templates.neovim_custom]
    input_path = "${nvimTemplate}"
    output_path = "${nvimOutput}"
    post_hook = "pkill -SIGUSR1 nvim || true"
  '';
}
