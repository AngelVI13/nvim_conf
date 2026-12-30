vim.g.clipboard = "xsel"
vim.opt.clipboard = "unnamedplus"

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local obsidian_vault = "/mnt/c/Users/angel.iliev/Documents/Obsidian/Everything"
local in_kitty = vim.env.KITTY_WINDOW_ID ~= nil
local excalidraw = require("excalidraw")

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    {
      "folke/snacks.nvim",
      lazy = false,
      priority = 1000,
      config = function(_, opts)
        require("snacks").setup(opts)
        if in_kitty then
          -- A new note can trigger FileType without first triggering BufReadPre.
          Snacks.image.setup()
        end
      end,
      opts = {
        image = {
          enabled = in_kitty,
          resolve = function(path, src)
            local api = require("obsidian.api")
            if api.path_is_note(path) then
              local file = vim.fs.joinpath(obsidian_vault, src)
              if vim.fn.filereadable(file) == 1 then
                return file
              end
              local attachment = api.resolve_attachment_path(src, path)
              if vim.fn.filereadable(attachment) == 1 then
                return attachment
              end
            end
          end,
        },
      },
    },
	{ "blazkowolf/gruber-darker.nvim" },
	{ 'nvim-treesitter/nvim-treesitter', lazy = false, build = ':TSUpdate'},
	{ 'nvim-lua/plenary.nvim' },
	{ 'BurntSushi/ripgrep' },
	{ 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
	{ 
		"nvim-telescope/telescope.nvim",
		dependencies = {
			{ 
				"nvim-telescope/telescope-live-grep-args.nvim" ,
				-- This will not install any breaking changes.
				-- For major updates, this must be adjusted manually.
				version = "^1.0.0",
			},
		},
		config = function()
			local telescope = require("telescope")

			-- first setup telescope
			telescope.setup({
				defaults = {
					buffer_previewer_maker = function(path, buf, opts)
						if excalidraw.is_drawing(path) then
							return excalidraw.preview(path, buf)
						end
						if in_kitty and Snacks.image.supports_file(path) then
							return Snacks.image.buf.attach(buf, { src = vim.fn.fnamemodify(path, ":p") })
						end
						return require("telescope.previewers").buffer_previewer_maker(path, buf, opts)
					end,
				},
			})

			-- then load the extension
			telescope.load_extension("live_grep_args")
			telescope.load_extension("fzf")
		end
	},
    	{ "nvim-telescope/telescope.nvim" },
	{ 'ThePrimeagen/harpoon' },
	{ "folke/todo-comments.nvim" },
	-- HyKiwi: tracked phrases (local plugin)
	{ dir = "~/src/hykiwi.nvim", opts = {} },
	{ 'neovim/nvim-lspconfig' },
	{ 'hrsh7th/nvim-cmp',
		-- lazy = true,
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			'hrsh7th/cmp-path',
			'L3MON4D3/LuaSnip',
            'saadparwaiz1/cmp_luasnip',
		},
	},
	{ "nvim-telescope/telescope.nvim" },
	{ 'joerdav/templ.vim', lazy = true },
	{
		"dstein64/vim-startuptime",
		-- lazy-load on a command
		cmd = "StartupTime",
		-- init is called during startup. Configuration for vim plugins typically should be set in an init function
		init = function()
			vim.g.startuptime_tries = 10
		end,
	},
    { "jannis-baum/vivify.vim" },
    {
        "mason-org/mason.nvim",
        opts = {}
    },
    {
      -- Icon provider for which-key; also mocks nvim-web-devicons for plugins like telescope.
      --
      -- Kitty under WSLg needs the Nerd Font installed in Linux; Windows Terminal
      -- uses the Windows font installation below.
      -- Setup on a new machine:
      --   1. Download "IosevkaTerm" from https://www.nerdfonts.com/font-downloads
      --      (or the IosevkaTerm.zip asset of the latest release at
      --      https://github.com/ryanoasis/nerd-fonts/releases).
      --   2. Unzip it and install the "IosevkaTermNerdFontMono-*.ttf" files on Windows
      --      (select them -> right-click -> Install). The "Mono" variant keeps icons one
      --      cell wide so they don't overlap text.
      --   3. Windows Terminal -> Settings -> Ubuntu profile -> Appearance -> Font face:
      --      "IosevkaTerm Nerd Font Mono" (or set "font": { "face": ... } in settings.json).
      --   4. Restart Windows Terminal. `:checkhealth which-key` should report mini.icons OK.
      "nvim-mini/mini.icons",
      lazy = true,
      opts = {},
      init = function()
        package.preload["nvim-web-devicons"] = function()
          require("mini.icons").mock_nvim_web_devicons()
          return package.loaded["nvim-web-devicons"]
        end
      end,
    },
    {
      "folke/which-key.nvim",
      event = "VeryLazy",
      opts = {
      },
      keys = {
        {
          "<leader>?",
          function()
            require("which-key").show({ global = false })
          end,
          desc = "Buffer Local Keymaps (which-key)",
        },
      },
    },
    {
      "numEricL/table.vim",
      opts = {
        disable_mappings = true,
        options = { multiline = false, auto_split_cell = false },
      },
      config = function(_, opts)
        require("table_vim").setup(opts)
        require("markdown_tables")
      end,
    },
    {
      "MeanderingProgrammer/render-markdown.nvim",
      ft = "markdown",
      dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
      opts = function()
        return require("markdown_render")
      end,
    },
    {
      "obsidian-nvim/obsidian.nvim",
      version = "*", -- use latest release, remove to use latest commit
      config = function(_, opts)
        local obsidian = require("obsidian")
        obsidian.setup(opts)
        if vim.fn.has("wsl") == 1 then
          excalidraw.setup(obsidian_vault)
          obsidian.register_command("paste_img", {
            nargs = "?",
            note_action = true,
            func = require("wsl_paste_img"),
          })
        end
      end,
      ---@module 'obsidian'
      ---@type obsidian.config
      opts = {
        legacy_commands = false, -- this will be removed in 4.0.0
        ui = { enable = false },
        callbacks = {
          enter_note = function()
            if vim.fn.has("wsl") == 1 then
              vim.keymap.set("n", "<CR>", require("wsl_obsidian_enter"), {
                buffer = true, expr = true, desc = "Open web link or run Obsidian smart action",
              })
            end
          end,
        },
        attachments = { folder = "5 Attachments" },
        picker = {
          name = "telescope.nvim",
        },
        workspaces = {
          {
            name = "Everything",
            path = obsidian_vault,
          },
        },
      },
    }
  },
  -- Configure any other settings here. See the documentation for more details.
  -- automatically check for plugin updates
  -- checker = { enabled = true },
})

