local interactive = not vim.tbl_contains(vim.v.argv, "--headless")
local save = { "<Cmd>update<CR>", desc = "Save changes" }
local function zen() require("workbench.mode").toggle "zen" end

return {
  "AstroNvim/astrocore",
  opts = {
    -- Batch commands should never replace the last interactive session.
    sessions = { autosave = { last = interactive, cwd = interactive } },
    features = { large_buf = { size = 1024 * 1024, lines = 30000, line_length = 1000 } },
    diagnostics = {
      virtual_text = { spacing = 2, source = "if_many" },
      float = { border = "rounded" },
    },
    options = {
      opt = {
        background = "dark",
        scrolloff = 6,
        sidescrolloff = 8,
        wrap = true,
        linebreak = true,
        breakindent = true,
        updatetime = 220,
        splitkeep = "screen",
        inccommand = "split",
        wildignorecase = true,
      },
    },
    autocmds = {
      prose_wrap = {
        {
          event = "FileType",
          pattern = { "markdown", "text", "gitcommit" },
          callback = function() vim.wo[0][0].wrap = true end,
          desc = "Soft wrap prose",
        },
      },
    },
    mappings = {
      n = {
        ["<C-S>"] = save,
        ["<C-Q>"] = { "<Cmd>confirm quit<CR>", desc = "Quit window safely" },
        ["<Leader>uZ"] = { zen, desc = "Toggle Zen" },
        ["<Leader>z"] = { zen, desc = "Toggle Zen" },
        ["<Leader>Z"] = { function() require("workbench.mode").toggle "focus" end, desc = "Toggle Focus" },
        ["<Leader>uz"] = { function() require("workbench.mode").toggle "zoom" end, desc = "Maximize window" },
        ["<Leader><Space>"] = { function() require("snacks").picker.smart() end, desc = "Recent and project files" },
        ["<Leader>,"] = { function() require("snacks").picker.buffers() end, desc = "Switch buffer" },
        ["<Leader>fj"] = { function() require("snacks").picker.jumps() end, desc = "Jump history" },
        ["<Leader>fq"] = { function() require("snacks").picker.qflist() end, desc = "Search quickfix" },
        ["<Leader>fB"] = { function() require("snacks").picker.grep_buffers() end, desc = "Grep open buffers" },
        ["<Leader>."] = { function() require("snacks").scratch() end, desc = "Toggle scratch buffer" },
        ["<Leader>f."] = { function() require("snacks").scratch.select() end, desc = "Find scratch buffers" },
        ["<Leader>yp"] = { function() vim.fn.setreg("+", vim.fn.expand "%:p") end, desc = "Copy file path" },
        ["<Leader>a"] = { desc = "Align" },
        ["<Leader>y"] = { desc = "Copy" },
      },
      v = { ["<Leader>l"] = { desc = "Language tools" } },
      i = { ["<C-S>"] = save },
      x = {
        ["<C-S>"] = save,
        ["<"] = { "<gv", desc = "Indent left and reselect" },
        [">"] = { ">gv", desc = "Indent right and reselect" },
      },
    },
  },
}
