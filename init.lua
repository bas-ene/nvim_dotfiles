vim.g.mapleader = " "
vim.g.maplocalleader = ","

vim.loader.enable()

-- Packages
vim.pack.add({
	{src = "https://github.com/maxmx03/solarized.nvim", name = "solarized"},
	{src = "https://github.com/nvim-mini/mini.nvim", version = "main"},
	{src = "https://github.com/rafamadriz/friendly-snippets"},
	{src = "https://github.com/chomosuke/typst-preview.nvim"},
	{src = "https://github.com/mason-org/mason.nvim"},
	{src = "https://github.com/jay-babu/mason-nvim-dap.nvim"},
	{src = 'https://github.com/neovim/nvim-lspconfig'},
	{src = "https://github.com/mfussenegger/nvim-dap"},
	{src = "https://github.com/rcarriga/nvim-dap-ui"},
	{src = "https://github.com/nvim-neotest/nvim-nio"},
	{src = "https://github.com/theHamsta/nvim-dap-virtual-text"},
	{src='https://github.com/MeanderingProgrammer/render-markdown.nvim'},
	{ src = "https://github.com/mfussenegger/nvim-jdtls" },
    { src = "https://github.com/lukas-reineke/indent-blankline.nvim" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
})

vim.cmd("colorscheme solarized")

require('nvim-treesitter').setup({
    ensure_installed = { 'go', 'c', 'cpp', 'java', 'lua', 'typst', 'python' },
    highlight = {
        enable = true, -- Required for IBL scope detection
    },
})

require("mini.icons").setup()

local gen_loader = require('mini.snippets').gen_loader
require("mini.snippets").setup({
  snippets = {
    -- Load custom file with global snippets first (adjust for Windows)
    gen_loader.from_file("~/.config/nvim/snippets/global.json"),

    -- Load snippets based on current language by reading files from
	-- "snippets/" subdirectories from 'runtimepath' directories.
    gen_loader.from_lang(),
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

require("mini.completion").setup({
})

require("mini.pairs").setup()

require("mini.ai").setup()
require("mini.surround").setup()


local dap = require("dap")
local dapui = require("dapui")

local function build_and_debug_file()
    local file = vim.fn.expand('%:p')      -- absolute path to current file
    local out = vim.fn.expand('%:p:r')     -- path without extension
    local ft = vim.bo.filetype

    -- ensure we are in a supported file
    if ft ~= 'c' and ft ~= 'cpp' then
        vim.notify("cannot auto-compile: not a C or C++ file", vim.log.levels.ERROR)
        return dap.ABORT
    end

    local compiler = (ft == 'cpp') and 'g++' or 'gcc'
    vim.notify("⚙️ Compiling " .. vim.fn.expand('%:t') .. "...", vim.log.levels.INFO)

    -- Run the compile command with debug symbols (-g)
	local result = vim.system({ compiler, "-g", file, "-o", out }, { text = true }):wait()
    
	if result.code ~= 0 then
        -- result.stderr usually holds compilation errors, fallback to stdout
        local err_msg = result.stderr ~= "" and result.stderr or result.stdout
        vim.notify("❌ Compilation failed!\n\n" .. err_msg, vim.log.levels.ERROR)
        return dap.ABORT
    end
    
    -- If successful, return the path to the newly compiled executable
    vim.notify("✅ Compilation successful!", vim.log.levels.INFO)
    return out
end

-- 2. Inject this logic into C and C++ configurations
local auto_compile_config = {
    name = "Auto-Compile & Debug (Current File)",
    type = "codelldb", -- Hooks into the Mason-installed codelldb
    request = "launch",
    program = build_and_debug_file,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    terminal = "integrated",
}

-- Apply to both C and C++ filetypes
dap.configurations.c = { auto_compile_config }
dap.configurations.cpp = { auto_compile_config }

dapui.setup()

-- Auto-open the DAP UI when debugging starts, and close it when finished
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

require("nvim-dap-virtual-text").setup()

require("mason").setup()
require("mason-nvim-dap").setup({    
	ensure_installed = {'codelldb', 'python', 'javadbg', 'javatest'},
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

vim.filetype.add({
	extension = {
		typst = "typst",
	}
})

vim.lsp.enable("tinymist")

vim.lsp.enable("gopls")

vim.lsp.enable("basedpyright")

require("mini.pick").setup()

require('mini.files').setup()

vim.keymap.set('n', '<leader>e', function()
    if not MiniFiles.close() then MiniFiles.open() end
end, { desc = "Toggle file explorer" })

require("mini.extra").setup()
require("mini.git").setup()
require("mini.diff").setup()

require("mini.statusline").setup({
content = {
        active = function()
			local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
            local git           = MiniStatusline.section_git({ trunc_width = 40 })
            local diagnostics   = MiniStatusline.section_diagnostics({ trunc_width = 75 })
            local filename      = MiniStatusline.section_filename({ trunc_width = 140 })

            local ft = vim.bo.filetype
			if ft ~= '' then
                local icon, _ = require('mini.icons').get('filetype', ft)
                ft = string.format('%s', icon)
            end

            local location = '%l:%c'

            return MiniStatusline.combine_groups({
                { hl = mode_hl,                  strings = { mode } },
                { hl = 'MiniStatuslineDevinfo',  strings = { git } },
                '%<', -- Mark where to truncate long filenames if the window shrinks
                { hl = 'MiniStatuslineFilename', strings = { filename } },
                '%=', -- THE SPRING: Pushes everything below this line to the right edge
                { hl = 'MiniStatuslineDevinfo',  strings = { diagnostics } },
                { hl = 'MiniStatuslineFileinfo', strings = { ft } },
                { hl = mode_hl,                  strings = { location } },
			})
			end
	},
	use_icons=true,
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


require('render-markdown').setup({
    completions = { lsp = { enabled = true } },
})

-- 1. Automatically wake up and attach native Tree-sitter to every file you open
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        -- pcall silently ignores filetypes that don't have a parser installed yet
        pcall(vim.treesitter.start, args.buf)
    end,
})

require("ibl").setup()

--Neovim settings
--Yank to and paste from global clipboard
vim.o.clipboard = "unnamedplus"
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
        vim.keymap.set({'n', 'v'}, '<leader>ca', vim.lsp.buf.code_action, { buffer = args.buf, desc = "Code actions" })
        vim.keymap.set('n', '<leader>f', function() vim.lsp.buf.format({ async = true }) end, { buffer = args.buf, desc = "Format buffer" })
    end,
})
-- Remember folds when entering/leaving a buffer
vim.api.nvim_create_autocmd({"BufWinLeave"}, {
    pattern = "?*",
    callback = function(ev)
        -- Only save views for normal file buffers
        if vim.bo[ev.buf].buftype == "" then
            vim.cmd([[silent! mkview]])
        end
    end,
})

vim.api.nvim_create_autocmd({"BufWinEnter"}, {
    pattern = "?*",
    callback = function(ev)
        if vim.bo[ev.buf].buftype == "" then
            vim.cmd([[silent! loadview]])
        end
    end,
})

-- DAP Keybindings
vim.keymap.set('n', '<F5>', function() require('dap').continue() end, { desc = "Debug: Start/Continue" })
vim.keymap.set('n', '<F10>', function() require('dap').step_over() end, { desc = "Debug: Step Over" })
vim.keymap.set('n', '<F11>', function() require('dap').step_into() end, { desc = "Debug: Step Into" })
vim.keymap.set('n', '<F12>', function() require('dap').step_out() end, { desc = "Debug: Step Out" })
vim.keymap.set('n', '<leader>b', function() require('dap').toggle_breakpoint() end, { desc = "Debug: Toggle Breakpoint" })
vim.keymap.set('n', '<leader>B', function() require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, { desc = "Debug: Set Conditional Breakpoint" })
