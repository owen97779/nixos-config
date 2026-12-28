vim.g.mapleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undofile = true
vim.o.scrolloff = 6
vim.o.signcolumn = "yes"
vim.o.clipboard = "unnamedplus"

require("which-key").setup()
require("gitsigns").setup()
require("neo-tree").setup({ filesystem = { use_libuv_file_watcher = true } })

local t = require("telescope.builtin")
vim.keymap.set("n", "<leader>f", t.find_files, { desc = "Find file" })
vim.keymap.set("n", "<leader>g", t.live_grep, { desc = "Search text" })
vim.keymap.set("n", "<leader>b", t.buffers, { desc = "Open buffers" })
vim.keymap.set("n", "<leader>h", t.help_tags, { desc = "Search help" })
vim.keymap.set("n", "<leader>k", t.keymaps, { desc = "Search keymaps" })
vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle reveal<CR>", { desc = "File tree" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args) pcall(vim.treesitter.start, args.buf) end,
})

vim.lsp.enable({ "nixd", "basedpyright", "bashls", "yamlls", "zls", "gopls", "clangd" })
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "Go to definition" })
    vim.lsp.completion.enable(true, args.data.client_id, args.buf, { autotrigger = true })
  end,
})
