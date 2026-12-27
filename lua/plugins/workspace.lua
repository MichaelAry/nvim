-- Adds the workspace keymap prefix (<Leader>s) without overwriting existing maps.
return {
  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      local maps = require("workspace.keymaps").mappings()
      opts.mappings = opts.mappings or {}
      for mode, entries in pairs(maps) do
        opts.mappings[mode] = opts.mappings[mode] or {}
        for lhs, spec in pairs(entries) do
          if opts.mappings[mode][lhs] == nil then
            opts.mappings[mode][lhs] = spec
          end
        end
      end
    end,
  },
}
