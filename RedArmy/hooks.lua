-- hooks.lua: small bits of code for things faction.toml can't say yet.
-- See the wiki, Part 3, "Code: [hooks]".
local H = {}

-- Primary AT rifles: the prone-firing patches in qm.toml look for weapon.primaryAT. It follows
-- faction.toml: an AT rifle (class "atRifle") on its own magazine, which kind = "at_rifle"
-- gives the PTRD, PTRS and Boys AT. So a new primary AT rifle only needs that kind there.
-- A weapon table is reused when a soldier changes guns, so the flag is set or cleared every time.
function H.on_weapon_created(weapon, tag)
  local W = _G.QM and _G.QM.Weapons
  local b = W and W.get(tag)
  weapon.primaryAT = (weapon.class == "atRifle" and b and b.ammo == "magazine") or nil
end

return H
