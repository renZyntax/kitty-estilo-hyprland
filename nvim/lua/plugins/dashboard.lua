-- El banner de la portada sale de scripts/logo.sh. Si existe scripts/logo.local.sh, se usa
-- ese: git lo ignora, así que ahí va el banner propio de cada uno.
local scripts = vim.fn.stdpath("config") .. "/scripts/"
local logo = vim.fn.filereadable(scripts .. "logo.local.sh") == 1 and "logo.local.sh" or "logo.sh"

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            {
              icon = " ",
              key = "c",
              desc = "Config",
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
            },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = " ", key = "t", desc = "Theme", action = ":lua require('fzf-lua').colorschemes()" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          {
            section = "terminal",
            cmd = scripts .. logo,
            height = 6,
            width = 80,
            ttl = 0,
            indent = 0,
            padding = { 2, 0 },
          },
          { section = "keys", gap = 1, padding = 1 },
          { section = "recent_files", limit = 5, title = "Recent", padding = 1 },
          { section = "startup" },
        },
      },
    },
  },
}
