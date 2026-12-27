-- Integrated graphical PDF reader: pdfreader.nvim state/bookmarks/ToC/pickers
-- extended by lua/workspace/pdf.lua with async Poppler rendering and caching.
return {
  {
    "r-pletnev/pdfreader.nvim",
    enabled = function() return require("config").workspace.pdf.enabled ~= false end,
    lazy = true,
    event = { "BufReadPre *.pdf", "BufEnter *.pdf" },
    dependencies = {
      "folke/snacks.nvim",
      "nvim-telescope/telescope.nvim",
    },
    config = function()
      local cfg = require("config").workspace.pdf
      local pdf = require "workspace.pdf"
      pdf.configure()
      require("pdfreader").setup {
        mode = cfg.dark_mode and 1 or 0,
        autosave = true,
      }
      pdf.setup()
    end,
  },
}
