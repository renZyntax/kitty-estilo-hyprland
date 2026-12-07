return {
  -- Shell / Bash LSP
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = {},
        -- Python: al autocompletar una función, añade los paréntesis
        -- automáticamente -> escribir "prin" + Tab inserta "print(|)".
        pyright = {
          settings = {
            python = {
              analysis = {
                completeFunctionParens = true,
              },
            },
          },
        },
        clangd = {
          keys = {
            { "<leader>ch", "<cmd>ClangdSwitchSourceHeader<cr>", desc = "Switch Source/Header (C/C++)" },
          },
        },
      },
    },
  },

  -- Mason: ensure shell tools are installed
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "bash-language-server",
        "shellcheck",
        "shfmt",
      },
    },
  },
}
