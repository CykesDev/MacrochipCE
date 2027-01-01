-- SCAN TEXT FOR CAMOUFLAGE, INVISIBILITY AND FORCE FIELD PROTECTION
-- One set of rules for Macrochips and Remote nodes (see objectScan below).
-- Camouflage and invisibility read the same way; camouflage only shows the
-- walls behind as if in front. Whether an object has "a wall behind it" is
-- decided by majority: at least half of the tiles it covers have a
-- background wall ("the wall" is the commonest one among them).
--
-- "edit", "view", "refuse":
--   camouflaged or invisible - "This wall conceals a <chip>." with a wall
--       behind it, else "An invisible <chip> is located here." (protected or
--       not: the owner has hidden it, the force field doesn't matter).
--       Remote nodes always have a wall behind them, so a camouflaged one
--       conceals and an invisible one is invisible.
--   otherwise - the full details; in "refuse", protected objects say only
--       what they are, with the orange "Protected by a force field" line
--   (a chip's scan always opens with its panel line: see panelScan)
-- "hidden":
--   camouflaged or invisible - the wall's own scan text plus "Though...
--       something seems amiss.", else a failed scan, as if nothing were there
--   protected, otherwise - an ordinary-sounding object: a line per skin
--       (chips) or for Remote nodes, in each vanilla race's own voice
--   unprotected, otherwise - the full details
-- Races without their own key (modded races) see the "default" lines. A
-- line is picked by the object's position, so it stays the same each scan.
-- The player's protection watch (protection.lua) notices walls placed or
-- mined behind a camouflaged or invisible object and has it update its scan.
--
-- setScan also clears every race key it does not set, so no text from an
-- earlier state is left behind.

SCAN_RACES = {"apex", "avian", "floran", "glitch", "human", "hylotl", "novakid", "avali", "fukirhos"}

-- Chips, per skin: two default lines, then one line per race.
DISGUISE_CHIP = {
  default = {
    default = {"A wall terminal with a glowing blue screen.", "A small computer panel. The screen shows nothing useful."},
    apex = "A wall terminal with a blue display. Standard issue, if a little outdated.",
    avian = "A terminal glowing with cold blue light. Its purpose is not written in any script I know.",
    floran = "Blue ssscreen glows on the wall. Floran pokes it. Nothing happensss.",
    glitch = "Curious. A wall terminal with a blue screen. It is displaying nothing of interest.",
    human = "A wall terminal with a glowing blue screen. Looks like it's waiting for a password.",
    hylotl = "A wall terminal bathed in soft blue light. Calming, in its own way.",
    novakid = "Little blue screen on the wall. Don't look like it's showin' anythin' worth a squint.",
    fukirhos = "A wall terminal. Basic, but a data port like that could be holding something worth a fortune."
  },
  foundry = {
    default = {"A rugged control box, built to survive a foundry.", "Green readouts flicker across a rusted panel."},
    apex = "A reinforced control box. Built for heat, grime and very little maintenance.",
    avian = "A rusted control box, scarred by heat. It has endured much labour.",
    floran = "Russsty box with green lightsss. Floran likes the lightsss.",
    glitch = "Impressed. A rugged control box. It has clearly survived a foundry.",
    human = "A beat-up control box. Green readouts flicker across the rust.",
    hylotl = "A rusted control box. Sturdy, though it has surrendered all beauty to function.",
    novakid = "Rusty ol' control box. Tough as a boot and twice as ugly.",
    fukirhos = "A rugged control box. Cheap casing, honest circuitry. I could sell it twice."
  },
  service = {
    default = {"A service panel. The warning sign says to keep out.", "A maintenance hatch. Authorized personnel only."},
    apex = "A maintenance panel. Miniknog regulations would require twice as many warning signs.",
    avian = "A service hatch, marked with warnings. Its makers did not trust outsiders.",
    floran = "Ssservice panel with a warning sssign. Floran could smash it. Floran won't. Probably.",
    glitch = "Cautious. A maintenance hatch. The warning sign is very clear.",
    human = "A maintenance hatch. Authorized personnel only, which probably doesn't include me.",
    hylotl = "A service panel. Its warning sign lacks any sense of harmony.",
    novakid = "Service hatch with a big ol' warnin' sign. Reckon I'll mind it.",
    fukirhos = "A service panel. In my experience, warning signs only mean the valuable parts are behind them."
  },
  cool = {
    default = {"A tidy lab panel covered in dials.", "Some sort of scientific instrument. Very precise."},
    apex = "A laboratory panel covered in dials. I recognise the calibration standards.",
    avian = "A pristine panel of many dials. Surely the work of careful hands.",
    floran = "Ssso many dialsss. Floran wantsss to turn them all.",
    glitch = "Fascinated. A lab panel covered in dials. Very precise.",
    human = "A tidy lab panel covered in dials. I'm not touching any of them.",
    hylotl = "A clean, orderly panel of dials. Pleasingly symmetrical.",
    novakid = "Fancy panel with a whole mess o' dials. Too clean for my likin'.",
    fukirhos = "A precise lab panel. Someone paid full price for these dials."
  },
  avian = {
    default = {"A sand-coloured panel in the Avian style.", "A stone-framed device. Its purpose is unclear."},
    apex = "A device housed in carved sandstone. Avian craftsmanship, unmistakably.",
    avian = "A device framed in the style of our ancestors. Kluex would approve.",
    floran = "Sssandy ssstone box. Sssmells like birdsss.",
    glitch = "Respectful. A stone-framed device in the Avian style. Its purpose is unclear.",
    human = "A sand-coloured panel in the Avian style. Probably older than it looks.",
    hylotl = "A panel carved in the Avian manner. Ornate, if somewhat severe.",
    novakid = "Sandy-lookin' bird contraption. Sturdy as a canyon wall.",
    fukirhos = "A stone-framed device. Old work, but old data is the most precious kind."
  },
  avali = {
    default = {"A sleek panel in bright Avali colours.", "A compact Avali device. It chirps softly."},
    apex = "A compact device in bright Avali colours. Efficient, lightweight design.",
    avian = "A brightly coloured device. Its makers favoured warmth and lightness.",
    floran = "Orange and white thing. Floran thinksss it might chirp.",
    glitch = "Delighted. A sleek device in bright Avali colours.",
    human = "A sleek panel in bright Avali colours. It chirps softly.",
    hylotl = "A sleek device in orange and white. Cheerful, and cleverly made.",
    novakid = "Bright little gizmo, orange as a sunset. Chirps now an' then.",
    fukirhos = "A compact Avali device. Clever, lightweight... and not a trace of Thulium in it, sadly."
  },
  station = {
    default = {"A server module. Its lights blink red.", "A piece of station hardware, humming away."},
    apex = "A server module. Its red indicators suggest it is working hard.",
    avian = "A dark tower of machinery. Its red eyes blink without rest.",
    floran = "Big black box with red eyesss. Floran doesn't trussst it.",
    glitch = "Wary. A server module. Its lights blink red.",
    human = "A piece of station hardware, humming away. The red lights are probably fine.",
    hylotl = "A server module of dark metal. Its humming is almost meditative.",
    novakid = "Big ol' server hummin' away. Red lights blinkin' like a jackrabbit's eyes.",
    fukirhos = "A server module, lights blinking red. I wonder what it's storing. I wonder what it's worth."
  }
}

-- Chips with a skin not listed above (one a later version adds).
DISGUISE_CHIP_FALLBACK = {
  default = {"A wall panel. It hums quietly.", "Some sort of control panel. Best not to touch it.",
    "A panel full of blinking lights. Probably important.", "A sealed circuit housing. No visible way in."}
}

-- Remote Input and Output nodes.
DISGUISE_REMOTE = {
  default = {"A small wall fixture. It does... something.", "A little antenna module. Quiet.", "A small sensor of some kind."},
  apex = "A small wall fixture. Probably a sensor of some kind.",
  avian = "A small device mounted in the wall. It watches silently.",
  floran = "Tiny thing in the wall. Floran could pry it out.",
  glitch = "Unsure. A small wall fixture. It does... something.",
  human = "A little antenna module. Quiet.",
  hylotl = "A small, unobtrusive fixture. Its purpose is modest.",
  novakid = "Little doodad stuck in the wall. Ain't makin' a peep.",
  fukirhos = "A small fixture with a data link. Tiny, but information flows through it. Never underestimate that."
}

-- An invisible object with no wall behind it: a failed scan.
FAILED_SCAN = {"Can't seem to get a reading; I should get closer.",
  "The signal's too faint to make out - might be out of range.",
  "That's outside my scanner's detection area.",
  "It must be out of range, I can't get a reading."}

-- The hint added to a camouflaged wall's text, per race.
CAMO_HINT = {
  default = " Though... something seems amiss.",
  novakid = " Something don't sit right with me though.",
  floran = " Sssomething is odd about it.",
  glitch = " Unsure. Something seems amiss.",
  avali = " Odd. Something seems... wrong?",
  fukirhos = " Still... the numbers on this one don't add up."
}

-- A stable choice from a list, by position ("x,y" or {x, y}).
local function pick(list, pos)
  local key = type(pos) == "table" and (math.floor(pos[1])..","..math.floor(pos[2])) or tostring(pos)
  local n = 0
  for i = 1, #key do n = (n * 31 + key:byte(i)) % 2147483647 end
  return list[n % #list + 1]
end

-- Sets the scan text: texts.default is what every race sees unless it has
-- its own (texts.<race>); every other race key is cleared.
function setScan(texts)
  object.setConfigParameter("description", texts.default)
  local done = {}
  for _, race in ipairs(SCAN_RACES) do
    object.setConfigParameter(race.."Description", texts[race])
    done[race] = true
  end
  for race, text in pairs(texts) do
    if race ~= "default" and not done[race] then object.setConfigParameter(race.."Description", text) end
  end
end

-- A material's own scan text, per race (nil: no material).
function materialScan(mat, hint)
  if not mat or mat == "metamaterial:empty" then return nil end
  local ok, asset = pcall(root.materialConfig, mat)
  local config = ok and asset and asset.config
  if not config or not config.description then return nil end
  local texts = {default = config.description}
  for key, value in pairs(config) do
    local race = type(value) == "string" and key:match("^(%l+)Description$")
    if race then texts[race] = value end
  end
  if hint then
    -- races with a hint of their own but no wall text of their own get the
    -- wall's default text with their hint
    for race in pairs(CAMO_HINT) do texts[race] = texts[race] or texts.default end
    for race, text in pairs(texts) do texts[race] = text..(CAMO_HINT[race] or CAMO_HINT.default) end
  end
  return texts
end

-- The commonest background material behind the tiles an object covers
-- (pos plus each of spaces), how many tiles have one, and how many there are.
function wallBehind(pos, spaces)
  if not spaces or #spaces == 0 then spaces = {{0, 0}} end
  local counts, best, covered = {}, nil, 0
  for _, space in ipairs(spaces) do
    local mat = world.material({pos[1] + space[1], pos[2] + space[2]}, "background")
    if mat and mat ~= "metamaterial:empty" then
      covered = covered + 1
      counts[mat] = (counts[mat] or 0) + 1
      if not best or counts[mat] > counts[best] then best = mat end
    end
  end
  return best, covered, #spaces
end

-- What a camouflaged or invisible object says outside "hidden", by race
-- (%s is what it is: "megamacrochip", "Remote Input Node").
CONCEALED_SCAN = {
  default = "This wall conceals a %s.",
  glitch = "Pleased. A %s has been hidden behind this wall.",
  floran = "A %s is hidden behind thiss wall. Floran sssees it."
}
INVISIBLE_SCAN = {
  default = "An invisible %s is located here.",
  glitch = "Pleased. An invisible %s is located here.",
  floran = "An invisssible %s is here. Floran can't sssee it, but it's here."
}

local function formatScan(set, what)
  local texts = {}
  for race, text in pairs(set) do texts[race] = string.format(text, what) end
  return texts
end

-- An object's scan text when it isn't simply its full details: returns
-- texts for setScan, "protected" for the refuse text (the object words that
-- itself), or nil for the full details.
-- d = {kind = "chip" or "remote", what (its name, as above), skin, camo,
--      invisible, pos, spaces}
function objectScan(d)
  local mode = protectionMode()
  if d.camo or d.invisible then
    -- Remote nodes always sit on a wall, so outside "hidden" they say which
    -- they are: camouflaged conceals, invisible is invisible
    if d.kind == "remote" and mode ~= "hidden" then
      return formatScan(d.camo and CONCEALED_SCAN or INVISIBLE_SCAN, d.what)
    end
    local wall, covered, total = wallBehind(d.pos, d.spaces)
    local walled = covered > 0 and covered * 2 >= total
    if mode == "hidden" then
      return walled and materialScan(wall, true) or {default = pick(FAILED_SCAN, d.pos)}
    end
    return formatScan(walled and CONCEALED_SCAN or INVISIBLE_SCAN, d.what)
  end
  if (mode == "refuse" or mode == "hidden") and objectProtected() then
    if mode == "refuse" then return "protected" end
    return panelScan(d.kind, d.skin, d.pos)
  end
end

-- The panel lines for an object: a line per race (and a "default" picked
-- by position), by chip skin or for Remote nodes. Chips open every scan with
-- these; in "hidden" a protected object says nothing more.
function panelScan(kind, skin, pos)
  local set = kind == "remote" and DISGUISE_REMOTE or DISGUISE_CHIP[skin or "default"] or DISGUISE_CHIP_FALLBACK
  local texts = {default = pick(set.default, pos)}
  for _, race in ipairs(SCAN_RACES) do
    if type(set[race]) == "string" then texts[race] = set[race] end
  end
  return texts
end
