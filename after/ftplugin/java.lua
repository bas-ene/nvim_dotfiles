local jdtls = require('jdtls')
local mason_registry = require('mason-registry')

-- 1. Grab the debugger plugin safely
local debug_path = mason_registry.get_package('java-debug-adapter'):get_install_path()
local debug_jar = vim.fn.glob(debug_path .. "/extension/server/com.microsoft.java.debug.plugin-*.jar")

local bundles = {}
if debug_jar ~= "" then
    table.insert(bundles, debug_jar)
end

-- 2. Define Root & Workspace Directories (CRITICAL for project isolation)
local root_markers = { '.git', 'mvnw', 'gradlew', 'pom.xml', 'build.gradle' }
local root_dir = require('jdtls.setup').find_root(root_markers) or vim.fn.expand('%:p:h')

-- Create a unique workspace directory for every project
local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ':p:h:t')
local workspace_dir = vim.fn.stdpath('data') .. '/site/java/workspace-root/' .. project_name

-- Find Mason's JDTLS installation path
local jdtls_path = mason_registry.get_package('jdtls'):get_install_path()

-- 3. Construct the proper command
local cmd = {
    'java',
    '-Declipse.application=org.eclipse.jdt.ls.core.id1',
    '-Dosgi.bundles.defaultStartLevel=4',
    '-Declipse.product=org.eclipse.jdt.ls.core.product',
    '-Dlog.protocol=true',
    '-Dlog.level=ALL',
    '-Xmx1g',
    '--add-modules=ALL-SYSTEM',
    '--add-opens', 'java.base/java.util=ALL-UNNAMED',
    '--add-opens', 'java.base/java.lang=ALL-UNNAMED',
    '-jar', vim.fn.glob(jdtls_path .. '/plugins/org.eclipse.equinox.launcher_*.jar'),
    '-configuration', jdtls_path .. '/config_linux', -- Change to /config_mac or /config_win if needed
    '-data', workspace_dir
}

-- 4. Start JDTLS
jdtls.start_or_attach({
    cmd = cmd,
    root_dir = root_dir,
    init_options = { bundles = bundles },
    
    on_attach = function(_, bufnr)
        -- Helper to create buffer-local keymaps
        local function opts(desc)
            return { silent = true, buffer = bufnr, desc = desc }
        end

        -- Initialize debugging
        jdtls.setup_dap({ hotcodereplace = 'auto' })
        require('jdtls.dap').setup_dap_main_class_configs()

        -- Java specific keymaps (now safely isolated to Java files)
        vim.keymap.set('n', '<leader>jo', jdtls.organize_imports, opts("Organize Imports"))       
        vim.keymap.set('n', '<leader>jv', jdtls.extract_variable, opts("Extract Variable"))
        vim.keymap.set('v', '<leader>jv', [[<Esc><Cmd>lua require('jdtls').extract_variable(true)<CR>]], opts("Extract Variable"))
        vim.keymap.set('n', '<leader>jc', jdtls.extract_constant, opts("Extract Constant"))
        vim.keymap.set('v', '<leader>jc', [[<Esc><Cmd>lua require('jdtls').extract_constant(true)<CR>]], opts("Extract Constant"))
        vim.keymap.set('v', '<leader>jm', [[<Esc><Cmd>lua require('jdtls').extract_method(true)<CR>]], opts("Extract Method"))
    end,
})
