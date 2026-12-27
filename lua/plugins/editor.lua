local cfg = require "config"

return {
  {
    "nvim-mini/mini.move",
    event = "VeryLazy",
    opts = {
      mappings = {
        left = "<M-h>",
        right = "<M-l>",
        down = "<M-j>",
        up = "<M-k>",
        line_left = "<M-h>",
        line_right = "<M-l>",
        line_down = "<M-j>",
        line_up = "<M-k>",
      },
    },
  },
  {
    "monaqa/dial.nvim",
    event = "VeryLazy",
    config = function() require("workbench.edit").setup_dial() end,
  },
  {
    "johmsalas/text-case.nvim",
    event = "VeryLazy",
    opts = { default_keymappings_enabled = false },
    config = function(_, opts)
      require("textcase").setup(opts)
      require("workbench.edit").setup()
    end,
  },
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    opts = { n_lines = 500 },
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    enabled = cfg.ui.rainbow_delimiters,
    event = "User AstroFile",
    init = function()
      vim.g.rainbow_delimiters = {
        strategy = { [""] = "rainbow-delimiters.strategy.global" },
        query = { [""] = "rainbow-delimiters" },
      }
    end,
  },
  {
    "stevearc/oil.nvim",
    event = "VeryLazy",
    opts = {
      default_file_explorer = false,
      columns = { "icon" },
      view_options = { show_hidden = true },
      float = { padding = 2, max_width = 0, border = "rounded" },
    },
    config = function(_, opts)
      require("oil").setup(opts)
      vim.keymap.set("n", "-", function() require("oil").open() end, { desc = "Open directory in Oil" })
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    enabled = cfg.features.markdown,
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    opts = {
      heading = { sign = false, width = "block", left_margin = 0, right_pad = 1 },
      bullet = { enabled = true },
      checkbox = { enabled = true },
      code = { sign = false },
      win_options = { concealcursor = { rendered = "nvic" } },
    },
  },
  {
    "folke/trouble.nvim",
    event = "VeryLazy",
    cmd = "Trouble",
    opts = {
      mode = "diagnostics",
      position = "bottom",
      height = 12,
      width = 40,
      icons = false,
      win = { border = "rounded" },
      filter = { buf = 0 },
    },
  },
  {
    "ThePrimeagen/refactoring.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    opts = {},
    config = function(_, opts)
      require("refactoring").setup(opts)
      local map = vim.keymap.set
      map({ "n", "x" }, "<Leader>le", function() return require("refactoring").extract_func() end, {
        expr = true,
        desc = "Extract function",
      })
      map({ "n", "x" }, "<Leader>lv", function() return require("refactoring").extract_var() end, {
        expr = true,
        desc = "Extract variable",
      })
      map({ "n", "x" }, "<Leader>ln", function() return require("refactoring").inline_var() end, {
        expr = true,
        desc = "Inline variable",
      })
    end,
  },
  {
    "m4xshen/hardtime.nvim",
    enabled = cfg.optional.hardtime,
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = { max_count = 3, restriction_mode = "block" },
  },
  {
    "obsidian-nvim/obsidian.nvim",
    enabled = cfg.optional.obsidian,
    ft = "markdown",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = function()
      local vault = vim.env.OBSIDIAN_VAULT
      if not vault or vault == "" then
        for _, candidate in ipairs { vim.fn.expand "~/Documents/Main", vim.fn.expand "~/notes" } do
          if vim.fn.isdirectory(candidate .. "/.obsidian") == 1 then
            vault = candidate
            break
          end
        end
      end
      vault = vault or vim.fn.expand "~/Documents/Main"
      return {
        legacy_commands = false,
        ui = { enabled = false },
        workspaces = { { name = vim.fs.basename(vault), path = vault } },
      }
    end,
  },
}
