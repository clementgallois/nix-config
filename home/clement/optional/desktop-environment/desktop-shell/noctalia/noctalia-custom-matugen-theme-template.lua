-- Other possible palettes
--
-- local tokyonight = {
-- 	base08 = "#f7768e", -- red: variables, errors, deleted
-- 	base09 = "#ff9e64", -- orange: numbers, booleans, constants
-- 	base0A = "#e0af68", -- yellow: types, classes, modified
-- 	base0B = "#9ece6a", -- green: strings, added
-- 	base0C = "#7dcfff", -- cyan: builtins, regex, escapes
-- 	base0D = "#7aa2f7", -- blue: functions, methods, directories
-- 	base0E = "#bb9af7", -- magenta: keywords
-- 	base0F = "#db4b4b", -- alt accent: deprecated, embedded
-- }
-- local terminal_palette = {
-- 	base08 = "{{colors.terminal_normal_red.default.hex}}", -- red: errors, deleted, variables
-- 	base09 = "{{colors.terminal_bright_red.default.hex}}", -- orange/coral: numbers, booleans, constants
-- 	base0A = "{{colors.terminal_normal_yellow.default.hex}}", -- yellow: types, classes, modified
-- 	base0B = "{{colors.terminal_normal_green.default.hex}}", -- green: strings, added
-- 	base0C = "{{colors.terminal_normal_cyan.default.hex}}", -- cyan: builtins, regex, escapes
-- 	base0D = "{{colors.terminal_normal_blue.default.hex}}", -- blue: functions, methods, directories
-- 	base0E = "{{colors.terminal_normal_magenta.default.hex}}", -- magenta: keywords
-- 	base0F = "{{colors.terminal_bright_yellow.default.hex}}", -- alt accent: deprecated, embedded tags
-- }
-- NOTE: Noctalia generated terminal palette (even standard) is not always great (green/yellow similar)

local is_light = "{{ mode }}" == "light"

-- Fixed syntax palette  paired with dynamic Noctalia surfaces
local syntax = is_light
		and {
			base08 = "#f52a65", -- red: variables, errors, deleted
			base09 = "#b15c00", -- orange: numbers, booleans, constants
			base0A = "#8c6c3e", -- yellow: types, classes, modified
			base0B = "#587539", -- green: strings, added
			base0C = "#007197", -- cyan: builtins, regex, escapes
			base0D = "#2e7de9", -- blue: functions, methods, directories
			base0E = "#9854f1", -- magenta: keywords
			base0F = "#c64343", -- alt accent: deprecated, embedded
		}
	or {
		base08 = "#ee6d85", -- red: variables, errors, deleted
		base09 = "#f6955b", -- orange: numbers, booleans, constants
		base0A = "#d7a65f", -- yellow: types, classes, modified
		base0B = "#95c561", -- green: strings, added
		base0C = "#38a89d", -- cyan: builtins, regex, escapes
		base0D = "#7199ee", -- blue: functions, methods, directories
		base0E = "#a485dd", -- magenta: keywords
		base0F = "#773440", -- alt accent: deprecated, embedded
	}

local c = {
	surface = "{{colors.surface.default.hex}}",
	surface_low = "{{colors.surface_container_low.default.hex}}",
	surface_mid = "{{colors.surface_container.default.hex}}",
	surface_high = "{{colors.surface_container_high.default.hex}}",
	outline = "{{colors.outline.default.hex}}",
	fg = "{{colors.on_surface.default.hex}}",
	fg_muted = "{{colors.on_surface_variant.default.hex}}",
	primary = "{{colors.primary.default.hex}}",
}

local editor_bg = is_light and c.surface or c.surface_low
local picker_bg = is_light and c.surface_mid or c.surface

-- Reset all highlight groups from any previous colorscheme before applying Base16
vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
	vim.cmd("syntax reset")
end
vim.o.background = is_light and "light" or "dark"

require("base16-colorscheme").setup({
	base00 = editor_bg, -- editor and LazyVim dashboard background
	base01 = picker_bg,
	base02 = c.surface_high,
	base03 = c.outline,
	base04 = c.fg_muted,
	base05 = c.fg,
	base06 = c.fg,
	base07 = "{{colors.on_background.default.hex}}",
	-- Hardcoded syntax and semantic accents
	-- Syntax, Git, and terminal accents (Standard ANSI palette)
	base08 = syntax.base08,
	base09 = syntax.base09,
	base0A = syntax.base0A,
	base0B = syntax.base0B,
	base0C = syntax.base0C,
	base0D = syntax.base0D,
	base0E = syntax.base0E,
	base0F = syntax.base0F,
})

