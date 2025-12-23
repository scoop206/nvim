vim.pack.add{
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  { src = 'https://github.com/mason-org/mason.nvim' },
  { src = 'https://github.com/mason-org/mason-lspconfig.nvim' },
  { src = 'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
  { src = 'https://github.com/b0o/schemastore.nvim' },
  { src = 'https://github.com/junegunn/fzf' },
  { src = 'https://github.com/junegunn/fzf.vim' },
  { src = 'https://github.com/tpope/vim-fugitive' },
}

require('mason').setup()
require('mason-lspconfig').setup({
	ensure_installed = {
		"rust_analyzer",
		"jsonls",
		"ts_ls",
		"eslint",
		"prismals",
	}
})
require('mason-tool-installer').setup({
	ensure_installed = {
		"cuelsp",
		"tailwindcss",
		"graphql",
		"pyright",
		"rustfmt",
    "astro",
	}
})

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    -- Conform will run multiple formatters sequentially
    python = { "isort", "black" },
    -- You can customize some of the format options for the filetype (:help conform.format)
    -- Conform will run the first available formatter
    javascript = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "deno_fmt" },
    rust = { "rustfmt" },
    astro = { "astro" },
  },
})

require("lspconfig").jsonls.setup {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
}

require("lspconfig").astro.setup({
  on_attach = function(client, bufnr)
    -- Disable automatic formatting from the LSP
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
    client.server_capabilities.documentOnTypeFormattingProvider = false
    vim.api.nvim_clear_autocmds({ group = "LspFormatting", buffer = bufnr })
  end,
})

-- rust autoformat on save
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("FormatRust", { clear = true }),
  pattern = "*.rs",
  callback = function()
    require("conform").format({ bufnr = vim.api.nvim_get_current_buf() })
  end,
})

-- Global defaults: 2 spaces everywhere, always use spaces
vim.opt.tabstop     = 2      -- <Tab> character width = 2 spaces
vim.opt.softtabstop = 2      -- number of spaces inserted when pressing <Tab>
vim.opt.shiftwidth  = 2      -- number of spaces used for (auto)indent
vim.opt.expandtab   = true   -- convert <Tab> keypresses into spaces
vim.opt.smarttab    = true   -- make <Tab> behave sensibly at start of line
vim.wo.number   = true   -- line numbers


vim.g.mapleader = " "      -- space

-- LSP hover
vim.keymap.set('n', 'K', vim.lsp.buf.hover, { noremap = true, silent = true })

-- Show diagnostic float
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { noremap = true, silent = true })

-- FZF bindings
vim.keymap.set('n', '<leader>f', '<cmd>Files<cr>', { desc = 'FZF Files' })
vim.keymap.set('n', '<leader>b', '<cmd>Buffers<cr>', { desc = 'FZF Buffers' })

-- Manual format with conform via <leader>h
vim.keymap.set({ 'n', 'i' }, '<leader>h', function()
  require("conform").format({
    async = true,
    lsp_fallback = true,
    bufnr = vim.api.nvim_get_current_buf(),
  })
end, { desc = "Format buffer with conform (lsp_fallback)" })
