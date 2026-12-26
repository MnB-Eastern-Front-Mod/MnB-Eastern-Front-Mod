-- Lua for what faction.toml can't do yet. See the wiki, Part 3, "Code: [hooks]".
local H = {}

-- Runs once per side the faction holds.
function H.on_enable(faction)
  _G.efZis3 = require("includes/ef_zis3")
  require("includes/ef_fab5000").install()
end

return H
