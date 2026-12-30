-- Lua for what faction.toml can't do yet. See the wiki, Part 3, "Code: [hooks]".
local H = {}

-- Run after vanilla has handled delivery, theft and the cargo sprite change.
local function guideT20(truck)
  if truck.faction ~= "allied" then return end
  truck.showDriver = 0
  if truck.sideRoller ~= 0 or truck.driver <= 0 or truck.health <= 0
    or truck.playerControlled == 1 or truck.operationalTimer <= 0 then return end
  local loaded = truck.ammoCrate > 0
  if not loaded and not truck.efDelivered then return end

  -- Drive to a recipient first, then trail the leading fit squad member.
  local lead
  for _, unit in ipairs(player.deployedTroops) do
    if unit.faction == "allied" and unit.playerControlled == 1
      and unit.health > 10 and unit.onFire <= 0
      and (not lead or unit.x > lead.x) then
      lead = unit
    end
  end
  if lead then
    truck.targetx = loaded and lead.x or math.max(0, lead.x - 150)
    truck.targety = lead.y
  elseif loaded then
    truck.targetx, truck.targety = truck.x, truck.y
  end
end

-- Runs once per side the faction holds.
function H.on_enable(faction)
  -- Check the final loadout after QM has equipped reinforcements and passengers.
  _G.efNpcGunners = { grunt = true, para = true, french = true }
  _G.efGuideT20 = guideT20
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
  _G.efRpgLoot = require("includes/ef_rpg_loot").install(faction)
  require("includes/ef_fab5000").install()
end

return H
