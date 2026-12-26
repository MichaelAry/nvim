local label = require "workbench.labels"

-- Keep related keys together (f/F), with sections before commands and pins last.
local function priority(item)
  if item.group then return 0 end
  if item.raw_key == "?" and #item.node.path == 2 then return 1 end
  if item.raw_key:match("^%d$") then return 3 end
  return 2
end

-- Gitsigns creates these mappings on attachment, after AstroCore setup.
local attached = {
  ["Align"] = "Выровнять",
  ["Align with preview"] = "С предпросмотром",
  ["View Git blame"] = "Автор строки",
  ["View full Git blame"] = "Подробно об авторе",
  ["Preview Git hunk"] = "Просмотр фрагмента",
  ["Reset Git hunk"] = "Откатить фрагмент",
  ["Reset Git buffer"] = "Откатить файл",
  ["Stage/Unstage Git hunk"] = "В индекс / из индекса",
  ["Stage Git hunk"] = "В индекс",
  ["Stage Git buffer"] = "Файл в индекс",
  ["View Git diff"] = "Сравнить файл",
}

return {
  {
    "AstroNvim/astrocore",
    opts = function(plugin, opts)
      for _, key in ipairs { "a", "f", "g" } do
        opts.mappings.v["<Leader>" .. key] = { desc = key }
      end
      label(plugin, opts)
      opts.mappings.n["<Leader>?"] = {
        function() require("snacks").picker.keymaps { title = "Сочетания клавиш" } end,
        desc = "Найти команду",
      }
    end,
  },
  { "AstroNvim/astrolsp", opts = label },
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      local ascii = vim.g.icons_enabled == false
      opts.spec = opts.spec or {}
      table.insert(opts.spec, { "<Leader>", group = "Space", mode = { "n", "x" } })
      opts.preset = "modern"
      opts.delay = function(ctx) return ctx.plugin and 0 or 160 end
      opts.sort = { "order", priority, "alphanum" }
      opts.win = {
        width = { min = 48, max = 144 },
        height = { min = 4, max = 0.78 },
        padding = { 1, 1 },
        border = ascii and "single" or "rounded",
        title = true,
        title_pos = "left",
        footer = {
          { " Esc ", "WhichKey" }, { "закрыть  ", "WhichKeyDesc" },
          { "BS ", "WhichKey" }, { "назад  ", "WhichKeyDesc" },
          { "^D/^U ", "WhichKey" }, { "листать ", "WhichKeyDesc" },
        },
        footer_pos = "right",
        wo = { winblend = 0 },
      }
      opts.layout = { width = { min = 24 }, spacing = 2 }
      opts.show_help = false
      opts.icons.mappings = false
      opts.icons.colors = false
      opts.icons.group = ""
      opts.icons.separator = ascii and "-" or "·"
      opts.icons.breadcrumb = ascii and ">" or "›"
      opts.icons.keys = vim.tbl_extend("force", opts.icons.keys or {}, {
        Space = "SPC", CR = "Enter", BS = "BS", Esc = "Esc", Tab = "Tab", Bar = "|", Bslash = "\\",
        C = "Ctrl-", M = "Alt-", S = "Shift-",
      })
      opts.replace = { desc = { function(desc) return attached[desc] or desc end } }
    end,
  },
}
