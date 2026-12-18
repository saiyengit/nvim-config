-- .py : flake8 a l'ouverture et a chaque :w ; ses erreurs s'affichent dans
-- nvim sur la bonne ligne (comme celles de clangd). Le style est deja corrige
-- au :w par autopep8 (format-lint.lua) : ne restent que les fautes qu'il ne
-- sait pas corriger (variable jamais utilisee...). flake8 : installe par sync42.
local ns = vim.api.nvim_create_namespace("flake8")

local function lance(buf)
  local fichier = vim.api.nvim_buf_get_name(buf)
  if fichier == "" or vim.fn.executable("flake8") == 0 then
    return
  end
  vim.system(
    { "flake8", "--format=%(row)d:%(col)d:%(code)s %(text)s", fichier },
    { text = true },
    function(r)
      local erreurs = {}
      for ligne in (r.stdout or ""):gmatch("[^\n]+") do
        local l, c, msg = ligne:match("^(%d+):(%d+):(.*)$")
        if l then
          table.insert(erreurs, {
            lnum = tonumber(l) - 1,
            col = tonumber(c) - 1,
            message = msg,
            source = "flake8",
            severity = vim.diagnostic.severity.ERROR,
          })
        end
      end
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.diagnostic.set(ns, buf, erreurs)
        end
      end)
    end
  )
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = vim.api.nvim_create_augroup("flake8_auto", { clear = true }),
  pattern = "*.py",
  callback = function(ev)
    lance(ev.buf)
  end,
})
