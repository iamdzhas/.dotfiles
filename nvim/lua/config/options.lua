-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Russian layout in normal, visual and operator-pending modes: each Cyrillic key
-- acts as the Latin key in the same position. Table in keys/keys.conf.
local keys = require("config.keys_conf")
local lat, cyr = keys.chars(keys.LATIN), keys.chars(keys.CYRILLIC)
if #lat > 0 and #lat == #cyr then
  local esc = function(ch)
    return (ch:gsub("([,;\\])", "\\%1"))
  end
  local pairs_list = {}
  for i = 1, #lat do
    table.insert(pairs_list, esc(cyr[i]) .. esc(lat[i]))
  end
  vim.opt.langmap = table.concat(pairs_list, ",")
end
