-- Full override
local hi = function(group, opts)
	vim.api.nvim_set_hl(0, group, opts)
end

-- Partial update (preserves existing fg/bg/style, resolving links if needed)
local hi_patch = function(group, opts)
	local current = vim.api.nvim_get_hl(0, { name = group, link = false })
	vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", current, opts))
end

local function apply_noctalia_overrides()
	-- Terminal Background opacity
	-- for _, group in ipairs({ "Normal", "NormalNC", "EndOfBuffer" }) do
	-- 	hi_patch(group, { bg = "NONE" })
	-- end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("NoctaliaOverrides", { clear = true }),
	pattern = "noctalia_custom_matugen_theme",
	callback = apply_noctalia_overrides,
})

if vim.g.colors_name == "noctalia" then
	apply_noctalia_overrides()
end

return {
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "noctalia_custom_matugen_theme",
		},
	},
	{
		"RRethy/base16-nvim",
		lazy = false,
		priority = 1000,
	},
}
