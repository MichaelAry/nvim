local palette = require "ui.palette"
local black, white = palette.black, palette.white
local syntax, ui, term, rainbow = palette.syntax, palette.ui, palette.term, palette.rainbow

return {
  {
    "brenoprata10/nvim-highlight-colors",
    event = { "User AstroFile", "InsertEnter" },
    cmd = "HighlightColors",
    keys = {
      { "<Leader>uM", "<Cmd>HighlightColors Toggle<CR>", desc = "Toggle color highlighting" },
    },
    specs = {
      {
        "AstroNvim/astrocore",
        opts = function(_, opts)
          -- Keep the user's Zoom shortcut after enabling the plugin spec.
          opts.mappings.n["<Leader>uz"] = {
            function() require("workbench.mode").toggle "zoom" end,
            desc = "Maximize window",
          }
        end,
      },
    },
    opts = {
      render = "virtual",
      virtual_symbol = "■",
      virtual_symbol_suffix = " ",
      enable_named_colors = false,
      enable_tailwind = true,
      enable_var_usage = true,
      exclude_buffer = function(bufnr)
        local buffer = require "astrocore.buffer"
        return buffer.is_large(bufnr) or not buffer.is_valid(bufnr)
      end,
    },
  },
  {
    "AstroNvim/astrotheme",
    opts = function(_, opts)
      local icons = {}
      for name in pairs(require("astrotheme.palettes.astrodark").icon) do
        icons[name] = ui.text
      end
      opts.palettes = { astrodark = { syntax = syntax, ui = ui, term = term, icon = icons } }
    end,
  },
  {
    "AstroNvim/astroui",
    opts = {
      colorscheme = "astrodark",
      status = {
        fallback_colors = {
          fg = syntax.text,
          bg = black,
          dark_bg = ui.statusline,
          white = white,
          grey = ui.text_inactive,
          bright_grey = ui.text,
          dark_grey = ui.none_text,
          red = ui.red,
          bright_red = white,
          green = ui.green,
          blue = ui.blue,
          yellow = ui.yellow,
          bright_yellow = syntax.yellow,
          orange = ui.orange,
          purple = ui.purple,
          bright_purple = white,
        },
      },
      highlights = {
        astrodark = {
          -- Built-in groups that AstroTheme leaves at Neovim defaults.
          DiagnosticDeprecated = { sp = ui.text_inactive, strikethrough = true },
          OkMsg = { fg = ui.green },
          FloatShadow = { bg = black, blend = 80 },
          FloatShadowThrough = { bg = black, blend = 100 },
          NvimInternalError = { fg = black, bg = white, bold = true },
          RedrawDebugClear = { fg = black, bg = white },
          RedrawDebugComposed = { bg = "#444444" },
          RedrawDebugRecompose = { bg = "#777777" },
          NeoTreeModified = { fg = white, bold = true },
          GrugFarResultsAddIndicator = { fg = white, bold = true },
          GrugFarResultsChangeIndicator = { fg = "#cccccc", italic = true },
          GrugFarResultsRemoveIndicator = { fg = "#999999", strikethrough = true },
          FlashLabel = { fg = black, bg = white, bold = true },
          WhichKeyNormal = { bg = "#080808", fg = ui.text },
          WhichKeyBorder = { fg = "#515151", bg = "#080808" },
          WhichKeyTitle = { fg = black, bg = "#e0e0e0", bold = true },
          WhichKey = { fg = white, bold = true },
          WhichKeyGroup = { fg = "#e7e7e7", bold = true },
          WhichKeyDesc = { fg = "#b9b9b9" },
          WhichKeySeparator = { fg = "#707070" },
          WhichKeyValue = { fg = "#969696", italic = true },
          SnacksIndent = { fg = "#242424" },
          SnacksIndentScope = { fg = "#555555" },
          Keyword = { fg = white, bold = true },
          ["@keyword"] = { link = "Keyword" },
          Function = { fg = syntax.blue, bold = true },
          CursorLineNr = { fg = white, bold = true },
          LineNr = { fg = "#757575" },
          Search = { fg = black, bg = "#bfbfbf" },
          CurSearch = { fg = black, bg = white, bold = true },
          MatchParen = { fg = white, bg = "#484848", bold = true, underline = true },
          PmenuSel = { fg = white, bg = ui.menu_selection, bold = true },
          BlinkCmpLabelMatch = { fg = white, bold = true, underline = true },
          BlinkCmpSource = { fg = "#979797" },
          DiagnosticError = { fg = white, bold = true },
          DiagnosticWarn = { fg = ui.yellow, italic = true },
          DiagnosticUnderlineWarn = { sp = ui.yellow, underline = true },
          DiagnosticUnderlineInfo = { sp = ui.blue, underdotted = true },
          DiagnosticUnderlineHint = { sp = ui.cyan, underdashed = true },
          DiffAdd = { bg = "#222222" },
          DiffDelete = { fg = "#979797", bg = "#131313", strikethrough = true },
          DiffChange = { bg = "#191919" },
          DiffText = { bg = "#404040", bold = true },
          -- Grayscale rainbow delimiters
          RainbowDelimiterRed = { fg = rainbow[1] },
          RainbowDelimiterYellow = { fg = rainbow[2] },
          RainbowDelimiterBlue = { fg = rainbow[3] },
          RainbowDelimiterOrange = { fg = rainbow[4] },
          RainbowDelimiterGreen = { fg = rainbow[5] },
          RainbowDelimiterViolet = { fg = rainbow[6] },
          RainbowDelimiterCyan = { fg = rainbow[3] },
          -- render-markdown.nvim
          RenderMarkdownH1 = { fg = white, bold = true },
          RenderMarkdownH2 = { fg = "#e6e6e6", bold = true },
          RenderMarkdownH3 = { fg = "#d6d6d6", bold = true },
          RenderMarkdownH4 = { fg = "#c6c6c6", bold = true },
          RenderMarkdownH5 = { fg = "#b6b6b6", bold = true },
          RenderMarkdownH6 = { fg = "#a6a6a6", bold = true },
          RenderMarkdownH1Bg = { bg = "#1d1d1d" },
          RenderMarkdownH2Bg = { bg = "#191919" },
          RenderMarkdownH3Bg = { bg = "#151515" },
          RenderMarkdownH4Bg = { bg = "#121212" },
          RenderMarkdownH5Bg = { bg = "#101010" },
          RenderMarkdownH6Bg = { bg = "#0c0c0c" },
          RenderMarkdownBullet = { fg = ui.text_inactive },
          RenderMarkdownQuote = { fg = ui.text_inactive, italic = true },
          RenderMarkdownCode = { bg = "#141414" },
          RenderMarkdownCodeInline = { fg = "#dfdfdf", bg = "#1a1a1a" },
          RenderMarkdownDash = { fg = ui.border },
          RenderMarkdownTodo = { fg = white, bold = true },
          -- trouble.nvim
          TroubleNormal = { fg = ui.text, bg = black },
          TroubleNormalNC = { fg = ui.text, bg = black },
          TroubleFilename = { fg = white, bold = true },
          TroubleDirectory = { fg = ui.blue },
          TroubleCount = { fg = white, bold = true },
          TroubleCode = { fg = ui.text_inactive },
          TroubleSource = { fg = ui.none_text, italic = true },
          -- Markdown preview / HTTP
          KulalaHeader = { fg = white, bold = true },
          KulalaBody = { fg = ui.text },
        },
      },
    },
  },
}
