# Red Army (QuarterMaster faction mod)

The Red Army takes over the Allied side of Mud and Blood. This folder is the mod itself.
The structure is complete; much of the content is still placeholder.

## Files

| File or folder | What it is |
|---|---|
| `mod.json` | The mod's id, name, version and the QuarterMaster features it uses. |
| `faction.toml` | The army: names, text, campaign maps, ranks, weapons, classes, grenades, fire missions, skills, buffs, battle conditions, commander abilities, perks, vehicles. Most work happens here. |
| `qm.toml` | Changes to the game's code (the rank icon's position, the melee skill fix, the FAB-5000 against pillboxes), loading the notification, the enemy's extra units in some sectors and Classic's map, the Red October steelworks. |
| `letter.lua` | The notification of death shown in place of the letter home: its words, dates and places, and who gets it. |
| `hooks.lua`, `fab5000.lua` | What the FAB-5000 does beyond its numbers: no cover, armour or pillbox stops it. `hooks.lua` only starts it. |
| `structures.toml` | The walls and cover of the steelworks' workshops. |
| `names/` | Soldier name lists, one name per line. |
| `units/<unit>/` | Soldier art, one image per animation frame (`idle.png`, `aim.png` ...). |
| `weapons/` | Weapon art: `top_<tag>.png` (in hand) and `side_<tag>.png` (in menus). |
| `sounds/` | Weapon sounds. |
| `voices/`, `voices_partisans/` | Voice lines, named like the game's (`contact1.wav` ...). |
| `vehicles/<name>/` | Vehicle art: `body.png`, `turret.png`, `husk.png`, `debris1.png` ... |
| `icons/`, `misc/` | Class badges and other images and sounds. The notification's paper is `misc/notice_sheet.png`, its seal `misc/notice_seal.png`. |
| `fonts/` | The notification's handwriting (Bad Script) and print (PT Serif), with their licenses. |
| `faction.schema.json` | Lets editors check `faction.toml` as you type. Don't edit it. |

## Real and placeholder

Comments in `faction.toml` mark what is REAL (from the planning doc or the Weapons Stats
sheet) and what is a PLACEHOLDER to replace. Lines starting with `# ` are switched off; remove
the `# ` to switch one on. Anything left out stays vanilla.

Real so far: ranks, campaign map names, 34 weapons with stats and text (31 with their own art),
AT rifle behaviour, the M44's bayonet (melee bonuses and the thrust), grenades, the 12 classes'
names, start weapons and unlocks, the Strelok's and Radist's skills, the Officer's and Assault
Sapper's passives, the Party Member perk, battle conditions, commander abilities, 7 vehicle
names and the partisan weapon pool.

Still placeholder: name lists, some soldier frames (mortar, bazooka and burning men are the
game's), voices, vehicle art other than the T-34s', T-70's, ZiS-3's and ML-20's, class descriptions,
most bonuses and icons, most numbers of the skills, buffs and fire missions, which map each
campaign sector gets, the enemy's extra units, and the notification's paper, seal, dates, places of
burial, home towns and order number.

## Checking your work

The mod needs Mud and Blood 1.0 and QuarterMaster 4.0.0 or newer. Run this after every change (`qm.exe` comes with
QuarterMaster):

```
qm faction check RedArmy
```

Errors must be fixed. Most warnings name art or sound that is still vanilla.

## Adding a weapon sprite

1. Save the image as `weapons/top_<tag>.png` or `weapons/side_<tag>.png` (100x100 px).
2. In `faction.toml`, find the weapon and remove the `# ` in front of its `top_sprite` or `side_sprite` line.
3. Run the check.

Full guide: QuarterMaster modding wiki, Part 3 ("Faction mods").
