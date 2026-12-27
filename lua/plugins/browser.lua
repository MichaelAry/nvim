-- Embedded web browser integration.
-- The shoji checkout is managed by lazy.nvim and loaded on demand by
-- lua/workspace/browser.lua; no browser process starts at Neovim startup.
return {
  {
    "kunalkushwaha/shoji",
    enabled = function()
      local b = require("config").workspace.browser
      return b.enabled ~= false and b.graphical.enabled ~= false
    end,
    lazy = true,
    build = false,
  },
}
