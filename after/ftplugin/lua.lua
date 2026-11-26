vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			-- Disables the missing global warning when editing config files (should looking into adding proper support such as lazydev.nvim)
			diagnostics = {
				globals = { "vim" },
			},
		},
	},
})
