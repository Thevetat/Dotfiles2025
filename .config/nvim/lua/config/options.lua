-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local g = vim.g

-- Override LazyVim defaults
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.colorcolumn = "120"
vim.opt.hlsearch = false
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldenable = true
vim.opt.undodir = os.getenv("HOME") .. "/.local/share/undodir"

-- Word wrap settings for better readability
vim.opt.wrap = true         -- Enable line wrapping at window edge
vim.opt.linebreak = true    -- Wrap at word boundaries, not mid-word
vim.opt.breakindent = true  -- Preserve indentation in wrapped lines
vim.opt.showbreak = "↪ "    -- Visual indicator for wrapped lines

-- Auto-reload files and disable swap/backup files
vim.opt.autoread = true     -- Automatically reload files changed outside Neovim
vim.opt.swapfile = false    -- Disable swap files completely (no more .swp conflicts)
vim.opt.backup = false      -- Disable backup files
vim.opt.writebackup = false -- Disable write backup

-- Disable default format on save (we'll use selective formatting)
vim.g.autoformat = false

-- Enable ESLint auto format
vim.g.lazyvim_eslint_auto_format = true

g.transparency = true
vim.cmd([[set pumblend=0]])

-- Fix cursor shape in different modes
vim.opt.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20"

-- Enable true colors for proper color rendering
vim.opt.termguicolors = true

vim.g.snacks_scroll = false
vim.opt.mousescroll = "ver:1,hor:6"

-- Smart clipboard configuration
-- Always use system clipboard integration
vim.opt.clipboard = "unnamedplus"

-- Detached clipboard jobs can't write to the pane's tty. Send + yanks via
-- Neovim's UI and keep the local copy for p. Never wait for an OSC 52 read.
if vim.env.HERDR_ENV == "1" and vim.env.WSL_DISTRO_NAME and vim.env.WAYLAND_DISPLAY
  and vim.fn.executable("/usr/bin/wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
  local send = require("vim.ui.clipboard.osc52").copy("+")
  vim.g.clipboard = {
    name = "Herdr + WSLg",
    copy = {
      ["+"] = function(lines)
        local text = table.concat(lines, "\n")
        vim.fn.system({ "/usr/bin/wl-copy", "--type", "text/plain" }, text)
        if #text <= 75000 and vim.env.HERDR_CLIPBOARD_LOCAL ~= "1" then
          send(lines)
        end
      end,
      ["*"] = { "/usr/bin/wl-copy", "--primary", "--type", "text/plain" },
    },
    paste = {
      ["+"] = { "wl-paste", "--no-newline" },
      ["*"] = { "wl-paste", "--no-newline", "--primary" },
    },
    cache_enabled = 0,
  }
elseif vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  vim.g.clipboard = "osc52"
end

-- Bound expensive syntax and regex work so large files remain responsive
vim.opt.synmaxcol = 3000
vim.opt.updatetime = 200 -- Faster completion
vim.opt.redrawtime = 2000
vim.opt.maxmempattern = 1000

-- LSP settings for better handling of large files
vim.lsp.log.set_level("ERROR") -- Reduce LSP logging overhead
