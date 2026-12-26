local M = {}

local function line_range()
  local mode = vim.fn.mode()
  if mode:match "[vV\22]" then
    local first, last = vim.fn.line "v", vim.fn.line "."
    if first > last then first, last = last, first end
    return first, last, mode
  end
  local line = vim.fn.line "."
  return line, line, "n"
end

function M.duplicate(direction)
  local first, last, mode = line_range()
  local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
  local insert_at = direction == "up" and first - 1 or last
  vim.api.nvim_buf_set_lines(0, insert_at, insert_at, false, lines)
  if mode ~= "n" then
    local start_line = direction == "up" and first or last + 1
    local end_line = start_line + #lines - 1
    vim.api.nvim_win_set_cursor(0, { start_line, 0 })
    if mode == "V" then
      vim.cmd("normal! V" .. (end_line - start_line) .. "j")
    elseif mode == "\22" then
      vim.cmd "normal! gv"
    else
      vim.cmd "normal! gv"
    end
  else
    vim.api.nvim_win_set_cursor(0, { direction == "up" and first or last + 1, 0 })
  end
end

function M.setup_dial()
  local ok, augend = pcall(require, "dial.augend")
  if not ok then return end
  local dial_config = require "dial.config"
  dial_config.augends:register_group {
    default = {
      augend.integer.alias.decimal,
      augend.integer.alias.hex,
      augend.date.alias["%Y-%m-%d"],
      augend.date.alias["%Y/%m/%d"],
      augend.constant.alias.bool,
      augend.constant.new { elements = { "yes", "no" }, word = true, cyclic = true },
      augend.constant.new { elements = { "on", "off" }, word = true, cyclic = true },
      augend.semver.alias.semver,
    },
  }
  local map = require "dial.map"
  local function set(mode)
    vim.keymap.set(mode, "<C-a>", function() map.manipulate("increment", mode == "x" and "visual" or "normal") end, { desc = "Увеличить значение" })
    vim.keymap.set(mode, "<C-x>", function() map.manipulate("decrement", mode == "x" and "visual" or "normal") end, { desc = "Уменьшить значение" })
  end
  set "n"
  set "x"
end

function M.setup_textcase()
  local ok, textcase = pcall(require, "textcase")
  if not ok then return end
  local cases = {
    c = { "to_camel_case", "camelCase" },
    p = { "to_pascal_case", "PascalCase" },
    s = { "to_snake_case", "snake_case" },
    k = { "to_dash_case", "kebab-case" },
    u = { "to_constant_case", "UPPER_CASE" },
    l = { "to_lower_case", "lowercase" },
    t = { "to_title_case", "Title Case" },
  }
  local function apply_case(kind)
    local mode = vim.fn.mode()
    if mode:match "[vV\22]" then
      textcase.visual(kind)
    else
      textcase.current_word(kind)
    end
  end
  for key, spec in pairs(cases) do
    vim.keymap.set(
      { "n", "x" },
      "<Leader>v" .. key,
      function() apply_case(spec[1]) end,
      { desc = "Регистр: " .. spec[2] }
    )
  end
  vim.keymap.set("n", "<Leader>v", "<Nop>", { desc = "Регистр текста", silent = true })
  vim.keymap.set("x", "<Leader>v", "<Nop>", { desc = "Регистр текста", silent = true })
end

function M.setup()
  vim.keymap.set("n", "<M-d>", function() M.duplicate "down" end, { desc = "Дублировать строку вниз" })
  vim.keymap.set("n", "<M-S-d>", function() M.duplicate "up" end, { desc = "Дублировать строку вверх" })
  vim.keymap.set("x", "<M-d>", function() M.duplicate "down" end, { desc = "Дублировать выделение вниз" })
  vim.keymap.set("x", "<M-S-d>", function() M.duplicate "up" end, { desc = "Дублировать выделение вверх" })
  M.setup_dial()
  M.setup_textcase()
end

return M
