-- FAB-5000 defenses bypass. Damage and radii remain in faction.toml.
local M = {}
local active = false
local installed = false
local unpack_values = unpack or table.unpack

local function pack(...)
  return { n = select("#", ...), ... }
end

local function is_fab5000(tag)
  local qm = rawget(_G, "QM")
  local g = qm and qm.Ordnance and qm.Ordnance.now and qm.Ordnance.now.g
  if type(g) ~= "table" or tag ~= g.explosion then return false end
  return g.id == "red_army:pe8_fab5000"
      or g.id == "eastern_front:pe8_fab5000"
      or g.id == "pe8_fab5000"
end

function M.active()
  return active
end

function M.install()
  if installed then return end
  assert(type(rawget(_G, "createExplosion")) == "function", "FAB-5000: createExplosion missing")
  assert(type(rawget(_G, "__qm_veh_struck")) == "function", "FAB-5000: QM vehicle hook missing")
  assert(type(rawget(_G, "confuseTroops")) == "function", "FAB-5000: confuseTroops missing")
  local wrap = assert(rawget(_G, "__qm_wrap"), "FAB-5000: QM wrapper API missing")

  -- Track each explosion separately. Secondary vehicle/ammunition explosions do
  -- not inherit the bypass. Restore the previous context even when a call fails.
  wrap("createExplosion", function(original)
    return function(tag, ...)
      local previous = active
      active = is_fab5000(tag)
      local result = pack(pcall(original, tag, ...))
      active = previous
      if not result[1] then error(result[2], 0) end
      return unpack_values(result, 2, result.n)
    end
  end)

  -- Same penetration result as QM's top-attack check, without enabling guidance
  -- on an airstrike. Normal AT damage rolls still run afterward.
  wrap("__qm_veh_struck", function(original)
    return function(...)
      if active then return true end
      return original(...)
    end
  end)

  -- Ignore cover, perk 14 and experience stun saves for this blast only.
  -- Keep the game's range, health threshold and supplied stun duration.
  wrap("confuseTroops", function(original)
    return function(explo, range, hit, ...)
      if not active then return original(explo, range, hit, ...) end
      for _, dude in ipairs(player.deployedTroops) do
        if dude.health >= 10 and distanceCheck2(explo, dude) < range then
          dude.confused = math.max(0, dude.confused) + hit
          if (dude.faction == "allied" or dude.flagged > 0) and dude.dead == 0 then
            floatyText(dude, "*stunned*")
          end
        end
      end
    end
  end)

  _G.efFab5000 = M -- read by the pillbox and infantry cover patches
  installed = true
end

return M
