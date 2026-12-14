local M = {}

function M.setup()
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

	vim.o.background = is_light and "light" or "dark"
	require("base16-colorscheme").setup({
		-- Neutral surfaces and text (Material You)
		base00 = "{{colors.surface.default.hex}}",
		base01 = "{{colors.surface_container.default.hex}}",
		base02 = "{{colors.surface_container_high.default.hex}}",
		base03 = "{{colors.outline.default.hex}}",
		base04 = "{{colors.on_surface_variant.default.hex}}",
		base05 = "{{colors.on_surface.default.hex}}",
		base06 = "{{colors.on_surface.default.hex}}",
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

	local warn = syntax.base0A -- use syntax.base0A for a lighter orange syntax.base09 for brighter (default is 0A)
	hi("DiagnosticWarn", { fg = warn })
	hi("DiagnosticSignWarn", { fg = warn })
	hi("DiagnosticVirtualTextWarn", { fg = warn })
	hi("DiagnosticFloatingWarn", { fg = warn })
	hi("DiagnosticUnderlineWarn", { sp = warn, undercurl = true })
	hi("WarningMsg", { fg = warn })
	-- snackpicker (file explorer) sync files status color to be same as lazygit
	hi("Added", { fg = syntax.base0B })
	hi("SnacksPickerGitStatusStaged", { fg = syntax.base0B })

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
		if vim.startswith(name, "BufferLine") then
			vim.api.nvim_set_hl(0, name, {})
		end
	end

	vim.g.colors_name = "noctalia_custom_matugen_theme"
	vim.api.nvim_exec_autocmds("ColorScheme", { pattern = vim.g.colors_name, modeline = false })

	-- Fallback if bufferline's ColorScheme autocmd did not rebuild highlights
	if package.loaded["bufferline"] and next(vim.api.nvim_get_hl(0, { name = "BufferLineFill" })) == nil then
		local ok_cfg, bl_cfg = pcall(require, "bufferline.config")
		local ok_hl, bl_hl = pcall(require, "bufferline.highlights")
		if ok_cfg and ok_hl and bl_cfg.update_highlights and bl_hl.set_all then
			if bl_hl.reset_icon_hl_cache then
				pcall(bl_hl.reset_icon_hl_cache)
			end
			pcall(bl_hl.set_all, bl_cfg.update_highlights())
		end
	end

	pcall(vim.cmd.redrawtabline)
	-- vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
	-- pcall(vim.cmd.redrawtabline)
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
	_G.__matugen_signal:stop()
	_G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
	"sigusr1",
	vim.schedule_wrap(function()
		package.loaded["noctalia_custom_matugen_theme"] = nil
		require("noctalia_custom_matugen_theme").setup()
	end)
)

return M
