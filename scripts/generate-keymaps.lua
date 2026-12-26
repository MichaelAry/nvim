-- Collect keymaps from the current Neovim session into KEYMAPS.generated.md.
-- Usage: nvim --headless -u init.lua -c "luafile scripts/generate-keymaps.lua" -c "qa!"
local modes = {
  n = "Обычный",
  x = "Визуальный",
  s = "Выделение",
  o = "Оператор",
  i = "Вставка",
  c = "Командная строка",
  t = "Терминал",
}

local lines = {
  "# Сгенерированный список сочетаний клавиш",
  "",
  "> Файл создан автоматически из активной сессии Neovim. Не редактируйте вручную.",
  "",
}

for _, mode in ipairs { "n", "x", "s", "o", "i", "c", "t" } do
  local maps = {}
  for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
    if map.desc and map.desc ~= "" then maps[#maps + 1] = map end
  end
  table.sort(maps, function(a, b) return a.lhs < b.lhs end)
  lines[#lines + 1] = "## " .. (modes[mode] or mode) .. " (`" .. mode .. "`)"
  lines[#lines + 1] = ""
  lines[#lines + 1] = "| Клавиши | Описание |"
  lines[#lines + 1] = "| --- | --- |"
  for _, map in ipairs(maps) do
    local lhs = map.lhs:gsub("%s+$", " ")
    lines[#lines + 1] = string.format("| `%s` | %s |", lhs:gsub("|", "\\|"), (map.desc or ""):gsub("|", "\\|"))
  end
  lines[#lines + 1] = ""
end

local path = vim.fn.stdpath "config" .. "/KEYMAPS.generated.md"
vim.fn.writefile(lines, path)
print("Keymaps written to " .. path)
