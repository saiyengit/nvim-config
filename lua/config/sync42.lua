-- Synchro de ~/42 (et de cette config) depuis nvim, avec sync42 :
-- 1. A l'ouverture d'un fichier : on recupere d'abord la derniere version de
--    GitHub. Sans ca, un poste pas synchronise depuis des jours ouvrait la
--    vieille version (gnl du 1er decembre au cluster, le 6 decembre).
--    Des que la nouvelle version arrive, nvim recharge le fichier tout seul ;
--    si GitHub ne repond pas, un message previent.
-- 2. Apres chaque :w : sync42 envoie tout de suite le fichier sur GitHub, sans
--    attendre la synchro automatique (toutes les 5 min).
local script = vim.fn.expand("~/42/utilitaires/sync42/sync42.sh")
local dossiers = { vim.fn.expand("~/42/"), vim.fn.expand("~/.config/nvim/") }
local groupe = vim.api.nvim_create_augroup("sync42", { clear = true })

local function dans_mes_dossiers(fichier)
  for _, d in ipairs(dossiers) do
    if vim.startswith(fichier, d) then return true end
  end
  return false
end

-- le repo du fichier, seulement si c'est un des miens (origin sur saiyengit) :
-- sync42 ne touche pas aux autres (testeurs clones, repos de rendu)
local function mon_depot(fichier)
  local dir = vim.fn.fnamemodify(fichier, ":h")
  if vim.fn.isdirectory(dir) == 0 then return nil end
  local depot = vim.fn.systemlist({ "git", "-C", dir, "rev-parse", "--show-toplevel" })[1]
  if vim.v.shell_error ~= 0 or not depot then return nil end
  local url = vim.fn.system({ "git", "-C", depot, "remote", "get-url", "origin" })
  if not url:find("[:/]saiyengit/") then return nil end
  return depot
end

local function prevenir(msg)
  vim.notify("sync42 : " .. msg, vim.log.levels.WARN)
end

-- le fichier change sur le disque (synchro arrivee) : nvim le recharge tout seul,
-- sauf si tu l'as deja modifie (il te demande alors quoi faire)
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = groupe,
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("silent! checktime") end
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = groupe,
  callback = function(ev)
    local fichier = vim.api.nvim_buf_get_name(ev.buf)
    if not dans_mes_dossiers(fichier) or vim.fn.filereadable(script) == 0 then return end
    local depot = mon_depot(fichier)
    if not depot then return end
    local debut = os.time()
    -- GitHub a repondu = le fetch de sync42 a reecrit FETCH_HEAD apres debut, et pas
    -- vide (un fetch rate le laisse vide)
    local function joint()
      local f = depot .. "/.git/FETCH_HEAD"
      return vim.fn.getftime(f) >= debut and vim.fn.getfsize(f) > 0
    end
    local function verifier(derniere_fois)
      vim.cmd("silent! checktime")
      if joint() then
        local n = tonumber(vim.fn.system({ "git", "-C", depot, "rev-list", "--count", "HEAD..@{u}" }))
        if n and n > 0 then
          prevenir("conflit avec l'autre machine sur " .. vim.fn.fnamemodify(depot, ":t")
            .. " : ce fichier n'est PAS la derniere version, demande a Claude")
        end
      elseif derniere_fois then
        prevenir("GitHub ne repond pas : ce fichier n'est peut-etre pas la derniere version."
          .. " Tape synchro dans un terminal avant de le modifier")
      else
        -- une autre synchro de ce repo etait deja en route : on lui laisse le temps
        vim.defer_fn(function() verifier(true) end, 20000)
      end
    end
    -- detach : si tu quittes nvim tout de suite, la synchro n'est pas coupee en plein milieu
    vim.fn.jobstart({ "sh", script, "fichier", fichier }, {
      detach = true,
      on_exit = function() vim.schedule(function() verifier(false) end) end,
    })
  end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
  group = groupe,
  callback = function(ev)
    local fichier = vim.api.nvim_buf_get_name(ev.buf)
    if not dans_mes_dossiers(fichier) or vim.fn.filereadable(script) == 0 then return end
    -- lance a part, sorties jetees : continue meme si on quitte nvim juste apres
    vim.fn.jobstart({ "sh", "-c", 'setsid -f sh "$0" fichier "$1" >/dev/null 2>&1 </dev/null',
      script, fichier }, { detach = true })
  end,
})
