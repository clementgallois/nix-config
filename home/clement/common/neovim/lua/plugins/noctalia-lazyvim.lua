-- Apparently how tokyonight do it
local function blend_bg(fg, bg, alpha)
	if not (fg and bg) then
		return bg or fg
	end
	local function channel(c1, c2)
		return math.floor(alpha * c1 + (1 - alpha) * c2 + 0.5)
	end
	local r = channel(math.floor(fg / 65536) % 256, math.floor(bg / 65536) % 256)
	local g = channel(math.floor(fg / 256) % 256, math.floor(bg / 256) % 256)
	local b = channel(fg % 256, bg % 256)
	return r * 65536 + g * 256 + b
end

local function apply_noctalia_overrides()
	local is_light = vim.o.background == "light"

	local syntax = is_light
			and {
				red = "#f52a65", -- red: variables, errors, deleted
				orange = "#b15c00", -- orange: numbers, booleans, constants
				yellow = "#8c6c3e", -- yellow: types, classes, modified
				green = "#587539", -- green: strings, added
				cyan = "#007197", -- cyan: builtins, regex, escapes
				blue = "#2e7de9", -- blue: functions, methods, directories
				magenta = "#9854f1", -- magenta: keywords
				alt_accent = "#c64343", -- alt accent: deprecated, embedded
			}
		or {
			red = "#f7768e", -- red: variables, errors, deleted
			orange = "#ff9e64", -- orange: numbers, booleans, constants
			yellow = "#e0af68", -- yellow: types, classes, modified
			green = "#9ece6a", -- green: strings, added
			cyan = "#7dcfff", -- cyan: builtins, regex, escapes
			blue = "#7aa2f7", -- blue: functions, methods, directories
			magenta = "#bb9af7", -- magenta: keywords
			alt_accent = "#db4b4b", -- alt accent: deprecated, embedded
		}

	local hi = function(group, opts)
		vim.api.nvim_set_hl(0, group, opts)
	end

	-- toplevel overrides
	-- apply cyan to DiagnosticHint
	hi("DiagnosticHint", { fg = vim.g.terminal_color_14 })
	-- hi("Added", { fg = vim.g.terminal_color_10 })

	-- 1. Git colors (Snacks Explorer, Gitsigns, diffs, and Lazygit)

	vim.g.terminal_color_1 = syntax.red
	vim.g.terminal_color_2 = syntax.green
	vim.g.terminal_color_3 = syntax.orange

	hi("Added", { fg = syntax.green })
	hi("Changed", { fg = syntax.yellow })
	hi("Removed", { fg = syntax.red })
	hi("GitSignsAdd", { fg = syntax.green })
	hi("GitSignsChange", { fg = syntax.yellow })
	hi("GitSignsDelete", { fg = syntax.red })
	hi("SnacksPickerGitStatusAdded", { fg = syntax.green })
	hi("SnacksPickerGitStatusStaged", { fg = syntax.green })
	hi("SnacksPickerGitStatusModified", { fg = syntax.yellow })
	hi("SnacksPickerGitStatusRenamed", { fg = syntax.yellow })
	hi("SnacksPickerGitStatusDeleted", { fg = syntax.red })

	-- 2. Remap Noctalia Material You surfaces (darker picker than editor, flat "Explorer h" title)
	local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
	local surface = normal.bg
	local surface_low = vim.api.nvim_get_hl(0, { name = "TabLineFill", link = false }).bg
	local surface_mid = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false }).bg
	local surface_high = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg
	local accent = vim.api.nvim_get_hl(0, { name = "Directory", link = false }).fg or normal.fg
	local border = vim.api.nvim_get_hl(0, { name = "LineNr", link = false }).fg or normal.fg
	local muted = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg or border

	local picker_bg = is_light and surface_mid or surface

	if not is_light and surface_low then
		-- Lift editor one step above surface so the picker stays darker
		hi("Normal", { fg = normal.fg, bg = surface_low })
		hi("NormalNC", { fg = normal.fg, bg = surface_low })
		hi("WinBar", { fg = normal.fg, bg = surface_low, bold = true })
		hi("WinBarNC", { fg = muted, bg = surface_low })
		hi("WinSeparator", { fg = border, bg = surface_low })
		if surface_high then
			hi("CursorLine", { bg = surface_high })
			hi("CursorLineNr", { fg = accent, bg = surface_high, bold = true })
		end
	elseif is_light and surface_high then
		hi("SnacksPickerCursorLine", { bg = surface_high })
		hi("SnacksPickerListCursorLine", { bg = surface_high })
	end

	-- Keep the LazyVim dashboard background aligned with the editor (Normal)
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
		hi(group, { fg = normal.fg, bg = picker_bg })
	end

	for _, group in ipairs({
		"SnacksPickerBorder",
		"SnacksPickerBoxBorder",
		"SnacksPickerListBorder",
	}) do
		hi(group, { fg = border, bg = picker_bg })
	end

	for _, group in ipairs({
		"SnacksPickerTitle",
		"SnacksPickerBoxTitle",
		"SnacksPickerListTitle",
		"SnacksPickerInputTitle",
		"SnacksPickerInputBorder",
	}) do
		hi(group, { fg = accent, bg = picker_bg, bold = true })
	end

	-- better Snack badge info (little h next to "explorer")
	local info_fg = vim.api.nvim_get_hl(0, { name = "DiagnosticInfo", link = false }).fg or accent
	hi("SnacksProfilerBadgeInfo", { fg = info_fg, bg = blend_bg(info_fg, picker_bg, 0.12) })

	-- more subtle highlight for when cursor hover keywords
	local outline_variant = vim.api.nvim_get_hl(0, { name = "Whitespace", link = false }).fg
	local ref_bg = blend_bg(outline_variant, surface_high, 0.4)
	for _, group in ipairs({
		"LspReferenceText",
		"LspReferenceRead",
		"LspReferenceWrite",
	}) do
		hi(group, { bg = ref_bg })
	end

	-- Sync which-key popup background with the background
	hi("WhichKeyNormal", { fg = normal.fg, bg = surface_low })
	hi("WhichKeyFloat", { fg = normal.fg, bg = surface_low })
	hi("WhichKeyBorder", { fg = border, bg = surface_low })
	hi("WhichKeyTitle", { fg = accent, bg = surface_low, bold = true })
	hi("WhichKeyGroup", { link = "Directory" })
	--
	hi("WhichKeyIconRed", { fg = vim.g.terminal_color_1 })
	hi("WhichKeyIconGreen", { fg = vim.g.terminal_color_2 })
	hi("WhichKeyIconYellow", { fg = vim.g.terminal_color_3 })
	hi("WhichKeyIconOrange", { fg = vim.g.terminal_color_3 })
	hi("WhichKeyIconBlue", { fg = vim.g.terminal_color_4 })
	hi("WhichKeyIconAzure", { fg = vim.g.terminal_color_12 or vim.g.terminal_color_4 })
	hi("WhichKeyIconPurple", { fg = vim.g.terminal_color_5 })
	hi("WhichKeyIconCyan", { fg = vim.g.terminal_color_6 })
	hi("WhichKeyIconGrey", { fg = muted })
	hi("WhichKeyValue", { fg = muted })
	-- Subtle theme-tinted Visual selection (replaces bright primary_container)
	local editor_bg = (not is_light and surface_low) or surface
	local visual_bg = blend_bg(accent, editor_bg, is_light and 0.18 or 0.22)
	hi("Visual", { bg = visual_bg })
	hi("VisualNOS", { bg = visual_bg })

	-- 3. Fixed TokyoNight syntax overrides
	-- local syntax = is_light
	-- 		and { keyword = "#9854f1", func = "#2e7de9", str = "#587539", num = "#b15c00", type = "#8c6c3e" }
	-- 	or { keyword = "#bb9af7", func = "#7aa2f7", str = "#9ece6a", num = "#ff9e64", type = "#e0af68" }
	hi("@keyword", { fg = syntax.magenta })
	hi("@function", { fg = syntax.blue })
	hi("@function.call", { fg = syntax.blue })
	hi("@function.method", { fg = syntax.blue })
	hi("@string", { fg = syntax.green })
	hi("@number", { fg = syntax.orange })
	hi("@boolean", { fg = syntax.orange })
	hi("@type", { fg = syntax.yellow })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("NoctaliaOverrides", { clear = true }),
	pattern = "noctalia",
	callback = apply_noctalia_overrides,
})

if vim.g.colors_name == "noctalia" then
	apply_noctalia_overrides()
end

return {
	{
		"LazyVim/LazyVim",
		opts = {
			-- colorscheme = "noctalia",
			colorscheme = "noctalia_custom_matugen_theme",
		},
	},
}
