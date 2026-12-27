-- Only label mappings that AstroNvim actually provides for the current mode.
-- This keeps the picker and which-key in sync, including optional LSP actions.
local groups = {
  a = { "󰉶", "Align" },
  b = { "󰓩", "Buffers" },
  bs = { "󰒺", "Sort" },
  d = { "", "Debug" },
  f = { "", "Find" },
  g = { "󰊢", "Git" },
  H = { "󰖟", "HTTP" },
  l = { "", "Code & LSP" },
  m = { "", "Marks & cursors" },
  p = { "󰏖", "Plugins" },
  P = { "󰉋", "Projects" },
  r = { "", "Run & build" },
  S = { "󰆓", "Sessions" },
  t = { "", "Terminal" },
  T = { "󰙨", "Tests" },
  u = { "󰒓", "Options" },
  v = { "Aa", "Text case" },
  x = { "", "Diagnostics" },
  y = { "", "Copy" },
}

local labels = {
  ["<Space>"] = "Quick access", [","] = "Buffer list", ["."] = "Scratch buffer", ["/"] = "Toggle comment",
  c = "Close buffer", C = "Force close buffer", D = "Database", e = "Explorer", h = "Home screen",
  j = "Flash jump", J = "Select syntax node", n = "New file", o = "Focus file tree",
  q = "Close window", Q = "Quit Neovim", R = "Rename file", w = "Save", z = "Zen", Z = "Focus",
  aa = "Align", aA = "Align with preview",
  bb = "Pick buffer by label", bd = "Close buffer by label", bp = "Previous buffer",
  bc = "Keep current only", bC = "Close all", bl = "Close to the left", br = "Close to the right",
  ["b|"] = "Split vertically", ["b\\"] = "Split horizontally",
  bse = "By extension", bsi = "By number", bsm = "By modification", bsp = "By full path", bsr = "By relative path",
  db = "Toggle breakpoint · F9", dB = "Clear breakpoints", dC = "Conditional breakpoint · Shift-F9",
  dc = "Start / continue · F5", dp = "Pause · F6", dr = "Restart · Ctrl-F5",
  di = "Step into · F11", ["do"] = "Step over · F10", dO = "Step out · Shift-F11", ds = "Run to cursor",
  dE = "Evaluate expression", dh = "Value under cursor", dq = "Close session",
  dQ = "Terminate · Shift-F5", dR = "Toggle REPL", du = "Debugger UI",
  ["f'"] = "Marks", ["f."] = "Scratch buffers", ["f<CR>"] = "Resume previous search",
  fa = "Neovim config", fb = "Buffers", fB = "Grep open buffers", fc = "Word under cursor", fC = "Commands",
  ff = "Files", fF = "All files", fg = "Git files", fh = "Help", fj = "Jump history", fk = "Keymaps",
  fl = "File lines", fm = "Man pages", fn = "Notifications", fo = "Recent files", fO = "Recent files in cwd",
  fp = "Projects", fq = "Quickfix list", fr = "Registers", fR = "Replace in project", fs = "Smart picker",
  ft = "Color schemes", fT = "TODO comments", fu = "Undo history", fw = "Grep project", fW = "Grep all files",
  gb = "Branches", gc = "Repository commits", gC = "File commits", gD = "Changes & conflicts",
  gg = "LazyGit", gH = "File history", go = "Open in browser", gt = "Git status", gT = "Git stash", gX = "Close Diffview",
  gB = "Toggle line blame", ga = "Line history", gw = "Switch worktree", gW = "Create worktree", gv = "Compare with branch",
  Hr = "Run request", Ha = "Run all requests", Hl = "Replay request", He = "HTTP environment", Ho = "Response headers",
  la = "Code actions", lA = "Source actions", ld = "Diagnostic under cursor", lD = "Search diagnostics",
  lb = "DevDocs reference", lE = "Emmet wrap", lj = "Generate JSDoc", lm = "Search MDN", lP = "Package versions",
  le = "Extract function", lv = "Extract variable", ln = "Inline variable", lo = "Organize imports", lp = "Python environment",
  lf = "Format", lG = "Workspace symbols", lh = "Signature help", li = "LSP servers", lI = "none-ls sources",
  ll = "Refresh CodeLens", lL = "Run CodeLens", lr = "Rename symbol", lR = "Find references",
  ls = "Document symbols", lS = "Symbols outline",
  ma = "Pin file", md = "Unpin file", mm = "Pinned files", mw = "Cursors on word matches",
  mn = "Cursors on search matches", mc = "Clear cursors", mu = "Restore cursors",
  pa = "Update everything", pB = "Backup configuration", pi = "Install plugins", pm = "Mason tools",
  pM = "Update Mason tools", pp = "Startup profile", ps = "Plugin status", pS = "Sync plugins",
  pu = "Check updates", pU = "Update plugins",
  Pp = "Pick project", Pr = "Recent projects", Pa = "Add to favorites", Pd = "Remove from favorites",
  Ps = "Save session", Pc = "Close project", Pi = "Project info", Pt = "Project terminal",
  ra = "Task actions", rb = "Build / check file", rp = "Project tasks", rr = "Run file · F8", rt = "Task list",
  rR = "Run with arguments", rB = "Build project", rA = "Build with ASan/UBSan", rk = "Clippy", rc = "Clean build", rs = "Stop processes",
  rl = "Repeat last task", ro = "Show last output", re = "Task environment", ri = "Standard input", rw = "Web preview", rW = "Stop web preview",
  rv = "Open web preview", rV = "Restart web preview", rm = "Markdown preview",
  ["S."] = "Restore directory session", Sd = "Delete session", SD = "Delete directory session", Sf = "Load session",
  SF = "Directory sessions", Sl = "Last session", Ss = "Save session", SS = "Save directory session", St = "Save tab session",
  tf = "Floating terminal", th = "Horizontal terminal", tv = "Vertical terminal", tl = "LazyGit", tn = "Node.js terminal", tp = "Python terminal",
  Tf = "Test file", Tl = "Repeat test run", Tn = "Nearest test", To = "Test output", Ts = "Test summary", Tx = "Stop tests",
  Ta = "All project tests", Td = "Debug test", Tw = "Watch tests", Tc = "Coverage",
  ["u>"] = "Fold column", ["u?"] = "Automatic signature help", ["u|"] = "Indent guides",
  ua = "Autopairs", uA = "Rooter autochdir", ub = "Toggle background",
  uc = "Completion · buffer", uC = "Completion · global", ud = "Diagnostics", uD = "Dismiss notifications",
  uf = "Autoformat · buffer", uF = "Autoformat · global", ug = "Sign column", uh = "Inlay hints · buffer", uH = "Inlay hints · global",
  ui = "Indent settings", ul = "Statusline", uL = "CodeLens", un = "Line numbers", uN = "Notifications",
  up = "Paste mode", ur = "Reference highlighting", us = "Spellcheck", uS = "Conceal",
  ut = "Tabline", uT = "Code context", uu = "URL highlighting", uv = "Virtual text",
  uV = "Virtual lines", uw = "Line wrap", uy = "Syntax highlighting", uY = "LSP semantic tokens", uM = "Color highlighting",
  uz = "Maximize window", uZ = "Zen",
  xd = "Buffer diagnostics", xD = "Project diagnostics", xl = "Location list", xq = "Quickfix", xt = "Trouble diagnostics",
  yc = "Clear yank history", yp = "Copy file path", yy = "Paste from yank history",
}
for i = 1, 5 do labels[tostring(i)] = "Pin " .. i end

local visual = { fR = "Replace selection", dE = "Evaluate selection", lf = "Format selection" }

return function(_, opts)
  for mode, maps in pairs(opts.mappings or {}) do
    if mode == "n" or mode == "x" or mode == "v" then
      for lhs, map in pairs(maps) do
        local key = lhs:match("^<Leader>(.+)") or lhs:match("^<Space>(.+)")
        if key and type(map) == "table" then
          local group = groups[key]
          if group and not map[1] then
            local glyph = vim.g.icons_enabled == false and ">" or group[1]
            map.desc = glyph .. "  " .. group[2]
          else
            map.desc = (mode ~= "n" and visual[key]) or labels[key] or map.desc
          end
        end
      end
    end
  end
end
