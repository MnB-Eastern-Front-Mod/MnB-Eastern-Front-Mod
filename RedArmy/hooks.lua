-- Lua for what faction.toml can't do yet. See the wiki, Part 3, "Code: [hooks]".
local H = {}

-- Runs once per side the faction holds.
function H.on_enable(faction)
  -- Read the buff ID as registered by QM, including its faction prefix.
  _G.efHail = function(soldier)
    if soldier.spec ~= "light" or soldier.faction ~= "allied" then return false end
    local skill = QM.Skills.get("light", 3)
    local id = skill and skill.buff
    if type(id) == "string" and id:match("hail_of_fire$") and QM.Buffs.has(soldier, id) then
      return true
    end
    -- Drop leftover gunner targets when normal light infantry targeting resumes.
    if soldier.targetOpportunities and #soldier.targetOpportunities > 0 then
      soldier.targetOpportunities = {}
    end
    return false
  end
  _G.efZis3 = require("includes/ef_zis3")
  require("includes/ef_fab5000").install()
end

return H
