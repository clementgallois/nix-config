local is_light = "{{ mode }}" == "light"

-- Fixed syntax palette (TokyoNight Night / Day) paired with dynamic Noctalia surfaces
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
		base08 = "#f7768e", -- red: variables, errors, deleted
		base09 = "#ff9e64", -- orange: numbers, booleans, constants
		base0A = "#e0af68", -- yellow: types, classes, modified
		base0B = "#9ece6a", -- green: strings, added
		base0C = "#7dcfff", -- cyan: builtins, regex, escapes
		base0D = "#7aa2f7", -- blue: functions, methods, directories
		base0E = "#bb9af7", -- magenta: keywords
		base0F = "#db4b4b", -- alt accent: deprecated, embedded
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

vim.o.background = is_light and "light" or "dark"
require("base16-colorscheme").setup({
	-- Neutral surfaces and text (Material You)
	-- base00 = "{{colors.surface.default.hex}}",
	-- base01 = "{{colors.surface_container.default.hex}}",
	-- base02 = "{{colors.surface_container_high.default.hex}}",
	-- base03 = "{{colors.outline.default.hex}}",
	-- base04 = "{{colors.on_surface_variant.default.hex}}",
	-- base05 = "{{colors.on_surface.default.hex}}",
	-- base06 = "{{colors.on_surface.default.hex}}",
	-- base07 = "{{colors.on_background.default.hex}}",
	base00 = editor_bg, -- editor and LazyVim dashboard background
	base01 = c.surface_mid,
	base02 = c.surface_high,
	base03 = c.outline,
	base04 = c.fg_muted,
	base05 = c.fg,
	base06 = c.fg,
	base07 = "{{colors.on_background.default.hex}}",
	-- Hardcoded syntax and semantic accents
	base08 = syntax.base08,
	base09 = syntax.base09,
	base0A = syntax.base0A,
	base0B = syntax.base0B,
	base0C = syntax.base0C,
	base0D = syntax.base0D,
	base0E = syntax.base0E,
	base0F = syntax.base0F,
	-- Syntax, Git, and terminal accents (Standard ANSI palette)
	-- base08 = "{{colors.terminal_normal_red.default.hex}}", -- red: errors, deleted, variables
	-- base09 = "{{colors.terminal_bright_red.default.hex}}", -- orange/coral: numbers, booleans, constants
	-- base0A = "{{colors.terminal_normal_yellow.default.hex}}", -- yellow: types, classes, modified
	-- base0B = "{{colors.terminal_normal_green.default.hex}}", -- green: strings, added
	-- base0C = "{{colors.terminal_normal_cyan.default.hex}}", -- cyan: builtins, regex, escapes
	-- base0D = "{{colors.terminal_normal_blue.default.hex}}", -- blue: functions, methods, directories
	-- base0E = "{{colors.terminal_normal_magenta.default.hex}}", -- magenta: keywords
	-- base0F = "{{colors.terminal_bright_yellow.default.hex}}", -- alt accent: deprecated, embedded tags
})

