-- Fast, framework-free Neovim IDE configuration. Keep this declaration first:
-- every mapping below (and all future mappings) depends on it.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
vim.opt.termguicolors = true
vim.opt.completeopt = { "menuone", "noselect", "popup" }

-- Native package management: no framework, no Mason, and no duplicate LSP
-- installations. `vim.pack` fetches these once; normal startup is local.
vim.pack.add({
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },
  { src = "https://github.com/nvim-tree/nvim-tree.lua" },
  { src = "https://github.com/ibhagwan/fzf-lua" },
  { src = "https://github.com/lewis6991/gitsigns.nvim" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
  -- A release tag gives Blink its prebuilt Rust matcher. It stays out of the
  -- startup path after this one-time package fetch.
  { src = "https://github.com/Saghen/blink.cmp", version = "v1.10.2" },
})

-- Blink is the completion interface; gopls remains the source of Go symbols,
-- methods, signatures, and documentation. Completion appears while typing and
-- after trigger characters such as `.`. Tab cycles choices; Enter accepts the
-- selected one. Outside the menu both keys retain normal editor behavior.
local blink = require("blink.cmp")
blink.setup({
  keymap = {
    preset = "default",
    ["<Tab>"] = { "select_next", "fallback" },
    ["<S-Tab>"] = { "select_prev", "fallback" },
    ["<CR>"] = { "accept", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    trigger = {
      show_on_keyword = true,
      show_on_trigger_character = true,
    },
    documentation = { auto_show = false },
  },
  signature = { enabled = true },
  sources = { default = { "lsp", "path", "snippets", "buffer" } },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})

-- Advertise richer completion support before language servers start.
vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })

require("nvim-tree").setup({
  disable_netrw = true,
  hijack_netrw = true,
  git = { enable = false }, -- never scan a repository just to paint a tree
  renderer = { group_empty = true },
  view = { side = "left", width = 34 },
  filters = { dotfiles = false, git_ignored = false },
  update_focused_file = { enable = true, update_root = false },
})

require("fzf-lua").setup({
  files = { cwd_prompt = false },
  grep = { rg_opts = "--column --line-number --no-heading --color=always --smart-case --hidden -g '!.git'" },
})

require("gitsigns").setup({
  current_line_blame = false,
  attach_to_untracked = false,
  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end
    map("n", "]c", gitsigns.next_hunk, "Next Git hunk")
    map("n", "[c", gitsigns.prev_hunk, "Previous Git hunk")
    map("n", "<leader>hp", gitsigns.preview_hunk, "Preview Git hunk")
    map("n", "<leader>hb", gitsigns.toggle_current_line_blame, "Toggle Git blame")
  end,
})

-- No zsh grammar is installed. The bash parser highlights zsh, and a missing
-- parser must not abort BufReadPost.
vim.treesitter.language.register("bash", "zsh")

require("nvim-treesitter").setup({})
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go", "gomod", "gowork", "python", "bash", "sh", "zsh", "lua", "json", "yaml", "toml" },
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match) or args.match
    if not pcall(vim.treesitter.start, args.buf, lang) then
      return
    end
    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  virtual_text = false,
  signs = true,
  float = { border = "rounded", source = "if_many" },
})

vim.lsp.config("gopls", {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.work", "go.mod", ".git" },
  settings = { gopls = { gofumpt = true, staticcheck = true } },
})

vim.lsp.config("basedpyright", {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "pyrightconfig.json", "setup.py", "setup.cfg", "requirements.txt", ".git" },
  settings = {
    basedpyright = {
      analysis = {
        diagnosticMode = "openFilesOnly", -- don't eagerly analyze huge workspaces
        inlayHints = { callArgumentNames = true },
      },
    },
  },
})

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
})

vim.lsp.config("bashls", {
  cmd = { "bash-language-server", "start" },
  filetypes = { "bash", "sh", "zsh" },
  root_markers = { ".git" },
})

vim.lsp.enable({ "gopls", "basedpyright", "ruff", "bashls" })

local lsp_group = vim.api.nvim_create_augroup("localenv-lsp", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = lsp_group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then return end
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    -- A floating picker keeps results together; Escape closes it immediately.
    map("gr", function() require("fzf-lua").lsp_references() end, "References")
    map("K", vim.lsp.buf.hover, "Hover documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>d", vim.diagnostic.open_float, "Line diagnostics")
  end,
})

local formatters = { python = "ruff", go = "gopls", bash = "bashls", sh = "bashls", zsh = "bashls" }
vim.keymap.set("n", "<leader>f", function()
  local wanted = formatters[vim.bo.filetype]
  vim.lsp.buf.format({
    async = true,
    filter = function(client) return wanted == nil or client.name == wanted end,
  })
end, { silent = true, desc = "Format buffer" })

vim.keymap.set("n", "<leader>e", function()
  require("nvim-tree.api").tree.toggle({ find_file = true, focus = true })
end, { silent = true, desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>ff", function() require("fzf-lua").files() end, { silent = true, desc = "Find files" })
vim.keymap.set("n", "<leader>fg", function() require("fzf-lua").live_grep() end, { silent = true, desc = "Grep project" })
vim.keymap.set("n", "<leader>fb", function() require("fzf-lua").buffers() end, { silent = true, desc = "Find buffers" })
vim.keymap.set("n", "<leader>b", "<C-o>", { silent = true, desc = "Jump back" })