local hi = function(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

-- Partial update (preserves existing fg/bg/style, resolving links if needed)
local hi_patch = function(group, opts)
	local current = vim.api.nvim_get_hl(0, { name = group, link = false })
	vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", current, opts))
end

-- Floating windows (Which-Key, Noice, Lazy, Mason, LSP hover, blink.cmp)
-- (Neovim falls back to Normal.bg if border/title bg is NONE)
hi_patch("NormalFloat", { bg = picker_bg })
hi_patch("FloatBorder", { fg = c.primary, bg = picker_bg })
hi_patch("FloatTitle", { fg = c.primary, bg = picker_bg })

-- Transparent gutter (blends with editor_bg in buffers and picker_bg in floats)
for _, group in ipairs({ "LineNr", "CursorLineNr", "SignColumn", "FoldColumn" }) do
	hi_patch(group, { bg = "NONE" })
end

-- Vertical separator between Explorer and editors (more discreet bar)
hi_patch("WinSeparator", { fg = c.outline, bg = "NONE" })

-- Warning colors
-- base16 use purple by default
-- use syntax.base0A for a lighter orange, syntax.base09 for brighter
local warn = syntax.base09
hi("DiagnosticWarn", { fg = warn }) -- default to magenta/purple
hi("DiagnosticUnderlineWarn", { sp = warn, undercurl = true })
hi("WarningMsg", { fg = warn })

--
-- Git status overrides
--
-- for snack explorer, gutter etc...
local git = {
	added = syntax.base0B, -- green: new / added files
	staged = syntax.base0B, -- green: staged changes
	modified = syntax.base09, -- bright orange: unstaged modifications
	deleted = syntax.base08, -- red: deleted / merge conflicts
	change_delete = syntax.base0E, -- magenta (or use syntax.base08 / syntax.base09)
}
-- Core Neovim groups
hi("Added", { fg = git.added })
hi("Changed", { fg = git.modified })
hi("Removed", { fg = git.deleted })
-- Git gutter (herited by gitsigns)
hi("GitGutterAdd", { fg = git.added })
hi("GitGutterChange", { fg = git.modified })
hi("GitGutterDelete", { fg = git.deleted })
hi("GitGutterChangeDelete", { fg = git.change_delete })
-- Snacks Explorer / Picker Git status
hi("SnacksPickerGitStatusStaged", { fg = git.staged }) --linked to DiagnosticHint (teal/cyan, set to green)

-- Subtle container background for inline LSP virtual text
local diag_bg = c.surface_high
hi("DiagnosticVirtualTextError", { fg = syntax.base08, bg = diag_bg })
hi("DiagnosticVirtualTextWarn", { fg = warn, bg = diag_bg })
hi("DiagnosticVirtualTextInfo", { fg = syntax.base0D, bg = diag_bg })
hi("DiagnosticVirtualTextHint", { fg = syntax.base0C, bg = diag_bg })

-- 3. Fixed TokyoNight syntax overrides
-- local syntax_highlight = is_light
-- 		and { keyword = "#9854f1", func = "#2e7de9", str = "#587539", num = "#b15c00", type = "#8c6c3e" }
-- 	or { keyword = "#bb9af7", func = "#7aa2f7", str = "#9ece6a", num = "#ff9e64", type = "#e0af68" }
-- hi("@keyword", { fg = syntax_highlight.keyword })
-- hi("@function", { fg = syntax_highlight.func })
-- hi("@function.call", { fg = syntax_highlight.func })
-- hi("@function.method", { fg = syntax_highlight.func })
-- hi("@string", { fg = syntax_highlight.str })
-- hi("@number", { fg = syntax_highlight.num })
-- hi("@boolean", { fg = syntax_highlight.num })
-- hi("@type", { fg = syntax_highlight.type })

local colors_name = "noctalia_custom_matugen_theme" -- must match colors/<name>.lua
vim.g.colors_name = colors_name

---------------------------------------------------------------------------
-- SIGUSR1 handler. Noctalia sends this signal after rewriting the file so
-- running Neovim sessions pick up new colours without restarting. The
-- handler reloads the colorscheme (firing ColorScheme so lualine and
-- bufferline refresh) only while noctalia is still the active scheme. A
-- previous handler is closed first to avoid stacking across reloads.
---------------------------------------------------------------------------
if _G.__noctalia_custom_matugen_signal then
	pcall(function()
		_G.__noctalia_custom_matugen_signal:stop()
	end)
	pcall(function()
		_G.__noctalia_custom_matugen_signal:close()
	end)
	_G.__noctalia_custom_matugen_signal = nil
end

local uv = vim.uv or vim.loop
local sig = uv and uv.new_signal()
if sig then
	_G.__noctalia_custom_matugen_signal = sig
	sig:start(
		"sigusr1",
		vim.schedule_wrap(function()
			if vim.g.colors_name == colors_name then
				pcall(vim.cmd.colorscheme, colors_name)
			end
		end)
	)
end
