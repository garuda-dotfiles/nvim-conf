local opt = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Look
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes" -- text doesn't jump when signs appear
opt.wrap = false
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.title = true
opt.cmdheight = 0
opt.laststatus = 3 -- one global statusline
opt.showmode = false -- lualine shows it
opt.termguicolors = true
opt.winborder = "rounded"
opt.pumheight = 10
opt.pumblend = 10
opt.showmatch = true
opt.matchtime = 2
opt.fillchars:append({ diff = "╱" })

-- Indent
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.breakindent = true
opt.formatoptions:append("r") -- continue block comments with an asterisk

-- Search and completion
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"
opt.path:append("**")
opt.wildmode = "longest:full,full"
opt.wildignore:append({ "*/node_modules/*", "*/vendor/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

-- Files
opt.swapfile = false
opt.writebackup = false
opt.undofile = true
opt.updatetime = 300
opt.timeoutlen = 500
opt.ttimeoutlen = 0

-- Behavior
opt.mouse = ""
opt.clipboard = "unnamedplus"
opt.iskeyword:append("-") -- foo-bar is one word
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "cursor"

-- Folds come from Treesitter and start open
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldtext = ""

-- Shell: PowerShell on Windows; elsewhere $SHELL, so nvm and ~/.bashrc PATH apply in :terminal
if vim.fn.has("win32") == 1 then
  opt.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  opt.shellcmdflag =
    "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
  opt.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
  opt.shellpipe = '2>&1 | %%{ "$_" } | tee %s; exit $LastExitCode'
  opt.shellquote = ""
  opt.shellxquote = ""
end

opt.messagesopt:append({ "timeout:5000", "pager:<CR>" })

-- Messages: short ones in a corner popup, long ones in a scrollable pager (experimental, see :h ui2)
require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      default = "msg",
      empty = "cmd",
      confirm = "cmd",
      completion = "cmd",
      search_cmd = "cmd",
      search_count = "cmd",
      wildlist = "cmd",
      typed_cmd = "cmd",
      emsg = "pager",
      echoerr = "pager",
      list_cmd = "pager",
      lua_error = "pager",
      progress = "pager",
      rpc_error = "pager",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      verbose = "pager",
    },
    dialog = { height = 0.5 },
    msg = { height = 0.3 },
    pager = { height = 0.5 },
  },
})
