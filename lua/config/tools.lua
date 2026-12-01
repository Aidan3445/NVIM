local M = {}

-- Our own bin dir for tools Mason can't provide. Put it on PATH once.
M.bin = vim.fn.stdpath("data") .. "/bin"
if not vim.env.PATH:find(M.bin, 1, true) then
  vim.env.PATH = M.bin .. ":" .. vim.env.PATH
end

local function notify(msg, level)
  vim.schedule(function() vim.notify("tools: " .. msg, level or vim.log.levels.INFO) end)
end

--- Install any missing Mason packages, then call on_done() (on the main loop)
--- once every package in `names` is installed.
---@param names string[] Mason package names
---@param on_done? fun()
function M.mason(names, on_done)
  local registry = require("mason-registry")
  registry.refresh(vim.schedule_wrap(function()
    local pending = 0
    local function finish()
      pending = pending - 1
      if pending == 0 and on_done then vim.schedule(on_done) end
    end

    pending = 1 -- guard so on_done fires once, after the loop
    for _, name in ipairs(names) do
      local ok, pkg = pcall(registry.get_package, name)
      if not ok then
        notify("Mason has no package '" .. name .. "'", vim.log.levels.ERROR)
      elseif not pkg:is_installed() and not pkg:is_installing() then
        pending = pending + 1
        notify("installing " .. name .. " via Mason…")
        pkg:install({}, function(success, err)
          if not success then
            notify(name .. " install failed: " .. vim.inspect(err), vim.log.levels.ERROR)
          end
          finish()
        end)
      end
    end
    finish()
  end))
end

local RG_VERSION = "16.0.0"

local function rg_target()
  local uname = vim.uv.os_uname()
  local arch = (uname.machine == "arm64" or uname.machine == "aarch64") and "aarch64" or "x86_64"
  if uname.sysname == "Darwin" then
    return arch .. "-apple-darwin"
  elseif uname.sysname == "Linux" then
    return arch == "aarch64" and "aarch64-unknown-linux-gnu" or "x86_64-unknown-linux-musl"
  end
end

local rg_installing = false

function M.ripgrep()
  if vim.fn.executable("rg") == 1 or rg_installing then return end
  local target = rg_target()
  if not target then
    notify("no ripgrep binary for this OS; install ripgrep manually", vim.log.levels.WARN)
    return
  end

  rg_installing = true
  local name = ("ripgrep-%s-%s"):format(RG_VERSION, target)
  local url = ("https://github.com/BurntSushi/ripgrep/releases/download/%s/%s.tar.gz"):format(RG_VERSION, name)
  local tmp = vim.fn.tempname()
  vim.fn.mkdir(tmp, "p")
  vim.fn.mkdir(M.bin, "p")
  notify("downloading ripgrep " .. RG_VERSION .. "…")

  local cmd = ("curl -fsSL %s | tar -xz -C %s && mv %s/%s/rg %s/rg")
      :format(vim.fn.shellescape(url), vim.fn.shellescape(tmp), vim.fn.shellescape(tmp), name, vim.fn.shellescape(M.bin))
  vim.system({ "sh", "-c", cmd }, {}, vim.schedule_wrap(function(res)
    rg_installing = false
    vim.fn.delete(tmp, "rf")
    if res.code == 0 then
      notify("ripgrep installed to " .. M.bin)
    else
      notify("ripgrep download failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
    end
  end))
end

return M
