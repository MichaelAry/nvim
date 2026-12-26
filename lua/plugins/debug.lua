-- Keep AstroNvim's DAP mappings, UI and launch.json support. Only fill the
-- missing adapters and override configurations which need project context.
return {
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = {
      handlers = {
        codelldb = function(config)
          for _, launch in ipairs(config.configurations) do
            if launch.request == "launch" then
              launch.program = function()
                local bin = require("workbench.run").cache(vim.api.nvim_buf_get_name(0)) .. "/program"
                local path = vim.fn.executable(bin) == 1 and bin or vim.fn.getcwd() .. "/"
                return vim.fn.input("Executable: ", path, "file")
              end
            end
          end
          require("mason-nvim-dap").default_setup(config)
        end,
        python = function(config)
          config.configurations[1].pythonPath = function() return require "workbench.python"() end
          require("mason-nvim-dap").default_setup(config)
        end,
        bash = function(config)
          config.filetypes = { "sh", "bash" }
          require("mason-nvim-dap").default_setup(config)
        end,
        delve = function(config)
          config.configurations[1].program = "${fileDirname}"
          require("mason-nvim-dap").default_setup(config)
        end,
        firefox = function(config)
          config.filetypes = { "html", "css" }
          config.configurations = {
            {
              type = "firefox",
              request = "launch",
              name = "Firefox: local page",
              firefoxExecutable = vim.fn.exepath "firefox",
              file = function()
                if vim.bo.filetype == "html" then return vim.fn.expand "%:p" end
                return vim.fn.input("HTML entry point: ", vim.fn.expand "%:p:h" .. "/index.html", "file")
              end,
            },
            {
              type = "firefox",
              request = "launch",
              name = "Firefox: development server",
              firefoxExecutable = vim.fn.exepath "firefox",
              webRoot = "${workspaceFolder}",
              url = function() return vim.fn.input("URL: ", "http://localhost:3000") end,
            },
          }
          require("mason-nvim-dap").default_setup(config)
        end,
        js = function()
          local dap = require "dap"
          local adapter = {
            type = "server",
            host = "127.0.0.1",
            port = "${port}",
            executable = { command = "js-debug-adapter", args = { "${port}" } },
          }
          dap.adapters["pwa-node"] = adapter
          dap.adapters.node = adapter
          for _, ft in ipairs { "javascript", "typescript", "javascriptreact", "typescriptreact" } do
            dap.configurations[ft] = {
              {
                type = "pwa-node",
                request = "launch",
                name = "Node: current file",
                program = "${file}",
                cwd = "${workspaceFolder}",
                sourceMaps = true,
                runtimeExecutable = ft == "javascript" and "node" or "tsx",
                skipFiles = { "<node_internals>/**" },
                console = "integratedTerminal",
              },
              {
                type = "pwa-node",
                request = "attach",
                name = "Node: attach",
                processId = require("dap.utils").pick_process,
                cwd = "${workspaceFolder}",
              },
            }
          end
        end,
        javadbg = function() require("jdtls.dap").setup_dap { hotcodereplace = "auto" } end,
      },
    },
  },
}
