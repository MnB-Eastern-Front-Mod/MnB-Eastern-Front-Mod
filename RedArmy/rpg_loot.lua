-- One carried grenade in the normal right-click equipment slot.
local R = {}
local items = {
  rpg40 = { class = "engy", name = "RPG-40", text = "High-explosive impact grenade" },
  rpg43 = { class = "sapper", name = "RPG-43", text = "Shaped-charge anti-tank grenade" },
}

function R.install(faction)
  local weights = {}
  for id, item in pairs(items) do
    local dir = faction.root .. "/misc/ordnance/"
    local ground = QM.Data.image(dir .. "loot_" .. id .. ".png")
    local pack = QM.Data.image(dir .. "pack_" .. id .. ".png")
    if ground and pack then
      _G["loot_" .. id], _G["pack_" .. id] = ground, pack
      _G["lootText_" .. id] = item.name .. " - " .. item.text .. ". Right-click to throw once equipped."
      if classicLootNames then classicLootNames[id] = item.name end
      weights["loot_" .. id] = 1
    end
  end
  QM.Pools.edit("loot", { weights = weights })
  QM.Pools.edit("supply", { weights = weights })
  return R
end

function R.pickup(dude, id)
  if not items[id] then return false end
  dropExtraLoot(id, dude)
  dude.efRpg = id
  return true
end

function R.drop(dude)
  if not items[dude.efRpg] then return end
  local loot = { name = "loot_" .. dude.efRpg, x = dude.x, y = dude.y,
    flagged = 1, faction = "allied", argument = "", size = 10, life = 60,
    rotation = math.rad(randNbr(360)) }
  screenSanity(loot)
  table.insert(player.lootables, loot)
  dude.efRpg = nil
end

-- Use the same registered projectile as the class skill without spending
-- a regular frag, changing the skill cooldown, or triggering the PWM swap.
function R.projectile(id)
  local item = items[id]
  if not item then return end
  local skill = QM.Skills.get(item.class, 1)
  local g = skill and skill.ordnance
  if type(g) == "table" and g.id:sub(-#id) == id then return g end
  for key, def in pairs(QM.Ordnance.byId) do
    if key == id or key:sub(-#id-1) == ":" .. id then return def end
  end
end

function R.release(i)
  local dude = player.deployedTroops[i]
  if dude.efRpg ~= dude.grenadeType then return end
  local g = R.projectile(dude.efRpg)
  if not g then return end
  local shot = {}
  for key, value in pairs(g) do shot[key] = value end
  shot.uses = nil
  QM.Ordnance.throw(i, shot, dude.fragx, dude.fragy)
  dude.efRpg = nil
  giveExtraLoot(dude)
end

return R
