-- Full override
local hi = function(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

-- Partial update (preserves existing fg/bg/style, resolving links if needed)
local hi_patch = function(group, opts)
	local current = vim.api.nvim_get_hl(0, { name = group, link = false })
	vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", current, opts))
end

local function apply_dms_overrides()
	if false then
		return
	end
	local base46 = require("base46")
	local colors = require("base46.colors")

	local theme = base46.theme_tables["dms"]
	if not theme or theme.type ~= "dark" or rawget(theme, "_dms_patched") then
		return
	end

	local surface = theme.base_30.black
	local b30 = theme.base_30
	local b16 = theme.base_16

	-- Shift lightness by +2% (adjust between 2 and 6 to taste)
	local new_bg = colors.change_hex_lightness(surface, 2) or surface
	theme = base46.theme_set_bg(theme, new_bg)

	-- Keep floats aligned with the active palette
	b30.darker_black = surface

	-- Statusline 2% darker than float (separation from snackspicker)
	b30.statusline_bg = colors.change_hex_lightness(surface, -2) or surface -- b30.darker_black

	-- fix some colors
	b30.lightbg = b30.one_bg
	b30.line = b30.one_bg2
	b16.base01 = b30.black2
	b16.base02 = b30.one_bg

	-- Neutralize tinted grays using base46's built-in HSL desaturation
	for _, key in ipairs({ "grey", "grey_fg", "grey_fg2", "light_grey", "white" }) do
		b30[key] = colors.change_hex_saturation(b30[key], -100) or b30[key]
	end
	for _, key in ipairs({ "base03", "base04", "base05" }) do
		b16[key] = colors.change_hex_saturation(b16[key], -100) or b16[key]
	end
	-- Hiher contrast for colors
	-- for _, key in ipairs({ "green", "vibrant_green", "blue", "purple" }) do
	-- 	b30[key] = colors.change_hex_saturation(b30[key], 15) or b30[key]
	-- end
	-- for _, key in ipairs({ "base08", "base09", "base0A", "base0B", "base0C", "base0D", "base0E", "base0F" }) do
	-- 	b16[key] = colors.change_hex_saturation(b16[key], 15) or b16[key]
	-- end
	-- Mark via rawset to persist across config reloads without LuaLS inject-field warnings
	rawset(theme, "_dms_patched", true)

	base46.theme_tables["dms"] = theme
	base46.load("dms")
	vim.g.colors_name = "dms"

	if package.loaded["lualine"] then
		package.loaded["lualine.themes.dms"] = nil
		local lualine = require("lualine")
		lualine.setup(lualine.get_config())
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("DmsOverrides", { clear = true }),
	pattern = "dms",
	callback = apply_dms_overrides,
})

if vim.g.colors_name == "dms" then
	apply_dms_overrides()
end

return {
	{
		"duxlabs-dev/base46",
		lazy = true,
		opts = {
			integrations = {
				bufferline = false,
				tbline = false,
				statusline = false,
			},
			hl_override = {
				Directory = { fg = "blue" },
				FloatTitle = { link = "FloatBorder" },
				-- Lighten editor background dynamically (+4% from Matugen `surface`)
				-- Normal = { bg = { "black", 2 } },
				-- NormalNC = { bg = { "black", 2 } },
				-- EndOfBuffer = { bg = { "black", 2 } },

				-- Pin floats to exact Matugen `surface` instead of `darker_black` (-6%)
				-- NormalFloat = { bg = { "black", 0 } },
				-- FloatBorder = { fg = "blue", bg = { "black", 0 } },
				-- FloatTitle = { fg = "blue", bg = { "black", 0 } },
			},
		},
	},
}