require('nvim-treesitter').setup {
  -- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
  install_dir = vim.fn.stdpath('data') .. '/site',
  highlight = { enable = true }
}

vim.opt.background = "dark"
-- vim.cmd("colorscheme gruber")

-- LSP
-- Set up nvim-cmp.
local cmp = require'cmp'
local compare = cmp.config.compare

-- Auto-import completions (e.g. ty's "String (import narwhals)") carry the import
-- statement as additionalTextEdits. cmp's exact-match boost would otherwise rank them
-- above e.g. a local "StringValue" while typing "String". Names that are already in
-- scope and start with the typed text (case-insensitive) are ranked first; everything
-- else falls back to cmp's normal ranking.
local function in_scope_prefix(entry)
    local edits = entry.completion_item.additionalTextEdits
    if edits ~= nil and #edits > 0 then
        return false
    end
    local col = vim.api.nvim_win_get_cursor(0)[2]
    local typed = vim.api.nvim_get_current_line():sub(entry.offset, col):lower()
    return entry:get_filter_text():lower():sub(1, #typed) == typed
end

local function prefer_in_scope(entry1, entry2)
    local first1, first2 = in_scope_prefix(entry1), in_scope_prefix(entry2)
    if first1 ~= first2 then
        return first1
    end
end

cmp.setup({
    snippet = {
        expand = function(args)
            require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
            -- require('snippy').expand_snippet(args.body) -- For `snippy` users.
            -- vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
        end,
    },
    window = {
        completion = cmp.config.window.bordered({
            border = "rounded",
            winhighlight = "Normal:Pmenu,FloatBorder:Normal,CursorLine:PmenuSel,Search:None",
        }),
        documentation = cmp.config.window.bordered({
            border = "rounded",
            winhighlight = "Normal:NormalFloat,FloatBorder:Normal,CursorLine:Visual,Search:None",
        }),
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-b>'] = cmp.mapping.scroll_docs(-4),
        ['<C-f>'] = cmp.mapping.scroll_docs(4),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<C-e>'] = cmp.mapping.abort(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
    }),
    sorting = {
        -- nvim-cmp's default comparators, with prefer_in_scope inserted before `exact`.
        comparators = {
            compare.offset,
            prefer_in_scope,
            compare.exact,
            compare.score,
            compare.recently_used,
            compare.locality,
            compare.kind,
            compare.sort_text,
            compare.length,
            compare.order,
        },
    },
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'luasnip' }, -- For luasnip users.
        -- { name = 'ultisnips' }, -- For ultisnips users.
        -- { name = 'snippy' }, -- For snippy users.
    }, {
        { name = 'buffer' },
    })
})

