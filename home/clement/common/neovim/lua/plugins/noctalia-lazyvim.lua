local function apply_noctalia_overrides() end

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
