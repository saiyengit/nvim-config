-- Fichiers .txt : une ligne qui commence par « but : » est en gras et en jaune
-- (ex. ~/42/divers/exos_push_swap/astuces.txt).

local function couleur()
	vim.api.nvim_set_hl(0, "AstuceBut", { fg = "#ffd75f", bold = true })
end
couleur()

vim.api.nvim_create_autocmd("ColorScheme", { callback = couleur })

vim.api.nvim_create_autocmd({ "FileType", "Syntax" }, {
	pattern = "text",
	callback = function(ev)
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(ev.buf) then
				vim.api.nvim_buf_call(ev.buf, function()
					vim.cmd([[syntax match AstuceBut /^\s*but\s*:.*$/]])
				end)
			end
		end)
	end,
})
