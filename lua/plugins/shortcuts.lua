local function jump() require("flash").jump() end
local function run() require("workbench.run").start(false) end
local function pins()
  local harpoon = require "harpoon"
  harpoon.ui:toggle_quick_menu(harpoon:list())
end

local normal = {
  ["<Leader>j"] = { jump, desc = "Flash jump" },
  ["<Leader>J"] = { function() require("flash").treesitter() end, desc = "Flash syntax selection" },
  ["<Leader>m"] = { desc = "Bookmarks" },
  ["<Leader>ma"] = { function() require("harpoon"):list():add() end, desc = "Pin file" },
  ["<Leader>md"] = { function() require("harpoon"):list():remove() end, desc = "Unpin file" },
  ["<Leader>mm"] = { pins, desc = "Edit pinned files" },
  ["<Leader>yy"] = { function() require("workbench.history").paste() end, desc = "Paste recent yank" },
  ["<Leader>yc"] = { function() require("workbench.history").clear() end, desc = "Clear yank history" },
  ["<Leader>fR"] = { "<Cmd>GrugFar<CR>", desc = "Search and replace in project" },
  ["<Leader>gD"] = { "<Cmd>DiffviewOpen<CR>", desc = "Diff and resolve conflicts" },
  ["<Leader>gH"] = { "<Cmd>DiffviewFileHistory %<CR>", desc = "File history" },
  ["<Leader>gX"] = { "<Cmd>DiffviewClose<CR>", desc = "Close Diffview" },
  ["<Leader>r"] = { desc = "Run and build" },
  ["<Leader>rr"] = { run, desc = "Run current file" },
  ["<F8>"] = { run, desc = "Run current file" },
  ["<Leader>rb"] = { function() require("workbench.run").start(true) end, desc = "Build or check current file" },
  ["<Leader>rp"] = { "<Cmd>OverseerRun<CR>", desc = "Choose project task" },
  ["<Leader>rt"] = { "<Cmd>OverseerToggle<CR>", desc = "Task list" },
  ["<Leader>ra"] = { "<Cmd>OverseerTaskAction<CR>", desc = "Task actions" },
  ["<Leader>T"] = { desc = "Tests" },
  ["<Leader>Tn"] = { function() require("neotest").run.run() end, desc = "Run nearest test" },
  ["<Leader>Tf"] = { function() require("neotest").run.run(vim.fn.expand "%") end, desc = "Test file" },
  ["<Leader>Tl"] = { function() require("neotest").run.run_last() end, desc = "Repeat tests" },
  ["<Leader>Ts"] = { function() require("neotest").summary.toggle() end, desc = "Test summary" },
  ["<Leader>To"] = { function() require("neotest").output.open { enter = true } end, desc = "Test output" },
  ["<Leader>Tx"] = { function() require("neotest").run.stop() end, desc = "Stop tests" },
  ["<Leader>uT"] = { function() require("treesitter-context").toggle() end, desc = "Toggle code context" },
  ["<Leader>xD"] = { function() require("snacks").picker.diagnostics() end, desc = "Project diagnostics" },
  ["<Leader>xd"] = { function() require("snacks").picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
  ["<Leader>pB"] = { "<Cmd>ConfigBackup<CR>", desc = "Back up configuration" },
  ["<Leader>pp"] = { "<Cmd>Lazy profile<CR>", desc = "Profile plugin startup" },
}
for index = 1, 5 do
  normal["<Leader>" .. index] = {
    function() require("harpoon"):list():select(index) end,
    desc = "Jump to pin " .. index,
  }
end

-- Neovim 0.13 supplies native cursors and preserves regular editing commands.
if vim.fn.has "nvim-0.13" == 1 then
  normal["<Leader>mw"] = { "zq*", desc = "Cursors on matching words" }
  normal["<Leader>mn"] = { "zqgn", desc = "Cursors on search matches" }
  normal["<Leader>mc"] = { "<C-L>", desc = "Clear cursors" }
  normal["<Leader>mu"] = { "gQ", desc = "Restore cursors" }
end

return {
  "AstroNvim/astrocore",
  opts = {
    mappings = {
      n = normal,
      x = {
        ["<Leader>j"] = { jump, desc = "Flash jump" },
        ["<Leader>fR"] = {
          function() require("grug-far").open { visualSelectionUsage = "prefill-search" } end,
          desc = "Replace selection in project",
        },
      },
    },
  },
}
