vim.lsp.config("clangd", {
	cmd = { "clangd", "--fallback-style=webkit" },
})

vim.lsp.enable({
	"lua_ls",
	"bashls",
	"html",
	"jsonls",
	"ts_ls",
	"gopls",
	"cssls",
	"terraformls",
	"clangd",
	"eslint",
})

vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, { desc = "References" })
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })

vim.keymap.set("n", "<leader>l", function()
	if vim.bo.filetype ~= "python" then
		vim.notify("No on-demand linter for " .. vim.bo.filetype .. " (ESLint runs live via LSP)")
		return
	end
	vim.cmd("compiler pylint")
	vim.cmd("silent make! %")
	vim.cmd("cwindow")
end, { desc = "Lint current file into quickfix" })
