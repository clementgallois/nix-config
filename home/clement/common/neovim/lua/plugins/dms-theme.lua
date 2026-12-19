-- Full override
local hi = function(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

-- Partial update (preserves existing fg/bg/style, resolving links if needed)
local hi_patch = function(group, opts)
	local current = vim.api.nvim_get_hl(0, { name = group, link = false })
	vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", current, opts))
end

local last_patched_theme

local function apply_dms_overrides()
	if false then
		return
	end
	local base46 = require("base46")
	local colors = require("base46.colors")

	local theme = base46.theme_tables["dms"]
	if not theme or theme.type ~= "dark" or theme._bg_patched then
		return
	end

	local surface = theme.base_30.black
	-- Shift lightness by +4% (adjust between 2 and 6 to taste)
	local new_bg = colors.change_hex_lightness(surface, 4)
	if not new_bg then
		return
	end
	theme = base46.theme_set_bg(theme, new_bg)
	-- Keep floats on the original Matugen surface instead of darkening further
	theme.base_30.darker_black = surface
	theme._bg_patched = true

	base46.theme_tables["dms"] = theme
	base46.load("dms")
	vim.g.colors_name = "dms"
	-- local c = {
	-- 	surface = "#15130c",
	-- 	surface_low = "#1d1c13",
	-- 	surface_mid = "#212017",
	-- 	surface_high = "#2c2a21",
	-- 	outline = "#959181",
	-- 	fg = "#e7e2d5",
	-- 	fg_muted = "#ccc6b5",
	-- 	primary = "#d5c871",
	-- }
	-- local picker_bg = c.surface
	-- local edito_bg = c.surface_low
	-- hi_patch("Normal", { bg = edito_bg })
	-- hi_patch("NormalFloat", { bg = picker_bg })
	-- hi_patch("FloatBorder", { fg = c.primary, bg = picker_bg })
	-- hi_patch("FloatTitle", { fg = c.primary, bg = picker_bg })
	-- -- Transparent gutter (blends with editor_bg in buffers and picker_bg in floats)
	-- for _, group in ipairs({ "LineNr", "CursorLineNr", "SignColumn", "FoldColumn" }) do
	-- 	hi_patch(group, { bg = "NONE" })
	-- end
	--
	-- Terminal Background opacity
	-- for _, group in ipairs({ "Normal", "NormalNC", "EndOfBuffer" }) do
	-- 	hi_patch(group, { bg = "NONE" })
	-- end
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
			},
			hl_override = {
				-- Use base_30 palette keys so overrides adapt to dark/light mode
				-- Normal = { bg = "black" },
				-- NormalFloat = { bg = "darker_black" },
				-- FloatBorder = { fg = "blue", bg = "black" },
				-- LineNr = { bg = "NONE" },
				-- CursorLineNr = { bg = "NONE" },
				-- SignColumn = { bg = "NONE" },
				-- FoldColumn = { bg = "NONE" },
			},
		},
	},
}
