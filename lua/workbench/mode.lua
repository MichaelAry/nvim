local M = {}
local current

-- Save each affected buffer independently. A buffer can change while the
-- centered window remains open, including through a picker.
local function quiet(buf)
  local filter = { bufnr = buf }
  local diagnostics = vim.diagnostic.is_enabled(filter)
  local hints = vim.lsp.inlay_hint.is_enabled(filter)
  local lens = vim.lsp.codelens.is_enabled and vim.lsp.codelens.is_enabled(filter)
  local completion, signature = vim.b[buf].completion, vim.b[buf].signature_help
  if diagnostics then vim.diagnostic.enable(false, filter) end
  if hints then vim.lsp.inlay_hint.enable(false, filter) end
  if lens then vim.lsp.codelens.enable(false, filter) end
  vim.b[buf].completion, vim.b[buf].signature_help = false, false
  return function()
    if not vim.api.nvim_buf_is_valid(buf) then return end
    if diagnostics then vim.diagnostic.enable(true, filter) end
    if hints then vim.lsp.inlay_hint.enable(true, filter) end
    if lens then vim.lsp.codelens.enable(true, filter) end
    vim.b[buf].completion, vim.b[buf].signature_help = completion, signature
  end
end

function M.toggle(mode)
  local zen = require("snacks").zen
  if zen.win and zen.win:valid() then
    local previous = current
    zen.win:close()
    if previous ~= mode then vim.schedule(function() M.toggle(mode) end) end
    return
  end
  if vim.bo.buftype ~= "" and mode ~= "zoom" then return vim.notify "Open a file first" end
  current = mode
  if mode == "zoom" then return zen.zoom() end

  local restore, active, context
  zen {
    toggles = {},
    on_open = function(win)
      if mode == "focus" then return end
      local trees = package.loaded["treesitter-context"]
      if trees and trees.enabled() then
        context = trees
        trees.disable()
      end
      local function enter()
        if not win:win_valid() then return end
        local buf = vim.api.nvim_win_get_buf(win.win)
        if active == buf then return end
        if restore then restore() end
        active, restore = buf, quiet(buf)
      end
      enter()
      vim.api.nvim_create_autocmd("BufWinEnter", { group = win.augroup, callback = enter })
    end,
    on_close = function()
      if restore then restore() end
      if context and not context.enabled() then context.enable() end
      current = nil
    end,
  }
end

return M