-- Set configuration for specific filetype.
cmp.setup.filetype('gitcommit', {
    sources = cmp.config.sources({
        { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it.
    }, {
        { name = 'buffer' },
    })
})


-- Set up lspconfig.
local capabilities = require('cmp_nvim_lsp').default_capabilities()

-- Mappings.
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
local opts = { noremap=true, silent=true }
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
vim.keymap.set('n', '<leader>E', "<cmd>Telescope diagnostics<cr>", opts)
vim.keymap.set('n', '<leader>[', vim.diagnostic.goto_prev, opts)
vim.keymap.set('n', '<leader>]', vim.diagnostic.goto_next, opts)
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts)
vim.keymap.set('n', '<leader>t', "<cmd>TodoTelescope<cr>", opts)
vim.keymap.set('n', '<leader>T', "<cmd>tabe +term<cr>", opts)

-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local on_attach = function(client, bufnr)
  -- Enable completion triggered by <c-x><c-o>
  vim.api.nvim_buf_set_option(bufnr, 'omnifunc', 'v:lua.vim.lsp.omnifunc')

  -- Mappings.
  -- See `:help vim.lsp.*` for documentation on any of the below functions
  local bufopts = { noremap=true, silent=true, buffer=bufnr }
  vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
  vim.keymap.set('n', 'gd', vim.lsp.buf.definition, bufopts)
  vim.keymap.set('n', 'gt', vim.lsp.buf.type_definition, bufopts)
  vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
  vim.keymap.set('n', 'gr', vim.lsp.buf.references, bufopts)
  vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
  vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, bufopts)
  vim.keymap.set('i', '<C-k>', vim.lsp.buf.signature_help, bufopts)
  vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, bufopts)
  vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, bufopts)
  vim.keymap.set('n', '<leader>wl', function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, bufopts)
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, bufopts)
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, bufopts)
  vim.keymap.set('n', '<leader>F', function() vim.lsp.buf.format { async = true } end, bufopts)
end

local ruff_formatting = function(client, bufnr)
    local bufopts = { noremap=true, silent=true, buffer=bufnr }
    vim.keymap.set('n', '<leader>f', function() 
        vim.lsp.buf.format { async = false, bufnr = bufnr } 

        -- Ruff proved import organization via the linter rather than the formatter.
        -- Call the corresponding code action here to get auto sort on save behavior analogous to e.g. clang-format.
        -- See https://github.com/astral-sh/ruff/issues/8926 for reference
        if client.name == "ruff" then
            vim.lsp.buf.code_action({
              context = { only = { "source.organizeImports" } },
              apply = true,
              buffer = bufnr,
            })
        end
    end, bufopts)
end

local py_on_attach = function(client, bufnr)
    on_attach(client, bufnr)
    ruff_formatting(client, bufnr)
    -- this fixes issues with gq on python files
    vim.bo[bufnr].formatexpr = nil
end

local lsp_flags = {
  -- This is the default in Nvim 0.7+
  debounce_text_changes = 150,
}

local ahk2_configs = {
  autostart = true,
  cmd = {
    "node",
    vim.fn.expand("$HOME/Documents/vscode-autohotkey2-lsp/server/dist/server.js"),
    "--stdio"
  },
  filetypes = { "ahk", "autohotkey", "ah2" },
  init_options = {
    locale = "en-us",
    InterpreterPath = "/mnt/c/Program Files/AutoHotkey/v2/AutoHotkey.exe",
    -- Same as initializationOptions for Sublime Text4, convert json literal to lua dictionary literal
  },
  single_file_support = true,
  flags = lsp_flags,
  capabilities = capabilities,
  on_attach = on_attach,
}


local function python_lsp(tool)
    local executables = {}
    return {
        root_dir = function(bufnr, on_dir)
            local pyenv_root = vim.env.PYENV_ROOT or (vim.env.HOME .. "/.pyenv")
            local version = vim.fn.system({ pyenv_root .. "/bin/pyenv", "latest", "-k", "3.12" })
            if vim.v.shell_error ~= 0 then
                vim.notify("Python LSP: unable to find an installed pyenv Python 3.12: " .. version, vim.log.levels.ERROR)
                return
            end
            local python_root = pyenv_root .. "/versions/" .. vim.trim(version)
            local result = vim.system({
                python_root .. "/bin/python",
                vim.fn.stdpath("config") .. "/python_lsp.py",
                vim.api.nvim_buf_get_name(bufnr),
                tool,
                python_root,
            }, { text = true }):wait()
            if result.code ~= 0 then
                vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR)
                return
            end
            local resolved = vim.json.decode(result.stdout)
            executables[resolved.root] = resolved.executable
            on_dir(resolved.root)
        end,
        cmd = function(dispatchers, config)
            return vim.lsp.rpc.start({ executables[config.root_dir], "server" }, dispatchers, {
                cwd = config.cmd_cwd,
                env = config.cmd_env,
                detached = config.detached,
            })
        end,
    }