local hi = function(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

-- Keep dashboard aligned with the editor, and darken the Explorer/Picker surface
hi("SnacksDashboardNormal", { link = "Normal" })

for _, group in ipairs({
	"SnacksNormal",
	"SnacksNormalNC",
	"SnacksPicker",
	"SnacksPickerNormal",
	"SnacksPickerBox",
	"SnacksPickerList",
	"SnacksPickerInput",
}) do
	hi(group, { fg = c.fg, bg = picker_bg })
end

--
for _, group in ipairs({
	"SnacksPickerBorder",
	"SnacksPickerBoxBorder",
	"SnacksPickerListBorder",
	"SnacksPickerTree",
}) do
	hi(group, { fg = c.outline, bg = picker_bg })
end
hi("SnacksPickerInputBorder", { fg = c.primary, bg = picker_bg })

for _, group in ipairs({
	"SnacksPickerTitle",
	"SnacksPickerBoxTitle",
	"SnacksPickerListTitle",
	"SnacksPickerInputTitle",
}) do
	hi(group, { fg = c.primary, bg = picker_bg, bold = true })
end
-- Vertical separator between Explorer and editor (replaces the purple bar)
hi("WinSeparator", { fg = c.outline, bg = editor_bg })
hi("SnacksWinSeparator", { fg = c.outline, bg = editor_bg })
hi("VertSplit", { fg = c.outline, bg = editor_bg })

-- Base tabline groups (override base16-nvim's lighter base01 defaults)
hi("TabLineFill", { fg = c.fg_muted, bg = picker_bg })
hi("TabLine", { fg = c.fg_muted, bg = picker_bg })
hi("TabLineSel", { fg = c.fg, bg = editor_bg, bold = true })

local warn = syntax.base0A -- use syntax.base0A for a lighter orange syntax.base09 for brighter (default is 0A)
hi("DiagnosticWarn", { fg = warn })
hi("DiagnosticSignWarn", { fg = warn })
hi("DiagnosticVirtualTextWarn", { fg = warn })
hi("DiagnosticFloatingWarn", { fg = warn })
hi("DiagnosticUnderlineWarn", { sp = warn, undercurl = true })
hi("WarningMsg", { fg = warn })
-- snackpicker (file explorer) sync files status color to be same as lazygit (green)
hi("Added", { fg = syntax.base0B })
hi("SnacksPickerGitStatusStaged", { fg = syntax.base0B })
-- hi("Added", { fg = syntax.green })
-- hi("Changed", { fg = syntax.yellow })
-- hi("Removed", { fg = syntax.red })
-- hi("GitSignsAdd", { fg = syntax.green })
-- hi("GitSignsChange", { fg = syntax.yellow })
-- hi("GitSignsDelete", { fg = syntax.red })
-- hi("SnacksPickerGitStatusAdded", { fg = syntax.green })
-- hi("SnacksPickerGitStatusStaged", { fg = syntax.green })
-- hi("SnacksPickerGitStatusModified", { fg = syntax.yellow })
-- hi("SnacksPickerGitStatusRenamed", { fg = syntax.yellow })
-- hi("SnacksPickerGitStatusDeleted", { fg = syntax.red })

-- telescope.nvim
hi("TelescopeNormal", { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface.default.hex}}" })
hi("TelescopeBorder", { fg = "{{colors.outline.default.hex}}", bg = "{{colors.surface.default.hex}}" })
hi("TelescopePromptNormal", {
	fg = "{{colors.on_surface.default.hex}}",
	bg = "{{colors.surface.default.hex}}",
})
hi("TelescopePromptBorder", {
	fg = "{{colors.outline.default.hex}}",
	bg = "{{colors.surface.default.hex}}",
})
hi("TelescopePromptPrefix", {
	fg = "{{colors.primary.default.hex}}",
	bg = "{{colors.surface.default.hex}}",
})
hi(
	"TelescopePromptCounter",
	{ fg = "{{colors.on_surface_variant.default.hex}}", bg = "{{colors.surface.default.hex}}" }
)
hi("TelescopePromptTitle", {
	fg = "{{colors.surface.default.hex}}",
	bg = "{{colors.primary.default.hex}}",
})
hi("TelescopePreviewTitle", {
	fg = "{{colors.surface.default.hex}}",
	bg = "{{colors.secondary.default.hex}}",
})
hi("TelescopeResultsTitle", {
	fg = "{{colors.surface.default.hex}}",
	bg = "{{colors.tertiary.default.hex}}",
})
hi(
	"TelescopeSelection",
	{ fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface_container_high.default.hex}}" }
)
hi(
	"TelescopeSelectionCaret",
	{ fg = "{{colors.primary.default.hex}}", bg = "{{colors.surface_container_high.default.hex}}" }
)
hi("TelescopeMatching", { fg = "{{colors.primary.default.hex}}", bold = true })

-- mini.pick
hi("MiniPickNormal", { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface.default.hex}}" })
hi("MiniPickBorder", { fg = "{{colors.outline.default.hex}}", bg = "{{colors.surface.default.hex}}" })
hi("MiniPickPrompt", { fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface.default.hex}}" })
hi("MiniPickPromptPrefix", {
	fg = "{{colors.primary.default.hex}}",
	bg = "{{colors.surface.default.hex}}",
})
hi("MiniPickBorderText", { fg = "{{colors.surface.default.hex}}", bg = "{{colors.primary.default.hex}}" })
hi(
	"MiniPickMatchCurrent",
	{ fg = "{{colors.on_surface.default.hex}}", bg = "{{colors.surface_container_high.default.hex}}" }
)
hi(
	"MiniPickPromptCaret",
	{ fg = "{{colors.primary.default.hex}}", bg = "{{colors.surface_container_high.default.hex}}" }
)
hi("MiniPickMatchRanges", { fg = "{{colors.primary.default.hex}}", bold = true })

-- Clear existing BufferLine* groups so bufferline.nvim regenerates them on ColorScheme
for name, _ in pairs(vim.api.nvim_get_hl(0, {})) do
	if
		vim.startswith(name, "BufferLine")
		or vim.startswith(name, "TroubleStatusLine")
		or vim.startswith(name, "GitSigns")
	then
		vim.api.nvim_set_hl(0, name, {})
	end
end

local colors_name = "noctalia_custom_matugen_theme" -- must match colors/<name>.lua
vim.g.colors_name = colors_name

vim.schedule(function()
	if vim.g.colors_name ~= colors_name then
		return
	end
	hi("BufferLineFill", { fg = c.fg_muted, bg = picker_bg })
	hi("BufferLineOffsetSeparator", { fg = c.outline, bg = picker_bg })
	pcall(vim.cmd.redrawtabline)
end)
-- Register a signal handler for SIGUSR1 (matugen updates)
-- if _G.__matugen_signal then
-- 	_G.__matugen_signal:stop()
-- 	_G.__matugen_signal:close()
-- end
--
-- local signal = vim.uv.new_signal()
-- _G.__matugen_signal = signal
-- signal:start(
-- 	"sigusr1",
-- 	vim.schedule_wrap(function()
-- 		if vim.g.colors_name == colors_name then
-- 			pcall(vim.cmd.colorscheme, colors_name)
-- 		end
-- 	end)
-- )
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
