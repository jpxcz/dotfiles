local function prettier(file)
	local bin = vim.fs.find("node_modules/.bin/prettier", { upward = true, path = vim.fs.dirname(file) })[1]
	return { bin or "prettier", "--single-quote", "--jsx-single-quote", "--stdin-filepath", file }
end

local formatters = {
	prettier = prettier,
	stylua = function(file)
		return { "stylua", "--search-parent-directories", "--stdin-filepath", file, "-" }
	end,
	isort = function(file)
		return { "isort", "--stdout", "--filename", file, "-" }
	end,
	black = function(file)
		return { "black", "--quiet", "--stdin-filename", file, "-" }
	end,
	goimports = function(file)
		return { "goimports", "-srcdir", vim.fs.dirname(file) }
	end,
	gofmt = function()
		return { "gofmt" }
	end,
	golines = function()
		return { "golines" }
	end,
}

local by_ft = {
	javascript = { "prettier" },
	typescript = { "prettier" },
	javascriptreact = { "prettier" },
	typescriptreact = { "prettier" },
	css = { "prettier" },
	html = { "prettier" },
	json = { "prettier" },
	yaml = { "prettier" },
	markdown = { "prettier" },
	graphql = { "prettier" },
	lua = { "stylua" },
	python = { "isort", "black" },
	go = { "goimports", "gofmt", "golines" },
}

local function apply(buf, old, new)
	local new_lines = vim.split(new, "\n")
	local hunks = vim.text.diff(old, new, { result_type = "indices" })
	for i = #hunks, 1, -1 do
		local a_start, a_count, b_start, b_count = unpack(hunks[i])
		local repl = vim.list_slice(new_lines, b_start, b_start + b_count - 1)
		local from = a_count == 0 and a_start or a_start - 1
		vim.api.nvim_buf_set_lines(buf, from, from + a_count, false, repl)
	end
end

local function format()
	local buf = vim.api.nvim_get_current_buf()
	local names = by_ft[vim.bo[buf].filetype]
	local mode = vim.fn.mode()
	if not names or mode == "v" or mode == "V" or mode == "\22" then
		return vim.lsp.buf.format({ bufnr = buf, timeout_ms = 2000 })
	end

	local file = vim.api.nvim_buf_get_name(buf)
	local old = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
	local text = old
	for _, name in ipairs(names) do
		local cmd = formatters[name](file)
		if vim.fn.executable(cmd[1]) == 0 then
			vim.notify(name .. " not found, skipping", vim.log.levels.WARN)
		else
			local res = vim.system(cmd, { stdin = text, cwd = vim.fs.dirname(file), text = true }):wait(5000)
			if res.code ~= 0 then
				vim.notify(name .. " failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
				return
			end
			text = res.stdout or ""
			if text:sub(-1) ~= "\n" then
				text = text .. "\n"
			end
		end
	end
	if text ~= old then
		apply(buf, old, text)
	end
end

vim.keymap.set({ "n", "v" }, "<leader>i", format, { desc = "Format file or range (in visual mode)" })
