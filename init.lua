-- Keep tree-sitter parsers in sync with the nvim-treesitter `main` branch:
-- whenever vim.pack installs/updates it, recompile all installed parsers so
-- their grammars match the plugin's queries (main requires this — it's the
-- vim.pack equivalent of the README's `:TSUpdate` build hook). Registered
-- before vim.pack.add() so it also fires on first install.
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		if ev.data.spec.name ~= "nvim-treesitter" then
			return
		end
		if ev.data.kind ~= "install" and ev.data.kind ~= "update" then
			return
		end
		-- Ensure the plugin's Lua is loaded before requiring it (e.g. on install).
		if not ev.data.active then
			pcall(vim.cmd.packadd, "nvim-treesitter")
		end
		local ok, nts = pcall(require, "nvim-treesitter")
		if ok then
			vim.notify("nvim-treesitter changed — updating parsers (:TSUpdate)", vim.log.levels.INFO)
			nts.update() -- async; updates all installed parsers
		end
	end,
})

vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim" },
	{ src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	{ src = "https://github.com/b0o/schemastore.nvim" },
	{ src = "https://github.com/junegunn/fzf" },
	{ src = "https://github.com/junegunn/fzf.vim" },
	{ src = "https://github.com/tpope/vim-fugitive" },
	{ src = "https://github.com/catgoose/nvim-colorizer.lua" },
	{ src = "https://github.com/iamcco/markdown-preview.nvim" },
})

-- nvim-treesitter `main` branch API (the `master`-branch `configs.setup{}` API
-- no longer exists). Parsers are compiled locally via the tree-sitter CLI.
-- `install` is async and a no-op for parsers already installed.
require("nvim-treesitter").install({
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
})

-- `main` does not auto-enable highlighting; start it per buffer. The pattern
-- list is exactly the filetypes we install parsers for, so markdown is
-- intentionally excluded (matching the previous `highlight.disable` setting).
vim.api.nvim_create_autocmd("FileType", {
	pattern = {
		"lua",
		"rust",
		"go",
		"python",
		"typescript",
		"typescriptreact",
		"javascript",
		"javascriptreact",
		"json",
		"astro",
		"html",
		"css",
		"yaml",
	},
	callback = function()
		-- pcall: a parser may still be compiling on first launch; ignore until ready.
		pcall(vim.treesitter.start)
	end,
})

vim.opt.termguicolors = true
require("colorizer").setup()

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

-- Netrw file explorer
vim.keymap.set("n", "<leader>x", "<cmd>Explore<cr>", { desc = "Netrw: Explore" })

-- FZF speed up
vim.env.FZF_DEFAULT_COMMAND = 'rg --files --hidden --glob "!.git/**" --glob "!node_modules/**"'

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

-- Buffer-first :Buffers preview (frame): terminal buffers (vite/server/claude…)
-- preview their live content over $NVIM RPC instead of "File not found"; file
-- buffers keep fzf.vim's stock bat preview. No-op until the script exists in
-- the frame checkout. See frame README "Buffer previews in fzf".
local frame_buf_preview = vim.fn.expand("~/git_repos/frame/bin/buf-preview.sh")
if vim.fn.executable(frame_buf_preview) == 1 then
	vim.api.nvim_create_user_command("Buffers", function(o)
		local stock = vim.api.nvim_get_runtime_file("bin/preview.sh", false)[1] or ""
		vim.fn["fzf#vim#buffers"](o.args, {
			options = {
				"--preview",
				vim.fn.shellescape(frame_buf_preview) .. " " .. vim.fn.shellescape(stock) .. " {1} {3}",
			},
		}, o.bang and 1 or 0)
	end, {
		bang = true,
		bar = true,
		nargs = "?",
		complete = "buffer",
		desc = "fzf buffers with buffer-first preview (frame)",
	})
end

-- FrameName - quick copy of the current frame name
vim.keymap.set("n", "<leader>n", "<cmd>FrameName<cr>", { desc = "Frame: Name" })

-- Launch Frame Claude buffer
vim.keymap.set("n", "<leader>c", "<cmd>FrameClaude<cr>", { desc = "Frame: Claude" })

-- FrameClaude: Ask Claude a typed question (about the current line)
vim.keymap.set("n", "<leader>l", ":FrameClaude ", { desc = "Frame: ask Claude" })

-- FrameClaude: Ask Claude a typed question about the visual selection
vim.keymap.set("x", "<leader>l", ":FrameClaude ", { desc = "Frame: ask Claude (selection)" })

-- GitCommitAll
vim.keymap.set("n", "<leader>a", ":!git add --all<cr>", { desc = "Git: add all uncommited)" })

-- FrameMerge
vim.keymap.set("n", "<leader>m", ":FrameMerge<cr>", { desc = "Frame: git merge into primary branch)" })

-- FramePush
vim.keymap.set("n", "<leader>p", ":FramePush<cr>", { desc = "Frame: git push upstead (deploy)" })

-- FrameDown
vim.keymap.set(
	"n",
	"<leader>d",
	":FrameDown<cr>",
	{ desc = "Frame: Tear down frame, rm worktree and branch (if all guards pass)" }
)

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
