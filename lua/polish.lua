local cfg = require "config"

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
if cfg.editor.russian_layout then
  vim.o.langmap =
    [[ёйцукенгшщзхъфывапролджэячсмитьбю;`qwertyuiop[]asdfghjkl\;'zxcvbnm\,.,ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ;~QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>]]
end

local group = vim.api.nvim_create_augroup("Workbench", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() require("workbench.history").record() end,
})
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = { "LazyUpdatePre", "LazySyncPre" },
  callback = function()
    if cfg.backups.enabled then require("workbench.backup").create() end
  end,
})
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  once = true,
  callback = function()
    vim.schedule(function()
      if cfg.editor.auto_restore_session then require("workbench.session").restore() end
      require("workbench.projects").record()
    end)
  end,
})

if cfg.ui.auto_resize_windows then
  vim.api.nvim_create_autocmd({ "WinEnter", "VimResized" }, {
    group = group,
    callback = function()
      vim.schedule(function()
        if #vim.api.nvim_tabpage_list_wins(0) <= 1 then return end
        if vim.api.nvim_win_get_config(0).relative ~= "" then return end
        if vim.bo.buftype ~= "" then return end
        local ok, type = pcall(vim.fn.getcmdtype)
        if ok and type ~= "" then return end
        pcall(vim.cmd, "wincmd =")
      end)
    end,
    desc = "Equalize windows on focus or resize",
  })
end

require("workbench.backup").setup()
require("core.health").setup()
require("workbench.build").setup()
require("workbench.projects").setup()
require("workbench.web").setup()
require("workbench.python").setup()
require("workspace").setup()
