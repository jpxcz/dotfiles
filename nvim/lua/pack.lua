local gh = function(repo)
	return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
			vim.system({ "make" }, { cwd = ev.data.path }):wait()
		end
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	gh("lewis6991/gitsigns.nvim"),
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	gh("nvim-treesitter/nvim-treesitter-context"),
	gh("mason-org/mason.nvim"),
	gh("neovim/nvim-lspconfig"),
	{ src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },
	gh("nvim-lua/plenary.nvim"),
	gh("MunifTanjim/nui.nvim"),
	gh("nvim-tree/nvim-web-devicons"),
	gh("nvim-telescope/telescope.nvim"),
	gh("nvim-telescope/telescope-fzf-native.nvim"),
	gh("nvim-telescope/telescope-ui-select.nvim"),
})

require("catppuccin").setup({
	background = { dark = "mocha" },
	color_overrides = {
		all = {
			base = "#282C34",
			blue = "#61AFEF",
			maroon = "#D86972",
			mauve = "#C678DD",
			yellow = "#E5C07B",
		},
	},
	custom_highlights = {
		["@variable"] = { fg = "#E5C07B" },
		["@keyword.export"] = { fg = "#C678DD" },
		["NeoTreeCursorLine"] = { bg = "#3D3F4F" },
	},
})
vim.cmd.colorscheme("catppuccin")

vim.keymap.set("n", "<leader>e", "<cmd>Neotree filesystem reveal left<CR>", { desc = "Explorer at current file" })
vim.keymap.set("n", "<leader>E", "<cmd>Neotree toggle<CR>", { desc = "Toggle explorer" })
vim.keymap.set("n", "<leader>bf", "<cmd>Neotree buffers reveal float<CR>", { desc = "Buffers (float)" })

require("neo-tree").setup({
	close_if_last_window = true,
	window = {
		mappings = {
			["h"] = "close_node",
			["l"] = "open",
		},
	},
	filesystem = {
		follow_current_file = { enabled = true },
		hijack_netrw_behavior = "open_current",
		filtered_items = {
			visible = true,
			hide_dotfiles = false,
			hide_gitignored = false,
		},
	},
	default_component_configs = {
		git_status = {
			symbols = {
				added = "",
				modified = "",
				deleted = "✖",
				renamed = "󰁕",
				untracked = "",
				ignored = "",
				unstaged = "󰄱",
				staged = "",
				conflict = "",
			},
		},
	},
})

require("gitsigns").setup({})

local parsers = {
	"bash", "c", "cpp", "css", "dart", "go", "gomod", "graphql", "groovy", "hcl",
	"html", "javascript", "json", "lua", "markdown", "python", "terraform",
	"tsx", "typescript", "yaml",
}
local function ts_cli_ok()
	if vim.fn.executable("tree-sitter") == 0 then
		return false, "not found"
	end
	local out = vim.fn.system({ "tree-sitter", "--version" })
	local v = vim.version.parse(out:match("%d+%.%d+%.%d+") or "")
	if not v or vim.version.lt(v, "0.26.1") then
		return false, "found " .. vim.trim(out) .. " at " .. vim.fn.exepath("tree-sitter")
	end
	return true
end
local ts_ok, ts_err = ts_cli_ok()
if ts_ok then
	require("nvim-treesitter").install(parsers)
else
	vim.schedule(function()
		vim.notify("tree-sitter CLI >= 0.26.1 needed to install parsers (" .. ts_err .. ")", vim.log.levels.WARN)
	end)
end

vim.api.nvim_create_autocmd("FileType", {
	callback = function(ev)
		if pcall(vim.treesitter.start, ev.buf) then
			vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

require("treesitter-context").setup({})

require("mason").setup()
local mason_packages = {
	"lua-language-server", "bash-language-server", "html-lsp", "json-lsp",
	"typescript-language-server", "gopls", "css-lsp", "terraform-ls", "clangd",
	"eslint-lsp",
	"prettier", "stylua", "isort", "black", "goimports", "golines",
	"pylint",
}
local registry = require("mason-registry")
registry.refresh(function()
	for _, name in ipairs(mason_packages) do
		local ok, pkg = pcall(registry.get_package, name)
		if ok and not pkg:is_installed() then
			pkg:install()
		end
	end
end)
