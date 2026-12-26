-- Centered window shared by Focus and Zen. Buffer state is handled in workbench.mode.
return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    local allow_indent = opts.indent.filter
    opts.indent.filter = function(buf, win) return not vim.w[win].focus_mode and allow_indent(buf, win) end
    opts.zen = {
      toggles = {},
      -- Snacks merges Zen options into zoom. Leave the parent window style intact in zoom.
      config = function(zen)
        if zen.win.width == 0 then
          zen.win.wo = {}
          zen.win.w = {}
        end
      end,
      show = { statusline = false, tabline = false },
      win = {
        width = function() return math.min(104, math.max(1, vim.o.columns - 4)) end,
        height = 0,
        backdrop = { bg = "#000000", blend = 0, transparent = false },
        w = { focus_mode = true },
        wo = {
          number = false,
          relativenumber = false,
          signcolumn = "no",
          foldcolumn = "0",
          statuscolumn = "",
          winbar = "",
          colorcolumn = "",
          cursorline = false,
          list = false,
          wrap = true,
          linebreak = true,
          breakindent = true,
          scrolloff = 8,
        },
      },
    }
  end,
}
