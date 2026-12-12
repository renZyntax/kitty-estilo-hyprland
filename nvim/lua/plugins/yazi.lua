return {
  {
    "mikavilpas/yazi.nvim",
    event = "VeryLazy",
    -- Las carpetas las abre yazi (open_for_directories), así que netrw no se carga
    init = function()
      vim.g.loaded_netrwPlugin = 1
    end,
    keys = {
      { "<leader>fy", "<cmd>Yazi<cr>", desc = "Yazi (current file)" },
      { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
    },
    opts = {
      open_for_directories = true,
      use_ya_for_events_reading = true,
      use_yazi_client_id_as_key = true,
      integrations = {
        resolve_relative_path_application = "fd",
      },
    },
  },
}
