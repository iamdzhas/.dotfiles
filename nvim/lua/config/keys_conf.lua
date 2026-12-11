-- Reads keys/keys.conf: vim-style key settings shared with zsh and tmux.
-- Returns a table of its NAME=value lines, or {} when the file is missing.
local M = {}

local config_dir = vim.fn.resolve(vim.fn.stdpath("config")) -- the nvim/ folder of the dotfiles repo
local path = vim.fs.joinpath(vim.fs.dirname(config_dir), "keys", "keys.conf")

local file = io.open(path, "r")
if not file then
  return M
end
for line in file:lines() do
  local name, value = line:match("^([A-Z][A-Z_]*)=(.*)$")
  if name then
    M[name] = value
  end
end
file:close()

-- Splits a UTF-8 string into a list of characters.
function M.chars(s)
  local list = {}
  for ch in (s or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    table.insert(list, ch)
  end
  return list
end

-- Returns s typed on the Russian layout, or nil if a character has no twin.
function M.to_ru(s)
  local lat, cyr = M.chars(M.LATIN), M.chars(M.CYRILLIC)
  local index = {}
  for i, ch in ipairs(lat) do
    index[ch] = i
  end
  local out = {}
  for _, ch in ipairs(M.chars(s)) do
    if not index[ch] then
      return nil
    end
    table.insert(out, cyr[index[ch]])
  end
  return table.concat(out)
end

return M
