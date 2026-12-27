local cfg = require "config"

return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local dash = opts.dashboard
      dash.width = 46
      dash.preset.header = "N E O V I M"
      local get_icon = require("astroui").get_icon
      dash.preset.keys = {
        { key = "n", action = "<Leader>n", icon = get_icon("FileNew", 0, true), desc = "New file          " },
        { key = "f", action = "<Leader>ff", icon = get_icon("Search", 0, true), desc = "Find file         " },
        { key = "o", action = "<Leader>fo", icon = get_icon("DefaultFile", 0, true), desc = "Recent files      " },
        { key = "w", action = "<Leader>fw", icon = get_icon("WordFile", 0, true), desc = "Search text       " },
        { key = "'", action = "<Leader>f'", icon = get_icon("Bookmarks", 0, true), desc = "Bookmarks         " },
        { key = "s", action = "<Leader>Sl", icon = get_icon("Refresh", 0, true), desc = "Last session      " },
        { key = "p", action = "<Leader>Pp", icon = get_icon("FolderOpen", 0, true), desc = "Projects          " },
        { key = "g", action = "<Leader>gg", icon = get_icon("Git", 0, true), desc = "LazyGit           " },
        { key = "c", action = "ConfigHealth", icon = get_icon("ActiveLSP", 0, true), desc = "Config health     " },
        { key = "q", action = "<Cmd>confirm qall<CR>", icon = get_icon("BufferClose", 0, true), desc = "Quit              " },
      }
      dash.sections = {
        { section = "header", padding = 1 },
        { section = "keys", padding = 1 },
        {
          section = "projects",
          title = "Projects",
          padding = 1,
          limit = 4,
          enabled = function() return vim.o.lines >= 28 end,
        },
        {
          section = "recent_files",
          cwd = true,
          title = "Recent files",
          limit = 4,
          padding = 1,
          enabled = function() return vim.o.lines >= 24 end,
        },
        { section = "startup" },
      }
      if cfg.ui.notifications then
        opts.notifier = vim.tbl_deep_extend("force", opts.notifier or {}, {
          timeout = 2500,
          sort = { "level", "added" },
          top_down = true,
        })
      end
      opts.scroll = vim.tbl_deep_extend("force", opts.scroll or {}, { enabled = cfg.ui.smooth_scroll })
      opts.scope = vim.tbl_deep_extend("force", opts.scope or {}, { enabled = cfg.ui.current_scope })
      opts.image = vim.tbl_deep_extend("force", opts.image or {}, {
        enabled = cfg.workspace.images.enabled ~= false,
        -- PDF files are owned by the integrated PDF reader, not Snacks.
        formats = {
          "png",
          "jpg",
          "jpeg",
          "gif",
          "bmp",
          "webp",
          "tiff",
          "tif",
          "svg",
          "heic",
          "avif",
          "mp4",
          "mov",
          "avi",
          "mkv",
          "webm",
          "icns",
        },
        doc = { enabled = cfg.features.markdown ~= false and cfg.workspace.images.enabled ~= false, inline = true, float = true },
        math = { enabled = true },
        resolve = function(file, src) return require("workspace.images").resolve(file, src) end,
      })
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
        wide(115, c.treesitter()),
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
      filesystem = { hijack_netrw_behavior = "open_default", follow_current_file = { enabled = true } },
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
