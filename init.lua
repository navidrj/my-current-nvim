--------------------------------------------------
-- LEADER
--------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

--------------------------------------------------
-- BASIC OPTIONS
--------------------------------------------------
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.clipboard = "unnamedplus"
vim.opt.mouse = "a"
vim.opt.updatetime = 300
vim.opt.timeoutlen = 500

--------------------------------------------------
-- RUN PYTHON
--------------------------------------------------
vim.keymap.set("n", "<leader>0", ":terminal python3 %<CR>", { silent = true })

--------------------------------------------------
-- BOOTSTRAP LAZY.NVIM
--------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

--------------------------------------------------
-- PLUGINS
--------------------------------------------------
require("lazy").setup({

--------------------------------------------------
-- TREESITTER
--------------------------------------------------
{
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter.configs").setup({
      ensure_installed = { "python", "lua", "json", "yaml", "markdown" },
      highlight = { enable = true },
      indent = { enable = true },
    })
  end,
},

--------------------------------------------------
-- LSP + MASON (FIXED)
--------------------------------------------------
{
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
  },
  config = function()
    require("mason").setup()

    require("mason-lspconfig").setup({
      ensure_installed = { "pyright", "ruff" },
    })

    local lspconfig = require("lspconfig")
    lspconfig.ruff.setup({
        cmd = { "ruff-lsp" },
        filetypes = { "python" },
        root_dir = lspconfig.util.root_pattern("pyproject.toml", ".git"),
        on_attach = on_attach,  -- قبلا تعریف شده
    })
    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    local on_attach = function(_, bufnr)
      local opts = { buffer = bufnr, silent = true }
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
      vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
      vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
      vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
      vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
      vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
      vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
      vim.keymap.set("n", "<leader>f", function()
        vim.lsp.buf.format({ async = true })
      end, opts)
    end

    require("mason-lspconfig").setup_handlers({
      function(server)
        lspconfig[server].setup({
          on_attach = on_attach,
          capabilities = capabilities,
        })
      end,

      ["ruff"] = function()
        lspconfig.ruff.setup({
          on_attach = on_attach,
          capabilities = capabilities,
          init_options = {
            settings = {
              args = {},
            },
          },
        })
      end,
    })
  end,
},

--------------------------------------------------
-- COMPLETION (CMP + COPILOT)
--------------------------------------------------
{
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "L3MON4D3/LuaSnip",
    "saadparwaiz1/cmp_luasnip",
    "zbirenbaum/copilot-cmp",
  },
  config = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    cmp.setup({
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ["<CR>"] = cmp.mapping.confirm({ select = true }),
        ["<C-e>"] = cmp.mapping.abort(),
      }),
      sources = {
        { name = "copilot" },
        { name = "nvim_lsp" },
        { name = "luasnip" },
        { name = "buffer" },
        { name = "path" },
      },
    })
  end,
},

--------------------------------------------------
-- GITHUB COPILOT
--------------------------------------------------
{
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  config = function()
    require("copilot").setup({
      suggestion = {
        enabled = true,
        auto_trigger = true,
        keymap = { accept = "<C-l>" },
      },
      panel = {
        enabled = true,
      },
    })
  end,
},

--------------------------------------------------
-- NEOAI (GPT)
--------------------------------------------------
{
  "Bryley/neoai.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
    "MunifTanjim/nui.nvim",
  },
  config = function()
    require("neoai").setup({
      provider = "openrouter",
      api_key = "REMOVED_API_KEY",
      model = "openai/gpt-4o-mini",
      mappings = {
        ["<leader>7"] = "code_complete",
        ["<leader>6"] = "explain_code",
        ["<leader>ar"] = "refactor",
        ["<leader>at"] = "unit_test",
        ["<leader>ad"] = "docstring",
      },
    })
  end,
},

--------------------------------------------------
-- FILE TREE
--------------------------------------------------
{
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    require("nvim-tree").setup()
    vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>")
  end,
},

--------------------------------------------------
-- TELESCOPE
--------------------------------------------------
{
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    require("telescope").setup()
    vim.keymap.set("n", "<leader>ff", ":Telescope find_files<CR>")
    vim.keymap.set("n", "<leader>fg", ":Telescope live_grep<CR>")
  end,
},

--------------------------------------------------
-- STATUSLINE
--------------------------------------------------
{
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    require("lualine").setup({ options = { theme = "auto" } })
  end,
},

--------------------------------------------------
-- JUPYTEXT
--------------------------------------------------
{
  "goerz/jupytext.vim",
  config = function()
    vim.g.jupytext_filetype_map = { python = "py:percent" }
  end,
},

--------------------------------------------------
-- COMMENTS
--------------------------------------------------
{
  "numToStr/Comment.nvim",
  config = function()
    require("Comment").setup()
  end,
},

--------------------------------------------------
-- THEME
--------------------------------------------------
{
  "folke/tokyonight.nvim",
  config = function()
    vim.cmd("colorscheme tokyonight")
  end,
},

})

--------------------------------------------------
-- PYTHON AUTOCMD
--------------------------------------------------
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.keymap.set("n", "<leader>r", ":w | !python3 %<CR>")
    local venv = os.getenv("VIRTUAL_ENV")
    vim.g.python3_host_prog = venv and (venv .. "/bin/python3") or "/usr/bin/python3"
  end,
})

