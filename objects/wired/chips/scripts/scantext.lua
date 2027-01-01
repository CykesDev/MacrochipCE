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

-- The lines themselves live in /racescantext.config, which players and
-- other mods can patch (see the top of that file). Read once per script.
-- Every part of it is checked: a section or line that's missing or isn't
-- text falls back to the built-in default below, so scans never go blank,
-- even with the file deleted. The built-in defaults are the file's
-- "default" lines (no race lines); keep them in step with it.
SCAN_TEXT_FILE = "/racescantext.config"

SCAN_TEXT_DEFAULTS = {
  chipOpening = {
    programmed = "A programmed {what}.",
    blank = "A programmable {what}."
  },
  chipProtected = {
    default = "\n\n^orange;Protected by a force field: its circuitry can't be read.^white;"
  },
  remoteNamed = {
    default = "A remote {type} node named ^darkcyan;{name}^white;."
  },
  remoteCategory = {
    default = "\nCategory: ^darkcyan;{category}^white;"
  },
  remoteProtected = {
    default = "A remote {type} node.\n\n^orange;Protected by a force field: its configuration can't be read.^white;"
  },
  concealed = {
    default = "This wall conceals a {what}."
  },
  invisible = {
    default = "An invisible {what} is located here."
  },
  camouflageHint = {
    default = " Though... something seems amiss."
  },
  chipPanels = {
    default = {
      default = {"A wall terminal with a glowing blue screen.", "A small computer panel. The screen shows nothing useful."}
    },
    foundry = {
      default = {"A rugged control box, built to survive a foundry.", "Green readouts flicker across a rusted panel."}
    },
    service = {
      default = {"A service panel. The warning sign says to keep out.", "A maintenance hatch. Authorized personnel only."}
    },
    cool = {
      default = {"A tidy lab panel covered in dials.", "Some sort of scientific instrument. Very precise."}
    },
    avian = {
      default = {"A sand-coloured panel in the Avian style.", "A stone-framed device. Its purpose is unclear."}
    },
    avali = {
      default = {"A sleek panel in bright Avali colours.", "A compact Avali device. It chirps softly."}
    },
    station = {
      default = {"A server module. Its lights blink red.", "A piece of station hardware, humming away."}
    }
  },
  chipPanelsOtherSkins = {
    default = {"A wall panel. It hums quietly.", "Some sort of control panel. Best not to touch it.", "A panel full of blinking lights. Probably important.", "A sealed circuit housing. No visible way in."}
  },
  remotePanels = {
    default = {"A small wall fixture. It does... something.", "A little antenna module. Quiet.", "A small sensor of some kind."}
  },
  failedScan = {"Can't seem to get a reading; I should get closer.", "The signal's too faint to make out - might be out of range.", "That's outside my scanner's detection area.", "It must be out of range, I can't get a reading."}
}

-- Sections that hold one line per race.
local RACE_SECTIONS = {"chipProtected", "remoteNamed", "remoteCategory", "remoteProtected",
  "concealed", "invisible", "camouflageHint"}

local function textList(list)
  if type(list) ~= "table" then return nil end
  local clean = {}
  for _, line in ipairs(list) do
    if type(line) == "string" then table.insert(clean, line) end
  end
  return #clean > 0 and clean or nil
end

-- A race table: its text lines, with a default line from the built-ins.
local function raceLines(section, builtin)
  local clean = {}
  if type(section) == "table" then
    for race, line in pairs(section) do
      if type(race) == "string" and type(line) == "string" then clean[race] = line end
    end
  end
  clean.default = clean.default or builtin.default
  return clean
end

-- A panel table: a list of generic lines ("default") and race lines.
local function panelLines(section, builtin)
  local clean = {}
  if type(section) == "table" then
    for race, line in pairs(section) do
      if type(race) == "string" and race ~= "default" and type(line) == "string" then clean[race] = line end
    end
  end
  clean.default = textList(type(section) == "table" and section.default) or builtin.default
  return clean
end

local function cleanScanText(text)
  text = type(text) == "table" and text or {}
  local clean = {}
  local opening = type(text.chipOpening) == "table" and text.chipOpening or {}
  clean.chipOpening = {}
  for key, builtin in pairs(SCAN_TEXT_DEFAULTS.chipOpening) do
    clean.chipOpening[key] = type(opening[key]) == "string" and opening[key] or builtin
  end
  for _, name in ipairs(RACE_SECTIONS) do
    clean[name] = raceLines(text[name], SCAN_TEXT_DEFAULTS[name])
  end
  clean.chipPanels = {}
  local skins = type(text.chipPanels) == "table" and text.chipPanels or {}
  for skin, section in pairs(skins) do
    if type(skin) == "string" and type(section) == "table" then
      clean.chipPanels[skin] = panelLines(section, SCAN_TEXT_DEFAULTS.chipPanels[skin] or SCAN_TEXT_DEFAULTS.chipPanelsOtherSkins)
    end
  end
  for skin, builtin in pairs(SCAN_TEXT_DEFAULTS.chipPanels) do
    clean.chipPanels[skin] = clean.chipPanels[skin] or panelLines(nil, builtin)
  end
  clean.chipPanelsOtherSkins = panelLines(text.chipPanelsOtherSkins, SCAN_TEXT_DEFAULTS.chipPanelsOtherSkins)
  clean.remotePanels = panelLines(text.remotePanels, SCAN_TEXT_DEFAULTS.remotePanels)
  clean.failedScan = textList(text.failedScan) or SCAN_TEXT_DEFAULTS.failedScan
  return clean
