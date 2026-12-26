local Z = { range = 1000 } -- AI acquisition and firing limit
local pelletRange = 1100 -- pellets travel beyond the selected target
local nearDamage, farDamage = 180, 35
local halfAngle = math.rad(14)
local minCos = math.cos(halfAngle)

-- Airburst's dust, spread downrange in five bands of four impacts.
local function dustFan(v, fx, fy)
  for band = 0, 4 do
    for lane = 0, 3 do
      local r = 70 + (pelletRange - 70) * (band + math.random()) / 5
      local a = halfAngle * ((lane + math.random()) / 2 - 1)
      local forward, side = r * math.cos(a), r * math.sin(a)
      local x = v.x + fx * forward - fy * side
      local y = v.y + fy * forward + fx * side
      if los(v.x, x, v.y, y) then
        player.delayedAction[#player.delayedAction + 1] = {
          action = "createDust", timer = r / 1000,
          arg1 = x, arg2 = y, arg3 = 0, arg4 = 0, arg5 = 0
        }
      end
    end
  end
end

function Z.selected(v)
  return v and v.tag == "m5" and v.faction == "allied"
      and v.efCanister == true
end

function Z.toggle(x, y)
  local v = player.deployedVehicles[getNearestAlliedVeh(x, y)]
  if not v or v.tag ~= "m5" or v.faction ~= "allied"
      or v.dead ~= 0 or v.health <= 0
      or distanceCheck(x, y, v.x, v.y) >= 65 then return false end

  v.efCanister = not v.efCanister
  v.targetPointer, v.vehicleTarget, v.targetDistance = 0, 0, 99999
  ammoChange:clone():play()
  floatyText(v, v.efCanister and "ZiS-3: CANISTER" or "ZiS-3: STANDARD")
  return true
end

function Z.fire(v, target)
  local dx, dy = target.x - v.x, target.y - v.y
  local length = math.sqrt(dx*dx + dy*dy)
  if length == 0 then return end
  local fx, fy = dx / length, dy / length
  dustFan(v, fx, fy)
  local shot = {
    tag = "ef_zis3_canister", x = v.x, y = v.y, dad = v,
    blastRadius = 0, fragRadius = pelletRange + 1
  }
  for i = #player.deployedTroops, 1, -1 do
    local d = player.deployedTroops[i]
    if d.dead == 0 and d.health > 10 then
      local x, y = d.x - v.x, d.y - v.y
      local r = math.sqrt(x*x + y*y)
      if r > 0 and r <= pelletRange and x*fx + y*fy >= r*minCos then
        shot.fragDamage = math.floor(nearDamage - (nearDamage - farDamage)*r/pelletRange)
        exploDamageCheck(d, shot)
      end
    end
  end
end

return Z
