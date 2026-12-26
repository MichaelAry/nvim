return {
  { "folke/flash.nvim", lazy = true, opts = { modes = { search = { enabled = false }, char = { enabled = false } } } },
  { "ThePrimeagen/harpoon", branch = "harpoon2", lazy = true, opts = {} },
  { "MagicDuck/grug-far.nvim", cmd = "GrugFar", opts = {} },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    opts = function()
      -- Keep Space b/c/e for buffers and Neo-tree even in a diff.
      local keys = vim.deepcopy(require("diffview.config").defaults.keymaps)
      keys.disable_defaults = true
      for _, maps in pairs(keys) do
        if type(maps) == "table" then
          for _, map in ipairs(maps) do
            map[2] = map[2]:gsub("^<leader>", "<localleader>")
          end
        end
      end
      return {
        keymaps = keys,
        file_panel = { win_config = { position = "right" } },
        view = { merge_tool = { layout = "diff3_mixed", winbar_info = true } },
      }
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "User AstroFile",
    opts = {
      max_lines = 3,
      min_window_height = 18,
      line_numbers = false,
      on_attach = function(buf) return vim.bo[buf].buftype == "" and not require("astrocore.buffer").is_large(buf) end,
    },
  },
  { "stevearc/overseer.nvim", cmd = { "OverseerRun", "OverseerToggle", "OverseerTaskAction" }, opts = {} },
  { "mfussenegger/nvim-jdtls", lazy = true },
  {
    "nvim-neotest/neotest",
    lazy = true,
    config = function()
      require("neotest").setup {
        discovery = { concurrent = 2 },
        adapters = {
          require "neotest-python" { python = require "workbench.python" },
          require "neotest-go",
          require "neotest-rust",
          require "neotest-dotnet",
          require "neotest-vitest",
          require "neotest-jest",
        },
      }
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "nvim-neotest/neotest-go",
      "rouge8/neotest-rust",
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
      "Issafalcon/neotest-dotnet",
    },
  },
}
