local function jump() require("flash").jump() end
local function run() require("workbench.run").start(false) end
local function pins()
  local harpoon = require "harpoon"
  harpoon.ui:toggle_quick_menu(harpoon:list())
end
local function notify(title, msg)
  vim.notify(msg, vim.log.levels.INFO, { title = title })
end
local function kulala(method)
  local ok, module = pcall(require, "kulala")
  if not ok then return vim.notify("Kulala is unavailable or the buffer is not an HTTP file", vim.log.levels.WARN) end
  module[method]()
end
local function coverage_toggle()
  if vim.fn.exists ":CoverageToggle" == 1 then
    vim.cmd "CoverageToggle"
  else
    vim.notify("Coverage is not loaded yet (run :Coverage or generate test coverage data)", vim.log.levels.INFO)
  end
end
local function toggle_blame()
  local ok, gitsigns = pcall(require, "gitsigns")
  if ok then
    gitsigns.toggle_current_line_blame()
  else
    vim.notify("Gitsigns is unavailable in this buffer", vim.log.levels.INFO)
  end
end
local function markdown_preview()
  if vim.fn.exists ":MarkdownPreviewToggle" == 1 then
    vim.cmd "MarkdownPreviewToggle"
  else
    vim.notify("Open a Markdown file and try again", vim.log.levels.INFO)
  end
