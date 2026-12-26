return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local dash = opts.dashboard
      dash.width = 46
      dash.preset.header = "N E O V I M"
      table.insert(dash.preset.keys, {
        key = "p",
        action = "<Leader>fp",
        icon = require("astroui").get_icon("FolderOpen", 0, true),
        desc = "Projects  ",
      })
      dash.sections = {
        { section = "header", padding = 1 },
        { section = "keys", padding = 1 },
        {
          section = "recent_files",
          cwd = true,
          limit = 4,
          padding = 1,
          enabled = function() return vim.o.lines >= 22 end,
        },
        { section = "startup" },
      }
    end,
  },
  {
    "rebelot/heirline.nvim",
    opts = function(_, opts)
      local status = require "astroui.status"
      local c = status.component
      local function wide(columns, component)
        return { condition = function() return vim.o.columns >= columns end, component }
      end
      opts.statusline = {
        hl = { fg = "fg", bg = "bg" },
        c.mode { mode_text = {} },
        wide(85, c.git_branch()),
        c.file_info { filename = { padding = { right = 1 } } },
        wide(100, c.git_diff()),
        c.diagnostics(),
        c.fill(),
        c.cmd_info(),
        c.fill(),
        wide(120, c.lsp()),
        wide(100, c.virtual_env()),
        c.nav { scrollbar = false },
      }
      -- Preserve AstroNvim's buffer picker and tab navigation.
      opts.tabline[2] = status.heirline.make_buflist(c.tabline_file_info { bufnr = { padding = { right = 1 } } })
    end,
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      filesystem = { hijack_netrw_behavior = "open_default" },
      window = {
        position = "right",
        width = 34,
        mappings = {
          P = { "toggle_preview", config = { use_float = true, use_snacks_image = false, use_image_nvim = false } },
          ["<C-p>"] = "focus_preview",
        },
      },
    },
  },
}