end

vim.lsp.config('ty', vim.tbl_extend('force', python_lsp('ty'), {
    on_attach = on_attach,
    flags = lsp_flags,
    capabilities = capabilities,
    offset_encoding = "utf-8",
}))
vim.lsp.enable('ty')

vim.lsp.config('ruff', vim.tbl_extend('force', python_lsp('ruff'), {
    on_attach = py_on_attach,
    flags = lsp_flags,
    capabilities = capabilities,
    offset_encoding = "utf-8",
}))

vim.lsp.enable('ruff')

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup('lsp_attach_disable_ruff_hover', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client == nil then
      return
    end
    if client.name == 'ruff' then
      -- Disable hover in favor of Pyright
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = 'LSP: Disable hover capability from Ruff',
})

vim.lsp.config('ocamllsp', {
    on_attach = custom_on_attach,
    flags = lsp_flags,
    capabilities = capabilities,
    settings = {
        codelens = { enable = true },
        inlayHints = { enable = true },
        syntaxDocumentation = { enable = true },
        duneDiagnostics = { enable = true },
        extendedHover = { enable = true },
        merlinJumpCodeActions = { enable = true },
    },
})
vim.lsp.enable('ocamllsp')

vim.lsp.config("gopls", {
	cmd = { "gopls" },
	settings = {
		gopls = {
			analyses = {
				nilness = true,
				unusedparams = true,
				unusedwrite = true,
				useany = true,
                shadow = true,
                unusedvariable = true,
			},
			experimentalPostfixCompletions = true,
			gofumpt = true,  -- requires gofumpt installed
			staticcheck = true,
		},
	},
	on_attach = on_attach,
    flags = lsp_flags,
    capabilities = capabilities,
})
vim.lsp.enable('gopls')

-- TODO: make a mechanism to switch this on and off
vim.api.nvim_create_autocmd('BufWritePre', {
    pattern = { '*.go' },
    callback = function()
        vim.lsp.buf.format({async = false})
    end,
    group = vim.api.nvim_create_augroup('GoFormatting', {}),
})

vim.api.nvim_create_autocmd('BufWritePre', {
    pattern = { '*.ml' },
    callback = function()
        vim.lsp.buf.format({async = false})
    end,
    group = vim.api.nvim_create_augroup('OcamlFormatting', {}),
})

vim.api.nvim_create_autocmd('BufWritePost', {
    pattern = { '*.go' },
    callback = function()
        vim.fn.execute("!golines -m 90 -w " .. vim.fn.expand("%"))
        vim.fn.execute(":e")
    end,
    group = vim.api.nvim_create_augroup('GoLinesFormatting', {}),
})

vim.api.nvim_create_autocmd('BufWritePost', {
    pattern = { '*.html', '*.css', '*.js' },
    callback = function()
        local filename = vim.fn.expand("%:t")  -- just the tail name
        if filename:match("%.eml%.html$") then
            return  -- skip Prettier for .eml.html files
        end
        vim.fn.execute("!prettier -w " .. vim.fn.expand("%"))
        vim.fn.execute(":e")
    end,
    group = vim.api.nvim_create_augroup('WebFormatting', {}),
})

-- additional filetypes
-- vim.filetype.add({
--  extension = {
--   templ = "templ",
--  },
-- })
-- require('lspconfig').templ.setup{}

local opts = { noremap=true, silent=true }
vim.keymap.set("n", "<Leader>H", "<Cmd>lua require'harpoon.mark'.add_file()<CR>", opts)
vim.keymap.set("n", "<Leader>h", "<Cmd>lua require'harpoon.ui'.toggle_quick_menu()<CR>", opts)
vim.keymap.set("n", "<Leader>1", "<Cmd>lua require'harpoon.ui'.nav_file(1)<CR>", opts)
vim.keymap.set("n", "<Leader>2", "<Cmd>lua require'harpoon.ui'.nav_file(2)<CR>", opts)
vim.keymap.set("n", "<Leader>3", "<Cmd>lua require'harpoon.ui'.nav_file(3)<CR>", opts)
vim.keymap.set("n", "<Leader>4", "<Cmd>lua require'harpoon.ui'.nav_file(4)<CR>", opts)
vim.keymap.set("n", "<Leader>5", "<Cmd>lua require'harpoon.ui'.nav_file(5)<CR>", opts)
vim.keymap.set("n", "<Leader>}", "<Cmd>lua require'harpoon.ui'.nav_next()<CR>", opts)
vim.keymap.set("n", "<Leader>{", "<Cmd>lua require'harpoon.ui'.nav_prev()<CR>", opts)

