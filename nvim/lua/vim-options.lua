-- Move lines up and down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- remove highlight of searched world
vim.keymap.set("n", "<leader>h", "<cmd>nohlsearch<CR>")

-- diagnostic float text
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float)

-- quickfix list navigation
vim.keymap.set("n", "<leader>]", "<cmd>cnext<CR>zz", { desc = "Forward qfixlist" })
vim.keymap.set("n", "<leader>[", "<cmd>cprev<CR>zz", { desc = "Backward qfixlist" })

local function toggle_list(open, is_loclist)
	for _, win in ipairs(vim.fn.getwininfo()) do
		if win.quickfix == 1 and win.loclist == (is_loclist and 1 or 0) and win.tabnr == vim.fn.tabpagenr() then
			vim.cmd(is_loclist and "lclose" or "cclose")
			return
		end
	end
	open()
end
vim.keymap.set("n", "<leader>xx", function()
	toggle_list(vim.diagnostic.setqflist, false)
end, { desc = "Diagnostics (workspace)" })
vim.keymap.set("n", "<leader>xX", function()
	toggle_list(vim.diagnostic.setloclist, true)
end, { desc = "Diagnostics (buffer)" })

-- others
vim.o.number = true
vim.o.relativenumber = true
vim.o.clipboard = "unnamedplus"
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.tabstop = 4
vim.o.expandtab = true
vim.o.scrolloff = 8
vim.o.smarttab = true
vim.o.smartindent = true
vim.o.splitright = true
vim.o.signcolumn = "yes"
vim.o.winborder = "rounded"
vim.o.pumborder = "rounded"

vim.o.list = true
vim.opt.listchars = { tab = "▏ ", trail = "·", nbsp = "␣" }
local function indent_guides()
	local sw = vim.fn.shiftwidth()
	vim.opt_local.listchars:append({ leadmultispace = "▏" .. string.rep(" ", sw - 1) })
end
vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType" }, { callback = indent_guides })
vim.api.nvim_create_autocmd("OptionSet", { pattern = "shiftwidth", callback = indent_guides })

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.INFO] = " ",
			[vim.diagnostic.severity.HINT] = "󰌵",
		},
	},
})
