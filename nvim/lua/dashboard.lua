local header = {
	[[    $$$$$\ $$$$$$$\             $$$$$$\             ]],
	[[    \__$$ |$$  __$$\           $$  __$$\            ]],
	[[       $$ |$$ |  $$ |$$\   $$\ $$ /  \__|$$$$$$$$\  ]],
	[[       $$ |$$$$$$$  |\$$\ $$  |$$ |      \____$$  | ]],
	[[ $$\   $$ |$$  ____/  \$$$$  / $$ |        $$$$ _/  ]],
	[[ $$ |  $$ |$$ |       $$  $$<  $$ |  $$\  $$  _/    ]],
	[[ \$$$$$$  |$$ |      $$  /\$$\ \$$$$$$  |$$$$$$$$\  ]],
	[[  \______/ \__|      \__/  \__| \______/ \________| ]],
}

local function recent_files(limit)
	local cwd = vim.fn.getcwd() .. "/"
	local in_cwd, other = {}, {}
	for _, f in ipairs(vim.v.oldfiles) do
		if vim.fn.filereadable(f) == 1 and not f:match("/%.git/") then
			table.insert(vim.startswith(f, cwd) and in_cwd or other, f)
		end
	end
	return vim.list_slice(vim.list_extend(in_cwd, other), 1, limit)
end

local function open()
	local buf = vim.api.nvim_get_current_buf()
	local files = recent_files(10)
	local lines = vim.list_extend({ "" }, header)
	vim.list_extend(lines, { "", "  Recent files", "" })
	local first = #lines + 1
	for i, f in ipairs(files) do
		lines[#lines + 1] = ("  [%d] %s"):format(i - 1, vim.fn.fnamemodify(f, ":~:."))
	end
	vim.list_extend(lines, { "", "  [e] new file   [q] quit" })

	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modified = false
	vim.bo[buf].modifiable = false
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].filetype = "dashboard"
	vim.opt_local.number = false
	vim.opt_local.relativenumber = false
	vim.opt_local.list = false
	vim.opt_local.signcolumn = "no"
	local ns = vim.api.nvim_create_namespace("dashboard")
	for row = 1, #header do
		vim.api.nvim_buf_set_extmark(buf, ns, row, 0, { end_col = #lines[row + 1], hl_group = "Title" })
	end
	if #files > 0 then
		vim.api.nvim_win_set_cursor(0, { first, 3 })
	end

	local function edit(i)
		if files[i] then
			vim.cmd.edit(vim.fn.fnameescape(files[i]))
		end
	end
	local map = function(lhs, rhs)
		vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true })
	end
	for i = 1, #files do
		map(tostring(i - 1), function()
			edit(i)
		end)
	end
	map("<CR>", function()
		edit(vim.api.nvim_win_get_cursor(0)[1] - first + 1)
	end)
	map("e", "<cmd>enew<CR>")
	map("q", "<cmd>qa<CR>")
end

vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		local buf = vim.api.nvim_get_current_buf()
		if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(buf) == "" and vim.api.nvim_buf_line_count(buf) == 1
			and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == "" then
			open()
		end
	end,
})