require('harpoon').setup()

require('todo-comments').setup({
  keywords = {
    FIX = { icon = "F ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
    TODO = { icon = "T ", color = "info" },
    HACK = { icon = "H ", color = "warning" },
    WARN = { icon = "W ", color = "warning", alt = { "WARNING", "XXX" } },
    PERF = { icon = "P ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
    NOTE = { icon = "N ", color = "hint", alt = { "INFO" } },
    TEST = { icon = "? ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
  }
})

vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle)

vim.diagnostic.config({
  -- virtual_lines = {},
  virtual_text = {}
})


vim.api.nvim_create_user_command('CenterWindow',
  function()
      vim.cmd("60 vsplit")
      vim.cmd("wincmd w")
  end,
  { nargs = 0 }
)

vim.api.nvim_create_user_command('OpenHarpoon1',
  function()
      require('harpoon.ui').nav_file(1)
  end,
  { nargs = 0 }
)

-- -----------------------------------
local function bind(op, outer_opts)
    outer_opts = outer_opts or {noremap = true}
    return function(lhs, rhs, opts)
        opts = vim.tbl_extend("force",
            outer_opts,
            opts or {}
        )
        vim.keymap.set(op, lhs, rhs, opts)
    end
end

nmap = bind("n", {noremap=false})
nnoremap = bind("n")
vnoremap = bind("v")
xnoremap = bind("x")
inoremap = bind("i")
tnoremap = bind("t")

nnoremap("<leader>D", "<cmd>Ex<CR>")

-- Adjust movement keys to always center the screen
nnoremap("<C-]>", "<C-]>zz")
nnoremap("<C-O>", "<C-O>zz")
nnoremap("<C-I>", "<C-I>zz")
nnoremap("<C-h>", "<cmd>tabp<cr>")
nnoremap("<C-l>", "<cmd>tabn<cr>")

inoremap("jk", "<C-[>")

-- Obisdian config 
vim.keymap.set("n", "<Leader>df", "<Cmd>Obsidian quick_switch<CR>")
vim.keymap.set("n", "<Leader>dg", "<Cmd>Obsidian search<CR>")
vim.keymap.set("n", "<Leader>dp", "<Cmd>Obsidian paste_img<CR>")

-- FZF config
-- Using Lua functions
nnoremap("<leader>ff", "<cmd>lua require('telescope.builtin').find_files()<cr>")
nnoremap("<leader>fg", "<cmd>lua require('telescope').extensions.live_grep_args.live_grep_args()<cr>")
nnoremap("<leader>fb", "<cmd>lua require('telescope.builtin').buffers()<cr>")
nnoremap("<leader>fh", "<cmd>lua require('telescope.builtin').help_tags()<cr>")

nnoremap("<leader>Q", "<cmd>e ~/.config/nvim<cr>")

nnoremap("<leader>z", "<cmd>:60 vsplit .<cr><C-w>l")
nnoremap("<leader>Z", "<cmd>:40 vsplit .<cr><C-w>l")

nnoremap("<leader>o", "<cmd>:copen 5<cr>")
nnoremap("<leader>e]", "<cmd>:cnext<cr>")
nnoremap("<leader>e[", "<cmd>:cprev<cr>")
tnoremap("jk", "<C-\\><C-n>")

-- this remap makes is so that i can paste the same thing multiple times but 
-- it makes pasting extra slow
-- xnoremap("p", "\"_dP")

-- ---------------------------------------

vim.opt.guicursor = ""

vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.completeopt = {"menu", "menuone", "noselect"}

vim.opt.colorcolumn={"90", "120"}
vim.opt.updatetime=250

vim.opt.grepprg = "rg -nH"
vim.opt.spelllang = 'en_us'
vim.opt.spell = true

vim.o.winborder = "rounded"
vim.o.pumborder = "rounded"

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.cmd("colorscheme gruber-darker")
  end,
})

vim.opt.runtimepath:append(',/home/angel/.opam/default/share/ocp-indent/vim')
