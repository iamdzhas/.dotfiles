-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Exit insert mode with ESCAPE_ALIAS from keys/keys.conf, and its Russian-layout twin.
local keys = require("config.keys_conf")
if keys.ESCAPE_ALIAS and keys.ESCAPE_ALIAS ~= "" then
  vim.keymap.set("i", keys.ESCAPE_ALIAS, "<Esc>", { desc = "Exit insert mode" })
  -- The Russian twin cannot be a mapping: insert-mode mappings never fire on
  -- characters listed in 'langmap' (set in options.lua). Watch typed characters instead.
  local ru = keys.ESCAPE_ALIAS_RU == "yes" and keys.to_ru(keys.ESCAPE_ALIAS)
  if ru then
    local alias = keys.chars(ru)
    local matched, last_time = 0, 0
    vim.api.nvim_create_autocmd("InsertCharPre", {
      desc = "Exit insert mode (Russian-layout escape alias)",
      callback = function()
        local now = vim.uv.now()
        if matched > 0 and now - last_time > vim.o.timeoutlen then
          matched = 0
        end
        last_time = now
        if vim.v.char == alias[matched + 1] then
          matched = matched + 1
        else
          matched = vim.v.char == alias[1] and 1 or 0
        end
        if matched == #alias then
          matched = 0
          vim.v.char = ""
          local keys_to_feed = string.rep("<BS>", #alias - 1) .. "<Esc>"
          vim.schedule(function()
            vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys_to_feed, true, false, true), "n", false)
          end)
        end
      end,
    })
  end
end
