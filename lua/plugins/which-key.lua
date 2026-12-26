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
  ["Align"] = "Align",
  ["Align with preview"] = "With preview",
  ["View Git blame"] = "Line author",
  ["View full Git blame"] = "Full blame",
  ["Preview Git hunk"] = "Preview hunk",
  ["Reset Git hunk"] = "Reset hunk",
  ["Reset Git buffer"] = "Reset buffer",
  ["Stage/Unstage Git hunk"] = "Stage / unstage hunk",
  ["Stage Git hunk"] = "Stage hunk",
  ["Stage Git buffer"] = "Stage buffer",
  ["View Git diff"] = "Compare file",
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
        function() require("snacks").picker.keymaps { title = "Keymaps" } end,
        desc = "Find keymap",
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
          { " Esc ", "WhichKey" }, { "close  ", "WhichKeyDesc" },
          { "BS ", "WhichKey" }, { "back  ", "WhichKeyDesc" },
          { "^D/^U ", "WhichKey" }, { "scroll ", "WhichKeyDesc" },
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
