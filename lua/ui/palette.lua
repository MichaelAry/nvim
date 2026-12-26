local black, white = "#000000", "#ffffff"

local palette = {
  black = black,
  white = white,
  syntax = {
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
  },
  ui = {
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
  },
  rainbow = { "#c8c8c8", "#8f8f8f", "#eeeeee", "#777777", "#bfbfbf", "#a0a0a0" },
}

local term = { background = black, foreground = palette.syntax.text, black = black, bright_black = "#797979" }
for name, gray in pairs { red = 205, green = 175, yellow = 200, blue = 150, purple = 190, cyan = 165, white = 225 } do
  term[name] = ("#%06x"):format(gray * 0x010101)
  term["bright_" .. name] = ("#%06x"):format((gray + 30) * 0x010101)
end
palette.term = term

return palette
