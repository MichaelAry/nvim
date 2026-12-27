-- Focused web-development extensions: documentation, annotations, Emmet wrap,
-- npm metadata, schema validation and readable TypeScript diagnostics.
return {
  {
    "b0o/SchemaStore.nvim",
    lazy = false,
    config = function()
      local schemastore = require "schemastore"
      vim.lsp.config("jsonls", {
        settings = {
          json = {
            schemas = schemastore.json.schemas(),
            validate = { enable = true },
          },
        },
      })
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" },
            schemas = schemastore.yaml.schemas(),
          },
        },
      })
    end,
  },
  {
    "dmmulroy/ts-error-translator.nvim",
    lazy = false,
    opts = {
      auto_attach = true,
      servers = { "ts_ls", "vtsls", "typescript-tools" },
    },
  },
  {
    "danymat/neogen",
    cmd = "Neogen",
    keys = {
      { "<Leader>lj", "<Cmd>Neogen<CR>", desc = "Generate JSDoc annotation" },
    },
    opts = { snippet_engine = "luasnip" },
  },
  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    ft = "json",
    cmd = {
      "PackageInfoShow",
      "PackageInfoShowForce",
      "PackageInfoHide",
      "PackageInfoToggle",
      "PackageInfoUpdate",
      "PackageInfoDelete",
      "PackageInfoInstall",
      "PackageInfoChangeVersion",
    },
    keys = {
      {
        "<Leader>lP",
        "<Cmd>PackageInfoShowForce<CR>",
        desc = "Refresh npm dependency versions",
      },
    },
    opts = {
      autostart = true,
      hide_up_to_date = true,
      hide_unstable_versions = false,
      icons = {
        enable = vim.g.icons_enabled ~= false,
        style = { up_to_date = "|  ", outdated = "|  ", invalid = "|  " },
      },
      highlights = {
        up_to_date = { fg = "#757575" },
        outdated = { fg = "#e0e0e0" },
        invalid = { fg = "#ffffff", underline = true },
      },
    },
  },
  {
    "olrtg/nvim-emmet",
    keys = {
      {
        "<Leader>lE",
        function() require("nvim-emmet").wrap_with_abbreviation() end,
        mode = { "n", "x" },
        desc = "Wrap with Emmet abbreviation",
      },
    },
  },
  {
    "luckasRanarison/nvim-devdocs",
    cmd = {
      "DevdocsFetch",
      "DevdocsInstall",
      "DevdocsUninstall",
      "DevdocsUpdate",
      "DevdocsUpdateAll",
      "DevdocsOpen",
      "DevdocsOpenFloat",
      "DevdocsOpenCurrent",
      "DevdocsOpenCurrentFloat",
      "DevdocsToggle",
    },
    keys = {
      { "<Leader>lb", "<Cmd>DevdocsOpenCurrentFloat<CR>", desc = "Open DevDocs for current filetype" },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
      },
    },
    opts = {
      wrap = true,
      filetypes = {
        javascript = { "javascript", "node" },
        javascriptreact = { "javascript", "react" },
        typescript = { "typescript", "node" },
        typescriptreact = { "typescript", "react" },
        html = "html",
        css = "css",
      },
    },
  },
}
