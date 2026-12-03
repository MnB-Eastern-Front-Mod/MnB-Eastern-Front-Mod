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

-- Runs once per side the faction holds; only wrap once.
function H.on_enable(faction)
  if not H.wrapped then
    H.wrapped = true
    wrap_non_standard()
  end
end

-- The game's window icon is set before QuarterMaster replaces this sprite.
function H.on_enable(faction)
  local path = faction.root .. "/misc/modIcon.png"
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

return H
