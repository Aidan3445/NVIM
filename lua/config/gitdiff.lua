-- Git diff shortcuts (uses vim-fugitive, see lua/plugins.lua).
-- <leader>gv: vertical split diff of the current file against the index
-- <leader>gh: horizontal split diff of the current file against the index
-- Close the diff windows with :diffoff! (or :only to keep just the current one).
vim.keymap.set("n", "<leader>gv", "<cmd>Gvdiffsplit<CR>", { desc = "git diff (vertical)" })
vim.keymap.set("n", "<leader>gh", "<cmd>Gdiffsplit<CR>", { desc = "git diff (horizontal)" })
