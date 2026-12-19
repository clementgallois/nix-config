# code snippet from: https://github.com/LazyVim/LazyVim/discussions/1972
{
  pkgs,
  lib,
  config,
  ...
}:
let
  flakeDir = config.programs.nh.flake or null;
in
{
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    defaultEditor = true;

    withRuby = false;
    withPython3 = false;

    # Tools and LSP servers available on $PATH for Neovim.
    extraPackages = with pkgs; [
      # general dependencies
      git
      lazygit
      ripgrep
      fzf
      fd
      tree-sitter # treesitter cli

      # Language Servers (make sure to install these,
      # they can easily be configured via the extras available
      # for many languages: https://www.lazyvim.org/extras)
      # LUA
      lua-language-server
      stylua

      imagemagick
      ghostscript # Required only when rendering PDF files
      # NIX old formater
      # nil
      # nixfmt
      # statix

      # NIX new formater - trying new one, copying the cool kids
      nixd
      nixfmt
      statix
    ];

    # Only lazy-nvim itself is loaded as a Neovim plugin.
    plugins = with pkgs.vimPlugins; [ lazy-nvim ];

    initLua =
      # if treesitter is configured correctly,
      # the follwing language-hint will cause the embedded language
      # to be highlighted correctly:
      # lua
      let
        # treesitter = pkgs.vimPlugins.nvim-treesitter.withAllGrammars;
        # NOTE: when using only a few treesitter grammars, make sure
        # to clear ensure_installed in nvim-treesitter (see below)
        treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
          p.lua
          p.nix
        ]);

        # Collect all grammar derivations into a single directory
        # so nvim-treesitter can find them via install_dir
        treesitterGrammars = pkgs.symlinkJoin {
          name = "nvim-treesitter-grammars";
          paths = treesitter.dependencies;
        };

        # List of all plugins that you want to use.
        # These get turned into a linkFarm directory that Lazy uses
        # as its dev.path (see below).
        plugins = with pkgs.vimPlugins; [
          blink-cmp
          bufferline-nvim
          conform-nvim
          flash-nvim
          friendly-snippets
          fzf-lua
          gitsigns-nvim
          grug-far-nvim
          lazydev-nvim
          lazy-nvim
          LazyVim
          lualine-nvim
          mini-ai
          mini-icons
          mini-pairs
          neo-tree-nvim
          noice-nvim
          nui-nvim
          nvim-lint
          nvim-lspconfig
          nvim-treesitter
          nvim-treesitter-textobjects
          nvim-ts-autotag
          persistence-nvim
          plenary-nvim
          snacks-nvim
          todo-comments-nvim
          tokyonight-nvim
          trouble-nvim
          ts-comments-nvim
          which-key-nvim

          # extras
          mini-surround
          mini-misc # auto color term
          # When a plugin's name in nixpkgs doesn't match what Lazy expects,
          # you can manually specify the mapping like this:
          # {
          #   name = "catppuccin";
          #   path = catppuccin-nvim;
          # }
          {
            name = "dracula";
            path = dracula-vim;
          }
          {
            name = "base46";
            path = pkgs.fetchFromGitHub {
              owner = "duxlabs-dev";
              repo = "base46";
              rev = "v3.0"; # keep the rev you used
              hash = "sha256-B/S9RO+WvAz6A+3PbxThE+uvXpFS0ogMTt9KoXyNi/o="; # keep the hash from your previous build
            };
          }
          base16-nvim
        ];

        # Maps a plugin derivation to a { name, path } pair.
        # linkFarm expects this format to create a directory of symlinks
        # where each plugin is accessible by its name.
        mkEntryFromDrv =
          drv:
          if lib.isDerivation drv then
            {
              name = "${lib.getName drv}";
              path = drv;
            }
          else
            drv;

        # Creates a directory with symlinks to all plugins, keyed by name.
        # This is what Lazy uses as its local plugin source via dev.path.
        lazyPath = pkgs.linkFarm "lazy-plugins" (builtins.map mkEntryFromDrv plugins);
      in
      # lua
      /* lua */ ''
        require("lazy").setup({
        	defaults = {
        		lazy = true,
        	},
        	dev = {
        		-- reuse files from pkgs.vimPlugins.*
        		path = "${lazyPath}",
        		patterns = { "." },
        		-- if a plugin isn't found in the linkFarm,
        		-- Lazy will fall back to downloading it directly
        		fallback = true,
        	},
        	spec = {
            { "LazyVim/LazyVim", import = "lazyvim.plugins", opts = { colorscheme = "tokyonight-night" } },

        		-- colorschemes
        		-- Not a fan of catppuccin so disable it
        		{ "catppuccin/nvim", name = "catppuccin", enabled = false },
        		{
        			"dracula/vim",
        			name = "dracula",
        		},
        		-- here you can enable extras like this:
        		{ import = "lazyvim.plugins.extras.coding.mini-surround" }, -- surround commands with gs

        		-- language specific config is often available via an extra
        		-- find available languages here: https://www.lazyvim.org/extras or via :LazyExtras
        		-- { import = "lazyvim.plugins.extras.lang.nix" }, -- configure lsp/formatters/treesitter etc. for nix

        		-- disable mason.nvim, use programs.neovim.extraPackages
        		{ "mason-org/mason-lspconfig.nvim", enabled = false },
        		{ "mason-org/mason.nvim", enabled = false },

        		-- import/override with your plugins
        		{ import = "plugins" },

        		-- since mason is disabled, each server needs to be explicitly
        		-- configured here so nvim-lspconfig picks it up without mason
        		{
        			{
        				"neovim/nvim-lspconfig",
        				opts = {
        					servers = {
        						-- nil_ls = {},
        						nixd = {},
        					},
        				},
        			},
        		},

        		-- make sure nvim-treesitter is configured last,
        		-- if you dont want to install all grammars you might
        		-- need to use a function for ensure_installed to
        		-- clear it
        		{
        			"nvim-treesitter/nvim-treesitter",
        			-- dont run anything when installing/updating
        			build = "",
        			-- NOTE: when not all grammars are installed, make sure
        			-- to clear encure_installed by making opts a function:
        			opts = function(_, opts)
        				opts.ensure_installed = {}
        				opts.install_dir = "${treesitterGrammars}"
        				return opts
        			end,
        			-- opts = {
        			--   install_dir = "${treesitterGrammars}",
        			-- },
        		},
        	},
        	-- see https://www.lazyvim.org/plugins/colorscheme on how to change/install colorschemes
        	install = { colorscheme = { "dracula", "habamax" } },
        	checker = { enabled = false }, -- disable automatic update checking
        })
      '';
  };

  # maybe
  # Normal LazyVim config here, like this: https://github.com/LazyVim/starter/tree/main/lua
  # mkOutOfStoreSymlink is used instead of a regular source so the files
  # aren't copied into the Nix store. This keeps them writable, allowing
  # you to edit your Lua config and see changes immediately without rebuilding.
  # TODO: adjust your source directory accordingly
  #
  # Point ~/.config/nvim/lua directyl to the nh configured flake dir (should be the lua folder here) fallback to ./lua
  xdg.configFile."nvim/lua" = {
    source =
      if flakeDir != null && builtins.isString flakeDir then
        config.lib.file.mkOutOfStoreSymlink "${flakeDir}/home/clement/common/neovim/lua"
      else
        ./lua;
    recursive = true;
  };
}
