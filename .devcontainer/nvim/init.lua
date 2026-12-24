---------------------------------------------------------------------------
-- Basic settings
---------------------------------------------------------------------------
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.mouse = "a"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.termguicolors = true

---------------------------------------------------------------------------
-- Plugin manager (lazy.nvim), downloaded on first run
---------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

---------------------------------------------------------------------------
-- Plugins
---------------------------------------------------------------------------
require("lazy").setup({
  -- Color scheme
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("kanagawa").setup({ theme = "wave" }) -- "wave" | "dragon" | "lotus"
      vim.cmd.colorscheme("kanagawa")
    end,
  },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>/", builtin.live_grep, { desc = "Fuzzy search text in project" })
      vim.keymap.set("n", "<leader>ff", builtin.git_files, { desc = "Find committed file" })
    end,
  },

  -- File tree
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        view = { side = "right", width = 35 },
      })
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })
    end,
  },

  -- Git change markers
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        signs = {
          add = { text = "+" },
          change = { text = "~" },
          delete = { text = "_" },
          topdelete = { text = "‾" },
          changedelete = { text = "~" },
        },
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          vim.keymap.set("n", "<leader>hp", gs.preview_hunk, { buffer = bufnr, desc = "Gitsigns: preview hunk" })
        end,
      })
    end,
  },

  -- Language servers: TypeScript (hover, go to definition) and ESLint (linting)
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Shortcuts for any language server
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local function map(keys, action, desc)
            vim.keymap.set("n", keys, action, { buffer = args.buf, desc = desc })
          end

          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>k", vim.diagnostic.open_float, "Show diagnostic")
          map("K", vim.lsp.buf.hover, "Hover")
          map("gd", vim.lsp.buf.definition, "Go to definition")
        end,
      })

      -- lspconfig's own on_attach creates the :LspEslintFixAll command
      local base_on_attach = vim.lsp.config.eslint.on_attach

      vim.lsp.config("eslint", {
        on_attach = function(client, bufnr)
          base_on_attach(client, bufnr)
          vim.keymap.set("n", "<leader>ef", "<cmd>LspEslintFixAll<cr>", { buffer = bufnr, desc = "ESLint: fix all" })
          -- Fix everything ESLint can before the file is written
          vim.api.nvim_create_autocmd("BufWritePre", { buffer = bufnr, command = "LspEslintFixAll" })
        end,
        settings = {
          experimental = { useFlatConfig = true },
          workingDirectory = { mode = "auto" },
        },
      })

      vim.lsp.enable({ "ts_ls", "eslint" })
    end,
  },
})
