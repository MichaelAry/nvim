-- AstroTheme also uses these keys for semantic tokens, plugins and Heirline.
local black, white = "#000000", "#ffffff"
local syntax = {
  text = "#d6d6d6",
  comment = "#898989",
  mute = "#757575",
  red = "#dddddd",
  orange = "#bebebe",
  yellow = "#e5e5e5",
  green = "#a9a9a9",
  cyan = "#c8c8c8",
  blue = "#eeeeee",
  purple = white,
}
local ui = {
  base = black,
  inactive_base = black,
  tool = black,
  float = "#0c0c0c",
  tabline = "#101010",
  statusline = "#151515",
  winbar = "#a2a2a2",
  split = "#363636",
  border = "#5f5f5f",
  current_line = "#121212",
  selection = "#393939",
  menu_selection = "#424242",
  highlight = "#292929",
  prompt = "#1e1e1e",
  scrollbar = "#777777",
  none_text = "#707070",
  text = "#c8c8c8",
  text_active = white,
  text_inactive = "#909090",
  text_match = white,
  accent = white,
  title = white,
  red = white,
  orange = "#bbbbbb",
  yellow = "#d0d0d0",
  green = "#eeeeee",
  blue = "#c6c6c6",
  purple = "#dfdfdf",
  cyan = "#959595",
}
local term = { background = black, foreground = syntax.text, black = black, bright_black = "#797979" }
for name, gray in pairs { red = 205, green = 175, yellow = 200, blue = 150, purple = 190, cyan = 165, white = 225 } do
  term[name] = ("#%06x"):format(gray * 0x010101)
  term["bright_" .. name] = ("#%06x"):format((gray + 30) * 0x010101)
end

return {
  { "brenoprata10/nvim-highlight-colors", enabled = false },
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
        },
      },
    },
  },
}
