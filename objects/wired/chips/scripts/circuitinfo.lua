-- Circuit text and timing helpers, shared by the chip, the editor and the
-- Macrochip CE Workstation so every place describes a circuit the same way.
--
-- Each chip has an update delta (how many ticks pass between evaluations
-- while it is active) and a rest interval (how long a settled chip waits
-- before it responds again). Both are saved with the chip, on datasticks and
-- in workstation slots. New chips, and circuits saved before these settings
-- existed, use the defaults from macrochipce.config.
-- Update deltas are stored as the engine's value (ticks per evaluation) and
-- shown to players as ticks waited between evaluations (one less): 1 is shown
-- as 0 ticks, or "Instant".
UPDATE_DELTAS = {1, 2, 3, 4, 5, 6, 11, 16, 21, 31, 46, 61}
REST_INTERVALS = {0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5}

-- Reads a setting from /macrochipce.config, falling back to a default if the
-- file or the setting is missing.
function getSetting(name, default)
  local ok, settings = pcall(root.assetJson, "/macrochipce.config")
  if ok and type(settings) == "table" and settings[name] ~= nil then
    return settings[name]
  end
  return default
end

function validTiming(value, list, fallback)
  for _, v in ipairs(list) do
    if v == value then return value end
  end
  return fallback
end

-- The config gives the default update delta as players see it (ticks waited).
function timingDefaults()
  local waited = getSetting("defaultUpdateDelta", 1)
  local delta = validTiming(type(waited) == "number" and waited + 1 or nil, UPDATE_DELTAS, 2)
  local rest = validTiming(getSetting("defaultRestInterval", 0.25), REST_INTERVALS, 0.25)
  return delta, rest
end

-- Scan and item text: a circuit's timing, one setting per line. Missing or
-- unknown values read as the defaults. Values faster than the defaults (more
-- costly) show in red, the defaults and slower in green.
function timingText(delta, rest)
  local deltaText, restText = timingValues(delta, rest)
  return "\nUpdate Delta: "..deltaText.."\nRest Interval: "..restText
end

-- A circuit's update delta and rest interval as coloured text ("1 tick",
-- "Instant", "0.25 s", "None"), for anywhere they are shown on their own,
-- such as the workstation's circuit table.
function timingValues(delta, rest)
  local defaultDelta, defaultRest = timingDefaults()
  delta = validTiming(delta, UPDATE_DELTAS, defaultDelta)
  rest = validTiming(rest, REST_INTERVALS, defaultRest)
  local function shade(below) return below and "^red;" or "^green;" end
  return shade(delta < defaultDelta)..formatDelta(delta, true).."^white;",
    shade(rest < defaultRest)..formatRest(rest, true).."^white;"
end

-- Whether saved circuit data is a sub-circuit rather than a full circuit.
-- Sub-circuits do not exist yet; they will set subCircuit = true.
function isSubCircuit(savedData)
  return type(savedData) == "table" and savedData.subCircuit == true
end

-- The details every chip (scans and items) and Datastick description shares,
-- added after the item's own opening sentence:
--
--   Stored Data Identification:
--   <circuit name, or "No Data Written">
--                         (scans: "Status: <status>" on this line)
--   Update Delta: ...
--   Rest Interval: ...
--
-- Every circuit has a name (see randomCircuitName), so an empty or missing
-- name means there is no circuit. status is the scan status, colour codes
-- included; items have none, so leave it nil.
function circuitDetails(circuitName, status, updateDelta, restInterval)
  local name = (circuitName and circuitName ~= "") and "^darkcyan;"..circuitName.."^white;"
    or "^gray;No Data Written^white;"
  local statusLine = status and "\n\nStatus: "..status or "\n"
  return "\n\nStored Data Identification:\n"..name..statusLine
    ..timingText(updateDelta, restInterval)
end

-- A random circuit name, XXXXX-XXXXX-XXXXX. Circuits are never left unnamed:
-- new chips, circuits saved without a name and names cleared in the editor
-- all get one.
function randomCircuitName()
  -- seed once per script: reseeding from the clock on every call gave the
  -- same name to every call within the same second
  if not circuitNameSeeded then
    math.randomseed(os.time() + math.floor(os.clock() * 1000000))
    math.random() math.random()
    circuitNameSeeded = true
  end
  local chars = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
  local name = ""
  for i = 1, 15 do
    local n = math.random(#chars)
    name = name..chars:sub(n, n)
    if i == 5 or i == 10 then name = name.."-" end
  end
  return name
end

-- An update delta as players see it: ticks waited between evaluations.
-- Outside the editor's Options panel, no waiting reads as "Instant".
function formatDelta(delta, words)
  local waited = delta - 1
  if waited == 0 and words then return "Instant" end
  return waited == 1 and "1 tick" or waited.." ticks"
end

-- A rest interval in seconds; outside the Options panel, none reads "None".
function formatRest(rest, words)
  if rest == 0 and words then return "None" end
  return formatSeconds(rest).." s"
end

function formatSeconds(value)
  local text = string.format("%.2f", value):gsub("0+$", ""):gsub("%.$", "")
  return text
end
