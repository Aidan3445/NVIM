local ensure_installed = {
  "typescript", "javascript", "cpp", "c_sharp", "rust", "python", "c", "lua",
  "vim", "vimdoc", "query", "markdown", "markdown_inline",
}

local function install_parsers()
  require("nvim-treesitter").install(ensure_installed)
end

-- nvim-treesitter (main branch) builds parsers with the `tree-sitter` CLI and a
-- C compiler. On a fresh machine the CLI usually isn't there, so fetch it with
-- Mason (whose bin dir is on PATH once mason.setup() has run) and then install.
if vim.fn.executable("tree-sitter") == 1 then
  install_parsers()
else
  require("config.tools").mason({ "tree-sitter-cli" }, install_parsers)
end

if vim.fn.executable("cc") == 0 then
  vim.notify("treesitter: no C compiler (cc) found; parsers can't be built. On macOS run: xcode-select --install",
    vim.log.levels.WARN)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("UserTreesitterStart", { clear = true }),
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
