-- Keep s, S and ga available for the native Vim commands.
return {
  { "max397574/better-escape.nvim", enabled = false },
  { "andweeb/presence.nvim", cond = function() return vim.env.NVIM_DISCORD == "1" end },
  {
    "nvim-mini/mini.surround",
    event = "User AstroFile",
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        replace = "gsr",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        suffix_last = "",
        suffix_next = "",
      },
    },
  },
  {
    "nvim-mini/mini.align",
    event = "User AstroFile",
    opts = { mappings = { start = "<Leader>aa", start_with_preview = "<Leader>aA" } },
  },
  { "nvim-mini/mini.splitjoin", event = "User AstroFile", opts = {} },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = false,
      current_line_blame_opts = { delay = 500, virt_text_pos = "eol" },
      current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> · <summary>",
      signs_staged = {
        add = { text = "A" },
        change = { text = "M" },
        delete = { text = "D" },
        topdelete = { text = "D" },
        changedelete = { text = "M" },
      },
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "≃" },
        untracked = { text = "?" },
      },
    },
  },
}
