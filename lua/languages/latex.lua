local compat = vim.fn.stdpath "data" .. "/sdk/latexindent/lib"
local tex_env
if vim.uv.fs_stat(compat .. "/libcrypt.so.1") then
  tex_env = { LD_LIBRARY_PATH = compat .. (vim.env.LD_LIBRARY_PATH and ":" .. vim.env.LD_LIBRARY_PATH or "") }
end

return {
  parsers = { "latex", "bibtex" },
  lsp = {
    texlab = {
      cmd_env = tex_env,
      settings = {
        texlab = { build = { executable = "pdflatex", args = { "-interaction=nonstopmode", "-synctex=1", "%f" } } },
      },
    },
  },
}
