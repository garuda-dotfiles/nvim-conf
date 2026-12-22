# nvim-conf

Neovim configuration built on Neovim's own plugin manager (`vim.pack`) and LSP setup (`vim.lsp.enable`), without a distribution.

The setup follows [Effective Neovim setup for agentic coding towards 2027](https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/) and [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles).

## Requirements

- Neovim >= 0.13
- git, curl, tar, a C compiler, `tree-sitter-cli`
- ripgrep, fd, lazygit
- A [Nerd Font](https://www.nerdfonts.com/) or a terminal with built-in Nerd Font symbols (kitty)
- Node.js (language servers installed by mason), Go, Rust

## Linux (Arch / Garuda)

```bash
sudo pacman -S --needed neovim tree-sitter-cli ripgrep fd lazygit ttf-jetbrains-mono-nerd go xsel

# Node.js through nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.8/install.sh | bash
nvm install node && nvm alias default node

# Rust
rustup component add rust-analyzer

# Go language server, not installed by mason. Put ~/go/bin on PATH.
go install golang.org/x/tools/gopls@latest

git clone https://github.com/garuda-dotfiles/nvim-conf ~/dotfiles-conf/nvim-conf
ln -s ~/dotfiles-conf/nvim-conf ~/.config/nvim
nvim
```

## Windows

- Link the repo as the config: `New-Item -ItemType Junction -Path $env:LOCALAPPDATA\nvim -Target <repo>`.
- Tools (scoop): `scoop install neovim tree-sitter ripgrep fd lazygit mingw`.
- Rust: `rustup component add rust-analyzer`. rust-analyzer runs clippy for diagnostics because bacon-ls hangs on `initialize` there.
- The shell is `pwsh` when installed, otherwise Windows PowerShell 5.1.

## Layout

| Path | Purpose |
| --- | --- |
| `init.lua` | Entry point, sets the `Phamnam` and `dd()` globals |
| `lua/phamnam/core/` | Options, keymaps, autocmds and commands that need no plugin |
| `lua/phamnam/pack/` | `init.lua` lists every plugin, the other files configure them by group |
| `lua/phamnam/pack/keymaps.lua` | Every keymap that uses a plugin |
| `lua/phamnam/lib/` | Helpers, available as `Phamnam.<file>` |
| `after/lsp/` | Settings per language server |
| `nvim-pack-lock.json` | Pinned plugin versions |

## Languages

| Language | Language servers / tools |
| --- | --- |
| Lua | lua_ls, stylua |
| TypeScript / JavaScript | vtsls, eslint, oxlint, oxfmt or prettier (when the project has a config) |
| HTML / CSS / Tailwind | html, cssls, tailwindcss |
| Go | gopls (from `PATH`), goimports, gofumpt, delve |
| Rust | rust-analyzer (rustaceanvim), bacon-ls, crates.nvim, codelldb |
| Markdown | marksman |
| JSON / YAML | jsonls (SchemaStore), yamlls |

## Keys

The leader is `Space`.

| Keys | Action |
| --- | --- |
| `;f` / `;r` / `\\` / `;;` | Find files / live grep / buffers / resume |
| `;t` / `;s` / `;e` / `;n` | Help / symbols / diagnostics / notifications |
| `sf` | File explorer (oil): edit names, then `:w` |
| `<leader>e` | File tree, opens and closes |
| `ss` / `sv`, `sh` `sj` `sk` `sl` | Split, move between windows |
| `te`, `Tab` / `S-Tab` | New tab, cycle tabs |
| `gd` / `gr` / `gI` / `gy` / `;c` | Definition / references / source or implementation / type / incoming calls |
| `<leader>ca` / `cr` / `cR` / `cs` | Code action / rename / rename file / outline |
| `<leader>f` | Format |
| `]e` / `[e`, `]w` / `[w` | Next / previous error, warning |
| `]d` / `[d`, `<C-j>` | Next / previous diagnostic of any kind |
| `;g` | Lazygit, `e` opens the file in the current window |
| `<leader>gd` / `dv` / `dh` / `dH` | Diff overlay / diff view / file history / repo history |
| `]c` / `[c`, `;h` | Next / previous hunk, list hunks |
| `<leader>gb` / `gB` / `go` / `gO` | Blame line / blame buffer / open on the Git host / open at the blamed commit |
| `<leader>gs` / `gh` | Stage or unstage the buffer / hunk |
| `<leader>yf` / `yp` | Copy the relative / absolute path with the line, for an agent |
| `<leader>cc` (visual) | Copy the selection as a Markdown code block |
| `<leader>db` / `dc` / `di` / `dO` / `du` | Breakpoint / continue / step into / step over / debugger UI |
| `<A-i>` / `<C-/>` | Floating / bottom terminal |
| `<leader>i` / `r` / `j` / `z` | Inlay hints / Hex to HSL / package.json / zen mode |
| `<leader>bd` | Close hidden buffers |
| `ZR` | Restart Neovim and restore the session |
| `:ToggleFormatter` / `:ToggleAutoformat` | Format on save for this buffer / everywhere |

## Updating plugins

`:packupdate` shows the changes: `:write` applies them, `:quit` discards them. Then restart with `ZR` and commit `nvim-pack-lock.json`.
To remove a plugin, delete it from `lua/phamnam/pack/init.lua`, restart, then run `:packdel <name>`.
