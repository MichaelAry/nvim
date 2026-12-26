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
                local file = vim.api.nvim_buf_get_name(0)
                local bin = require("workbench.run").cache(file) .. "/program"
                local path = vim.fn.executable(bin) == 1 and bin or vim.fn.getcwd() .. "/"
                if vim.fn.executable(bin) == 1 and vim.fn.getftime(bin) < vim.fn.getftime(file) then
                  local choice = vim.fn.confirm("Собранный бинарник устарел. Пересобрать?", "&Да\n&Нет", 1)
                  if choice == 1 then
                    local dir = vim.fs.dirname(file)
                    local cmd = require("workbench.run").command(vim.bo.filetype, file, dir, true)
                    if type(cmd) == "table" then
                      local result = vim.system(cmd, { cwd = dir, text = true }):wait()
                      if result.code == 0 and vim.fn.executable(bin) == 1 then
                        path = bin
                      else
                        vim.notify(result.stderr or "Ошибка сборки", vim.log.levels.ERROR)
                      end
                    end
                  else
                    path = vim.fn.getcwd() .. "/"
                  end
                end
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
