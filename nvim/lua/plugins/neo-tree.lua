return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    keys = {
      { "<leader>e", "<cmd>Neotree reveal toggle<cr>", desc = "File Explorer (Neo-tree)" },
      { "<leader>E", "<cmd>Neotree focus<cr>", desc = "File Explorer focus" },
      { "<leader>ge", "<cmd>Neotree git_status toggle<cr>", desc = "Git Explorer" },
    },
    -- LazyVim abre Neo-tree por su cuenta cuando nvim recibe una carpeta (`nvim .`).
    -- Aquí las carpetas las abre yazi, así que ese arranque automático queda vacío.
    init = function() end,
    opts = {
      close_if_last_window = true,
      popup_border_style = "rounded",
      enable_git_status = true,
      enable_diagnostics = true,

      default_component_configs = {
        indent = {
          indent_size = 2,
          padding = 1,
          with_markers = true,
          indent_marker = "│",
          last_indent_marker = "└",
          with_expanders = true,
        },
        icon = {
          folder_closed = "",
          folder_open = "",
          folder_empty = "",
        },
        modified = {
          symbol = "●",
        },
        git_status = {
          symbols = {
            added = "",
            modified = "",
            deleted = "✖",
            renamed = "➜",
            untracked = "★",
            ignored = "◌",
            unstaged = "✗",
            staged = "✓",
            conflict = "",
          },
        },
      },

      window = {
        position = "left",
        width = 35,
        mappings = {
          ["<space>"] = "none", -- libera space para que funcione <leader>
          ["<cr>"] = "open",
          ["l"] = "open", -- abrir con l (natural para vim)
          ["h"] = "close_node",
          ["v"] = "open_vsplit",
          ["s"] = "open_split",
          ["t"] = "open_tabnew",
          ["a"] = { "add", config = { show_path = "relative" } },
          ["A"] = "add_directory",
          ["d"] = "delete",
          ["r"] = "rename",
          ["y"] = "copy_to_clipboard",
          ["x"] = "cut_to_clipboard",
          ["p"] = "paste_from_clipboard",
          ["P"] = "toggle_preview",
          ["q"] = "close_window",
          ["?"] = "show_help",
          ["<"] = "prev_source",
          [">"] = "next_source",
        },
      },

      filesystem = {
        -- Al abrir una carpeta, Neo-tree no ocupa su lugar: lo hace yazi
        hijack_netrw_behavior = "disabled",
        filtered_items = {
          visible = false,
          hide_dotfiles = false, -- muestra archivos ocultos (.env, .gitignore)
          hide_gitignored = true,
          hide_by_name = { "node_modules", ".git", "__pycache__" },
          never_show = { ".DS_Store" },
        },
        follow_current_file = {
          enabled = true, -- el sidebar sigue el archivo que estás editando
          leave_dirs_open = false,
        },
        group_empty_dirs = true,
        use_libuv_file_watcher = true, -- refresca automáticamente al cambiar archivos
      },

      buffers = {
        follow_current_file = {
          enabled = true,
        },
      },

      git_status = {
        window = {
          position = "float",
        },
      },
    },
  },
}
