local ls = require "luasnip"

local s, t, i = ls.snippet, ls.text_node, ls.insert_node

local M = {}

local function javascript_common()
  return {
    s("clg", { t "console.log(", i(1), t ")" }),
    s("cer", { t "console.error(", i(1), t ")" }),
    s("ctb", { t "console.table(", i(1), t ")" }),
    s("ael", {
      i(1, "element"),
      t ".addEventListener(",
      i(2, '"click"'),
      t ", (event) => {",
      t { "", "\t" },
      i(3),
      t { "", "})" },
    }),
    s("afn", {
      t "(",
      i(1, "args"),
      t ") => {",
      t { "", "\t" },
      i(2),
      t { "", "}" },
    }),
    s("asfn", {
      t "async (",
      i(1, "args"),
      t ") => {",
      t { "", "\t" },
      i(2),
      t { "", "}" },
    }),
    s("fetch", {
      t "const response = await fetch(",
      i(1, '"https://example.com"'),
      t ");",
      t { "", 'if (!response.ok) throw new Error("Request failed: " + response.status);', "const " },
      i(2, "data"),
      t " = await response.json();",
    }),
    s("express", {
      t { 'const express = require("express")', "", "const app = express()", "", 'app.get("/", (req, res) => {', "  res.send(" },
      i(1, '"Hello World"'),
      t { ")", "})", "", "const port = " },
      i(2, "3000"),
      t { "", "app.listen(port, () => console.log(`Server: http://localhost:${port}`))" },
    }),
  }
end

local function react_common(typed)
  local useState
  if typed then
    useState = s("ust", {
      t "const [",
      i(1, "state"),
      t ", ",
      i(2, "setState"),
      t "] = useState<",
      i(3, "string"),
      t ">(",
      i(4),
      t ")",
    })
  else
    useState = s("ust", {
      t "const [",
      i(1, "state"),
      t ", ",
      i(2, "setState"),
      t "] = useState(",
      i(3),
      t ")",
    })
  end
  return {
    useState,
    s("uef", {
      t "useEffect(() => {",
      t { "", "\t" },
      i(1),
      t { "", "}, [" },
      i(2),
      t "])",
    }),
    s("urf", {
      t "const ",
      i(1, "ref"),
      t " = useRef(",
      i(2, "null"),
      t ")",
    }),
  }
end

local function without_duplicate_console_snippets(snippets)
  -- friendly-snippets also provides clg/cer for React buffers.
  return vim.tbl_filter(function(snip) return snip.trigger ~= "clg" and snip.trigger ~= "cer" end, snippets)
end

function M.javascript() return javascript_common() end

function M.javascriptreact()
  local snippets = without_duplicate_console_snippets(javascript_common())
  vim.list_extend(snippets, react_common(false))
  return snippets
end

function M.typescript()
  local snippets = javascript_common()
  vim.list_extend(snippets, {
    s("tc", {
      t "try {",
      t { "", "\t" },
      i(1),
      t { "", "} catch (error) {" },
      t { "", "\t" },
      i(2),
      t { "", "}" },
    }),
  })
  return snippets
end

function M.typescriptreact()
  local snippets = without_duplicate_console_snippets(javascript_common())
  vim.list_extend(snippets, react_common(true))
  vim.list_extend(snippets, {
    s("tc", {
      t "try {",
      t { "", "\t" },
      i(1),
      t { "", "} catch (error) {" },
      t { "", "\t" },
      i(2),
      t { "", "}" },
    }),
  })
  return snippets
end

return M
