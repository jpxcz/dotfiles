vim.o.autocomplete = true
vim.o.complete = "o,.,w,b"
vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.o.pumheight = 12

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

vim.keymap.set("i", "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
	elseif vim.snippet.active({ direction = 1 }) then
		return "<Cmd>lua vim.snippet.jump(1)<CR>"
	end
	return "<Tab>"
end, { expr = true, desc = "Accept completion / next snippet field" })

vim.keymap.set("i", "<C-Space>", function()
	vim.lsp.completion.get()
end, { desc = "Trigger LSP completion" })

vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
	callback = function(ev)
		if vim.bo[ev.buf].buftype == "prompt" or vim.bo[ev.buf].filetype == "TelescopePrompt" then
			vim.bo[ev.buf].autocomplete = false
		end
	end,
})
