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
  local registry = require("mason-registry")
  registry.refresh(function()
    local ok, pkg = pcall(registry.get_package, "tree-sitter-cli")
    if not ok then
      vim.notify("treesitter: Mason has no tree-sitter-cli package; install it manually", vim.log.levels.ERROR)
      return
    end
    if pkg:is_installed() then
      install_parsers() -- installed but PATH was stale; Mason's bin is on PATH now
      return
    end
    if pkg:is_installing() then return end -- e.g. config re-sourced mid-install

    vim.notify("treesitter: installing tree-sitter-cli via Mason…")
    pkg:install({}, vim.schedule_wrap(function(success, err)
      if success then
        install_parsers()
      else
        vim.notify("treesitter: tree-sitter-cli install failed: " .. vim.inspect(err), vim.log.levels.ERROR)
      end
    end))
  end)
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
