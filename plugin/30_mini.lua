GlobalConfig.now(function()
	require('mini.icons').setup()
	-- Mock 'nvim-tree/nvim-web-devicons' for plugins without 'mini.icons' support.
	GlobalConfig.later(MiniIcons.mock_nvim_web_devicons)

	-- Add LSP kind icons. Useful for 'mini.completion'.
	GlobalConfig.later(MiniIcons.tweak_lsp_kind)
end)

GlobalConfig.later(function()
	local ai = require('mini.ai')
	ai.setup({
		custom_textobjects = {
			F = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),
		},

		-- 'mini.ai' by default mostly mimics built-in search behavior: first try
		-- to find textobject covering cursor, then try to find to the right.
		-- Although this works in most cases, some are confusing. It is more robust to
		-- always try to search only covering textobject and explicitly ask to search
		-- for next (`an`/`in`) or last (`al`/`il`).
		-- Try this. If you don't like it - delete next line and this comment.
		search_method = 'cover',
	})
end
)

GlobalConfig.later(function()
	require("mini.surround").setup()
end)

GlobalConfig.later(function()
	local snippets = require('mini.snippets')
	require("mini.snippets").setup({
		snippets = {
			-- Load snippets based on current language by reading files from
			-- "snippets/" subdirectories from 'runtimepath' directories.
			snippets.gen_loader.from_lang(),
		},
		mappings = {
			-- Use Tab and Shift-Tab to jump between snippet placeholders.
			-- These mappings ONLY activate when a snippet session is active!
			jump_next = '<Tab>',
			jump_prev = '<S-Tab>',
			stop      = '<C-c>',
		},
	})
	MiniSnippets.start_lsp_server()
end)

require("mini.completion").setup()

GlobalConfig.later(function()
	require('mini.pairs').setup({ modes = { command = true } })
end)

require('mini.files').setup()

GlobalConfig.later(function()
	require('mini.pick').setup()
end)


vim.keymap.set('n', '<leader>e', function()
	if not MiniFiles.close() then MiniFiles.open() end
end, { desc = "Toggle file explorer" })

GlobalConfig.later(function()
	require('mini.extra').setup()
end)

GlobalConfig.later(function()
	require('mini.git').setup()
end)

GlobalConfig.later(function()
	require('mini.diff').setup()
end)

require("mini.statusline").setup({
	content = {
		active = function()
			local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
			local git           = MiniStatusline.section_git({ trunc_width = 40 })
			local diagnostics   = MiniStatusline.section_diagnostics({ trunc_width = 75 })
			local filename      = MiniStatusline.section_filename({ trunc_width = 140 })

			local ft            = vim.bo.filetype
			if ft ~= '' then
				local icon, _ = require('mini.icons').get('filetype', ft)
				ft = string.format('%s', icon)
			end

			local location = '%l:%c'

			return MiniStatusline.combine_groups({
				{ hl = mode_hl,                 strings = { mode } },
				{ hl = 'MiniStatuslineDevinfo', strings = { git } },
				'%<', -- Mark where to truncate long filenames if the window shrinks
				{ hl = 'MiniStatuslineFilename', strings = { filename } },
				'%=', -- THE SPRING: Pushes everything below this line to the right edge
				{ hl = 'MiniStatuslineDevinfo',  strings = { diagnostics } },
				{ hl = 'MiniStatuslineFileinfo', strings = { ft } },
				{ hl = mode_hl,                  strings = { location } },
			})
		end
	},
	use_icons = true,
})
local miniclue = require('mini.clue')
miniclue.setup({
	triggers = {
		-- Leader triggers
		{ mode = 'n', keys = '<leader>' },
		{ mode = 'x', keys = '<leader>' },

		-- `[` and `]` keys
		{ mode = 'n', keys = '[' },
		{ mode = 'n', keys = ']' },

		-- Built-in completion
		{ mode = 'i', keys = '<C-x>' },

		-- `g` key
		{ mode = 'n', keys = 'g' },
		{ mode = 'x', keys = 'g' },

		-- Marks
		{ mode = 'n', keys = "'" },
		{ mode = 'x', keys = "'" },
		{ mode = 'n', keys = '`' },
		{ mode = 'x', keys = '`' },

		-- Registers
		{ mode = 'n', keys = '"' },
		{ mode = 'x', keys = '"' },
		{ mode = 'i', keys = '<C-r>' },
		{ mode = 'c', keys = '<C-r>' },

		-- Window commands
		{ mode = 'n', keys = '<C-w>' },

		-- `z` key
		{ mode = 'n', keys = 'z' },
		{ mode = 'x', keys = 'z' },

		{ mode = 'n', keys = '<F5>' },
		{ mode = 'n', keys = '<F10>' },
		{ mode = 'n', keys = '<F11>' },
		{ mode = 'n', keys = '<F12>' },
	},

	clues = {
		-- Enhance this by adding descriptions for <Leader> mapping groups
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),
		{ mode = 'n', keys = '<leader>b', desc = '+Debug (Breakpoint)' },
	},
	window = {
		delay = 100
	}
})
