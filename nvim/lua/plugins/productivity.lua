return {

  -- Tema principal: synthwave/cyberpunk, fondo morado suave #262335, glow neon
  {
    "maxmx03/fluoromachine.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      theme = "retrowave", -- opciones: "fluoromachine" | "retrowave" | "delta"
      transparent = false,
      glow = true,
    },
    config = function(_, opts)
      require("fluoromachine").setup(opts)
      vim.cmd("colorscheme fluoromachine")
    end,
  },

  -- Tema alternativo: TokyoNight con paleta cyberpunk (prueba con :colorscheme neon-netrunner-night)
  {
    "Zeioth/neon.nvim",
    lazy = true,
    priority = 999,
    opts = { style = "netrunner" }, -- cyberpunk | netrunner | punkpeach | cherrykiss
  },

  -- Navegación: marca hasta 4 archivos y cambia entre ellos al instante
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      {
        "<leader>ha",
        function()
          require("harpoon"):list():add()
        end,
        desc = "Harpoon: add file",
      },
      {
        "<leader>hh",
        function()
          require("harpoon").ui:toggle_quick_menu(require("harpoon"):list())
        end,
        desc = "Harpoon: menu",
      },
      {
        "<leader>1",
        function()
          require("harpoon"):list():select(1)
        end,
        desc = "Harpoon: file 1",
      },
      {
        "<leader>2",
        function()
          require("harpoon"):list():select(2)
        end,
        desc = "Harpoon: file 2",
      },
      {
        "<leader>3",
        function()
          require("harpoon"):list():select(3)
        end,
        desc = "Harpoon: file 3",
      },
      {
        "<leader>4",
        function()
          require("harpoon"):list():select(4)
        end,
        desc = "Harpoon: file 4",
      },
    },
    opts = {},
  },

  -- Historial de undo como árbol navegable — nunca pierdes código
  {
    "mbbill/undotree",
    keys = {
      { "<leader>uu", "<cmd>UndotreeToggle<cr>", desc = "Undotree: toggle" },
    },
  },
}
