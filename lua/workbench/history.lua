local M = {}
local entries = {}

function M.record()
  local ev = vim.v.event
  if ev.operator ~= "y" or ev.regname == "_" or vim.bo.buftype ~= "" or vim.bo.filetype == "grug-far" then return end
  if vim.fn.expand("%:t"):match "^%.env" or vim.b.private or #ev.regcontents > 500 then return end
  local text = table.concat(ev.regcontents, "\n")
  if text == "" or #text > 65536 then return end
  for i, item in ipairs(entries) do
    if item.text == text then
      table.remove(entries, i)
      break
    end
  end
  table.insert(entries, 1, { text = text, lines = vim.deepcopy(ev.regcontents), kind = ev.regtype })
  entries[41] = nil
end

function M.paste()
  if #entries == 0 then return vim.notify "No recent yanks" end
  vim.ui.select(entries, {
    prompt = "Paste recent yank",
    format_item = function(item) return vim.fn.strcharpart(item.text:gsub("%s+", " "), 0, 130) end,
  }, function(item)
    if item then vim.api.nvim_put(item.lines, item.kind, true, true) end
  end)
end

function M.clear()
  entries = {}
  vim.notify "Yank history cleared"
end

return M
