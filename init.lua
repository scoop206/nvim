vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim" },
	{ src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "master" },
	{ src = "https://github.com/b0o/schemastore.nvim" },
	{ src = "https://github.com/junegunn/fzf" },
	{ src = "https://github.com/junegunn/fzf.vim" },
	{ src = "https://github.com/tpope/vim-fugitive" },
	{ src = "https://github.com/iamcco/markdown-preview.nvim" },
})

require("nvim-treesitter.configs").setup({
	ensure_installed = {
		"lua",
		"rust",
		"go",
		"python",
		"typescript",
		"tsx",
		"javascript",
		"json",
		"astro",
		"html",
		"css",
		"yaml",
	},
	highlight = {
		enable = true,
		disable = { "markdown" },
	},
})

require("mason").setup()
require("mason-lspconfig").setup({
	ensure_installed = {
		"rust_analyzer",
		"jsonls",
		"ts_ls",
		"eslint",
		"prismals",
		"gopls",
	},
})
require("mason-tool-installer").setup({
	ensure_installed = {
		"cuelsp",
		"tailwindcss",
		"graphql",
		"pyright",
		"astro",
		"goimports",
	},
})

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "isort", "black" },
		javascript = { "prettierd", "prettier", stop_after_first = true },
		typescript = { "prettierd", "prettier", stop_after_first = true },
		rust = { "rustfmt" },
		go = { "goimports" },
		astro = { "prettierd", "prettier", stop_after_first = true },
		html = { "prettierd", "prettier", stop_after_first = true },
		css = { "prettierd", "prettier", stop_after_first = true },
		json = { "prettierd", "prettier", stop_after_first = true },
		markdown = { "prettierd", "prettier", stop_after_first = true },
		yaml = { "prettierd", "prettier", stop_after_first = true },
	},
	format_on_save = {
		timeout_ms = 3000, -- Can lower this now (prettierd is fast); try 2000 later
		lsp_fallback = true,
		async = false, -- Or true if you prefer non-blocking
	},
})

require("lspconfig").jsonls.setup({
	settings = {
		json = {
			schemas = require("schemastore").json.schemas(),
			validate = { enable = true },
		},
	},
})

require("lspconfig").astro.setup({
	on_attach = function(client, bufnr)
		-- Disable automatic formatting from the LSP
		client.server_capabilities.documentFormattingProvider = false
		client.server_capabilities.documentRangeFormattingProvider = false
		client.server_capabilities.documentOnTypeFormattingProvider = false
		-- vim.api.nvim_clear_autocmds({ group = "LspFormatting", buffer = bufnr })
	end,
})

vim.lsp.config("tailwindcss", {
	filetypes = {
		"astro",
		"html",
		"css",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"vue",
		"svelte",
	},
})

require("lspconfig").eslint.setup({
	-- only linting + fixAll quick-fixes
})

vim.api.nvim_create_user_command("Rename", function(opts)
	local bufnr = vim.api.nvim_get_current_buf()
	local current_name = vim.api.nvim_buf_get_name(bufnr)
	local new_name = opts.args ~= "" and opts.args or vim.fn.input("New buffer name: ", current_name)
	if new_name ~= "" and new_name ~= current_name then
		vim.api.nvim_buf_set_name(bufnr, new_name)
		vim.cmd("redraw")
	end
end, { nargs = "?", desc = "Rename current buffer" })

-- Global defaults: 2 spaces everywhere, always use spaces
vim.opt.tabstop = 2 -- <Tab> character width = 2 spaces
vim.opt.softtabstop = 2 -- number of spaces inserted when pressing <Tab>
vim.opt.shiftwidth = 2 -- number of spaces used for (auto)indent
vim.opt.expandtab = true -- convert <Tab> keypresses into spaces
vim.opt.smarttab = true -- make <Tab> behave sensibly at start of line
vim.wo.number = true -- line numbers
vim.opt.signcolumn = "yes"

vim.opt.autoread = true

vim.g.mapleader = " " -- space

-- LSP hover
vim.keymap.set("n", "K", vim.lsp.buf.hover, { silent = true })

-- Show diagnostic float
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { silent = true })

-- FZF bindings
vim.keymap.set("n", "<leader>f", "<cmd>Files<cr>", { desc = "FZF Files" })
vim.keymap.set("n", "<leader>b", "<cmd>Buffers<cr>", { desc = "FZF Buffers" })
vim.keymap.set("n", "<leader>rg", function()
	vim.cmd("RG " .. vim.fn.expand("<cword>"))
end, { desc = "FZF Rg word under cursor" })
vim.keymap.set("x", "<leader>rg", function()
	-- yank the visual selection into the "v" register without clobbering the unnamed register
	local saved = vim.fn.getreg('"')
	vim.cmd('noautocmd normal! "vy')
	local text = vim.fn.getreg("v")
	vim.fn.setreg('"', saved)
	vim.cmd("RG " .. vim.fn.fnameescape(text))
end, { desc = "FZF Rg visual selection" })

-- Launch Frame Claude buffer
vim.keymap.set("n", "<leader>c", "<cmd>FrameClaude<cr>", { desc = "Frame: Claude" })

-- Manual format with conform via <leader>h
vim.keymap.set("n", "<leader>h", function()
	require("conform").format({
		async = true,
		lsp_fallback = true,
		bufnr = vim.api.nvim_get_current_buf(),
	})
end, { desc = "Format buffer with conform (lsp_fallback)" })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	pattern = "*",
	command = "if mode() != 'c' | checktime | endif",
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
	pattern = "*",
	command = "echohl WarningMsg | echo 'File changed on disk. Buffer reloaded.' | echohl None",
})

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function()
		vim.diagnostic.enable(false, { bufnr = 0 })
	end,
})

-- Exit terminal mode with Ctrl-; instead of Ctrl-\ Ctrl-n
-- (Ctrl-o collided with Claude Code's toggle-transcript; Ctrl-; needs a
--  terminal that speaks the kitty keyboard protocol — Ghostty does)
vim.keymap.set("t", "<C-;>", "<C-\\><C-n>", { silent = true })

-- Prevent quitting if terminal buffers are open
local function safe_quit(o)
	for _, b in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buftype == "terminal" then
			return vim.notify("terminal open — use :q! to force quit", vim.log.levels.WARN)
		end
	end
	vim.cmd(o.bang and "quit!" or "quit")
end
vim.api.nvim_create_user_command("Q", safe_quit, { bang = true })
vim.cmd([[cnoreabbrev <expr> q getcmdtype()==':' ? 'Q' : 'q']])
