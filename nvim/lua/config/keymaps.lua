-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

if vim.fn.has("mac") == 1 then
  -- Cmd+C / Cmd+V en macOS
  vim.keymap.set({ "n", "v" }, "<D-c>", '"+y',    { desc = "Copy to clipboard" })
  vim.keymap.set({ "n", "v" }, "<D-v>", '"+p',    { desc = "Paste from clipboard" })
  vim.keymap.set("i",          "<D-v>", '<C-r>+', { desc = "Paste from clipboard (insert)" })
  vim.keymap.set("c",          "<D-v>", '<C-r>+', { desc = "Paste from clipboard (command)" })
else
  -- Ctrl+Shift+C / Ctrl+Shift+V en Linux (igual que terminales estándar)
  vim.keymap.set({ "n", "v" }, "<C-S-c>", '"+y',    { desc = "Copy to clipboard" })
  vim.keymap.set({ "n", "v" }, "<C-S-v>", '"+p',    { desc = "Paste from clipboard" })
  vim.keymap.set("i",          "<C-S-v>", '<C-r>+', { desc = "Paste from clipboard (insert)" })
end
