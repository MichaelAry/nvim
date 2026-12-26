-- Check that every global leader mapping is documented in KEYMAPS.md.
-- Usage: nvim --headless -u init.lua -c "luafile scripts/check-keymaps.lua" -c "qa!"
local root = vim.fn.stdpath "config"
local keymaps_path = root .. "/KEYMAPS.md"
local content = table.concat(vim.fn.readfile(keymaps_path), "\n"):gsub("\\|", "|")
local missing = {}

local function display(lhs)
  local rest = lhs:match "^<Space>(.*)$" or lhs:match "^<Leader>(.*)$" or lhs:match "^ (.*)$" or lhs
  local tokens = {}
  local i = 1
  while i <= #rest do
    local special = rest:match("^<[^>]+>", i)
    if special then
      tokens[#tokens + 1] = special
      i = i + #special
    else
      local char = rest:sub(i, i)
      tokens[#tokens + 1] = char == " " and "Space" or char
      i = i + 1
    end
  end
  return "Space " .. table.concat(tokens, " ")
end

local function documented(lhs)
  if content:find("`" .. lhs .. "`", 1, true) then return true end
  -- Some rows group several keys in one code span or mention them in prose.
  return content:find(lhs, 1, true) ~= nil
end

for _, mode in ipairs { "n", "x" } do
  for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
    local lhs = map.lhs
    local key
    if lhs:match "^<Space>" or lhs:match "^<Leader>" or lhs:match "^ " then key = display(lhs) end
    if key and (map.desc and map.desc ~= "") and not documented(key) then
      missing[#missing + 1] = string.format("[%s] %s — %s", mode, key, map.desc)
    end
  end
end

if #missing == 0 then
  print("KEYMAPS.md covers all global leader mappings.")
else
  table.sort(missing)
  io.stderr:write("Missing from KEYMAPS.md:\n")
  for _, item in ipairs(missing) do io.stderr:write("  " .. item .. "\n") end
  vim.cmd "cquit 1"
end
