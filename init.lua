--
-- Structure heavily inspired by https://github.com/nvim-mini/MiniMax, thanks @echasnovski for the inspiration and the mini ecosystem
vim.loader.enable()

_G.GlobalConfig = {}

vim.pack.add({ 'https://github.com/nvim-mini/mini.nvim' })

local misc = require('mini.misc')

GlobalConfig.now = function(f) misc.safely('now', f) end
GlobalConfig.later = function(f) misc.safely('later', f) end
GlobalConfig.now_if_args = vim.fn.argc(-1) > 0 and GlobalConfig.now or GlobalConfig.later

vim.filetype.add({
	extension = {
		typst = "typst",
	}
})
