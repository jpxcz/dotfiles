# NeoVim Configuration

Requires **Neovim 0.12+**. Plugins are managed by the built-in `vim.pack`;
most former plugins are replaced by native features.

## Prerequisites
#### Mac
```sh
$ brew install neovim ripgrep tree-sitter-cli node
$ brew install --cask font-hack-nerd-font
```
#### Arch
`neovim`, `ripgrep`, `tree-sitter-cli`, `nodejs` (see `../arch/pacman.txt`).

## Installation
```
$ rm -rf ~/.config/nvim
$ ln -sf ~/dotfiles/nvim ~/.config/nvim
```
On first start `vim.pack` installs plugins at the revisions in
`nvim-pack-lock.json`, and Mason installs language servers and formatters.
Restart once (`:restart`) after the first launch.

## Plugins
| Plugin | Why it's still here |
| --- | --- |
| catppuccin | colorscheme |
| gitsigns.nvim | git signs/hunks (no native equivalent) |
| nvim-treesitter (`main`) | installs parsers (highlighting itself is native) |
| nvim-treesitter-context | sticky context header |
| mason.nvim | installs LSP servers, formatters, linters |
| nvim-lspconfig | provides `lsp/*.lua` server configs only |
| neo-tree.nvim (+ plenary, nui, nvim-web-devicons) | sidebar file explorer (netrw's tree view is too limited) |
| telescope.nvim (+ fzf-native, ui-select) | fuzzy finder; fzf-native is compiled with `make` on install |

Update plugins: `:lua vim.pack.update()`, review, then `:w` to apply.

## Layout
| File | Replaces |
| --- | --- |
| `lua/pack.lua` | lazy.nvim, plugin setups |
| `lua/lsp.lua` | mason-lspconfig, nvim-lint |
| `lua/completion.lua` | blink.cmp, friendly-snippets |
| `lua/formatting.lua` | conform.nvim |
| `lua/finder.lua` | telescope setup, word_finder |
| `lua/statusline.lua` | lualine |
| `lua/dashboard.lua` | alpha-nvim |
| `lua/vim-options.lua` | options, keymaps, indent guides (indent-blankline), trouble |

## Keybindings
| Keys | Action |
| --- | --- |
| `<leader>ff` / `fa` / `fg` / `fb` / `fh` | find files / all files incl. hidden / live grep / buffers / help (Telescope) |
| `<leader>ws` | LSP workspace symbols for word under cursor |
| `<leader>e` / `<leader>E` / `<leader>bf` | explorer at current file / toggle explorer / buffers float |
| `<leader>xx` / `<leader>xX` | diagnostics in quickfix / location list |
| `<leader>i` | format (visual mode: LSP range format) |
| `<leader>l` | pylint current Python file into quickfix |
| `<leader>gd` `<leader>gr` `<leader>ca` | definition / references / code action |
| `K` `grn` `gra` `grr` `gri` `gO` | native LSP defaults |
| `<Tab>` / `<C-Space>` | accept completion / trigger LSP completion |
