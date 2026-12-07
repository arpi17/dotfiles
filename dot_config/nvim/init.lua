require("config.options")
require("config.keymaps")
require("config.autocommands")

-- Colorscheme
vim.pack.add({ "https://github.com/folke/tokyonight.nvim" })
require("tokyonight").setup({
	transparent = true,
})
vim.cmd([[colorscheme tokyonight]])

-- Oil
vim.pack.add({
	{ src = "https://github.com/stevearc/oil.nvim" },
})

require("oil").setup()

vim.keymap.set("n", "<leader>o", "<cmd>Oil --float<CR>", { desc = "[O]il" })

-- Smart splits (seamless navigation with WezTerm panes)
vim.pack.add({
	{ src = "https://github.com/mrjones2014/smart-splits.nvim" },
})

local smart_splits = require("smart-splits")
smart_splits.setup({
	-- Allow Ctrl+hjkl to unzoom and move focus even when the WezTerm pane is zoomed
	disable_multiplexer_nav_when_zoomed = false,
})

vim.keymap.set("n", "<C-h>", smart_splits.move_cursor_left, { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-j>", smart_splits.move_cursor_down, { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", smart_splits.move_cursor_up, { desc = "Move focus to the upper window" })
vim.keymap.set("n", "<C-l>", smart_splits.move_cursor_right, { desc = "Move focus to the right window" })

-- Treesitter
vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
	{ src = "https://github.com/mks-h/treesitter-autoinstall.nvim" }, -- Autohighight and install plugin, check if still needed
})

require("treesitter-autoinstall").setup()

-- Fuzzy finder
vim.pack.add({
	{ src = "https://github.com/nvim-mini/mini.icons" }, -- Dependency
	{ src = "https://github.com/ibhagwan/fzf-lua" },
})

require("mini.icons").setup()
require("fzf-lua").setup()

vim.keymap.set("n", "<leader><Space>", "<cmd>FzfLua files<CR>", { desc = "Find Files" })
vim.keymap.set("n", "<leader>fb", "<cmd>FzfLua buffers<CR>", { desc = "Find Buffers" })
vim.keymap.set("n", "<leader>/", "<cmd>FzfLua live_grep<CR>", { desc = "Live Grep" })

-- LSP
vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim" },
	{ src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
})

require("mason").setup()
require("mason-lspconfig").setup()
require("mason-tool-installer").setup({
	ensure_installed = {
		"angularls",
		"djls",
		"lua_ls",
		"ruff",
		"stylua",
		"gopls",
		"tailwindcss",
		"oxfmt",
		"prettierd",
		"ty",
		"vtsls",
		"vue_ls",
	},
})

-- Autocomplete
vim.o.autocomplete = true
vim.o.complete = "o,.,w,b,u"
vim.o.completeopt = "fuzzy,menuone,noselect,popup"
vim.o.pumborder = "rounded"
vim.o.pumheight = 7
-- vim.o.pummaxwidth = 48

-- LSP Features
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		local lspMethods = vim.lsp.protocol.Methods

		-- Enable completion
		if client and client:supports_method(lspMethods.textDocument_completion) then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		-- Enable document highlight when cursor is over symbol
		if client and client:supports_method(lspMethods.textDocument_documentHighlight, ev.buf) then
			local highlight_augroup = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = ev.buf,
				group = highlight_augroup,
				callback = vim.lsp.buf.document_highlight,
			})

			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				buffer = ev.buf,
				group = highlight_augroup,
				callback = vim.lsp.buf.clear_references,
			})

			vim.api.nvim_create_autocmd("LspDetach", {
				group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
				callback = function(event)
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = "lsp-highlight", buffer = event.buf })
				end,
			})
		end

		-- LSP Keymaps
		-- Toggle inlay hints if supported
		vim.keymap.set("n", "grh", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }))
		end, { desc = "Toggle inlay hints" })

		-- Better Go to Definition and References
		vim.keymap.set("n", "grd", require("fzf-lua").lsp_definitions)
		vim.keymap.set("n", "grr", require("fzf-lua").lsp_references)
	end,
})

-- Diagnostics
vim.diagnostic.config({
	severity_sort = true,
	virtual_text = true,
})

-- Autoformat
vim.pack.add({
	{ src = "https://github.com/stevearc/conform.nvim" },
})

require("conform").setup({
	format_on_save = function(bufnr)
		-- Disable with a global or buffer-local variable
		if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
			return
		end
		return { timeout_ms = 500, lsp_format = "fallback" }
	end,
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
		javascript = { "oxfmt", "prettierd", stop_after_first = true },
	},
})

-- Utils
vim.pack.add({
	{ src = "https://github.com/nvim-mini/mini.surround" },
	{ src = "https://github.com/nvim-mini/mini.ai" },
	{ src = "https://github.com/nvim-mini/mini.diff" },
})

require("mini.surround").setup()
require("mini.ai").setup({ n_lines = 500 })
require("mini.diff").setup({
	view = {
		style = "sign",
		signs = {
			add = "▎",
			change = "▎",
			delete = "",
		},
	},
})

-- Enable Undotree
vim.cmd([[packadd nvim.undotree]])

-- SQL
-- Disable dbext see: https://github.com/neovim/neovim/issues/14433#issuecomment-1183682651
vim.cmd([[let g:omni_sql_default_compl_type = 'syntax']])

vim.pack.add({
	{ src = "https://github.com/tpope/vim-dadbod" },
	{ src = "https://github.com/kristijanhusak/vim-dadbod-ui" },
	{ src = "https://github.com/kristijanhusak/vim-dadbod-completion" },
})

-- Autocomplete for SQL filetypes for the ominfunc
vim.cmd([[autocmd FileType sql setlocal omnifunc=vim_dadbod_completion#omni]])
-- Use nerdfonts in the DB UI
vim.g.db_ui_use_nerd_fonts = 1

-- TODO: Check SQL LSP and formatting options
