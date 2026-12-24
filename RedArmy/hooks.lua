-- Lua for what faction.toml can't do yet. See the wiki, Part 3, "Code: [hooks]".
local H = {}

-- Standardisation (battle condition)
-- At battle start the game asks nonStandard(gun) about each Allied soldier's gun, and swaps
-- every "non-standard" one for a Garand (SVT-40 here) or, for gunners, a BAR (DP here).
-- Its list of non-standard guns includes our PPSh-41, SVT-40 and MG42, so we wrap the function:
--   - our PPSh-41 and SVT-40, and a gunner's MG42, are standard
--   - any other German gun is swapped for the class's weapon in ISSUE
--   - the Diversant (and the Golden Boy perk) stay immune, as in the game

local SOVIET = { ppsh41 = true, svt40 = true }

-- Weapon issued per class. Anyone not listed (AT Rifleman, recruits) gets DEFAULT_ISSUE.
local ISSUE = {
  rifle = "svt40", medic = "svt40", officer = "svt40", comms = "svt40", sniper = "svt40",
  light = "pps", scout = "pps", engy = "pps", commando = "pps",
  gunner = "dp",
}
local DEFAULT_ISSUE = "svt40"

-- The deployed soldier carrying this gun, if any.
local function holder(gun)
  local troops = rawget(_G, "player") and player.deployedTroops
  if type(troops) ~= "table" then return nil end
  for _, dude in ipairs(troops) do
    if dude.weapon == gun then return dude end
  end
  return nil
end

-- True while the Standardisation condition is being applied.
local function standardising()
  local p = rawget(_G, "player")
  return p ~= nil and (tonumber(p.bcModStandard) or 0) > 0
end

local function immune(dude)
  if dude.faction ~= "allied" or dude.spec == "intel" then return true end
  local hasPerk = rawget(_G, "hasPerk")
  return type(hasPerk) == "function" and hasPerk(dude, 8)   -- perk 8: Golden Boy
end

local function wrap_non_standard()
  local orig = rawget(_G, "nonStandard")
  if type(orig) ~= "function" then
    print("[Eastern Front] nonStandard not found; Standardisation stays the game's")
    return
  end
  _G.nonStandard = function(gun, ...)
    if type(gun) ~= "table" or not standardising() then return orig(gun, ...) end
    local dude = holder(gun)
    if SOVIET[gun.tag] or (gun.tag == "mg42" and dude and dude.spec == "gunner") then return false end
    if not orig(gun, ...) then return false end
    if not dude or immune(dude) then return true end
    -- Swap the gun here, then report it as standard so the game doesn't swap it again.
    _G.weaponCreator(gun, ISSUE[dude.spec] or DEFAULT_ISSUE)
    return false
  end
end

-- Bayonet thrust
-- In the game every hand-to-hand attack is a rifle-butt swing. A soldier holding a weapon in
-- THRUST stabs straight ahead instead. This is looks only: the damage comes from the weapon's
-- melee keys in faction.toml. qm.toml has the draw patches that call efThrust below.

-- Weapon tag = the sprite drawn during the thrust:
--   "top"   the in-hand sprite (top_<tag>.png), as when aiming. The bayonet must show on it.
--   "side"  the menu sprite (side_<tag>.png), turned to point ahead.
local THRUST = {
  mosin44 = "top", ppd40dsz = "top", sks44 = "top"
}
local BACK, REACH = 8, 16   -- pixels the weapon slides back (wind-up, recovery) and forward (stab)

-- The game's four attack steps (wind-up, stab, stab held, pull back) use two thrust frames:
-- 1 drawn back, 2 stabbing. So the thrust plays 1, 2, 2, 1.
local STEP = { attack1 = 1, attack2 = 2, attack3 = 2, attack4 = 1 }

-- "top", "side" or nil (not thrusting). A "top" weapon without a top sprite uses "side".
local function thrust_kind(soldier)
  if not STEP[soldier.state] or type(soldier.weapon) ~= "table" then return nil end
  local kind = THRUST[soldier.weapon.tag]
  if kind == "top" and rawget(_G, "top_" .. soldier.weapon.tag) == nil then kind = "side" end
  return kind
end

local Thrust = {}

-- Soldier art: <unit>_thrust1 or 2 when [sprites] in faction.toml sets them, else the
-- game's attack frame (nil here).
function Thrust.frame(soldier)
  if not thrust_kind(soldier) then return nil end
  return rawget(_G, soldier.tag .. "_thrust" .. STEP[soldier.state])
end

-- The weapon image: the top sprite for a "top" thrust, else the game's side sprite (nil here).
function Thrust.gun(soldier)
  if thrust_kind(soldier) ~= "top" then return nil end
  return rawget(_G, "top_" .. soldier.weapon.tag)
end

