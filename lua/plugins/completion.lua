-- Large, documentation-first completion for web development.
return {
  "saghen/blink.cmp",
  opts = {
    keymap = {
      ["<C-y>"] = { "select_and_accept", "fallback" },
      ["<C-e>"] = { "cancel", "fallback" },
      ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
    },
    completion = {
      list = { selection = { preselect = true, auto_insert = false } },
      menu = {
        border = "rounded",
        max_height = 16,
        draw = {
          columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 60,
        update_delay_ms = 50,
        treesitter_highlighting = true,
        window = {
          border = "rounded",
          max_width = 112,
          max_height = 30,
          desired_min_width = 72,
          desired_min_height = 12,
          scrollbar = true,
        },
      },
      ghost_text = {
        enabled = true,
        show_with_selection = true,
        show_without_selection = true,
        show_with_menu = true,
        show_without_menu = false,
      },
    },
    signature = {
      enabled = true,
      trigger = {
        enabled = true,
        show_on_keyword = false,
        show_on_trigger_character = true,
        show_on_insert_on_trigger_character = true,
        show_on_accept_on_trigger_character = true,
      },
      window = {
        border = "rounded",
        max_width = 112,
        max_height = 24,
        show_documentation = true,
        treesitter_highlighting = true,
      },
    },
    sources = {
      providers = {
        lsp = { score_offset = 10 },
        snippets = { score_offset = 5 },
        buffer = { min_keyword_length = 3, max_items = 6, score_offset = -2 },
      },
    },
    cmdline = { completion = { menu = { auto_show = function() return vim.fn.getcmdtype() == ":" end } } },
  },
}
