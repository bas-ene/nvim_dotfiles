vim.pack.add({
	{ src = "https://github.com/rafamadriz/friendly-snippets" },
	{ src = "https://github.com/chomosuke/typst-preview.nvim" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/jay-babu/mason-nvim-dap.nvim" },
	{ src = 'https://github.com/neovim/nvim-lspconfig' },
	{ src = "https://github.com/mfussenegger/nvim-dap" },
	{ src = "https://github.com/rcarriga/nvim-dap-ui" },
	{ src = "https://github.com/nvim-neotest/nvim-nio" },
	{ src = "https://github.com/theHamsta/nvim-dap-virtual-text" },
	{ src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' },
	{ src = "https://github.com/mfussenegger/nvim-jdtls" },
	{ src = "https://github.com/lukas-reineke/indent-blankline.nvim" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
})

GlobalConfig.now(function()
	vim.pack.add({ "https://github.com/miikanissi/modus-themes.nvim" })
	vim.cmd("colorscheme modus")
end)

require('nvim-treesitter').setup({
	ensure_installed = { 'go', 'c', 'cpp', 'java', 'lua', 'typst', 'python' },
	highlight = {
		enable = true, -- Required for IBL scope detection
	},
})

-- 1. Automatically wake up and attach native Tree-sitter to every file you open
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		-- pcall silently ignores filetypes that don't have a parser installed yet
		pcall(vim.treesitter.start, args.buf)
	end,
})

local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- Auto-open the DAP UI when debugging starts, and close it when finished
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

require("nvim-dap-virtual-text").setup()

require("mason").setup()
require("mason-nvim-dap").setup({
	ensure_installed = { 'codelldb', 'python', 'javadbg', 'javatest' },
	automatic_installation = true,
	handlers = {
		-- Default handler: Auto-configures DAP adapters & configurations for ANY installed Mason debugger!
		function(config)
			require("mason-nvim-dap").default_setup(config)
		end,
	},
})


local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

-- 2. Use '*' to apply these capabilities globally as a default to ALL servers
vim.lsp.config('*', {
	capabilities = capabilities,
})

vim.lsp.enable("clangd")
vim.lsp.enable("tinymist")
vim.lsp.enable("gopls")
vim.lsp.enable("basedpyright")
vim.lsp.enable("lua_ls")

require("ibl").setup()