-- Takes the game's angle, x/y scale and x/y offsets for the weapon and returns the thrust's.
-- Offsets: minus is forward.
function Thrust.pose(soldier, angle, sx, sy, x, y)
  local kind = thrust_kind(soldier)
  if not kind then return angle, sx, sy, x, y end
  local slide = -REACH
  if soldier.state == "attack1" or soldier.state == "attack4" then slide = BACK end
  if kind == "top" then return 0, 1, 1, 0, slide end
  return math.rad(-90), 0.7, 0.8, -slide, 0
end
H.thrust = Thrust

-- The game's window icon is set before QuarterMaster replaces this sprite.
local function set_window_icon(faction)
  local path = faction.root .. "/icons/modIcon.png"
  local file, err = io.open(path, "rb")
  if not file then
    error("can't read window icon " .. path .. ": " .. tostring(err))
  end
  local bytes = file:read("*a")
  file:close()
  if not bytes then
    error("can't read window icon data from " .. path)
  end

  local data = love.filesystem.newFileData(bytes, "modIcon.png")
  love.window.setIcon(love.image.newImageData(data))
end

-- OT-34: Sherman variant with a limited hull-mounted flame projector.
-- The cannon remains the game's Sherman cannon. Only the chosen variant burns.
local function update_ot34(dt)
  local p = rawget(_G, "player")
  if type(p) ~= "table" or type(p.deployedVehicles) ~= "table"
      or type(p.deployedTroops) ~= "table" or type(p.particles) ~= "table" then return end

  for _, tank in ipairs(p.deployedVehicles) do
    if tank.tag == "sherman" and tank.qmVariant == "red_army_ot34"
        and tank.faction == "allied" and tank.dead == 0 and tank.health > 0
        and (tank.driver or 0) > 0 then
      tank.ot34Fuel = tank.ot34Fuel or 250 -- 250 pulses at 0.12s: about 30s of continuous spray.
      tank.ot34Cooldown = math.max(0, (tank.ot34Cooldown or 0) - dt)
      tank.ot34SoundCooldown = math.max(0, (tank.ot34SoundCooldown or 0) - dt)
      tank.ot34FlameTime = math.max(0, (tank.ot34FlameTime or 0) - dt)
      -- Track the hull each frame so the stream moves with its nozzle.
      local fx, fy = -math.sin(tank.rotation), math.cos(tank.rotation)
      local mx, my = tank.x + 75 * fx, tank.y + 75 * fy

      if tank.ot34Fuel > 0 and tank.ot34Cooldown <= 0 then
        local function in_cone(soldier)
          local dx, dy = soldier.x - mx, soldier.y - my
          local ahead = dx * fx + dy * fy
          local side = math.abs(dx * fy - dy * fx)
          return ahead > 0 and ahead < 250 and side < 18 + ahead * 0.35
        end

        local enemyAhead = false
        for _, soldier in ipairs(p.deployedTroops) do
          if soldier.faction == "axis" and soldier.dead == 0
              and soldier.health > 0 and in_cone(soldier) then
            enemyAhead = true
            break
          end
        end

        if enemyAhead then
          tank.ot34Fuel = tank.ot34Fuel - 1
          tank.ot34Cooldown = 0.12
          tank.ot34FlameTime = 0.12

          -- As with infantry flamethrowers, friendly troops in the spray can burn.
          for _, soldier in ipairs(p.deployedTroops) do
            if soldier.dead == 0 and soldier.health > 0
                and (soldier.onFire or 0) == 0 and in_cone(soldier)
                and math.random() < 0.35 then
              soldier.onFire = 1
            end
          end

          if tank.ot34SoundCooldown <= 0 then
            local sound = rawget(_G, "flamerSound")
            if sound then sound:clone():play() end
            tank.ot34SoundCooldown = 0.8
          end
        end
      end
      -- The vanilla flash lives for 0.03s: emit it every update while firing.
      -- Fuel and ignition still tick separately, once per 0.12s.
      if tank.ot34FlameTime > 0 then
        local flame = {}
        addParticle(flame, "flamerFlash", mx, my, tank.rotation)
        -- particleUpdate follows vehicleUpdate; survive that update at low FPS.
        flame.lifeSpan = math.max(flame.lifeSpan, dt + 0.01)
        p.particles[#p.particles + 1] = flame
      end
    end
  end
end

local function wrap_vehicle_update()
  if H.ot34Wrapped then return end
  local original = rawget(_G, "vehicleUpdate")
  if type(original) ~= "function" then
    print("[Eastern Front] vehicleUpdate not found; OT-34 flamethrower inactive")
    return
  end
  _G.vehicleUpdate = function(dt)
    local result = original(dt)
    update_ot34(dt)
    return result
  end
  H.ot34Wrapped = true
end

-- Runs once per side the faction holds; the wrap is done only once.
function H.on_enable(faction)
  require("includes/ef_fab5000").install()
  if not H.wrapped then
    H.wrapped = true
    wrap_non_standard()
  end
  _G.efThrust = Thrust
  wrap_vehicle_update()
  set_window_icon(faction)
end

return H
