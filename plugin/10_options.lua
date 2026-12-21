--Neovim settings
vim.g.mapleader = " "
vim.g.maplocalleader = ","

--Yank to and paste from global clipboard
vim.o.clipboard = "unnamedplus"

vim.o.shada = "'100,<50,s10,:1000,/100,@100,h" -- Limit ShaDa file (slightly faster startup)

--Set tab to 4 spaces and don't use spaces instead of tab
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false

--Spellchecking
vim.opt.spelllang = "it,en_us"
vim.opt.spell = true

--Keep indentation on broken lines
vim.opt.breakindent = true

--Save undo history
vim.opt.undofile = true

--Case-insensitive search
vim.opt.ignorecase = true
vim.opt.smartcase = true

--Limit shown suggestions
vim.opt.pumheight = 10;

--Better completion experience
vim.opt.completeopt = "fuzzy,menuone,noselect"

--Enable relative number line and sign column
vim.wo.number = true
vim.opt.relativenumber = true
vim.wo.signcolumn = "yes"

--Disable highlight on search
vim.opt.hlsearch = false

--Mouse mode
vim.opt.mouse = "a"
vim.diagnostic.config({ virtual_text = true })

-- Things that should be moved to someplace else, like plugin/...
-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(args)
		local opts = { buffer = args.buf, silent = true }
		vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { buffer = args.buf, desc = "Rename symbol" })
		vim.keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, { buffer = args.buf, desc = "Code actions" })
		vim.keymap.set('n', '<leader>f', function() vim.lsp.buf.format({ async = true }) end,
			{ buffer = args.buf, desc = "Format buffer" })
	end,
})
-- Remember folds when entering/leaving a buffer
vim.api.nvim_create_autocmd({ "BufWinLeave" }, {
	pattern = "?*",
	callback = function(ev)
		-- Only save views for normal file buffers
		if vim.bo[ev.buf].buftype == "" then
			vim.cmd([[silent! mkview]])
		end
	end,
})

vim.api.nvim_create_autocmd({ "BufWinEnter" }, {
	pattern = "?*",
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "" then
			vim.cmd([[silent! loadview]])
		end
	end,
})
