-- Neovim config, ported from the nvf (Nix) module.
--
--   lua/config/options.lua    editor options, leader
--   lua/config/lazy.lua       lazy.nvim bootstrap
--   lua/plugins/*.lua         plugin specs
--   lua/config/keymaps.lua    general + LSP keymaps, line number colors
--   lua/config/terminal.lua   <leader>tt / <leader>to
--   lua/config/compile.lua    <leader>gcc / <leader>gca (C)
--   lua/config/fond.lua       fond d'écran derrière nvim (kitty)
--   lua/config/sync42.lua     :w dans ~/42 → envoyé tout de suite sur GitHub
--   lua/config/astuces.lua   .txt : ligne « but : » en gras jaune
--   lua/config/flake8.lua    .py : flake8 à chaque :w, erreurs affichées

require("config.options")
require("config.lazy")

-- run after every plugin setup so they can override plugin keymaps
require("config.keymaps")
require("config.terminal")
require("config.compile")
require("config.indent")
require("config.fond")
require("config.sync42")
require("config.astuces")
require("config.flake8")