end

function scanText()
  if not SCAN_TEXT then
    local ok, text = pcall(root.assetJson, SCAN_TEXT_FILE)
    SCAN_TEXT = cleanScanText(ok and text or nil)
    -- every race any line is written for, so setScan can clear the ones a
    -- scan doesn't set (a patch adding a race is picked up by itself)
    SCAN_RACES = {}
    local seen = {}
    local function collect(section, depth)
      if type(section) ~= "table" then return end
      for key, value in pairs(section) do
        if type(key) == "string" and key ~= "default" and type(value) == "string" and not seen[key] then
          seen[key] = true
          table.insert(SCAN_RACES, key)
        elseif depth > 0 then
          collect(value, depth - 1)
        end
      end
    end
    for name, section in pairs(SCAN_TEXT) do
      if name ~= "chipOpening" and name ~= "failedScan" then collect(section, 1) end
    end
  end
  return SCAN_TEXT
end

-- One section of the scan text (an empty table if it's missing).
function scanSection(name)
  local section = scanText()[name]
  return type(section) == "table" and section or {}
end

-- A race table's lines with {placeholders} filled in from vars.
function fillScan(set, vars)
  local texts = {}
  for race, text in pairs(set) do
    if type(text) == "string" then
      texts[race] = text:gsub("{(%w+)}", function(key) return vars[key] ~= nil and tostring(vars[key]) or "{"..key.."}" end)
    end
  end
  return texts
end

-- A stable choice from a list, by position ("x,y" or {x, y}).
local function pick(list, pos)
  local key = type(pos) == "table" and (math.floor(pos[1])..","..math.floor(pos[2])) or tostring(pos)
  local n = 0
  for i = 1, #key do n = (n * 31 + key:byte(i)) % 2147483647 end
  if type(list) ~= "table" or #list == 0 then return "" end
  return list[n % #list + 1]
end

-- Sets the scan text: texts.default is what every race sees unless it has
-- its own (texts.<race>); every other race key is cleared.
function setScan(texts)
  scanText()
  object.setConfigParameter("description", texts.default)
  -- every race key set now, then every one that could be left from before:
  -- the races in the scan text, the ones this object set last time (kept
  -- in its storage, so a race whose lines were removed or whose file is
  -- missing is still cleared) and the races older versions always set
  local set = {}
  for race, text in pairs(texts) do
    if race ~= "default" then
      object.setConfigParameter(race.."Description", text)
      set[race] = true
    end
  end
  local stale = {}
  for _, race in ipairs(SCAN_RACES) do stale[race] = true end
  for _, race in ipairs(storage.mceScanRaces or SCAN_LEGACY_RACES) do stale[race] = true end
  for race in pairs(stale) do
    if not set[race] then object.setConfigParameter(race.."Description", nil) end
  end
  local keep = {}
  for race in pairs(set) do table.insert(keep, race) end
  storage.mceScanRaces = keep
end

-- The races versions before storage.mceScanRaces wrote lines for.
SCAN_LEGACY_RACES = {"apex", "avian", "floran", "glitch", "human", "hylotl", "novakid", "avali", "fukirhos"}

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
    local hints = scanSection("camouflageHint")
    for race in pairs(hints) do texts[race] = texts[race] or texts.default end
    for race, text in pairs(texts) do texts[race] = text..(hints[race] or hints.default or "") end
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
      return fillScan(scanSection(d.camo and "concealed" or "invisible"), {what = d.what})
    end
    local wall, covered, total = wallBehind(d.pos, d.spaces)
    local walled = covered > 0 and covered * 2 >= total
    if mode == "hidden" then
      return walled and materialScan(wall, true) or {default = pick(scanSection("failedScan"), d.pos)}
    end
    return fillScan(scanSection(walled and "concealed" or "invisible"), {what = d.what})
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
  local set = kind == "remote" and scanSection("remotePanels")
    or scanSection("chipPanels")[skin or "default"] or scanSection("chipPanelsOtherSkins")
  local texts = {default = pick(set.default, pos)}
  for race, line in pairs(set) do
    if race ~= "default" and type(line) == "string" then texts[race] = line end
  end
  return texts
end
