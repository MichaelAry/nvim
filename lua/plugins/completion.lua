-- Keep AstroNvim's LuaSnip, DAP and lazydev providers and snippet navigation.
return {
  "saghen/blink.cmp",
  opts = {
    keymap = {
      ["<C-y>"] = { "select_and_accept", "fallback" },
      ["<C-e>"] = { "cancel", "fallback" },
    },
    completion = {
      list = { selection = { preselect = false, auto_insert = false } },
      menu = {
        border = "rounded",
        max_height = 10,
        draw = {
          columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 180,
        window = { border = "rounded", max_width = 80, max_height = 18 },
      },
    },
    sources = {
      providers = {
        lsp = { score_offset = 5 },
        buffer = { min_keyword_length = 3, max_items = 6 },
      },
    },
    cmdline = { completion = { menu = { auto_show = function() return vim.fn.getcmdtype() == ":" end } } },
  },
}
