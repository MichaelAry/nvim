if vim.lsp.document_color then vim.lsp.document_color.enable(false) end

vim.filetype.add {
  filename = {
    ["compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
}

-- Physical QWERTY positions for Russian letters, including shifted symbols.
-- Leave literal input, search strings and mapping expansions alone.
vim.o.langremap = false
vim.o.langmap =
  [[ёйцукенгшщзхъфывапролджэячсмитьбю;`qwertyuiop[]asdfghjkl\;'zxcvbnm\,.,ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ;~QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>]]

local group = vim.api.nvim_create_augroup("Workbench", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() require("workbench.history").record() end,
})
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = { "LazyUpdatePre", "LazySyncPre" },
  callback = function() require("workbench.session").backup() end,
})
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  once = true,
  callback = function()
    vim.schedule(function() require("workbench.session").restore() end)
  end,
})
vim.api.nvim_create_user_command("ConfigBackup", function() require("workbench.session").backup() end, {})