end
local function mdn()
  local query = vim.fn.input("MDN search: ", vim.fn.expand "<cword>")
  query = vim.trim(query)
  if query == "" then return end
  vim.ui.open("https://developer.mozilla.org/en-US/search?q=" .. require("workspace.utils").urlencode(query))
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
  ["<Leader>gB"] = { toggle_blame, desc = "Toggle line blame" },
  ["<Leader>ga"] = { function() require("workbench.git").line_history() end, desc = "Line or selection history" },
  ["<Leader>gw"] = { function() require("workbench.git").worktrees() end, desc = "Switch worktree" },
  ["<Leader>gW"] = { function() require("workbench.git").worktree_add() end, desc = "Create worktree" },
  ["<Leader>gv"] = { function() require("workbench.git").compare() end, desc = "Compare with branch" },
  ["<Leader>r"] = { desc = "Run and build" },
  ["<Leader>rr"] = { run, desc = "Run current file" },
  ["<Leader>rR"] = { function() require("workbench.build").run_with_args() end, desc = "Run with arguments" },
  ["<F8>"] = { run, desc = "Run current file" },
  ["<S-F8>"] = { function() require("workbench.build").run() end, desc = "Run project" },
  ["<C-F8>"] = { function() require("workbench.run").restart_last() end, desc = "Repeat last task" },
  ["<Leader>rb"] = { function() require("workbench.run").start(true) end, desc = "Build or check current file" },
  ["<Leader>rB"] = { function() require("workbench.build").build() end, desc = "Build project" },
  ["<Leader>rA"] = { function() require("workbench.build").start "asan" end, desc = "Build with ASan/UBSan" },
  ["<Leader>rk"] = { function() require("workbench.build").clippy() end, desc = "Clippy" },
  ["<Leader>rc"] = { function() require("workbench.build").clean() end, desc = "Clean build artifacts" },
  ["<Leader>rs"] = { function() require("workbench.run").stop() end, desc = "Stop processes" },
  ["<Leader>rl"] = { function() require("workbench.run").restart_last() end, desc = "Repeat last task" },
  ["<Leader>ro"] = { function() require("workbench.run").show_output() end, desc = "Show last output" },
  ["<Leader>re"] = { function() require("workbench.run").select_env() end, desc = "Choose environment file" },
  ["<Leader>ri"] = { function() require("workbench.run").select_input() end, desc = "Choose standard input file" },
  ["<Leader>rw"] = { function() require("workbench.web").start() end, desc = "Web page preview" },
  ["<Leader>rW"] = { function() require("workbench.web").stop() end, desc = "Stop web preview" },
  ["<Leader>rv"] = { function() require("workbench.web").open() end, desc = "Open web preview" },
  ["<Leader>rV"] = { function() require("workbench.web").restart() end, desc = "Restart web preview" },
  ["<Leader>rm"] = { markdown_preview, desc = "Markdown preview" },
  ["<Leader>lm"] = { mdn, desc = "Search MDN documentation" },
  ["<Leader>lo"] = {
    function()
      vim.lsp.buf.code_action {
        apply = true,
        context = { only = { "source.organizeImports" }, diagnostics = {} },
      }
    end,
    desc = "Organize imports",
  },
  ["<Leader>lp"] = { function() require("workbench.python").select() end, desc = "Choose Python environment" },
  ["<Leader>rp"] = { "<Cmd>OverseerRun<CR>", desc = "Choose project task" },
  ["<Leader>rt"] = { "<Cmd>OverseerToggle<CR>", desc = "Task list" },
  ["<Leader>ra"] = { "<Cmd>OverseerTaskAction<CR>", desc = "Task actions" },
  ["<Leader>T"] = { desc = "Tests" },
  ["<Leader>Tn"] = { function() require("neotest").run.run() end, desc = "Run nearest test" },
  ["<Leader>Tf"] = { function() require("neotest").run.run(vim.fn.expand "%") end, desc = "Test file" },
  ["<Leader>Ta"] = { function() require("neotest").run.run(vim.fn.getcwd()) end, desc = "Run all project tests" },
  ["<Leader>Td"] = { function() require("neotest").run.run { strategy = "dap" } end, desc = "Debug nearest test" },
  ["<Leader>Tl"] = { function() require("neotest").run.run_last() end, desc = "Repeat tests" },
  ["<Leader>Tw"] = { function() require("neotest").watch.toggle(vim.fn.expand "%") end, desc = "Watch tests" },
  ["<Leader>Tc"] = { coverage_toggle, desc = "Show coverage" },
  ["<Leader>Ts"] = { function() require("neotest").summary.toggle() end, desc = "Test summary" },
  ["<Leader>To"] = { function() require("neotest").output.open { enter = true } end, desc = "Test output" },
  ["<Leader>Tx"] = { function() require("neotest").run.stop() end, desc = "Stop tests" },
  ["<Leader>uT"] = { function() require("treesitter-context").toggle() end, desc = "Toggle code context" },
  ["<Leader>xD"] = { function() require("snacks").picker.diagnostics() end, desc = "Project diagnostics" },
  ["<Leader>xd"] = { function() require("snacks").picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
  ["<Leader>xt"] = { "<Cmd>Trouble diagnostics toggle<CR>", desc = "Trouble diagnostics" },
  ["<Leader>D"] = { "<Cmd>DBUIToggle<CR>", desc = "Database UI" },
  ["<Leader>pB"] = { "<Cmd>ConfigBackup<CR>", desc = "Back up configuration" },
  ["<Leader>pp"] = { "<Cmd>Lazy profile<CR>", desc = "Profile plugin startup" },
  ["<Leader>P"] = { desc = "Projects" },
  ["<Leader>Pp"] = { function() require("workbench.projects").pick() end, desc = "Pick project" },
  ["<Leader>Pr"] = { function() require("workbench.projects").recent() end, desc = "Recent projects" },
  ["<Leader>Pa"] = { function() require("workbench.projects").add_favorite() end, desc = "Add to favorites" },
  ["<Leader>Pd"] = { function() require("workbench.projects").remove_favorite() end, desc = "Remove from favorites" },
  ["<Leader>Ps"] = { function() require("workbench.projects").save_session() end, desc = "Save project session" },
  ["<Leader>Pc"] = { function() require("workbench.projects").close() end, desc = "Close project" },
  ["<Leader>Pi"] = { function() notify("Project", require("workbench.projects").info()) end, desc = "Project information" },
  ["<Leader>Pt"] = { function() require("workbench.projects").terminal() end, desc = "Project terminal" },
  ["<Leader>H"] = { desc = "HTTP" },
  ["<Leader>Hr"] = { function() kulala "run" end, desc = "Run request" },
  ["<Leader>Ha"] = { function() kulala "run_all" end, desc = "Run all file requests" },
  ["<Leader>Hl"] = { function() kulala "replay" end, desc = "Replay request" },
  ["<Leader>He"] = { function() kulala "set_selected_env" end, desc = "HTTP environment" },
  ["<Leader>Ho"] = { function() kulala "toggle_view" end, desc = "Response headers" },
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
        ["<Leader>ga"] = { function() require("workbench.git").line_history() end, desc = "Selection history" },
      },
    },
  },
}
