{
  programs.noctalia = {
    enable = true;
    settings = {
      theme.templates = {
        user.neovim_custom = {
          input_path = "${./noctalia-custom-matugen-theme-template.lua}";
          output_path = "$XDG_CONFIG_HOME/nvim/colors/noctalia_custom_matugen_theme.lua";
          post_hook = "pkill -SIGUSR1 nvim";
        };
      };
    };
  };
}
