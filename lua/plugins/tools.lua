local cfg = require "config"

return {
  {
    "mistweaverco/kulala.nvim",
    enabled = cfg.features.http,
    ft = { "http", "rest" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      default_view = "body",
      winbar = true,
      icons = { inlay = false },
    },
  },
  {
    "tpope/vim-dadbod",
    enabled = cfg.features.database,
    dependencies = {
      "kristijanhusak/vim-dadbod-ui",
      "kristijanhusak/vim-dadbod-completion",
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_auto_execute_table_helpers = 1
      vim.g.db_ui_show_database_icon = 0
    end,
  },
  {
    "kristijanhusak/vim-dadbod-ui",
    enabled = cfg.features.database,
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer", "DBUIRenameBuffer" },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_auto_execute_table_helpers = 1
    end,
  },
  {
    "kristijanhusak/vim-dadbod-completion",
    enabled = cfg.features.database,
    ft = { "sql", "mysql", "plsql" },
  },
  {
    "lervag/vimtex",
    enabled = cfg.features.latex,
    ft = { "tex", "plaintex", "bib" },
    init = function()
      vim.g.vimtex_compiler_method = vim.fn.executable "latexmk" == 1 and "latexmk" or "generic"
      if vim.g.vimtex_compiler_method == "generic" then
        vim.g.vimtex_compiler_generic = {
          command = "pdflatex -interaction=nonstopmode -synctex=1 @tex",
        }
      end
      vim.g.vimtex_view_method = "workspace"
      vim.g.vimtex_view_automatic = cfg.workspace.latex.auto_preview and 1 or 0
      vim.g.vimtex_view_general_viewer = "xdg-open"
      vim.g.vimtex_quickfix_mode = 0
      vim.g.tex_conceal = ""
    end,
  },
  {
    "iamcco/markdown-preview.nvim",
    enabled = cfg.features.markdown,
    ft = "markdown",
    build = function() vim.fn["mkdp#util#install"]() end,
    init = function()
      vim.g.mkdp_auto_start = 0
      vim.g.mkdp_auto_close = 1
      vim.g.mkdp_filetypes = { "markdown" }
    end,
  },
  {
    "andythigpen/nvim-coverage",
    enabled = cfg.features.testing,
    event = "VeryLazy",
    opts = {
      auto_reload = true,
      summary = { enabled = true },
      signs = { covered = "", uncovered = "" },
    },
  },
}
