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
require "/scripts/Storm_UI/hobo.lua"
require "/objects/wired/chips/scripts/settings.lua"

UPDATE_DELTAS = {1, 2, 3, 4, 5, 6, 11, 16, 21, 31, 46, 61}
REST_INTERVALS = {0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5}

-- Reads a setting from /macrochipce.config: its value if the file has it
-- and it's valid, else its default (see settings.lua; default is only for a
-- setting settings.lua doesn't know).
function getSetting(name, default)
  -- the editor uses the server's settings, sent by its chip (the server
  -- wins), except verboseLog and subcircuitTraceLog, which each side keeps
  -- for its own logging
  local server = self and self.serverSettings
  if type(server) == "table" and server[name] ~= nil and name ~= "verboseLog"
    and name ~= "subcircuitTraceLog" then
    local spec = MCE_SETTINGS[name]
    if not (spec and spec.valid) or spec.valid(server[name]) then return server[name] end
  end
  return mceSetting(name, default)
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

-- The parts of a circuit the mod no longer has (a removed component, such
-- as the old Inverted T Flip-flop), as a sorted list of their names. Such a
-- circuit cannot run: the chip stays off and the editor removes them. Call
-- registerSubCircuitParts first, so sub-circuit blocks are known.
function unknownParts(netlist)
  local names = {}
  if type(component) ~= "table" then return names end
  for _, part in pairs(netlist or {}) do
    if not component[part.name] then names[#names + 1] = tostring(part.name) end
  end
  table.sort(names)
  return names
end

-- Behaviour revisions. When a part's behaviour changes in a way that can
-- change what an existing circuit does, its revision goes up here and in its
-- component data (rev, so newly placed parts carry it). A saved part with an
-- older revision (no rev at all counts as 0) is checked against each change
-- it missed; if the change could affect it, the chip powers off and the
-- editor says which parts changed. Switching the chip back on accepts the
-- change: every part is stamped with its current revision.
--   affects(part, pins) says whether the change can show in this part.
BEHAVIOUR_CHANGES = {
  -- 1: flip-flops and the SR Latch follow real chips when Set and Reset are
  -- both on (and race when both are released). Only parts with both
  -- overrides wired can ever have both on.
  {parts = {dataflipflop = true, srlatch = true, jkflipflop = true},
   affects = function(part, pins)
     local overrides = LATCH_PARTS and LATCH_PARTS[part.name]
     return overrides ~= nil and pinWired(part, pins, overrides[1]) and pinWired(part, pins, overrides[2])
   end},
  -- 2: the JK flip-flop's Set and Reset are active high, like every other
  -- latch and flip-flop (they were active low, S' and R'). Any JK with
  -- either of them wired behaves differently.
  {parts = {jkflipflop = true},
   affects = function(part, pins)
     return pinWired(part, pins, 4) or pinWired(part, pins, 5)
   end},
  -- 3: priority encoders follow real chips: with no input on, every output
  -- goes off (they held their last value), and they gained a V (valid)
  -- output. Only encoders whose outputs are wired can show the difference.
  {parts = {["4to2encoder"] = true, ["8to3encoder"] = true, ["16to4encoder"] = true},
   affects = function(part, pins)
     return outputWired(part, pins)
   end},
  -- 4: the Timer's E and R became an E / E' pair, like the Earle Latch's: a
  -- Timer needs one of them wired to run (an unwired E counted as on), and
  -- with both wired a disagreement freezes it (it used to reset). With just
  -- one wired it behaves as before (R high meant off, as E' high does now).
  {parts = {timer = true},
   affects = function(part, pins)
     return outputWired(part, pins) and pinWired(part, pins, 1) == pinWired(part, pins, 2)
   end}
}

-- Whether any of a part's outputs is wired, from a pins table.
function outputWired(part, pins)
  for _, id in ipairs(part.outputPins or {}) do
    local pin = pins and pins[id]
    if type(pin) == "table" and type(pin.connections) == "table"
      and type(pin.connections.to) == "table" and next(pin.connections.to) ~= nil then
      return true
    end
  end
  return false
end

-- The current revision of each component (0 for those never changed).
function behaviourRevision(name)
  local rev = 0
  for i, change in ipairs(BEHAVIOUR_CHANGES) do
    if change.parts[name] then rev = i end
  end
  return rev
end

-- Whether a part's input is wired, from a pins table (works before the chip
-- has set up its own).
function pinWired(part, pins, node)
  local id = part.inputPins and part.inputPins[node]
  local pin = id and pins and pins[id]
  return type(pin) == "table" and type(pin.connections) == "table"
    and type(pin.connections.from) == "table" and next(pin.connections.from) ~= nil
end

-- The parts of a circuit whose behaviour changed since they were saved, in
-- a way that can show, as a sorted list of their names.
function changedParts(netlist, pins)
  local names, seen = {}, {}
  for _, part in pairs(netlist or {}) do
    local rev = part.rev or 0
    for i = rev + 1, #BEHAVIOUR_CHANGES do
      local change = BEHAVIOUR_CHANGES[i]
      if change.parts[part.name] and change.affects(part, pins) and not seen[part.name] then
        seen[part.name] = true
        names[#names + 1] = tostring(part.name)
      end
    end
  end
  table.sort(names)
  return names
end

-- Names players see for parts in behaviour notices.
PART_DISPLAY_NAMES = {dataflipflop = "Data Flip-Flop", srlatch = "Basic SR Latch", jkflipflop = "JK Flip-Flop",
  toggleflipflop = "T Flip-Flop", srflipflop = "SR Flip-Flop", gatedsrlatch = "SR Latch", datalatch = "Data Latch",
  jklatch = "JK Latch", togglelatch = "T Latch",
  timer = "Timer", ["4to2encoder"] = "4-to-2 Encoder", ["8to3encoder"] = "8-to-3 Encoder", ["16to4encoder"] = "16-to-4 Encoder"}
function partDisplayNames(names)
  local shown = {}
  for i, name in ipairs(names or {}) do shown[i] = PART_DISPLAY_NAMES[name] or name end
  return shown
end

-- Accepts every behaviour change: stamps each part with its current revision.
function stampRevisions(netlist)
  for _, part in pairs(netlist or {}) do
    local rev = behaviourRevision(part.name)
    if rev > 0 then part.rev = rev end
  end
end

-- Whether saved circuit data is a sub-circuit rather than a full circuit.
function isSubCircuit(savedData)
  return type(savedData) == "table" and savedData.subCircuit == true
end

-- What is kept of saved circuit data. A sub-circuit keeps only its name,
-- truth table (sub-circuits nest, so the table is all they need) and block
-- layout (worked out when the stick was ejected); a full circuit keeps
-- everything. Always a copy, never the original table.
function storableData(savedData)
  if isSubCircuit(savedData) then
    return {circuitName = savedData.circuitName, subCircuit = true,
      sub = copyData(savedData.sub), shape = copyData(savedData.shape), orient = copyData(savedData.orient)}
  end
  return copyData(savedData)
end

function copyData(value)
  if type(value) ~= "table" then return value end
  local copy = {}
  for k, v in pairs(value) do copy[k] = copyData(v) end
  return copy
end

-- The named Main Input and Output nodes of saved circuit data, as a block for
-- descriptions (Datasticks, programmed chips, scans), or "" when none is
-- named. A full circuit keeps its names in nodeNames ("in<n>", "out<n>", see
-- NODE NAMES in boardscreen.lua); a sub-circuit on its pins. Inputs and
-- outputs are numbered separately, by their own node or pin numbers:
--
--   Named nodes:
--   In: 1 Clk, 3 Reset
--   Out: 2 Lamp
function nodeNamesText(data)
  if type(data) ~= "table" then return "" end
  local lists = {input = {}, output = {}}
  local function add(kind, number, name)
    if type(name) == "string" and name ~= "" then
      local list = lists[kind]
      list[#list + 1] = {n = tonumber(number) or 0, text = tostring(number).." "..name:gsub("%^", "")}
    end
  end
  if data.subCircuit == true and type(data.sub) == "table" then
    for _, pin in ipairs(data.sub.inputs or {}) do add("input", pin.label, pin.name) end
    for _, pin in ipairs(data.sub.outputs or {}) do add("output", pin.label, pin.name) end
  else
    for key, name in pairs(data.nodeNames or {}) do
      local kind, number = tostring(key):match("^(%a+)(%d+)$")
      if kind == "in" then add("input", number, name) elseif kind == "out" then add("output", number, name) end
    end
  end
  local lines = {}
  for _, kind in ipairs({"input", "output"}) do
    local list = lists[kind]
    if #list > 0 then
      table.sort(list, function(a, b) return a.n < b.n end)
      local texts = {}
      for i, entry in ipairs(list) do texts[i] = entry.text end
      lines[#lines + 1] = (kind == "input" and "^#6868c9;In:^white; " or "^#cc6464;Out:^white; ")
        ..table.concat(texts, ", ")
    end
  end
  if #lines == 0 then return "" end
  return "\n\nNamed nodes:\n"..table.concat(lines, "\n")
end

-- A placed chip's Remote and Multi-Remote nodes, for scans only (items and
-- Datasticks leave them out):
--
--   Remote nodes:
--   In: [Base] Door, [(All)] Lamp (multi)
--   Out: [Sec] Alarm
--
-- remoteInputs and remoteOutputs are the world's RemoteInputs and
-- RemoteOutputs properties, for the names of nodes aimed at by position.
-- Each target is listed once.
function remoteNodesText(netlist, remoteInputs, remoteOutputs)
  if type(netlist) ~= "table" then return "" end
  local lists, seen = {input = {}, output = {}}, {}
  for _, part in pairs(netlist) do
    local name = type(part) == "table" and part.name
    local kind = (name == "remoteinput" or name == "multiremoteinput") and "input"
      or (name == "remoteoutput" or name == "multiremoteoutput") and "output"
    if kind then
      local text
      local function clean(s) return (tostring(s):gsub("%^", "")) end
      if name:find("^multi") then
        if part.remoteName then
          local cat = (part.cat and part.cat ~= "") and part.cat or "(All)"
          text = "["..clean(cat).."] "..clean(part.remoteName).." (multi)"
        end
      elseif part.remotePos then
        local nodes = (kind == "input" and remoteInputs or remoteOutputs) or {}
        local node = nodes[part.remotePos]
        if type(node) == "table" and node.name then
          local cat = (node.cat and node.cat ~= "") and node.cat or "(All)"
          text = "["..clean(cat).."] "..clean(node.name)
        else
          text = "^gray;(missing) "..clean(part.remotePos).."^white;"
        end
      end
      if text then
        if not seen[kind..text] then
          seen[kind..text] = true
          local list = lists[kind]
          list[#list + 1] = text
        end
      end
    end
  end
  local lines = {}
  for _, kind in ipairs({"input", "output"}) do
    local list = lists[kind]
    if #list > 0 then
      table.sort(list)
      lines[#lines + 1] = (kind == "input" and "^#6868c9;In:^white; " or "^#cc6464;Out:^white; ")
        ..table.concat(list, ", ")
    end
  end
  if #lines == 0 then return "" end
  return "\n\nRemote nodes:\n"..table.concat(lines, "\n")
end

-- The Datastick that carries saved circuit data: its item name and its
-- parameters. Used by the editor's eject and the workstation's Download.
function datastickItem(savedData)
  local data = storableData(savedData)
  local parameters = {savedData = data}
  if isSubCircuit(data) then
    local ins, outs = #data.sub.inputs, #data.sub.outputs
    local name = (data.circuitName and data.circuitName ~= "")
      and "^darkcyan;"..fitCircuitName(data.circuitName).."^white;" or "^gray;Unnamed^white;"
    parameters.description = "A read-only Datastick holding a Macrochip sub-circuit with "
      ..ins..(ins == 1 and " input" or " inputs").." and "
      ..outs..(outs == 1 and " output." or " outputs.")
      .."\n\nStored Data Identification:\n"..name
      -- its block as the editor places it (subcircuit.lua; set in the Pilec)
      -- what it costs to carry and to run (subcircuit.lua)
      ..(subStorageText and "\n\nStorage: ^cyan;"..subStorageText(data.sub).."^white;"
        .."\nCost: ^cyan;"..subCostLine(data.sub).."^white;"
        or "")
  else
    parameters.description = "A read-only Datastick designed to hold digital logic data for a Macrochip."
      ..circuitDetails(data.circuitName, nil, data.updateDelta, data.restInterval)
  end
  nodeTooltip(parameters, data)
  return isSubCircuit(data) and "scdatastick" or "vcdatastick", parameters
end

-- Sets an item's tooltip from its circuit's named nodes: with any, the
-- tooltip with the side panel (macrochipnodes.tooltip) listing them one per
-- line; with none, the plain one. Both are set every time, so an item whose
-- names were cleared goes back to plain. Used for Datasticks and programmed
-- Macrochip items; scans list names inline (nodeNamesText).
function nodeTooltip(parameters, data)
  local iNodes = inputNodeNamesLines(data)
  local oNodes = outputNodeNamesLines(data)
  parameters.tooltipKind = (iNodes ~= "" or oNodes ~= "") and "macrochipnodes" or "macrochip"
  parameters.tooltipFields = {inputNodesLabel = iNodes, outputNodesLabel = oNodes}
  return parameters
end

-- Every Main Input and Output node of saved circuit data (a sub-circuit's
-- pins, or a full circuit's Main Input/Output parts), each with its custom
-- name if it has one, and whether any node is named at all.
local function allNodes(data)
  local lists, named = {input = {}, output = {}}, false
  local seen = {input = {}, output = {}}
  local function add(kind, number, name)
    number = tonumber(number)
    if not number or seen[kind][number] then return end
    seen[kind][number] = true
    if type(name) == "string" and name ~= "" then named = true else name = nil end
    local list = lists[kind]
    list[#list + 1] = {n = number, name = name and (name:gsub("%^", ""))}
  end
  if data.subCircuit == true and type(data.sub) == "table" then
    for _, pin in ipairs(data.sub.inputs or {}) do add("input", pin.label, pin.name) end
    for _, pin in ipairs(data.sub.outputs or {}) do add("output", pin.label, pin.name) end
  else
    local names = data.nodeNames or {}
    for _, part in pairs(type(data.netlist) == "table" and data.netlist or {}) do
      if type(part) == "table" and (part.name == "maininput" or part.name == "mainoutput") then
        local kind = part.name == "maininput" and "input" or "output"
        add(kind, part.node, names[(kind == "input" and "in" or "out")..tostring(part.node)])
      end
    end
  end
  for _, list in pairs(lists) do table.sort(list, function(a, b) return a.n < b.n end) end
  return lists, named
end

-- The Main Inputs (or a sub-circuit's input pins), one per line, for the
-- node tooltip's side panel (no heading: the I and O already say which,
-- and 16 lines need the room). If any input or output has a custom name,
-- all of them are listed, the unnamed ones with their number as their name:
--
--   I1: Clk
--   I2: 2
--   I3: Reset
--
-- Empty when nothing is named.
function inputNodeNamesLines(data)
  if type(data) ~= "table" then return "" end
  local lists, named = allNodes(data)
  if not named or #lists.input == 0 then return "" end
  local lines = {}
  for _, entry in ipairs(lists.input) do
    lines[#lines + 1] = "^#6868c9;I"..entry.n..":^white; "..(entry.name or tostring(entry.n))
  end
  return table.concat(lines, "\n")
end

-- The Main Outputs (or a sub-circuit's output pins), the same way:
--
--   O1: Lamp
--   O2: 2
--
-- Empty when nothing is named. Outputs are numbered on their own, as on
-- the Pilec.
function outputNodeNamesLines(data)
  if type(data) ~= "table" then return "" end
  local lists, named = allNodes(data)
  if not named or #lists.output == 0 then return "" end
  local lines = {}
  for _, entry in ipairs(lists.output) do
    lines[#lines + 1] = "^#cc6464;O"..entry.n..":^white; "..(entry.name or tostring(entry.n))
  end
  return table.concat(lines, "\n")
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
-- A circuit name cut to one line of the item tooltips (the narrower node
-- tooltip's 118 pixels), ending in "..." when cut, so absurdly long names
-- stay on one line. Widths are Storm UI's estimate of the game font.
CIRCUIT_NAME_WIDTH = 118
function fitCircuitName(name, width)
  width = width or CIRCUIT_NAME_WIDTH
  name = tostring(name or ""):gsub("%^", "")
  if hobo.getLength(name, 8) <= width then return name end
  while #name > 0 and hobo.getLength(name.."...", 8) > width do name = name:sub(1, -2) end
  return name.."..."
end

function circuitDetails(circuitName, status, updateDelta, restInterval)
  local name = (circuitName and circuitName ~= "") and "^darkcyan;"..fitCircuitName(circuitName).."^white;"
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

-- Bug-report logging ("verboseLog" : true in macrochipce.config). Chips and
-- the editor write one line per event to starbound.log:
--   [MCE:log] {"src":"chip"|"editor","e":<event>,"t":<world ms>,"id":<chip x,y>,"n":<circuit name>,...}
-- See the events listed where each is logged (search for mceLog).
function mceLog(source, event, fields)
  if mceVerbose == nil then mceVerbose = getSetting("verboseLog", false) == true end
  if not mceVerbose then return end
  local line = {src = source, e = event, t = math.floor(world.time() * 1000)}
  for key, value in pairs(fields or {}) do line[key] = value end
  sb.logInfo("[MCE:log] %s", sb.printJson(line))
end

-- Timed components (Timer, Countdown Timer, Delay, and any component marked
-- timed = true in components.lua) take one of these settings, in ticks
-- (60 ticks = 1 s). Intervals are saved in seconds (ticks / 60).
TIMED_TICKS = {
  1, 2, 3, 4, 5, 10, 15, 20, 30, 45, 60,
  75, 90, 105, 120, 135, 150, 165, 180, 195, 210, 225, 240, 255, 270, 285, 300,
  600, 900, 1200, 1800, 2700, 3600
}
-- Timers add up seconds every evaluation; this absorbs the rounding drift so
-- a 15-tick timer fires on the 15th tick, not the 16th.
TIMING_EPSILON = 1e-6

function intervalTicks(interval)
  return math.floor((interval or 0) * 60 + 0.5)
end

-- The index of the setting nearest an interval. Old saves had 0.05 s steps;
-- none of them is ever exactly between two settings.
function nearestTimedIndex(interval)
  local ticks = math.max(intervalTicks(interval), 1)
  local best, bestDistance = 1, math.huge
  for i, setting in ipairs(TIMED_TICKS) do
    local distance = math.abs(setting - ticks)
    if distance < bestDistance then best, bestDistance = i, distance end
  end
  return best
end

-- A timed setting is never shorter than the update delta players see (ticks
-- waited between evaluations), and never below 1 tick. Like the update delta,
-- a setting of N ticks spans N + 1 ticks with the evaluation it starts on, so
-- at an update delta of 10 ticks a 10-tick setting fits one evaluation.
-- updateDelta is the engine value (ticks waited + 1).
function minimumTimedIndex(updateDelta)
  local minimum = math.max((updateDelta or 1) - 1, 1)
  for i, setting in ipairs(TIMED_TICKS) do
    if setting >= minimum then return i end
  end
  return #TIMED_TICKS
end

-- The setting an interval should use: the nearest one, raised to the minimum.
function validInterval(interval, updateDelta)
  local i = math.max(nearestTimedIndex(interval), minimumTimedIndex(updateDelta))
  return TIMED_TICKS[i] / 60
end

-- Settings moved per click while Alt is held.
TIMED_FAST_STEP = 5

-- One click of a timed component's adjust arrows: the next setting up or
-- down (TIMED_FAST_STEP settings with fast), wrapping between the minimum and
-- 1 minute. A fast step that would pass either end stops there first.
function stepInterval(interval, down, updateDelta, fast)
  local minimum = minimumTimedIndex(updateDelta)
  local current = math.max(nearestTimedIndex(interval), minimum)
  local i = current + (down and -1 or 1) * (fast and TIMED_FAST_STEP or 1)
  if i < minimum then
    i = current > minimum and minimum or #TIMED_TICKS
  elseif i > #TIMED_TICKS then
    i = current < #TIMED_TICKS and #TIMED_TICKS or minimum
  end
  return TIMED_TICKS[i] / 60
end

-- A Delay of N ticks holds each change N ticks longer than a plain gate
-- would, so its queue size is N.
function delayQueueSize(interval)
  return math.max(intervalTicks(interval), 1)
end

-- An interval as shown on the board: "15t", "1.25s", "1m". With words:
-- "15 ticks", "1.25 s", "1 m".
function formatInterval(interval, words)
  local ticks = intervalTicks(interval)
  if ticks < 60 then
    if words then return ticks == 1 and "1 tick" or ticks.." ticks" end
    return ticks.."t"
  elseif ticks % 3600 == 0 then
    return math.floor(ticks / 3600)..(words and " m" or "m")
  end
  return formatSeconds(ticks / 60)..(words and " s" or "s")
end

-- Puts every timed component in a netlist on a valid setting (see
-- validInterval), so circuits saved with old or too-fast values run on the
-- current list. Returns whether anything changed.
function normalizeTiming(netlist, updateDelta)
  local changed = false
  for _, part in pairs(netlist or {}) do
    local info = component and component[part.name]
    local timed = (info and info.timed) or part.name == "timer"
      or part.name == "countdowntimer" or part.name == "delay"
    if timed and type(part.interval) == "number" then
      -- the old "1 tick" Delay (saved as 0) really delayed 2 ticks; keep that
      if part.name == "delay" and part.interval == 0 then part.interval, changed = 2 / 60, true end
      local interval = validInterval(part.interval, updateDelta)
      if math.abs(interval - part.interval) > 1e-9 then
        part.interval = interval
        changed = true
        if part.name == "countdowntimer" then part.timer = math.min(part.timer or 0, interval) end
        if part.name == "timer" and (part.timer or 0) > interval then part.timer = 0 end
      end
      if part.name == "delay" and part.queueSize ~= delayQueueSize(interval) then
        part.queueSize = delayQueueSize(interval)
        changed = true
      end
    end
  end
  return changed
end
