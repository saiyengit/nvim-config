return {
  -- formatting, on save (falls back to the LSP formatter for other filetypes)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = {
      formatters_by_ft = {
        c = { "c_formatter_42" },
        -- python : autopep8 corrige au :w ce que flake8 signale (espaces,
        -- lignes vides, tabs...) ; installe par sync42 (~/.local/bin)
        python = { "autopep8" },
      },
      formatters = {
        -- « autopep8 » = NOTRE version prudente, ~/42/utilitaires/py42/autopep8
        -- (lien pose par sync42) : le :w ne deplace aucune ligne, et ne touche
        -- a rien si le code a une faute de syntaxe. Elle ignore ces options, qui
        -- ne servent que sur un poste ou le lien n'est pas encore pose.
        autopep8 = {
          prepend_args = { "--ignore=E226,E24,W50,W690,E112,E113" },
        },
        -- 42 norm formatter: `pipx install c-formatter-42`
        -- run with its own python, minus the parenthesize_return step:
        -- no automatic ( ) around return values, everything else unchanged
        c_formatter_42 = {
          command = function()
            local exe = vim.fn.resolve(vim.fn.exepath("c_formatter_42"))
            local python = vim.fn.fnamemodify(exe, ":h") .. "/python"
            return vim.fn.executable(python) == 1 and python or "python3"
          end,
          args = {
            "-E",
            "-c",
            "import sys, re, c_formatter_42.run as r\n"
              .. "r.parenthesize_return = lambda content: content\n"
              -- t_xxx p = {...}; stays on one line (otherwise it gets split
              -- into `t_xxx p;` + `p = {...};`, which doesn't compile)
              .. "keep = []\n"
              .. "def mask(m):\n"
              .. "    keep.append(m.group(2))\n"
              .. "    return m.group(1) + '__KEEP42_%d__;' % (len(keep) - 1)\n"
              .. "src = re.sub(r'^(\\s*t_\\w+\\s+\\**\\w+)\\s*=\\s*(\\{[^;\\n]*\\})\\s*;', mask, sys.stdin.read(), flags=re.M)\n"
              .. "out = r.run_all(src)\n"
              .. "out = re.sub(r'__KEEP42_(\\d+)__', lambda m: ' = ' + keep[int(m.group(1))], out)\n"
              .. "print(out, end='')",
          },
          stdin = true,
        },
      },
      -- skip headers: .h opens as cpp, so clangd's fallback would rewrite
      -- structs/typedefs in LLVM style (brace on same line, 2 spaces)
      format_on_save = function(bufnr)
        if vim.api.nvim_buf_get_name(bufnr):match("%.h$") then
          return
        end
        return { timeout_ms = 2000, lsp_format = "fallback" }
      end,
    },
  },
}
