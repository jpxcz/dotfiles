local telescope = require("telescope")
local actions = require("telescope.actions")

telescope.setup({
	defaults = {
		sorting_strategy = "ascending",
		layout_config = {
			prompt_position = "top",
		},
		vimgrep_arguments = {
			"rg",
			"--color=never",
			"--no-heading",
			"--with-filename",
			"--line-number",
			"--column",
			"--smart-case",
			"--hidden",
		},
		file_ignore_patterns = {
			"node_modules",
			".git",
			"dist",
			"yarn.lock",
			"package%-lock.json",
		},
		mappings = {
			i = {
				["<C-h>"] = "which_key",
				["<C-d>"] = actions.delete_buffer,
			},
			n = {
				["<C-h>"] = "which_key",
				["<C-d>"] = actions.delete_buffer,
			},
		},
	},
	extensions = {
		["ui-select"] = {
			require("telescope.themes").get_dropdown({}),
		},
		fzf = {
			fuzzy = true,
			override_generic_sorter = true,
			override_file_sorter = true,
			case_mode = "smart_case",
		},
	},
})

telescope.load_extension("ui-select")
pcall(telescope.load_extension, "fzf")

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set(
	"n",
	"<leader>fa",
	"<Cmd>Telescope find_files find_command=rg,--ignore,--hidden,--files prompt_prefix=🔍<CR>",
	{ desc = "Find all files (hidden)" }
)
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help" })

vim.keymap.set("n", "<leader>ws", function()
	local win = vim.api.nvim_get_current_win()
	if vim.api.nvim_win_get_config(win).relative ~= "" then
		vim.api.nvim_win_close(win, true)
	end
	builtin.lsp_workspace_symbols({ query = vim.fn.expand("<cword>") })
end, { desc = "Workspace symbols for word under cursor" })
