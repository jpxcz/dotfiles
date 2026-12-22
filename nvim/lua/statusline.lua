function _G.Statusline()
	local progress = vim.ui.progress_status()
	local diagnostics = vim.diagnostic.status()
	return table.concat({
		"%#StatusLineMode# %f %*",
		" %m%r%h%w",
		"%=",
		progress ~= "" and (progress .. "  ") or "",
		diagnostics ~= "" and (diagnostics .. "  ") or "",
		"%{&fileformat}  %{&filetype}  %l:%c %P ",
	})
end

vim.o.statusline = "%!v:lua.Statusline()"
vim.o.laststatus = 3

local function set_hl()
	vim.api.nvim_set_hl(0, "StatusLineMode", { fg = "#282C34", bg = "#61AFEF", bold = true })
end
set_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })
