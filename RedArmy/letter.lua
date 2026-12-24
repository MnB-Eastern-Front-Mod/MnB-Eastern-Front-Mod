-- The notification of death ("pokhoronka") a family gets, in place of the game's letter home.
-- Read from the memorial and after a battle. The game's own letter stays in the save.
--
--   The paper: misc/notice_sheet.png and misc/notice_seal.png, named under [sprites] in faction.toml.
--   Both are PLACEHOLDER art. To redraw one, keep its shape (the sheet is 620 x 540, or twice that)
--   and leave the words off: they are written here.
--   REAL and PLACEHOLDER mean the same as in faction.toml.
local g = love.graphics
local UI = require 'includes/trenchUI'
local Notice = {}

-- Who gets the form. PLACEHOLDER: everyone. With a number, a man with that many patrols or more gets
-- the game's own letter instead (2: the form is only for men who fall on their first patrol).
local LETTER_FROM = nil

local ORDER = '220'                    -- PLACEHOLDER: from a form of 1945, not confirmed for the years before
local REGIMENT = '117'
local STAMP = { '117-й ГВАРДЕЙСКИЙ', 'СТРЕЛКОВЫЙ ПОЛК', '39-й гв. стр. дивизии' }
local DAYS_TO_WRITE = 12               -- PLACEHOLDER: days between the death and the form

-- Where and when, by the game's name for the sector. day is the campaign day the game starts it on;
-- a death part of the way through falls as far between from and to.
-- PLACEHOLDER: the dates follow the real campaign and the planning doc's order, to be checked.
local sectors = {
  { game = 'Omaha Beach',        day = 1,   from = { 24, 10, 1943 }, to = { 24, 10, 1943 }, fell = 'on the Dnieper, near Chapli', buried = 'in a mass grave near Chapli' },
  { game = 'Aure Valley',        day = 2,   from = { 25, 10, 1943 }, to = { 26, 10, 1943 }, fell = 'in Dnipropetrovsk', buried = 'in a military cemetery in Dnipropetrovsk' },
  { game = 'Hedgerows',          day = 5,   from = { 27, 10, 1943 }, to = { 8, 2, 1944 },   fell = 'in the Nikopol region', buried = 'in a military cemetery in Nikopol' },
  { game = 'St-Lo',              day = 25,  from = { 9, 2, 1944 },   to = { 5, 3, 1944 },   fell = 'on the Inhulets River', buried = 'in a mass grave by the Inhulets' },
  { game = 'Vire',               day = 48,  from = { 6, 3, 1944 },   to = { 17, 3, 1944 },  fell = 'west of the Inhulets River', buried = 'in a mass grave by the Inhulets' },
  { game = 'Operation Lüttich',  day = 62,  from = { 18, 3, 1944 },  to = { 27, 3, 1944 },  fell = 'on the Southern Bug', buried = 'in a mass grave by the Southern Bug' },
  { game = 'Outskirts of Brest', day = 68,  from = { 28, 3, 1944 },  to = { 7, 4, 1944 },   fell = 'in the Odessa region', buried = 'in a military cemetery in Odessa' },
  { game = 'Brest Fortress',     day = 85,  from = { 8, 4, 1944 },   to = { 10, 4, 1944 },  fell = 'in Odessa', buried = 'in a military cemetery in Odessa' },
  { game = 'Siegfried Line',     day = 105, from = { 14, 4, 1944 },  to = { 10, 6, 1944 },  fell = 'on the Dniester, near Sherpen', buried = 'in a mass grave near Sherpen' },
  { game = 'Aachen',             day = 108, from = { 18, 7, 1944 },  to = { 21, 7, 1944 },  fell = 'on the Western Bug', buried = 'in a military cemetery near Kovel' },
  { game = 'Hürtgen Forest',     day = 137, from = { 22, 7, 1944 },  to = { 25, 7, 1944 },  fell = 'in Lublin, Poland', buried = 'in a military cemetery in Lublin' },
  { game = 'Rhine',              day = 163, from = { 1, 8, 1944 },   to = { 3, 8, 1944 },   fell = 'on the Vistula, Poland', buried = 'in a mass grave by the Vistula' },
  { game = 'Ardenne',            day = 185, from = { 4, 8, 1944 },   to = { 13, 1, 1945 },  fell = 'near Magnuszew, Poland', buried = 'in a military cemetery in Magnuszew' },
  { game = 'Roer',               day = 216, from = { 14, 1, 1945 },  to = { 2, 2, 1945 },   fell = 'between the Vistula and the Oder', buried = 'in a mass grave in Poland' },
  { game = 'Cologne Plain',      day = 232, from = { 3, 2, 1945 },   to = { 14, 2, 1945 },  fell = 'in Kustrin, Germany', buried = 'in a military cemetery in Kustrin' },
  { game = 'München-Gladbach',   day = 262, from = { 15, 2, 1945 },  to = { 20, 2, 1945 },  fell = 'on the Oder, Germany', buried = 'in a mass grave by the Oder' },
  { game = 'Heart of Germany',   day = 268, from = { 21, 2, 1945 },  to = { 15, 4, 1945 },  fell = 'near Kustrin, Germany', buried = 'in a military cemetery in Kustrin' },
  { game = 'Elbe River',         day = 330, from = { 16, 4, 1945 },  to = { 19, 4, 1945 },  fell = 'on the Seelow Heights, Germany', buried = 'in a military cemetery in Seelow' },
  { game = 'Berlin',             day = 333, from = { 20, 4, 1945 },  to = { 2, 5, 1945 },   fell = 'in Berlin, Germany', buried = 'in a military cemetery in Berlin' },
}

-- What the game does not know of a man. PLACEHOLDER: picked by his name and age, so each man keeps his.
local homes = { 'Moscow', 'Gorky', 'Kazan', 'Saratov', 'Tula', 'Voronezh', 'Ryazan', 'Penza', 'Kuibyshev', 'Sverdlovsk', 'Chelyabinsk', 'Omsk',
  'Novosibirsk', 'Tashkent', 'Alma-Ata', 'Tbilisi', 'Baku', 'Yaroslavl', 'Vologda', 'Kirov' }
local fathers = { 'Andreevich', 'Alekseevich', 'Fyodorovich', 'Grigorievich', 'Ivanovich', 'Mikhailovich', 'Nikolaevich', 'Pavlovich', 'Petrovich',
  'Sergeevich', 'Stepanovich', 'Vasilievich' }
-- The game gives an initial. Letters without a Russian name stay an initial.
local first = { A = 'Aleksei', B = 'Boris', D = 'Dmitri', E = 'Efim', F = 'Fyodor', G = 'Grigori', I = 'Ivan', K = 'Konstantin', L = 'Leonid',
  M = 'Mikhail', N = 'Nikolai', O = 'Oleg', P = 'Pavel', R = 'Roman', S = 'Sergei', T = 'Timofei', U = 'Ustin', V = 'Vasili', Y = 'Yuri', Z = 'Zakhar' }

-- ---- the man ------------------------------------------------------------------------------------
local months = { 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December' }
local function long(m, y) return m == 2 and (y % 4 == 0 and 29 or 28) or (m == 4 or m == 6 or m == 9 or m == 11) and 30 or 31 end
--- The date `n` days after `date`.
local function later(date, n)
  local d, m, y = date[1] + n, date[2], date[3]
  while d > long(m, y) do
    d, m = d - long(m, y), m + 1
    if m > 12 then m, y = 1, y + 1 end
  end
  return { d, m, y }
end
local function between(a, b)
  local n = 0
  while a[1] ~= b[1] or a[2] ~= b[2] or a[3] ~= b[3] do a, n = later(a, 1), n + 1 end
  return n
end
local function written(date) return date[1] .. ' ' .. months[date[2]] .. ' ' .. date[3] end

local function pick(list, s, salt)
  local n = salt + (s.age or 0)
  for i = 1, #s.name do n = (n * 31 + s.name:byte(i)) % 1000003 end
  return list[n % #list + 1]
end
--- "I. Petrov" as the form has it: "Petrov, Ivan Andreevich". A name the player gave stays as it is.
local function full_name(s)
  local given, last = s.name:match('^(%S+)%s+(.+)$')
  if not given then return s.name end
  return last .. ', ' .. (first[given:match('^(%a)%.$')] or given) .. ' ' .. pick(fathers, s, 7)
end
--- When and where he fell and lies, from the sector and the campaign's day.
local function fate(s)
  for i, p in ipairs(sectors) do
    if p.game == s.locationOfDeath then
      local stop = sectors[i + 1] and sectors[i + 1].day or p.day + 1
      local part = math.max(0, math.min(1, ((s.dateOfDeath or p.day) - p.day) / math.max(1, stop - 1 - p.day)))
      return later(p.from, math.floor(between(p.from, p.to) * part + .5)), p.fell, p.buried
    end
  end
  return nil, 'in ' .. (s.locationOfDeath or 'battle'), 'at the place of battle'
end
local function number(s)
  for i, d in ipairs(player.cimetery) do if d == s then return i .. '/' .. REGIMENT end end
  return REGIMENT
end

-- ---- the form -----------------------------------------------------------------------------------
local INK, PEN, STAMPED = { 40, 34, 28 }, { 58, 40, 110 }, { 60, 66, 84 }
local function set(c, a) g.setColor(c[1] / 255, c[2] / 255, c[3] / 255, a or 1) end

local files, fonts = {}, {}
--- A font of the mod's fonts folder. Without the file (a mod run from a zip), the game's small print.
local function font(name, size)
  local key = name .. size
  if not fonts[key] then
    if files[name] == nil then
      local f = Notice.dir and io.open(Notice.dir .. '/fonts/' .. name, 'rb')
      files[name] = f and love.filesystem.newFileData(f:read('*a'), name) or false
      if f then f:close() end
    end
    fonts[key] = files[name] and g.newFont(files[name], size) or g.newFont(size - 3)
  end
  return fonts[key]
end
local function Print(n) return font('PT_Serif-Web-Bold.ttf', n) end
local function Hand(n) return font('BadScript-Regular.ttf', n) end

local X, Y, W, H = 330, 97, 620, 540   -- the place is worked out from the page it is on
--- The form's printed words.
local function form(s, x, y, size, w, align)
  g.setFont(Print(size or 16))
  set(INK)
  g.printf(s, X + x, Y + y, w or 560, align or 'left')
end
--- What the clerk wrote on the line at `x`, `w` wide, as large as it fits.
local function pen(s, x, line, w, size, align)
  g.setColor(INK[1] / 255, INK[2] / 255, INK[3] / 255)
  g.rectangle('fill', X + x, Y + line, w, 1)
  size = size or 23
  while size > 12 and Hand(size):getWidth(s) > w - 14 do size = size - 1 end
  local f = Hand(size)
  g.setFont(f)
  set(PEN)
  -- Twice, half a pixel apart: a wet pen, not a fine one.
  for i = 0, 1 do g.printf(s, X + x + 7 + i * .6, Y + line - math.floor(f:getHeight() * .8), w - 7, align or 'left') end
end
--- A signature: one stroke of the pen through the points.
local function sign(x, y, p, c)
  local line, n = {}, #p / 2
  local function at(i) i = math.max(1, math.min(n, i)) return p[i * 2 - 1], p[i * 2] end
  for i = 1, n - 1 do
    local x0, y0 = at(i - 1)
    local x1, y1 = at(i)
    local x2, y2 = at(i + 1)
    local x3, y3 = at(i + 2)
    for t = 0, .95, .05 do
      local a, b, d, e = -t ^ 3 + 2 * t ^ 2 - t, 3 * t ^ 3 - 5 * t ^ 2 + 2, -3 * t ^ 3 + 4 * t ^ 2 + t, t ^ 3 - t ^ 2
      line[#line + 1] = X + x + (a * x0 + b * x1 + d * x2 + e * x3) / 2
      line[#line + 1] = Y + y + (a * y0 + b * y1 + d * y2 + e * y3) / 2
    end
  end
  set(c)
  g.setLineWidth(1.7)
  g.line(line)
end

--- The whole form for one man, in the middle of the page's box for a letter. False: he gets the letter.
local function sheet(s, x, y, w, h)
  if not (noticeSheet and noticeSeal) or LETTER_FROM and (s.patrols or 0) >= LETTER_FROM then return false end
  X, Y = math.floor(x + (w - W) / 2), math.floor(y + (h - H) / 2)
  local died, fell, buried = fate(s)
  local year = tostring(s.yearOfDeath or 1944)
  g.setLineStyle('smooth')
  g.setColor(1, 1, 1)
  g.draw(noticeSheet, X, Y, 0, W / noticeSheet:getWidth(), H / noticeSheet:getHeight())
  -- The cut line down the left.
  set(INK)
  g.rectangle('fill', X + 40, Y + 24, 2, 490)
  g.setFont(Print(11))
  g.print('Л И Н И Я   О Т Р Е З А', X + 18, Y + 330, -math.pi / 2)
  -- The unit's stamp.
  g.push()
  g.translate(X + 58, Y + 34)
  g.rotate(-.03)
  set(STAMPED, .72)
  for i, l in ipairs(STAMP) do
    g.setFont(UI.font(i == 3 and 15 or 17))
    g.printf(l, 0, (i - 1) * 23, 180, 'center')
  end
  g.pop()

  pen(died and written(later(died, DAYS_TO_WRITE)) or year, 58, 146, 170, 22)
  form('No.', 58, 158)
  pen(number(s), 90, 180, 138, 22)
  form('NOTIFICATION', 250, 26, 30, 330, 'center')
  form('Your', 250, 76)
  pen('son, ' .. soldierRankTell(s), 294, 99, 290)
  pen(full_name(s), 250, 133, 334, 25)
  form('Native of', 250, 144)
  pen(pick(homes, s, 3), 330, 167, 254)

  form('in battle for the Socialist Motherland, loyal to the military', 58, 200)
  form('oath, having shown heroism and courage, was', 58, 226)
  pen('killed', 424, 249, 160, 24, 'center')
  pen((died and written(died) or year) .. ', ' .. fell, 58, 281, 526, 24)
  form('Buried', 58, 292)
  pen(buried, 116, 315, 468, 24)
  form('This notification serves as a document for initiating a pension', 58, 334)
  form('petition (Order of the PCD of the USSR No.', 58, 360)
  pen(ORDER, 404, 383, 84, 25, 'center')
  form(').', 490, 360)

  form('Unit commander', 238, 414)
  form('Chief of staff', 238, 462)
  g.setColor(.23, .30, .42, .72)
  g.draw(noticeSeal, X + 118, Y + 440, -.2, 156 / noticeSeal:getWidth(), 156 / noticeSeal:getHeight(), noticeSeal:getWidth() / 2, noticeSeal:getHeight() / 2)
  sign(396, 398, { 0, 30, 18, -6, 26, -14, 20, 22, 10, 44, 26, 12, 40, 6, 38, 26, 50, 10, 56, 26, 66, 8, 70, 27, 82, 12, 88, 26, 104, 14, 170, 4, 60, 40 }, { 46, 82, 118 })
  sign(396, 450, { 0, 10, 26, -10, 34, 6, 12, 30, 4, 18, 40, 0, 48, 24, 58, 2, 64, 24, 76, 4, 74, 34, 60, 46, 84, 14, 98, 22, 110, 10, 118, 22, 160, 8 }, { 70, 44, 120 })
end

-- QuarterMaster asks for the paper wherever a letter home is shown. Left undrawn, the letter is there.
QM.UI.part('eastern_front', 'letter', sheet)
return Notice
