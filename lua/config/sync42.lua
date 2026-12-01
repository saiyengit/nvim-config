-- Après chaque :w d'un fichier de ~/42 (ou de cette config), sync42 l'envoie
-- tout de suite sur GitHub, sans attendre la synchro automatique (toutes les
-- 5 min) : un :w fait juste avant de partir n'est plus coincé sur ce poste.
local script = vim.fn.expand("~/42/utilitaires/sync42/sync42.sh")
local dossiers = { vim.fn.expand("~/42/"), vim.fn.expand("~/.config/nvim/") }

vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("sync42", { clear = true }),
  callback = function(ev)
    local fichier = vim.api.nvim_buf_get_name(ev.buf)
    local dedans = false
    for _, d in ipairs(dossiers) do
      if vim.startswith(fichier, d) then dedans = true end
    end
    if not dedans or vim.fn.filereadable(script) == 0 then return end
    -- lancé à part, sorties jetées : continue même si on quitte nvim juste après
    vim.fn.jobstart({ "sh", "-c", 'setsid -f sh "$0" fichier "$1" >/dev/null 2>&1 </dev/null',
      script, fichier }, { detach = true })
  end,
})
