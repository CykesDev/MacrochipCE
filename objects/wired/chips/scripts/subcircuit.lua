-- Sub-circuits (see the design document, "Sub-circuits 2.0, revised plan").
--
-- A circuit is saved as a sub-circuit: a sealed block holding a network of
-- truth tables, built once when the Datastick is ejected (Shift+E).
--
--   logic                gates, frozen switches and buttons, flip-flops,
--                        latches, edge detectors, shift registers, counters
--                        and the 16x4 Memory all become truth tables (stored
--                        bits wire back into them); races are tamed by
--                        family (TAMED_LATCHES)
--   timed or random      Delays, Countdown Timers, the Timer and the
--                        Randomizer keep a circuit from becoming one
--   remote nodes         keep it from becoming one too
--   lights, displays     ignored
--   main inputs/outputs  the block's pins, numbered by node
--   sub-circuits inside  flattened into the new one
-- No table has more inputs than "subcircuitTableBits" (a single part that
-- cannot be split may go to 16), and the stick fits the server's
-- "subcircuitStorageKB". A block shows its outputs together, every Cycles
-- evaluations (the longest path from its inputs to its outputs).

SUBCIRCUIT_MAX_PINS = 16

local STATELESS = {}
for _, name in ipairs({"and", "or", "not", "nand", "nor", "xor", "xnor", "buffer",
    "and3", "or3", "nand3", "nor3", "xor3", "xnor3",
    "3statebufferhigh", "3statebufferhighinverting", "3statebufferlow", "3statebufferlowinverting",
    "mux", "mux4to1", "mux8to1", "demux", "demux1to4", "demux1to8",
    "halfadder", "halfsubtractor", "fulladder", "fullsubtractor",
    "4to2encoder", "8to3encoder", "16to4encoder", "2to4decoder", "3to8decoder", "4to16decoder",
    "4bitComparator", "4bitALU",
    "2to4splitter", "4to8splitter", "6to12splitter", "4to2combiner", "8to4combiner",
    "12to6combiner", "4bitinterleaver", "8bitinterleaver", "12bitinterleaver", "4bitreverser",
    "8bitreverser", "12bitreverser", "4bitunweaver", "8bitunweaver", "12bitunweaver",
    "3bitparitygen", "7bitparitygen", "4bitparitycheck", "8bitparitycheck"}) do
  STATELESS[name] = true
end
local BUFFERED = {delay = true, countdowntimer = true}
local FROZEN = {switch = true, switchbank = true, button = true, buttonedge = true}
local IGNORED = {indicator = true, hexdisplay = true, bcddisplay = true}
local INPUTS = {maininput = true, remoteinput = true, multiremoteinput = true}
local OUTPUTS = {mainoutput = true, remoteoutput = true, multiremoteoutput = true}

local function partTitle(name)
  local data = tooltipData and tooltipData[name]
  return (data and data.name) or name
end

local function remoteName(part, list, key)
  if part.remoteName then return part.remoteName end
  local remote = part.remotePos and list and list[part.remotePos]
  return remote and remote.name or key
end

-- Parts a sub-circuit cannot hold: timed or random, not logic.
SUB_EXCLUDED = {delay = "Delay", countdowntimer = "Countdown Timer", timer = "Timer",
  randomizer = "Randomizer", lockdelay = "Lockdelay Gate"}

-- How the latch and flip-flop families settle inside a sub-circuit when Set
-- and Reset are both active (see the design document): what Q and Q' show,
-- kept until a clean input changes them. On a board they race instead.
TAMED_LATCHES = {
  srflipflop = {false, false}, srlatch = {false, false}, gatedsrlatch = {false, false},
  jkflipflop = {true, true}, jklatch = {true, true},
  dataflipflop = {false, true}, datalatch = {false, true},
  toggleflipflop = {true, false}, togglelatch = {true, false}
}

-- Server settings for sub-circuits: the editor uses the ones its chip sent
-- (the server's), else its own copy of macrochipce.config.
local function subSetting(key, default)
  if getSetting then return getSetting(key, default) end
  local ok, settings = pcall(root.assetJson, "/macrochipce.config")
  if ok and type(settings) == "table" and settings[key] ~= nil then return settings[key] end
  return default
end

-- The most inputs any one table may have (a cap; grouping decides the rest), 4 to 16.
function subTableBits()
  local n = tonumber(subSetting("subcircuitTableBits", 16)) or 16
  return math.max(4, math.min(16, math.floor(n)))
end

-- The storage budget for a Sub-Circuit Datastick, in KB.
function subStorageKB()
  local n = tonumber(subSetting("subcircuitStorageKB", 64)) or 64
  return math.max(1, n)
end

-- The settings a chip sends its editor (read on the server).
function subServerSettings()
  local ok, settings = pcall(root.assetJson, "/macrochipce.config")
  return ok and type(settings) == "table" and settings or {}
end

-- LOGGING
-- verboseLog: how sticks are built, their tables stored, placed and sent
-- ([MCE:log] lines, as editorLog/chipLog). subcircuitTraceLog: blocks at
-- work, every evaluation that changes what a block shows, and a summary of
-- busy blocks every few seconds ([MCE:trace] lines). Each side (chip,
-- editor) reads both from its own macrochipce.config.
function subLog(event, fields)
  if type(editorLog) == "function" then editorLog(event, fields)
  elseif type(chipLog) == "function" then chipLog(event, fields)
  elseif type(mceLog) == "function" then mceLog("sub", event, fields) end
end

local traceOn
function subTraceOn()
  if traceOn == nil then
    traceOn = type(getSetting) == "function" and getSetting("subcircuitTraceLog", false) == true or false
  end
  return traceOn
end

function subTrace(event, fields)
  if not subTraceOn() then return end
  local line = {src = type(editorLog) == "function" and "editor" or "chip", e = event,
    t = math.floor(world.time() * 1000)}
  if type(editorLog) == "function" then
    local pos = self.position or {0, 0}
    line.id, line.n = math.floor(pos[1])..","..math.floor(pos[2]), self.circuitName
  else
    line.id, line.n = self.pos, storage and storage.circuitName
  end
  for key, value in pairs(fields or {}) do line[key] = value end
  sb.logInfo("[MCE:trace] %s", sb.printJson(line))
end

-- "1010": levels as a row of digits
function subLevelText(levels, n)
  local s = {}
  for i = 1, n do s[i] = levels[i] and "1" or "0" end
  return table.concat(s)
end

-- PROGRESS
-- What a build is doing, for the editor's progress overlay: a stage name and
-- how far through the whole build it is (0 to 1).
-- (a build may take several tries: each try fills only part of what is
-- left of the bar, set by subBuildWithinBudget, so the bar never goes back)
function subProgressSet(stage, fraction)
  local f = math.max(0, math.min(1, fraction or 0))
  local span = self.subProgressSpan
  if span then
    f = span[1] + (span[2] - span[1]) * f
    local last = self.subProgress and self.subProgress.fraction or 0
    if f < last then f = last end
  end
  self.subProgress = {stage = stage, fraction = f}
end

local function copyValue(v)
  if type(v) ~= "table" then return v end
  local t = {}
  for k, x in pairs(v) do t[k] = copyValue(x) end
  return t
end

local function sortedKeys(set)
  local list = {}
  for k in pairs(set) do list[#list + 1] = k end
  table.sort(list)
  return list
end

-- A value as text with its keys sorted (to compare part states).
local function stateText(v)
  if type(v) ~= "table" then return tostring(v) end
  local keys = {}
  for k in pairs(v) do keys[#keys + 1] = tostring(k) end
  table.sort(keys)
  local out = {}
  for _, k in ipairs(keys) do
    local value = v[k]
    if value == nil then value = v[tonumber(k)] end
    out[#out + 1] = k.."="..stateText(value)
  end
  return "{"..table.concat(out, ",").."}"
end

-- Fields of a part that are not its state.
local STATIC_FIELDS = {name = true, ori = true, mirror = true, inputPins = true, outputPins = true,
  inputLevel = true, node = true, revision = true, sub = true, shape = true, label = true}

local function partState(part)
  local state = {}
  for k, v in pairs(part) do
    if not STATIC_FIELDS[k] then state[k] = v end
  end
  return state
end

-- Explores a stateful part: every state it can reach from a cold start,
-- with its wired inputs taking every combination (unwired inputs stay as
-- they are on the board). Runs the part's own code, one evaluation at a
-- time, with races tamed. Returns the transitions, or nil when it has too
-- many states or inputs to explore.
local function exploreState(pos, part, pins, wired, limitStates, yieldEvery)
  local name = part.name
  local inputs = #(part.inputPins or {})
  local srcPins, cellPins = {}, {}
  local cold = copyValue(part)
  cold.inputPins, cold.outputPins = {}, {}
  for i = 1, inputs do
    local id = "x"..i
    cold.inputPins[i] = id
    srcPins[i] = "s"..i
    cellPins[id] = {level = false, OC = wired[i] and {[srcPins[i]] = true} or {},
      connections = {from = wired[i] and {[srcPins[i]] = 1} or {}, to = {}}}
    cellPins[srcPins[i]] = {level = false, OC = {}, connections = {from = {}, to = {[id] = 1}}}
  end
  for k = 1, #(part.outputPins or {}) do
    local id = "y"..k
    cold.outputPins[k] = id
    cellPins[id] = {level = false, OC = {}, connections = {from = {}, to = {x = 1}}}
  end
  coldStart({[pos] = cold}, cellPins)
  local wiredList = {}
  for i = 1, inputs do if wired[i] then wiredList[#wiredList + 1] = i end end
  if #wiredList > 12 then return nil end
  local sims = 0
  local combos = math.floor(2 ^ #wiredList)

  local states, index, queue = {}, {}, {}
  local function add(p)
    local text = stateText(partState(p))
    if not index[text] then
      states[#states + 1] = copyValue(p)
      index[text] = #states
      queue[#queue + 1] = #states
    end
    return index[text]
  end
  add(cold)
  local trans = {}
  local netlist, savedPins, tame, metastable = self.netlist, self.pins, self.tameLatches, self.metastable
  self.tameLatches = true
  local ok, err = pcall(function()
    local head = 1
    while head <= #queue do
      local s = queue[head]
      head = head + 1
      trans[s] = {}
      for c = 0, combos - 1 do
        local p = copyValue(states[s])
        for j, i in ipairs(wiredList) do
          cellPins[srcPins[i]].level = math.floor(c / 2 ^ (j - 1)) % 2 == 1
        end
        for id, pin in pairs(cellPins) do
          if id:sub(1, 1) == "x" or id:sub(1, 1) == "y" then pin.level = false end
        end
        self.netlist, self.pins = {[pos] = p}, cellPins
        netlistCalculation(1)
        local out = {}
        for k = 1, #p.outputPins do out[k] = (p.outputLevel or {})[k] == true end
        trans[s][c] = {out = out, nxt = add(p)}
        if #states > limitStates then error("too many states", 0) end
        sims = sims + 1
        if sims > 400000 then error("too many states", 0) end
        if yieldEvery and sims % yieldEvery == 0 then
          -- the editor runs between steps: leave it as it was meanwhile
          self.netlist, self.pins, self.tameLatches = netlist, savedPins, tame
          coroutine.yield()
          self.tameLatches = true
        end
      end
    end
  end)
  self.netlist, self.pins, self.tameLatches, self.metastable = netlist, savedPins, tame, metastable
  if not ok then
    if err == "too many states" then return nil end
    error(err, 0)
  end
  local bits = 0
  while 2 ^ bits < #states do bits = bits + 1 end
  return {trans = trans, wiredList = wiredList, bits = bits, states = #states}
end

-- Checks a circuit. Returns a plan for buildSubCircuit, or nil and the
-- reason it cannot be a sub-circuit (shown to the player).
function analyzeSubCircuit(netlist, pins, remoteInputs, remoteOutputs)
  local notes, inputs, outputs, keys = {}, {}, {}, {}
  local seenIn, seenOut = {}, {}
  local frozen = 0
  for pos, part in pairs(netlist) do
    local name = part.name
    if (INPUTS[name] or OUTPUTS[name]) and name ~= "maininput" and name ~= "mainoutput" then
      return nil, "Has Remote nodes; it stays a full circuit."
    elseif SUB_EXCLUDED[name] then
      return nil, "Has a "..SUB_EXCLUDED[name]..", which is timed or random, not logic."
    elseif INPUTS[name] or OUTPUTS[name] then
      local key = "m"..tostring(part.node)
      keys[pos] = key
      local set, seen = INPUTS[name] and inputs or outputs, INPUTS[name] and seenIn or seenOut
      if not seen[key] then
        seen[key] = true
        set[#set + 1] = {key = key, node = part.node}
      end
    elseif FROZEN[name] then
      frozen = frozen + 1
    end
  end
  if #outputs == 0 then return nil, "Has no Main Outputs; a sub-circuit needs at least one." end
  if #inputs > SUBCIRCUIT_MAX_PINS then
    return nil, "Has "..#inputs.." inputs; a sub-circuit can have up to "..SUBCIRCUIT_MAX_PINS.."."
  end
  if #outputs > SUBCIRCUIT_MAX_PINS then
    return nil, "Has "..#outputs.." outputs; a sub-circuit can have up to "..SUBCIRCUIT_MAX_PINS.."."
  end
  for _, set in ipairs({inputs, outputs}) do
    table.sort(set, function(a, b) return a.node < b.node end)
    for _, pin in ipairs(set) do pin.label = pin.node end
  end
  if frozen > 0 then notes[#notes + 1] = "Switches and buttons are frozen as they are now." end
  return {inputs = inputs, outputs = outputs, notes = notes, keys = keys,
    bits = subTableBits(), budget = subStorageKB()}
end

-- The 16x4 Memory as its equivalent logic (see the design document): an
-- address decoder, 64 one-bit cells and an output pick per data bit, with
-- the outputs held while the chip is disabled. Adds nodes to the graph.
local function memoryRecipe(pos, src, wiredE, addNode)
  -- src(i): the source wires of the part's input i
  local w = pos.."/"
  local function inp(i) return src(i) end
  local function cells(word, bit) return w.."c"..word.."_"..bit end
  -- write line for each word: CS, enabled, RW high, address matches
  for word = 1, 16 do
    local a = word - 1
    addNode({ins = {inp(5), inp(11), inp(10), inp(6), inp(7), inp(8), inp(9)}, outs = {w.."we"..word},
      eval = function(l)
        local enabled = not wiredE or l[2]
        local addr = (l[4] and 8 or 0) + (l[5] and 4 or 0) + (l[6] and 2 or 0) + (l[7] and 1 or 0)
        return {l[1] and enabled and l[3] and addr == a}
      end})
    for bit = 1, 4 do
      -- a cell: Master Reset clears it; its word's write line loads it
      addNode({ins = {{w.."we"..word}, inp(12), inp(bit), {cells(word, bit)}}, outs = {cells(word, bit)},
        eval = function(l)
          if l[2] then return {false} end
          if l[1] then return {l[3]} end
          return {l[4]}
        end})
    end
  end
  -- output pick for each data bit: four words by A2 A1, then the group by A4 A3
  local outs = {}
  for bit = 1, 4 do
    for group = 0, 3 do
      local ins = {inp(8), inp(9)}
      for k = 1, 4 do ins[#ins + 1] = {cells(group * 4 + k, bit)} end
      addNode({ins = ins, outs = {w.."g"..group.."_"..bit}, eval = function(l)
        local k = (l[1] and 2 or 0) + (l[2] and 1 or 0)
        return {l[3 + k]}
      end})
    end
    local out = w.."o"..bit
    outs[bit] = out
    local ins = {inp(12), inp(5), inp(11), inp(10), inp(6), inp(7)}
    for group = 0, 3 do ins[#ins + 1] = {w.."g"..group.."_"..bit} end
    ins[#ins + 1] = {out}
    addNode({ins = ins, outs = {out}, eval = function(l)
      if l[1] then return {false} end                      -- Master Reset
      if not l[2] then return {false} end                  -- not selected
      if wiredE and not l[3] then return {l[11]} end       -- disabled: hold
      if l[4] then return {false} end                      -- writing
      local group = (l[5] and 2 or 0) + (l[6] and 1 or 0)
      return {l[7 + group]}                                -- reading
    end})
  end
  return outs
end

-- Builds a sub-circuit for a plan from analyzeSubCircuit, at a table size
-- of bits inputs. Runs as a coroutine body (yields every rowsPerStep rows).
-- Returns the data saved on the stick, or nil and the reason.
--
-- Every part becomes logic in a graph of nodes over wires: plain gates and
-- frozen controls as they are, stateful parts as their states explored
-- (their stored bits are wires looping back into them), the 16x4 Memory
-- through its recipe, and sub-circuits inside flattened into their tables.
-- The nodes are then grouped into truth tables of at most bits inputs:
-- wires that close a loop are cut (each loop takes one evaluation per node,
-- as on a board), and a group too wide is cut at its nodes' input wires.
function buildSubCircuit(plan, netlist, pins, rowsPerStep, bits)
  local N = bits or plan.bits or 12
  local nodes, producer = {}, {}
  local report = {parts = {}, splits = 0}
  -- progress: one stage per stateful part (one at a time), then reducing,
  -- then the tables (counted twice: they are most of the work)
  local stageTotal, stageDone, stageNow = 2, 0, nil
  for _, part in pairs(netlist) do
    if not (STATELESS[part.name] or FROZEN[part.name] or IGNORED[part.name] or part.name == "maininput"
        or part.name == "mainoutput" or type(part.sub) == "table") then
      stageTotal = stageTotal + 1
    end
  end
  stageTotal = stageTotal + 2
  local function stage(text, weight)
    if stageNow then stageDone = stageDone + stageNow.weight end
    stageNow = {text = text, weight = weight or 1}
    subProgressSet(text, stageDone / stageTotal)
  end
  local function progress(f)
    if stageNow then subProgressSet(stageNow.text, (stageDone + stageNow.weight * f) / stageTotal) end
  end
  stage("Reading the circuit")
  local function note(pos, name, as, extra)
    local entry = {pos = pos, part = name, as = as}
    for k, v in pairs(extra or {}) do entry[k] = v end
    report.parts[#report.parts + 1] = entry
  end
  local inputWire = {}       -- a main input part's output pin -> its block input
  local function addNode(node)
    nodes[#nodes + 1] = node
    node.id = #nodes
    for _, wire in ipairs(node.outs) do producer[wire] = node end
    return node
  end
  local pinOwner = {}
  for pos, part in pairs(netlist) do
    for _, pin in ipairs(part.outputPins or {}) do pinOwner[pin] = pos end
  end
  local inIndex = {}
  for i, pin in ipairs(plan.inputs) do inIndex[pin.key] = i end
  local outWires = {}
  for i = 1, #plan.outputs do outWires[i] = {} end
  local outIndex = {}
  for i, pin in ipairs(plan.outputs) do outIndex[pin.key] = i end

  -- the wires feeding input i of a part (several are wired-OR); wires from
  -- parts that drive nothing (lights) are dropped
  local alias = {}            -- an output pin standing for other wires (flattened blocks)
  local function sources(pos, i, depth)
    depth = (depth or 0) + 1
    if depth > 64 then return {} end
    local pin = pins[(netlist[pos].inputPins or {})[i]]
    local list = {}
    for src in pairs(pin and pin.OC or {}) do
      if alias[src] then
        for _, w in ipairs(alias[src]) do
          if type(w) == "table" then
            -- a block passing one of its own inputs straight through
            for _, s in ipairs(sources(pinOwner[src], w.block, depth)) do list[#list + 1] = s end
          else
            list[#list + 1] = w
          end
        end
      elseif pinOwner[src] then
        list[#list + 1] = src
      end
    end
    table.sort(list)
    return list
  end
  local function isWired(pos, i)
    local pin = pins[(netlist[pos].inputPins or {})[i]]
    return pin and next(pin.connections.from) ~= nil or false
  end

  local positions = sortedKeys(netlist)
  -- flattened blocks first, so their outputs can stand for their wires
  local pending = {}
  for _, pos in ipairs(positions) do
    local part = netlist[pos]
    if type(part.sub) == "table" then
      local sub = part.sub
      local prefix = pos.."/"
      if type(sub.net) == "table" and sub.net.v == 5 then
        local net = sub.net
        local inner = {}
        for i, list in ipairs(net.ins) do
          for _, w in ipairs(list) do inner[w] = {block = i} end
        end
        note(pos, part.subName or "sub-circuit", "built in", {tables = #net.tables})
        for ti, t in ipairs(net.tables) do
          local tbl = t.tbl or (self.subLibrary or {})[t.lib] or (sub.lib or {})[t.lib]
          if type(tbl) ~= "table" then return nil, "A sub-circuit inside it is damaged." end
          pending[#pending + 1] = {pos = pos, prefix = prefix, inner = inner, t = t, tbl = tbl}
        end
        for k, list in ipairs(net.outs) do
          local wires = {}
          for _, w in ipairs(list) do wires[#wires + 1] = inner[w] and {block = inner[w].block} or prefix..w end
          alias[(part.outputPins or {})[k] or ""] = wires
        end
      elseif type(sub.rows) == "string" then
        -- a block from before sub-components: one table over its inputs
        note(pos, part.subName or "sub-circuit", "built in (one table)")
        local wires = {}
        for k = 1, #sub.outputs do wires[k] = prefix.."o"..k end
        pending[#pending + 1] = {pos = pos, prefix = prefix, rows = sub, outs = wires}
        for k, w in ipairs(wires) do alias[(part.outputPins or {})[k] or ""] = {w} end
      else
        return nil, "A sub-circuit inside it is from an older version: eject it again."
      end
    end
  end
  for _, job in ipairs(pending) do
    local pos, prefix = job.pos, job.prefix
    if job.rows then
      local ins = {}
      for i = 1, #job.rows.inputs do ins[i] = sources(pos, i) end
      local sub = job.rows
      addNode({ins = ins, outs = job.outs, eval = function(l) return subCircuitLookup(sub, l) end})
    else
      local t, tbl = job.t, job.tbl
      local ins = {}
      for i, w in ipairs(t.ins) do
        ins[i] = job.inner[w] and sources(pos, job.inner[w].block) or {prefix..w}
      end
      local outs = {}
      for k, w in ipairs(t.outs) do outs[k] = prefix..w end
      addNode({ins = ins, outs = outs, eval = function(l) return subTableLookup(tbl, l) end})
    end
  end

  for _, pos in ipairs(positions) do
    local part = netlist[pos]
    local name = part.name
    local nIn = #(part.inputPins or {})
    if name == "maininput" then
      local pin = (part.outputPins or {})[1]
      if pin then inputWire[pin] = inIndex[plan.keys[pos]] end
    elseif name == "mainoutput" then
      local list = outWires[outIndex[plan.keys[pos]]]
      for _, s in ipairs(sources(pos, 1)) do list[#list + 1] = s end
    elseif type(part.sub) == "table" then
      -- flattened above
    elseif IGNORED[name] or not gateFunction(name) and not FROZEN[name] then
      -- drives nothing
      note(pos, name, "left out (drives nothing)")
    elseif name == "16x4memory" then
      stage("Building the 16x4 Memory at "..pos)
      note(pos, name, "recipe")
      local outs = memoryRecipe(pos, function(i) return sources(pos, i) end, isWired(pos, 11), addNode)
      for k, w in ipairs(outs) do alias[(part.outputPins or {})[k] or ""] = {w} end
    elseif STATELESS[name] or FROZEN[name] then
      note(pos, name, FROZEN[name] and "frozen" or "logic")
      local ins = {}
      for i = 1, nIn do ins[i] = sources(pos, i) end
      addNode({ins = ins, outs = copyValue(part.outputPins or {}), eval = function(l)
        if name == "switchbank" then
          local out = {}
          for k = 1, 4 do out[k] = (part.outputLevel or {})[k] or false end
          return out
        elseif FROZEN[name] then
          local on = part.on == true or part.held == true
          return {on and (not isWired(pos, 1) or l[1])}
        end
        return gateFunction(name)(pos, l, 0)
      end})
    else
      -- a stateful part: its states explored, its stored bits wires
      local wired = {}
      for i = 1, nIn do wired[i] = isWired(pos, i) end
      stage("Working out the "..partTitle(name).." at "..pos)
      local ex = exploreState(pos, part, pins, wired, 512, rowsPerStep)
      if not ex then
        return nil, "Cannot eject as sub-circuit. Too complex: its "..partTitle(name).." has too many states."
      end
      note(pos, name, "states", {states = #ex.trans, bits = ex.bits, inputs = #ex.wiredList})
      local stateWires = {}
      for b = 1, ex.bits do stateWires[b] = pos.."#"..b end
      local ins = {}
      for j, i in ipairs(ex.wiredList) do ins[j] = sources(pos, i) end
      for b, w in ipairs(stateWires) do ins[#ins + 1] = {w} end
      local outs = copyValue(part.outputPins or {})
      local nOut = #outs
      for _, w in ipairs(stateWires) do outs[#outs + 1] = w end
      local nWired = #ex.wiredList
      addNode({ins = ins, outs = outs, eval = function(l)
        local c, s = 0, 0
        for j = 1, nWired do if l[j] then c = c + math.floor(2 ^ (j - 1)) end end
        for b = 1, ex.bits do if l[nWired + b] then s = s + math.floor(2 ^ (b - 1)) end end
        local tr = ex.trans[s + 1] and ex.trans[s + 1][c]
        local out = {}
        if not tr then
          for k = 1, nOut + ex.bits do out[k] = false end
          return out
        end
        for k = 1, nOut do out[k] = tr.out[k] end
        local nxt = tr.nxt - 1
        for b = 1, ex.bits do out[nOut + b] = math.floor(nxt / 2 ^ (b - 1)) % 2 == 1 end
        return out
      end})
    end
  end
  -- wires that came from a Memory or a flattened block's outputs
  for _, node in ipairs(nodes) do
    for i, list in ipairs(node.ins) do
      local out = {}
      for _, w in ipairs(list) do
        if alias[w] then for _, a in ipairs(alias[w]) do out[#out + 1] = a end else out[#out + 1] = w end
      end
      node.ins[i] = out
    end
  end
  for i, list in ipairs(outWires) do
    local out = {}
    for _, w in ipairs(list) do
      if alias[w] then for _, a in ipairs(alias[w]) do out[#out + 1] = a end else out[#out + 1] = w end
    end
    outWires[i] = out
  end
  local function isNodeWire(w) return producer[w] ~= nil end

  -- REDUCTION 1: Main Inputs with the same node number are one signal, so
  -- every part reads the same wire for them (fewer table inputs)
  stage("Reducing")
  local canon, isInput = {}, {}
  for pin, i in pairs(inputWire) do
    if i and (not canon[i] or pin < canon[i]) then canon[i] = pin end
  end
  local inputCanon = {}
  for pin, i in pairs(inputWire) do
    if i then inputCanon[pin] = canon[i]; isInput[canon[i]] = true end
  end
  report.mergedInputs = 0
  for _ in pairs(inputCanon) do report.mergedInputs = report.mergedInputs + 1 end
  for _ in pairs(isInput) do report.mergedInputs = report.mergedInputs - 1 end
  local function canonList(list)
    local out, seenW = {}, {}
    for _, w in ipairs(list) do
      local c = inputCanon[w] or w
      if not seenW[c] then seenW[c] = true; out[#out + 1] = c end
    end
    table.sort(out)
    return out
  end
  for _, node in ipairs(nodes) do
    for i, list in ipairs(node.ins) do node.ins[i] = canonList(list) end
  end
  for i, list in ipairs(outWires) do outWires[i] = canonList(list) end

  -- a node's input sources that are node outputs
  local function feeders(node)
    local list = {}
    for _, srcs in ipairs(node.ins) do
      for _, w in ipairs(srcs) do
        if producer[w] then list[#list + 1] = producer[w] end
      end
    end
    return list
  end

  -- every wire of a loop is cut (one evaluation per node round the loop)
  local cut, index, low, onStack, stack, counter = {}, {}, {}, {}, {}, 0
  local function strong(node)
    counter = counter + 1
    index[node], low[node] = counter, counter
    stack[#stack + 1], onStack[node] = node, true
    local selfLoop = false
    for _, f in ipairs(feeders(node)) do
      if f == node then selfLoop = true end
      if not index[f] then
        strong(f)
        low[node] = math.min(low[node], low[f])
      elseif onStack[f] then
        low[node] = math.min(low[node], index[f])
      end
    end
    if low[node] == index[node] then
      local members = {}
      repeat
        local m = table.remove(stack)
        onStack[m] = nil
        members[#members + 1] = m
      until m == node
      if #members > 1 or selfLoop then
        for _, m in ipairs(members) do
          for _, w in ipairs(m.outs) do cut[w] = true end
        end
      end
    end
  end
  for _, node in ipairs(nodes) do
    if not index[node] then strong(node) end
  end

  -- nodes in wiring order (cut wires count as outside)
  local order, seen = {}, {}
  local function visit(node)
    if seen[node] then return end
    seen[node] = true
    for _, srcs in ipairs(node.ins) do
      for _, w in ipairs(srcs) do
        if producer[w] and not cut[w] then visit(producer[w]) end
      end
    end
    order[#order + 1] = node
  end
  for _, node in ipairs(nodes) do visit(node) end

  -- evaluates wires for one assignment of leaf wires (inputs and cut
  -- wires); a fixed wire is its constant, anything else unknown is low
  local fixed = {}
  local same = {}            -- a wire found equal to another (reduction 5)
  -- (made once per wire and called once per row: assign is changed in
  -- place between calls, and each call starts with nothing worked out)
  local function evaluator(assign)
    local done, wires, value = {}, {}, nil
    local function run(node)
      local levels = {}
      for i, srcs in ipairs(node.ins) do
        local level = false
        for _, w in ipairs(srcs) do
          if value(w) then level = true break end
        end
        levels[i] = level
      end
      local out = node.eval(levels) or {}
      for k, w in ipairs(node.outs) do wires[w] = out[k] == true end
      done[node] = true
    end
    function value(w)
      if same[w] then return value(same[w]) end
      local a = assign[w]
      if a ~= nil then return a end
      if fixed[w] ~= nil then return fixed[w] end
      local node = producer[w]
      if not node or cut[w] then return false end
      if not done[node] then run(node) end
      return wires[w] == true
    end
    return function(w)  -- a target wire: its own node, run for this assignment
      done, wires = {}, {}
      local node = producer[w]
      if fixed[w] ~= nil then return fixed[w] end
      if not node then return value(w) end
      run(node)
      return wires[w] == true
    end
  end
  -- the truth vector of a target wire over its live leaves (nil if too wide)
  local steps = 0
  -- counts work and pauses the build every so often, so no single frame
  -- runs long (Starbound stops a script that runs too long in one go)
  local function work(n)
    steps = steps + (n or 1)
    if rowsPerStep and steps >= rowsPerStep then steps = 0; coroutine.yield() end
  end
  local function truth(w, leaves)
    local n = #leaves
    -- (a wire this wide almost always depends on all of them, and working
    -- it out row by row would cost far more than it could save)
    if n > SUB_ANALYSE_BITS then return nil end
    local vec, assign = {}, {}
    local at = evaluator(assign)
    for r = 0, (1 << n) - 1 do
      for i, x in ipairs(leaves) do assign[x] = (r >> (i - 1)) & 1 == 1 end
      vec[r] = at(w)
      work()
    end
    return vec
  end

  -- every wire's leaves: the inputs and cut wires it is worked out from
  local raw = {}
  local function rawOf(w)
    if not producer[w] or cut[w] then return {[w] = true} end
    return raw[w] or {}
  end
  for _, node in ipairs(order) do
    local set = {}
    for _, srcs in ipairs(node.ins) do
      for _, w in ipairs(srcs) do
        for x in pairs(rawOf(w)) do set[x] = true end
      end
    end
    for _, w in ipairs(node.outs) do raw[w] = set end
  end

  -- REDUCTION 2: stored bits that can never be set. Every loop wire starts
  -- low (as the block does); a loop wire stays "never set" until some
  -- combination of inputs and already-settable loop wires can raise it
  local loops = {}
  for w in pairs(cut) do if producer[w] then loops[#loops + 1] = w end end
  table.sort(loops)
  local varies = {}
  local function live(x) return isInput[x] or (cut[x] and varies[x]) end
  local function liveLeaves(set)
    local list = {}
    for x in pairs(set) do if live(x) then list[#list + 1] = x end end
    table.sort(list)
    return list
  end
  local changed = true
  while changed do
    changed = false
    for li, w in ipairs(loops) do
      if not varies[w] then
        local vec = truth(w, liveLeaves(raw[w] or {}))
        local can = vec == nil
        if vec then for _, v in pairs(vec) do if v then can = true break end end end
        if can then varies[w], changed = true, true end
      end
      progress(0.5 * li / math.max(1, #loops))
    end
  end
  report.constants = 0
  for _, w in ipairs(loops) do
    if not varies[w] then fixed[w] = false; report.constants = report.constants + 1 end
  end

  -- each node's support: the outside wires its outputs depend on
  local support = {}
  local function supportOf(w)
    if fixed[w] ~= nil then return {} end
    if not producer[w] or cut[w] then return {[w] = true} end
    return support[w] or {}
  end
  local function gather(node)
    local set, n = {}, 0
    for _, srcs in ipairs(node.ins) do
      for _, w in ipairs(srcs) do
        for x in pairs(supportOf(w)) do
          if not set[x] then set[x], n = true, n + 1 end
        end
      end
    end
    return set, n
  end
  -- the most inputs a table may have: the cap, and never more than a table
  -- that could fit in the storage limit on its own (a table doubles with
  -- each input, so one that can never fit is not planned, then thrown away)
  local fitBits = 0
  local budgetBytesPlan = (plan.budget or 64) * 1024
  while fitBits < SUBCIRCUIT_TABLE_MAX
    and 2 ^ (fitBits + 1) + 6 * (fitBits + 2) + 60 <= budgetBytesPlan do fitBits = fitBits + 1 end
  local limit = math.max(math.min(N, fitBits), 1)
  report.limitBits = limit
  for _, node in ipairs(order) do
    local set, n = gather(node)
    if n > limit then
      report.splits = report.splits + 1
      for _, srcs in ipairs(node.ins) do
        for _, w in ipairs(srcs) do if producer[w] then cut[w] = true end end
      end
      set, n = gather(node)
      if n > SUBCIRCUIT_TABLE_MAX then
        return nil, "Cannot eject as sub-circuit. Too complex: one of its parts needs more than "
          ..SUBCIRCUIT_TABLE_MAX.." inputs."
      end
    end
    for _, w in ipairs(node.outs) do support[w] = set end
  end

  -- REDUCTION 3: wires that are constant, and leaves a wire does not
  -- really depend on. A wire worked out the same way for every live
  -- combination is a constant (a loop wire only ever as "never set": it
  -- starts low); a leaf whose value never changes the result is dropped
  local function isLive(x) return isInput[x] or (cut[x] and producer[x] and fixed[x] == nil) end
  local function leavesFor(w)
    local list = {}
    for x in pairs(support[w] or {}) do if isLive(x) then list[#list + 1] = x end end
    table.sort(list)
    return list
  end
  -- ANALYSIS of one wire over its leaves: wide (not worked out), constant,
  -- or the leaves that really matter and its logic over them (its shape,
  -- without names: wires alike make the same table). Kept per wire: every
  -- reduction keeps a wire's logic as it is, so while its leaves stay the
  -- same (or shrink to exactly the ones that matter) the answer stands
  -- (shared by every attempt at one stick: a wire's logic over the same
  -- leaves is the same whatever table size an attempt uses)
  plan.analysis = plan.analysis or {}
  local memo = plan.analysis
  local function analyse(w, leaves)
    local key = table.concat(leaves, ",")
    local m = memo[w]
    if m and m.keys[key] then return m end
    local vec = truth(w, leaves)
    if not vec then
      m = {wide = true, keys = {[key] = true}}
      memo[w] = m
      return m
    end
    local first, constant = vec[0], true
    for r = 1, #vec do
      if vec[r] ~= first then constant = false break end
      if r % 64 == 0 then work() end
    end
    local set, list = {}, {}
    if not constant then
      for i, x in ipairs(leaves) do
        local bit = math.floor(2 ^ (i - 1))
        for r = 0, #vec do
          if r & bit == 0 and vec[r] ~= vec[r | bit] then set[x] = true; list[#list + 1] = x break end
          if r % 64 == 0 then work() end
        end
      end
    end
    local sub = {}
    for k, x in ipairs(leaves) do if set[x] then sub[#sub + 1] = k end end
    local bits = {}
    for r = 0, 2 ^ #sub - 1 do
      local full = 0
      for j, k in ipairs(sub) do
        if (r >> (j - 1)) & 1 == 1 then full = full | (1 << (k - 1)) end
      end
      bits[r + 1] = vec[full] and "1" or "0"
      if r % 64 == 0 then work() end
    end
    m = {set = set, bits = table.concat(bits),
      keys = {[key] = true, [table.concat(list, ",")] = true}}
    if constant then m.constant = first == true end
    m.shape = #sub..":"..m.bits
    memo[w] = m
    return m
  end
  local candidates = {}
  for w in pairs(cut) do if producer[w] then candidates[#candidates + 1] = w end end
  for _, list in ipairs(outWires) do
    for _, w in ipairs(list) do if producer[w] and not cut[w] then candidates[#candidates + 1] = w end end
  end
  table.sort(candidates)
  local rel = {}
  for pass = 1, 4 do
    local newFixed = false
    for ci, w in ipairs(candidates) do
      if fixed[w] == nil then
        local m = analyse(w, leavesFor(w))
        if m.wide then
          rel[w] = support[w]
        -- a loop wire starts low, so it can only be fixed low ("never
        -- set"); any other wire is fixed at whatever it always is
        elseif m.constant ~= nil and (not varies[w] or m.constant == false) then
          fixed[w] = m.constant
          newFixed = true
          report.constants = report.constants + 1
        else
          local set = {}
          for x in pairs(m.set) do set[x] = true end
          rel[w] = set
        end
      end
      progress(0.5 + 0.5 * ci / math.max(1, #candidates))
    end
    if not newFixed then break end
  end

  -- REDUCTION 4: only what reaches an output. Starting from the block's
  -- outputs, follow each needed wire's real leaves back through the cut
  -- wires; anything never reached (unused bit lanes and their cells) is
  -- left out
  local needed = {}
  local queue = {}
  for _, list in ipairs(outWires) do
    for _, w in ipairs(list) do
      if producer[w] and fixed[w] == nil and not needed[w] then needed[w] = true; queue[#queue + 1] = w end
    end
  end
  while #queue > 0 do
    local w = table.remove(queue)
    for x in pairs(rel[w] or support[w] or {}) do
      if cut[x] and producer[x] and fixed[x] == nil and not needed[x] then
        needed[x] = true
        queue[#queue + 1] = x
      end
    end
  end
  report.loopWires = 0
  for w in pairs(needed) do if cut[w] then report.loopWires = report.loopWires + 1 end end
  report.unused = 0
  for w in pairs(cut) do if producer[w] and fixed[w] == nil and not needed[w] then report.unused = report.unused + 1 end end
  for w in pairs(needed) do
    if rel[w] then support[w] = rel[w] end
  end

  -- REDUCTION 5: between the wires tables will produce, repeated until a
  -- pass changes nothing: a wire that just repeats another is replaced by
  -- it; two wires worked out the same way from the same leaves become one;
  -- and a wire cut only to keep a table small is folded back into the
  -- wires that read it, wherever they still fit. Every change is followed
  -- by another look at the wires it touched.
  local isLoop, isOutput = {}, {}
  for _, w in ipairs(loops) do isLoop[w] = true end
  for _, list in ipairs(outWires) do for _, w in ipairs(list) do isOutput[w] = true end end
  local function resolve(w)
    local n = 0
    while same[w] and n < 64 do w, n = same[w], n + 1 end
    return w
  end
  local function setSize(s) local n = 0 for _ in pairs(s) do n = n + 1 end return n end
  -- works a wire out again over its live leaves: constant, or only the
  -- leaves that matter
  local shapeOf = {}
  local function refine(w)
    local leaves = leavesFor(w)
    local m = analyse(w, leaves)
    if m.wide then return "wide" end
    if m.constant ~= nil and (not isLoop[w] or m.constant == false) then
      fixed[w] = m.constant
      needed[w] = nil
      report.constants = report.constants + 1
      return "constant"
    end
    local set = {}
    for x in pairs(m.set) do set[x] = true end
    support[w] = set
    shapeOf[w] = m.shape
    return m, leaves
  end
  local function readers(w)
    local list = {}
    for x in pairs(needed) do if support[x] and support[x][w] then list[#list + 1] = x end end
    table.sort(list)
    return list
  end
  local function replaceLeaf(w, by)
    for _, x in ipairs(readers(w)) do
      support[x][w] = nil
      if by then
        for y in pairs(type(by) == "table" and by or {[by] = true}) do support[x][y] = true end
      end
    end
  end
  report.folded, report.repeats = 0, 0
  local pass = 0
  repeat
    pass = pass + 1
    local changed = false
    local keys = {}
    for _, w in ipairs(sortedKeys(needed)) do
      if needed[w] and fixed[w] == nil then
        local vec, leaves = refine(w)
        if vec == "constant" then
          changed = true
        elseif type(vec) == "table" and not isLoop[w] then
          local list = sortedKeys(support[w])
          -- a repeat of one leaf: read that leaf instead
          if #list == 1 and vec.bits == "01" then
            same[w] = list[1]
            needed[w] = nil
            replaceLeaf(w, list[1])
            report.repeats = report.repeats + 1
            changed = true
          end
          -- the same function of the same leaves as a wire already seen
          if needed[w] then
            local key = table.concat(list, ",").."="..vec.bits
            if keys[key] and keys[key] ~= w then
              same[w] = keys[key]
              needed[w] = nil
              replaceLeaf(w, keys[key])
              report.repeats = report.repeats + 1
              changed = true
            else
              keys[key] = w
            end
          end
        end
      end
      progress(0.9)
    end
    -- fold back wires cut only for size (never loop wires or block outputs)
    for _, w in ipairs(sortedKeys(needed)) do
      if needed[w] and cut[w] and not isLoop[w] and not isOutput[w] and fixed[w] == nil then
        local fits = true
        local list = readers(w)
        for _, x in ipairs(list) do
          local merged = {}
          for y in pairs(support[x]) do if y ~= w then merged[y] = true end end
          for y in pairs(support[w]) do merged[y] = true end
          if setSize(merged) > limit then fits = false break end
        end
        if fits and #list > 0 then
          replaceLeaf(w, support[w])
          cut[w] = nil
          needed[w] = nil
          report.folded = report.folded + 1
          changed = true
        end
      end
    end
  -- (every change takes a wire off the list, so this always ends; the
  -- bound below can never be reached)
  until not changed or pass > #candidates + 64
  report.passes = pass
  report.loopWires = 0
  for w in pairs(needed) do if isLoop[w] then report.loopWires = report.loopWires + 1 end end
  -- GROUPING: the fewest Lua operations per evaluation, within the storage
  -- limit. Every needed wire starts in a table of its own; then the merge
  -- that saves the most time per evaluation is made, again and again, while
  -- the stick still fits, no table passes the input cap, the merge does not
  -- tangle the order tables must run in, and the time saved is worth the
  -- storage it costs (SUB_BYTES_PER_NS)
  stage("Grouping tables")
  local cost = SUB_COST_WEIGHTS
  local budgetBytes = (plan.budget or 64) * 1024
  local function tblBytes(k, m) return 2 ^ k * math.max(1, math.ceil(m / 4)) + 6 * (k + m) + 60 end
  local function tblCost(k, m) return cost.a + cost.b * k + cost.c + cost.d * m end
  -- (grouping is greedy, so it is run twice: once counting tables alike as
  -- stored once, once counting every table; the one with fewer operations
  -- is kept)
  local function groupAll(useShapes)
  local groups, groupOf = {}, {}
  for _, w in ipairs(sortedKeys(needed)) do
    local g = {inputs = {}, outputs = {w}, n = 0}
    for x in pairs(support[w] or {}) do g.inputs[x] = true; g.n = g.n + 1 end
    groups[#groups + 1] = g
    groupOf[w] = g
  end
  -- storage so far: tables alike (same logic, same size) are stored once,
  -- so each kind counts once however many groups have it
  local shapeCount = {}
  for _, g in ipairs(groups) do
    local s = useShapes and shapeOf[g.outputs[1]]
    if s then g.shape = s; shapeCount[s] = (shapeCount[s] or 0) + 1 end
  end
  local totalBytes = 0
  for _, g in ipairs(groups) do
    if not g.shape then totalBytes = totalBytes + tblBytes(g.n, #g.outputs)
    elseif shapeCount[g.shape] > 0 and not g.counted then
      totalBytes = totalBytes + 2 ^ g.n * math.max(1, math.ceil(#g.outputs / 4))
      for _, o in ipairs(groups) do if o.shape == g.shape then o.counted = true end end
    end
    -- (each table still has its own entry in the network)
    if g.shape then totalBytes = totalBytes + 6 * (g.n + #g.outputs) + 60 end
  end
  -- the storage a merge frees: a group's table goes only if no other
  -- group shares it
  local function freed(g, other)
    if not g.shape then return tblBytes(g.n, #g.outputs) end
    local left = shapeCount[g.shape] - 1 - ((other and other.shape == g.shape) and 1 or 0)
    local rows = left <= 0 and 2 ^ g.n * math.max(1, math.ceil(#g.outputs / 4)) or 0
    if other and other.shape == g.shape and left <= 0 then rows = rows / 2 end
    return rows + 6 * (g.n + #g.outputs) + 60
  end
  -- which groups each group needs first (the wires it reads that another
  -- group works out this same evaluation; loop wires are read as they were,
  -- so they set no order)
  local function closure()
    local deps = {}
    for _, g in ipairs(groups) do
      local set = {}
      for x in pairs(g.inputs) do
        local h = groupOf[x]
        if h and h ~= g and not isLoop[x] then set[h] = true end
      end
      deps[g] = set
    end
    local all, busy = {}, {}
    local function visit(g)
      if all[g] then return all[g] end
      if busy[g] then return {} end
      busy[g] = true
      local set = {}
      for h in pairs(deps[g]) do
        set[h] = true
        for x in pairs(visit(h)) do set[x] = true end
      end
      all[g] = set
      return set
    end
    for _, g in ipairs(groups) do visit(g) end
    return all, deps
  end
  -- every pair that could ever be worth merging, scored once: a pair is
  -- scored again only when a merge replaces one of its groups
  local cand = {}
  local function consider(g, h)
    local n = g.n
    for x in pairs(h.inputs) do if not g.inputs[x] then n = n + 1 end end
    if n > limit then return end
    local m = #g.outputs + #h.outputs
    local saved = tblCost(g.n, #g.outputs) + tblCost(h.n, #h.outputs) - tblCost(n, m)
    if saved <= 0 then return end
    local bytes = tblBytes(n, m)
    -- (even freeing both tables whole, this merge would cost more storage
    -- than it is worth: it never will be)
    local least = bytes - tblBytes(g.n, #g.outputs) - tblBytes(h.n, #h.outputs)
    if least > 0 and least > saved * SUB_BYTES_PER_NS then return end
    cand[#cand + 1] = {g = g, h = h, n = n, m = m, saved = saved, bytes = bytes}
  end
  for i = 1, #groups do
    for j = i + 1, #groups do consider(groups[i], groups[j]) end
    work(math.ceil(#groups / 8))
  end
  local merges, dead = 0, 0
  while true do
    local after = closure()
    local best
    local over = totalBytes > budgetBytes
    for ci, e in ipairs(cand) do
      local g, h = e.g, e.h
      if not g.dead and not h.dead and not after[g][h] and not after[h][g] then
        local extra = e.bytes - freed(g, h) - freed(h, g)
        -- a merge that frees storage is always welcome; one that costs
        -- storage only while the stick still fits, and only if worth it.
        -- While over the limit, the merge freeing the most storage goes
        -- first (fitting comes before speed)
        if extra <= 0 or (totalBytes + extra <= budgetBytes and extra <= e.saved * SUB_BYTES_PER_NS) then
          local better
          if not best then better = true
          elseif over then better = extra < best.extra or (extra == best.extra and e.saved > best.e.saved)
          else better = e.saved > best.e.saved or (e.saved == best.e.saved and extra < best.extra) end
          if better then best = {e = e, extra = extra} end
        end
      end
      if ci % 256 == 0 then work() end
    end
    if not best then break end
    local g, h = best.e.g, best.e.h
    if g.shape then shapeCount[g.shape] = shapeCount[g.shape] - 1 end
    if h.shape then shapeCount[h.shape] = shapeCount[h.shape] - 1 end
    -- the merged group replaces both
    local ng = {inputs = {}, outputs = {}, n = best.e.n}
    for x in pairs(g.inputs) do ng.inputs[x] = true end
    for x in pairs(h.inputs) do ng.inputs[x] = true end
    for _, w in ipairs(g.outputs) do ng.outputs[#ng.outputs + 1] = w; groupOf[w] = ng end
    for _, w in ipairs(h.outputs) do ng.outputs[#ng.outputs + 1] = w; groupOf[w] = ng end
    g.dead, h.dead = true, true
    local kept = {}
    for _, o in ipairs(groups) do
      if o == g then kept[#kept + 1] = ng elseif o ~= h then kept[#kept + 1] = o end
    end
    groups = kept
    totalBytes = totalBytes + best.extra
    merges = merges + 1
    for _, o in ipairs(groups) do if o ~= ng then consider(ng, o) end end
    -- now and then, drop the pairs of groups that are gone
    dead = dead + #groups
    if dead > #cand then
      local live = {}
      for _, e in ipairs(cand) do if not e.g.dead and not e.h.dead then live[#live + 1] = e end end
      cand, dead = live, 0
    end
    progress(math.min(0.95, merges / math.max(1, merges + #groups)))
  end
  return groups, groupOf, merges, closure, totalBytes
  end
  local groups, groupOf, merges, closure, est = groupAll(true)
  local groups2, groupOf2, merges2, closure2, est2 = groupAll(false)
  if #groups2 < #groups or (#groups2 == #groups and est2 < est) then
    groups, groupOf, merges, closure = groups2, groupOf2, merges2, closure2
  end
  report.merges = merges
  -- run order: every table after the tables it needs first
  local _, deps = closure()
  local tables, placedG = {}, {}
  local function place(g)
    if placedG[g] then return end
    placedG[g] = true
    for h in pairs(deps[g]) do place(h) end
    tables[#tables + 1] = g
  end
  for _, g in ipairs(groups) do table.sort(g.outputs) end
  table.sort(groups, function(x, y) return x.outputs[1] < y.outputs[1] end)
  for _, g in ipairs(groups) do place(g) end

  -- each table's rows: every combination of its inputs, through its nodes
  stage("Building "..#tables.." truth table"..(#tables == 1 and "" or "s"), 2)
  local done, total = 0, 0
  for _, t in ipairs(tables) do total = total + 2 ^ t.n end
  for _, t in ipairs(tables) do
    t.list = sortedKeys(t.inputs)
    local idx = {}
    for i, w in ipairs(t.list) do idx[w] = i end
    local width = math.max(1, math.ceil(#t.outputs / 4))
    local rows = {}
    local fmt = "%0"..width.."x"
    local r, done_, wires = 0, {}, {}
    local value
    local function run(node)
      local levels = {}
      for i, srcs in ipairs(node.ins) do
        local level = false
        for _, w in ipairs(srcs) do
          if value(w) then level = true break end
        end
        levels[i] = level
      end
      local out = node.eval(levels) or {}
      for k, w in ipairs(node.outs) do wires[w] = out[k] == true end
      done_[node] = true
    end
    function value(w)
      if same[w] and not idx[w] then return value(same[w]) end
      local i = idx[w]
      if i then return (r >> (i - 1)) & 1 == 1 end
      if fixed[w] ~= nil then return fixed[w] end
      local node = producer[w]
      -- a leaf the table does not read made no difference (reduction 3)
      if not node or cut[w] then return false end
      if not done_[node] then run(node) end
      return wires[w] == true
    end
    for row = 0, (1 << t.n) - 1 do
      r, done_, wires = row, {}, {}
      local word = 0
      for k, w in ipairs(t.outputs) do
        local node = producer[w]
        if not done_[node] then run(node) end
        if wires[w] == true then word = word | (1 << (k - 1)) end
      end
      rows[row + 1] = string.format(fmt, word)
      done = done + 1
      if rowsPerStep and done % rowsPerStep == 0 then
        progress(done / total)
        coroutine.yield(done / total)
      end
    end
    t.tbl = {k = t.n, m = #t.outputs, width = width, rows = table.concat(rows)}
  end

  -- wire names on the stick: short, numbered
  local names, count = {}, 0
  local function name(w)
    if not names[w] then count = count + 1; names[w] = "w"..count end
    return names[w]
  end
  local net = {v = 5, ins = {}, outs = {}, tables = {}}
  for i = 1, #plan.inputs do net.ins[i] = {} end
  for pin, i in pairs(inputWire) do
    if i then net.ins[i][#net.ins[i] + 1] = name(pin) end
  end
  for i = 1, #plan.inputs do table.sort(net.ins[i]) end
  local tableOf = {}
  for ti, t in ipairs(tables) do
    local entry = {tbl = t.tbl, ins = {}, outs = {}}
    for i, w in ipairs(t.list) do entry.ins[i] = name(w) end
    for k, w in ipairs(t.outputs) do entry.outs[k] = name(w); tableOf[w] = ti end
    net.tables[ti] = entry
  end
  local trueWire
  for i, list in ipairs(outWires) do
    local out, seenW = {}, {}
    for _, w0 in ipairs(list) do
      local w = resolve(w0)
      if fixed[w] == true then
        -- an output that is always on: one table with no inputs
        if not trueWire then
          trueWire = name("#on")
          net.tables[#net.tables + 1] = {tbl = {k = 0, m = 1, width = 1, rows = "1"}, ins = {}, outs = {trueWire}}
        end
        if not seenW["#on"] then seenW["#on"] = true; out[#out + 1] = trueWire end
      elseif fixed[w] == false then
        -- always off: nothing drives it
      elseif (producer[w] or inputWire[w]) and not seenW[w] then
        seenW[w] = true
        out[#out + 1] = name(w)
      end
    end
    net.outs[i] = out
  end

  -- the wires that close a loop: always read as they were before this
  -- evaluation; every other wire as it is now (tables run in order)
  net.hold = {}
  for w in pairs(needed) do if isLoop[w] then net.hold[#net.hold + 1] = name(w) end end
  table.sort(net.hold)
  -- the estimated time of one evaluation with every table looked up
  local function labels(set)
    local list = {}
    for i, pin in ipairs(set) do list[i] = {label = pin.label, key = pin.key} end
    return list
  end
  report.operations = math.max(1, #net.tables)
  return {inputs = labels(plan.inputs), outputs = labels(plan.outputs), net = net,
    operations = #net.tables}, nil, report
end

-- The largest table any eject builds, whatever the setting (a part that
-- cannot be split may go up to this).
SUBCIRCUIT_TABLE_MAX = 16

-- How much storage a nanosecond saved per evaluation is worth, in bytes,
-- when deciding whether to merge two tables (merging always saves time,
-- but a merged table can be far bigger than the two it replaces).
SUB_BYTES_PER_NS = 128

-- The most leaves a wire is analysed over (constant, or which leaves really
-- matter) while reducing. Wider wires are assumed to need them all.
SUB_ANALYSE_BITS = 14

-- How much Lua work one table is per evaluation, in rough nanoseconds: a
-- (fixed) + b per input to check it, and when its inputs changed, c (the
-- lookup) + d per output written. Only the proportions matter: they decide
-- which merges are worth making. (Typical figures from desktop Lua; the real
-- time also depends on the machine and the world, so no time is shown.)
SUB_COST_WEIGHTS = {a = 90, b = 28, c = 240, d = 55}

-- What a block costs to run, as text: "44 operations".
function subCostLine(sub)
  local ops = subOperationsText(sub)
  return ops..(ops == "1" and " operation" or " operations")
end

-- The size of a value saved as text, in bytes (the stick's storage).
function subStorageBytes(value)
  if sb and sb.printJson then
    local ok, text = pcall(sb.printJson, value)
    if ok and type(text) == "string" then return #text end
  end
  local function size(v)
    if type(v) == "table" then
      local n = 2
      for k, x in pairs(v) do n = n + #tostring(k) + 4 + size(x) end
      return n
    elseif type(v) == "string" then return #v + 2 end
    return #tostring(v)
  end
  return size(value)
end

-- A short fingerprint of a sub-circuit's logic (to tell sticks apart).
function subLogicKey(sub)
  if type(sub.rows) == "string" then return sub.rows end
  local net = sub.net or {}
  local parts = {}
  for i, t in ipairs(net.tables or {}) do
    parts[#parts + 1] = (t.lib or (t.tbl and subTableId(t.tbl)) or "")..":"
      ..table.concat(t.ins or {}, ",")..">"..table.concat(t.outs or {}, ",")
  end
  for i, list in ipairs(net.ins or {}) do parts[#parts + 1] = "i"..i.."="..table.concat(list, ",") end
  for i, list in ipairs(net.outs or {}) do parts[#parts + 1] = "o"..i.."="..table.concat(list, ",") end
  local text = table.concat(parts, ";")..";h"..table.concat(net.hold or {}, ",")
  local h = 2166136261
  for i = 1, #text do h = ((h ~ text:byte(i)) * 16777619) & 0xFFFFFFFF end
  return string.format("%08x", h)
end

-- The outputs of a built table for a list of input levels (for the block,
-- and for sub-circuits inside sub-circuits).
function subCircuitLookup(sub, levels)
  local r = 0
  for i = 1, #sub.inputs do
    if levels[i] then r = r + math.floor(2 ^ (i - 1)) end
  end
  local w = sub.width
  local value = tonumber(sub.rows:sub(r * w + 1, r * w + w), 16) or 0
  local out = {}
  for i = 1, #sub.outputs do out[i] = (value >> (i - 1)) & 1 == 1 end
  return out
end

-- Whether a stick's sub-circuit data is complete and consistent. A blank
-- stick (spawned or crafted, never written) has none, and a damaged or
-- hand-made one may not match itself; neither is offered for placing.
function validSubCircuit(sub)
  if type(sub) ~= "table" or type(sub.inputs) ~= "table" or type(sub.outputs) ~= "table" then return false end
  local inputs, outputs = #sub.inputs, #sub.outputs
  if inputs > SUBCIRCUIT_MAX_PINS or outputs < 1 or outputs > SUBCIRCUIT_MAX_PINS then return false end
  if sub.net ~= nil then
    -- a network of truth tables
    local net = sub.net
    if type(net) ~= "table" or net.v ~= 5 or type(net.tables) ~= "table"
      or type(net.ins) ~= "table" or type(net.outs) ~= "table" or #net.ins ~= inputs or #net.outs ~= outputs then
      return false
    end
    for _, entry in ipairs(net.tables) do
      local tbl = type(entry) == "table" and (entry.tbl or (type(sub.lib) == "table" and sub.lib[entry.lib]))
      if not (type(tbl) == "table" and type(tbl.rows) == "string" and type(tbl.k) == "number"
        and tbl.k <= SUBCIRCUIT_TABLE_MAX and type(entry.ins) == "table" and #entry.ins == tbl.k
        and type(entry.outs) == "table" and #entry.outs == tbl.m
        and #tbl.rows == math.floor(2 ^ tbl.k) * (tbl.width or 0) and not tbl.rows:find("[^0-9a-f]")) then
        return false
      end
    end
    return true
  end
  if sub.width ~= math.max(1, math.ceil(outputs / 4)) then return false end
  if type(sub.rows) ~= "string" or #sub.rows ~= math.floor(2 ^ inputs) * sub.width then return false end
  if sub.rows:find("[^0-9a-f]") then return false end
  return true
end

-- PLACED BLOCKS
-- A placed sub-circuit is a component whose size depends on its pins and
-- name, so each shape gets its own component type, registered at run time
-- (by the editor and the chip, whenever a circuit holding one is loaded).
-- The shape is saved on the part, so the type can always be rebuilt.
--
-- Its art is built from Katherine's tile sheet (tilecircuit.png) and font
-- (tilefont.png) by her rules (see the design document):
--   * the body is wide at rotation 0, and the name runs along it, wrapped to
--     two lines when long, inside a panel with a little room all round it
--     (moved off centre if that is what it takes)
--   * inputs and outputs sit on opposite sides: the short ends if they fit
--     there, else the long sides, else both (inputs left then top, outputs
--     right then bottom); the body grows along its long axis if even that
--     fails
--   * every block has an Enable pin (the last input): alone on a side if it
--     can be, else after the inputs (a cell apart if there is room), else
--     after the outputs
--   * pins are centred on their sides where they can be, the body giving or
--     taking a row or column for it (see subShape)
--   * pins are spaced a cell apart when the side has room, else packed
--   * the panel stands back from the edge (one cell deeper) wherever it can
--     reach a lone pin, which is then drawn large with a line to the panel;
--     next to packed pins, at E, and where there is no room for a step, it
--     meets the edge and pins are drawn small. A step costs one empty cell.
--   * the sides with the most pins use edge rows 3-6, the others rows 7-10
--     (they differ in the Printed style), and all of them on a square block

local subMeta = {__call = function(t) return table.unpack(t) end}

-- Glyph metrics of tilefont.png, measured from the sheet: ink width, top and
-- bottom ink rows of each 7x7 glyph (ASCII 32-126, then the tofu box). If the
-- font changes, these need measuring again.
SUB_FONT = {
  w = {0,1,3,5,5,7,5,1,3,3,3,3,2,3,1,5,3,3,3,3,3,3,3,3,3,3,1,2,3,3,3,3,7,4,4,4,4,4,4,4,4,3,4,4,4,5,5,4,4,4,4,4,5,4,5,5,5,5,5,3,5,3,3,5,2,3,3,3,3,3,3,3,3,1,2,3,1,5,3,3,3,3,3,3,3,3,3,5,3,3,3,3,1,3,5,5},
  t = {0,0,0,1,0,0,0,0,0,0,2,2,4,3,5,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,6,0,2,0,2,0,2,0,2,0,1,2,0,0,2,2,2,2,2,2,2,0,2,2,2,2,2,2,0,0,0,2,2},
  b = {0,5,1,5,6,6,5,1,6,6,4,4,5,3,5,5,5,5,5,5,5,5,5,5,5,5,4,5,5,3,5,5,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,6,5,5,5,5,5,5,5,5,5,6,5,6,1,6,1,5,5,5,5,5,5,6,5,5,6,5,5,5,5,5,6,6,5,5,5,5,5,5,5,6,5,6,6,6,4,5}
}

SUB_WRAP_PX = 64

local function glyphIndex(ch)
  local k = ch:byte()
  if k >= 32 and k <= 126 then return k - 31 end
  return 96
end

local function glyphWidth(ch)
  if ch == " " then return 2 end
  local w = SUB_FONT.w[glyphIndex(ch)]
  return (w and w > 0) and w or 3
end

-- A line's width in pixels (one pixel between letters).
function subTextWidth(line)
  local w = 0
  for ch in line:gmatch(".") do w = w + glyphWidth(ch) + 1 end
  return math.max(0, w - 1)
end

-- A name as the lines it is drawn on: one, or two split at the space that
-- best evens them out once it is longer than SUB_WRAP_PX.
function subLabelLines(label)
  label = tostring(label or "")
  if subTextWidth(label) <= SUB_WRAP_PX or not label:find(" ") then return {label} end
  local best, bestW
  for i = 1, #label do
    if label:sub(i, i) == " " then
      local a, b = label:sub(1, i - 1), label:sub(i + 1)
      local w = math.max(subTextWidth(a), subTextWidth(b))
      if a ~= "" and b ~= "" and (not bestW or w < bestW) then best, bestW = {a, b}, w end
    end
  end
  return best or {label}
end

-- The name's ink box: its size, and each glyph's 7x7 cell (glyph number,
-- x, y from the box's top-left). Lines are centred on each other, one or
-- two pixels apart, the gap chosen so the box's height has the same parity
-- as shortPx (the body's short side), so it centres on whole pixels.
function subLabelBlock(lines, shortPx)
  local function build(pitch)
    local widths, bw = {}, 0
    for n, line in ipairs(lines) do
      widths[n] = subTextWidth(line)
      bw = math.max(bw, widths[n])
    end
    local top, bottom = nil, nil
    for n, line in ipairs(lines) do
      for ch in line:gmatch("[^ ]") do
        local i = glyphIndex(ch)
        if (SUB_FONT.w[i] or 0) > 0 then
          local t, b = (n - 1) * pitch + SUB_FONT.t[i], (n - 1) * pitch + SUB_FONT.b[i]
          top = math.min(top or t, t)
          bottom = math.max(bottom or b, b)
        end
      end
    end
    if not top then return {w = 0, h = 0, glyphs = {}} end
    local glyphs = {}
    for n, line in ipairs(lines) do
      local x = math.floor((bw - widths[n]) / 2)
      for ch in line:gmatch(".") do
        if ch ~= " " then
          glyphs[#glyphs + 1] = {i = glyphIndex(ch), x = x, y = (n - 1) * pitch - top}
        end
        x = x + glyphWidth(ch) + 1
      end
    end
    return {w = bw, h = bottom - top + 1, glyphs = glyphs}
  end
  local block = build(7)
  if #lines > 1 and shortPx and block.h % 2 ~= shortPx % 2 then block = build(8) end
  return block
end

local SIDES = {"t", "r", "b", "l"}

-- The edge cell at position p (1..L, from the top or the left) of a side,
-- and the cell just inside it. Grid cells count from the top-left, 0-based.
local function edgeCell(side, p, W, H)
  if side == "t" then return p, 0 elseif side == "b" then return p, H - 1
  elseif side == "l" then return 0, p else return W - 1, p end
end
local function bandCell(side, p, W, H)
  if side == "t" then return p, 1 elseif side == "b" then return p, H - 2
  elseif side == "l" then return 1, p else return W - 2, p end
end
local function sideLength(side, W, H)
  return (side == "t" or side == "b") and W - 2 or H - 2
end

-- The four corners: the two sides that meet there, and the end of each.
local CORNERS = {
  {"t", "first", "l", "first"}, {"t", "last", "r", "first"},
  {"b", "last", "r", "last"}, {"b", "first", "l", "last"}
}

-- Where the panel stands back from each side (deep[side][p]), working out
-- the steps it needs (see above). at[side][p] is the pin there. small (if
-- given) names sides whose pins are all drawn small, so the panel stays
-- flush along them.
local function panelDepths(at, W, H, small)
  small = small or {}
  local deep, L = {}, {}
  for _, side in ipairs(SIDES) do
    L[side], deep[side] = sideLength(side, W, H), {}
    for p = 1, L[side] do
      local node = at[side][p]
      local packed = node and (at[side][p - 1] or at[side][p + 1])
      deep[side][p] = not (node and (node.kind == "e" or packed or small[side]))
    end
  end
  local function endOf(side, which) return which == "first" and 1 or L[side] end
  local changed = true
  while changed do
    changed = false
    local function clear(side, p)
      if deep[side][p] then deep[side][p], changed = false, true end
    end
    for _, side in ipairs(SIDES) do
      local d, a = deep[side], 1
      while a <= L[side] do
        if d[a] then
          local b = a
          while b < L[side] and d[b + 1] do b = b + 1 end
          local openA, openB = a > 1, b < L[side]   -- ends that need a step
          if a == b and (openA or openB) then
            clear(side, a)
          else
            -- a step cell holds no pin
            if openA and at[side][a] then clear(side, a) end
            if openB and at[side][b] then clear(side, b) end
            -- a stretch with no large pin to reach stays flush
            local hosts = false
            for p = a, b do
              local node = at[side][p]
              if node and node.kind ~= "e" and not small[side] and (p ~= a or not openA) and (p ~= b or not openB) then hosts = true end
            end
            if not hosts then for p = a, b do clear(side, p) end end
          end
          a = b + 1
        else
          a = a + 1
        end
      end
    end
    for _, c in ipairs(CORNERS) do
      local s, ps, o, po = c[1], endOf(c[1], c[2]), c[3], endOf(c[3], c[4])
      local ds, do_ = deep[s][ps], deep[o][po]
      -- a flush end beside a deep one is a step: no pin there
      if ds and not do_ and at[o][po] then clear(s, ps)
      elseif do_ and not ds and at[s][ps] then clear(o, po)
      elseif ds and do_ and (at[s][ps] or at[o][po]) then
        -- both deep meet in a corner tile, which has no room for a line
        if at[s][ps] and not at[o][po] then clear(o, po) else clear(s, ps) end
      end
    end
  end
  return deep
end

-- How a side's nodes sit along it: spaced a cell apart, spaced with the
-- middle gap one wider (so an even count can centre: 1 3 6 8), packed, or
-- packed in two halves with one empty cell between (so an even count can
-- centre: six, a gap, six), at some offset. E keeps one empty cell from the pins before it when eGap
-- is set. Picks the best arrangement for the side: centred first, then
-- spaced, then nearest the middle. Returns at (p -> node), centred, how far
-- off centre.
local function arrangeSide(nodes, L, eGap)
  if #nodes == 0 then return {}, true, 0 end
  local best
  local k = #nodes
  for _, mode in ipairs({"spaced", "wide", "packed", "halves"}) do
    local spaced = mode == "spaced" or mode == "wide"
    local offs, o = {0}, 0
    for i = 2, k do
      local step = spaced and 2 or 1
      if i == k / 2 + 1 then
        if mode == "wide" then step = 3 elseif mode == "halves" then step = 2 end
      end
      if nodes[i].kind == "e" then step = eGap and 2 or 1 end
      o = o + step
      offs[i] = o
    end
    if (mode == "wide" or mode == "halves") and (k % 2 == 1 or k < 2) then o = L end   -- odd counts centre without it
    local span = o + 1
    for start = 1, L - span + 1 do
      local off = math.abs((start - 1) - (L - (start + span - 1)))
      local c = {spaced = spaced, start = start, off = off, offs = offs}
      if not best then best = c else
        local a = {c.off == 0 and 0 or 1, c.spaced and 0 or 1, c.off}
        local b = {best.off == 0 and 0 or 1, best.spaced and 0 or 1, best.off}
        if a[1] < b[1] or (a[1] == b[1] and (a[2] < b[2] or (a[2] == b[2] and a[3] < b[3]))) then best = c end
      end
    end
  end
  if not best then return nil end
  local at = {}
  for i, node in ipairs(nodes) do at[best.start + best.offs[i]] = node end
  return at, best.off == 0, best.off
end

-- One layout: an interior of pw x ph cells and the nodes for each side.
-- Returns the shape, whether every side with pins is centred (E alone on a
-- side may sit off centre), how far off centre they are in all, and how
-- many regular pins are drawn small.
local function buildLayout(ins, outs, pw, ph, sidesPlan, eGap)
  local W, H = pw + 2, ph + 2
  local at, centred, off = {}, true, 0
  for _, side in ipairs(SIDES) do
    local nodes = sidesPlan[side]
    local a, c, o = arrangeSide(nodes, sideLength(side, W, H), eGap)
    if not a then return nil end
    -- symmetry counts for the sides with pins; E alone is only a tie-break
    local eAlone = #nodes == 1 and nodes[1].kind == "e"
    at[side], off = a, off + o
    if not eAlone then centred = centred and c end
  end
  local deep = panelDepths(at, W, H)
  local count, small = {}, 0
  for _, side in ipairs(SIDES) do
    count[side] = 0
    for p, node in pairs(at[side]) do
      count[side] = count[side] + 1
      if node.kind ~= "e" and not deep[side][p] then small = small + 1 end
    end
  end
  local lr, tb = count.l + count.r, count.t + count.b
  local base = {}
  base.l = (W == H or lr >= tb) and 3 or 7
  base.t = (W == H or tb >= lr) and 3 or 7
  base.r, base.b = base.l, base.t
  local sides = {}
  for _, side in ipairs(SIDES) do
    local pins = {}
    for p, node in pairs(at[side]) do pins[#pins + 1] = {p = p, kind = node.kind, num = node.num} end
    table.sort(pins, function(a, b) return a.p < b.p end)
    sides[side] = {pins = pins, deep = deep[side], base = base[side]}
  end
  return {v = 2, w = W, h = H, ins = ins, outs = outs, sides = sides}, centred, off, small
end

-- Lexical comparison of two score lists (smaller is better).
local function better(a, b)
  for i = 1, #a do
    if a[i] ~= b[i] then return a[i] < b[i] end
  end
  return false
end

-- The room between the name and the panel's edge on each side (left,
-- right, top, bottom, in pixels) with the name moved (dx, dy) from the
-- body's centre; nil if it runs off the panel.
NAME_MARGIN = 2
local function nameGaps(shape, block, dx, dy, flat)
  local Wpx, Hpx = shape.w * 5, shape.h * 5
  local sides = shape.sides
  local function deepAt(side, p)
    return not flat and sides[side].deep[p] == true
  end
  local x0, y0 = math.floor((Wpx - block.w) / 2) + dx, math.floor((Hpx - block.h) / 2) + dy
  local x1, y1 = x0 + block.w - 1, y0 + block.h - 1
  local gx0, gx1, gy0, gy1 = math.floor(x0 / 5), math.floor(x1 / 5), math.floor(y0 / 5), math.floor(y1 / 5)
  if gx0 < 1 or gx1 > shape.w - 2 or gy0 < 1 or gy1 > shape.h - 2 then return nil end
  local top, bottom, left, right
  local deep = {l = false, r = false, t = false, b = false}
  for gx = gx0, gx1 do
    local t = y0 - (deepAt("t", gx) and 8 or 5)
    local b = (Hpx - 1 - (deepAt("b", gx) and 8 or 5)) - y1
    top, bottom = math.min(top or t, t), math.min(bottom or b, b)
    deep.t, deep.b = deep.t or deepAt("t", gx), deep.b or deepAt("b", gx)
  end
  for gy = gy0, gy1 do
    local l = x0 - (deepAt("l", gy) and 8 or 5)
    local r = (Wpx - 1 - (deepAt("r", gy) and 8 or 5)) - x1
    left, right = math.min(left or l, l), math.min(right or r, r)
    deep.l, deep.r = deep.l or deepAt("l", gy), deep.r or deepAt("r", gy)
  end
  return left, right, top, bottom, deep
end

-- Whether the name fits with (dx, dy): as nameGaps, but stopping at the
-- first side that is too tight (the search asks this thousands of times).
local function nameFitsAt(shape, block, dx, dy, flat)
  local Wpx, Hpx = shape.w * 5, shape.h * 5
  local x0, y0 = math.floor((Wpx - block.w) / 2) + dx, math.floor((Hpx - block.h) / 2) + dy
  local x1, y1 = x0 + block.w - 1, y0 + block.h - 1
  local gx0, gx1, gy0, gy1 = math.floor(x0 / 5), math.floor(x1 / 5), math.floor(y0 / 5), math.floor(y1 / 5)
  if gx0 < 1 or gx1 > shape.w - 2 or gy0 < 1 or gy1 > shape.h - 2 then return false end
  local sides, m = shape.sides, NAME_MARGIN
  local dt, db, dl, dr = sides.t.deep, sides.b.deep, sides.l.deep, sides.r.deep
  for gx = gx0, gx1 do
    if y0 - ((not flat and dt[gx]) and 8 or 5) < m then return false end
    if (Hpx - 1 - ((not flat and db[gx]) and 8 or 5)) - y1 < m then return false end
  end
  for gy = gy0, gy1 do
    if x0 - ((not flat and dl[gy]) and 8 or 5) < m then return false end
    if (Wpx - 1 - ((not flat and dr[gy]) and 8 or 5)) - x1 < m then return false end
  end
  return true
end

-- Where the name goes, moved as little from the body's centre as it can be
-- and still have NAME_MARGIN pixels of room all round: on the panel, or
-- (flat) on a body with no panel, as in the Printed style. Returns its
-- offset, or nil if it fits nowhere.
local function placeName(shape, block, flat, reach)
  for r = 0, reach or 6 do
    for dy = -r, r do
      for dx = -r, r do
        if math.max(math.abs(dx), math.abs(dy)) == r and nameFitsAt(shape, block, dx, dy, flat) then return dx, dy end
      end
    end
  end
end

-- Where the name goes on a panel: as near the panel's own middle as whole
-- pixels allow (the panel stands back for large pins, so its middle can be
-- off the body's). When the middle falls between pixels, the spare pixel
-- goes on the side where the panel stands back; with neither (or both)
-- standing back, the smaller move wins. Taught by Katherine's corrections
-- (Full Adder one left, Adder 4 one up, Priority Encoder and Majority two up).
local function centreName(shape, block)
  local best, bestKey
  for dy = -4, 4 do
    for dx = -4, 4 do
      local l, r, t, b, deep = nameGaps(shape, block, dx, dy)
      if l and math.min(l, r, t, b) >= NAME_MARGIN then
        local function spare(a, c, da, dc)   -- 0 when a spare pixel sits on a deep side
          if a == c or da == dc then return 0 end
          return ((a > c) == da) and 0 or 1
        end
        local key = {math.abs(l - r) + math.abs(t - b), spare(l, r, deep.l, deep.r) + spare(t, b, deep.t, deep.b),
          math.abs(dx) + math.abs(dy), math.abs(dx)}
        if not bestKey or better(key, bestKey) then best, bestKey = {dx, dy}, key end
      end
    end
  end
  if best then return best[1], best[2] end
end

-- The ways to share the pins between the sides (rule 4): class 1 the short
-- ends, 2 the long sides, 3 both (inputs left then top, outputs right then
-- bottom). Each with where E can go, best first (Katherine's order): alone
-- on a side of its own; after the inputs with a cell between; after the
-- inputs, packed; after the outputs.
-- Where E would rather be: on the axis the pins leave free, preferring the
-- left and bottom sides (Katherine's preference): bottom for pins on the
-- ends, left for pins along the long sides.
local E_SIDE_ORDER = {{b = 1, t = 2, l = 3, r = 4}, {l = 1, r = 2, b = 3, t = 4}, {l = 1, b = 2, t = 3, r = 4}}
local function sidePlans(ins, outs, pw, ph, both)
  local function list(kind, a, b)
    local l = {}
    for k = a, b do l[#l + 1] = {kind = kind, num = k} end
    return l
  end
  local shares = {}
  if not both then
    if ins <= ph and outs <= ph then shares[#shares + 1] = {class = 1, l = {1, ins}, r = {1, outs}} end
    if ins <= pw and outs <= pw then shares[#shares + 1] = {class = 2, t = {1, ins}, b = {1, outs}} end
  else
    -- each kind fills one of its sides first: the end, or the long side
    local function splits(n)
      local list, seen = {}, {}
      for _, a in ipairs({math.min(n, ph), math.max(0, n - pw)}) do
        if not seen[a] then seen[a], list[#list + 1] = true, a end
      end
      return list
    end
    for _, a in ipairs(splits(ins)) do
      for _, b in ipairs(splits(outs)) do
        if ins - a <= pw and outs - b <= pw and not (a == ins and b == outs) and not (a == 0 and b == 0) then
          shares[#shares + 1] = {class = 3, l = {1, a}, t = {a + 1, ins}, r = {1, b}, b = {b + 1, outs}}
        end
      end
    end
  end
  local plans = {}
  for _, share in ipairs(shares) do
    local function sides(eSide)
      local s = {}
      for _, side in ipairs(SIDES) do
        local range = share[side]
        local kind = (side == "l" or side == "t") and "in" or "out"
        if share.class == 1 then kind = side == "l" and "in" or "out" end
        if share.class == 2 then kind = side == "t" and "in" or "out" end
        s[side] = range and list(kind, range[1], range[2]) or {}
      end
      table.insert(s[eSide], {kind = "e", num = ins + 1})
      return s
    end
    local function has(side, kind)
      local r = share[side]
      if not (r and r[2] >= r[1]) then return false end
      if share.class == 1 then return (side == "l" and "in" or "out") == kind end
      if share.class == 2 then return (side == "t" and "in" or "out") == kind end
      return ((side == "l" or side == "t") and "in" or "out") == kind
    end
    for _, side in ipairs(SIDES) do
      local r = share[side]
      if not (r and r[2] >= r[1]) then
        plans[#plans + 1] = {class = share.class, ePref = 0, sides = sides(side), eGap = true, eSide = E_SIDE_ORDER[share.class][side]}
      end
      if has(side, "in") then
        plans[#plans + 1] = {class = share.class, ePref = 1, sides = sides(side), eGap = true, eSide = E_SIDE_ORDER[share.class][side]}
        plans[#plans + 1] = {class = share.class, ePref = 2, sides = sides(side), eGap = false, eSide = E_SIDE_ORDER[share.class][side]}
      end
      if has(side, "out") then
        plans[#plans + 1] = {class = share.class, ePref = 3, sides = sides(side), eGap = true, eSide = E_SIDE_ORDER[share.class][side]}
        plans[#plans + 1] = {class = share.class, ePref = 4, sides = sides(side), eGap = false, eSide = E_SIDE_ORDER[share.class][side]}
      end
    end
  end
  return plans
end

-- The ways to draw a name: one line, or two split at the best space. A
-- name longer than SUB_WRAP_PX always takes two; never more than two.
local function nameLines(label)
  label = tostring(label or "")
  local split = subLabelLines(label)
  if #split == 1 then
    -- short enough for one line: offer two as well, if it has a space
    local best, bestW
    for i = 1, #label do
      if label:sub(i, i) == " " then
        local a, b = label:sub(1, i - 1), label:sub(i + 1)
        local w = math.max(subTextWidth(a), subTextWidth(b))
        if a ~= "" and b ~= "" and (not bestW or w < bestW) then best, bestW = {a, b}, w end
      end
    end
    return best and {split, best} or {split}
  end
  return {split}
end

-- The shape of a sub-circuit block with this name. Layouts around the size
-- the name and pins need are tried (within a row or column of it, or one
-- more for a last lone pin) and the best kept. Reshapes beyond that (two
-- rows or columns off, or the name wrapped when it would fit on one line)
-- are kept only if they are smaller than every one of those. Katherine's
-- order:
--   1. inputs and outputs each on one side (one axis) before both axes;
--   2. E's place (alone, after the inputs a cell apart, packed, outputs);
--   3. every side centred (then the smaller area first);
--   4. the fewest small pins;
--   5. the smallest area (width x height);
-- where 3 and 4 only count for layouts at most one row or column bigger
-- than the smallest (a bigger one has to win on area alone);
-- then one line of name before two, pins nearest their middles, and the
-- name moved least. If nothing fits, the body grows longer.
local shapeCache = {}
function subShape(sub, label)
  local ins, outs = #sub.inputs, #sub.outputs
  -- a name and pin count laid out before this session gives the same shape
  local cacheKey = ins..":"..outs..":"..tostring(label or "")
  if shapeCache[cacheKey] then return shapeCache[cacheKey] end
  local shape = findShape(ins, outs, label)
  shapeCache[cacheKey] = shape
  return shape
end

function findShape(ins, outs, label)
  for grow = 0, 40 do
    local found = {}
    for _, both in ipairs({false, true}) do
      for variant, lines in ipairs(nameLines(label)) do
        local block = subLabelBlock(lines)
        local fittedBlocks = {}   -- the name's ink box, by the parity of the body's height
        local pw0 = math.max(1, math.ceil((block.w + 2 * NAME_MARGIN) / 5))
        local ph0 = math.max(1, math.ceil((block.h + 2 * NAME_MARGIN) / 5))
        local most, extra = math.max(ins, outs), both and 0 or 1
        for ph = math.max(1, ph0 - 1), ph0 + 2 + extra do
          for pw = math.max(ph, pw0 - 2 + grow), pw0 + 2 + grow + extra do
            -- the extra row or column is only for a last lone pin (rule 5)
            local lone = (ph == ph0 + 3 and most ~= ph) or (pw == pw0 + 3 + grow and most ~= pw)
            -- a reshape: beyond a row or column of the natural size (a lone
            -- pin's extra one aside), or the name wrapped when it need not be
            local far = variant > 1 or ph > ph0 + 1 + (ph == ph0 + 2 + extra and most == ph and extra or 0)
              or pw < pw0 - 1 + grow or pw > pw0 + 1 + grow + (pw == pw0 + 2 + grow and most == pw and extra or 0)
            if ph == ph0 + 2 and extra == 1 and most == ph then far = variant > 1 end
            if pw == pw0 + 2 + grow and extra == 1 and most == pw then far = variant > 1 end
            -- the name has to fit the interior even where the panel is flush
            local roomy = pw * 5 >= block.w + 2 * NAME_MARGIN and ph * 5 >= block.h + 2 * NAME_MARGIN
            if not lone and roomy then
              for _, plan in ipairs(sidePlans(ins, outs, pw, ph, both)) do
                local shape, centred, off, small = buildLayout(ins, outs, pw, ph, plan.sides, plan.eGap)
                if shape then
                  local parity = shape.h % 2
                  local fitted = fittedBlocks[parity]
                  if not fitted then fitted = subLabelBlock(lines, shape.h * 5); fittedBlocks[parity] = fitted end
                  local tx, ty = placeName(shape, fitted, false, 2)
                  if tx then
                    shape.lines = lines
                    found[#found + 1] = {shape = shape, both = both and 1 or 0, ePref = plan.ePref,
                      centred = centred, small = small, area = shape.w * shape.h, lines = #lines,
                      off = off, eSide = plan.eSide, far = far, fitted = fitted}
                  end
                end
              end
            end
          end
        end
      end
    end
    if #found > 0 then
      -- a reshape is only kept if it is smaller than every ordinary layout
      local nearest
      for _, c in ipairs(found) do
        if not c.far and (not nearest or c.area < nearest) then nearest = c.area end
      end
      if nearest then
        local kept = {}
        for _, c in ipairs(found) do
          if not c.far or c.area < nearest then kept[#kept + 1] = c end
        end
        found = kept
      end
      -- rules 1 and 2 first; then how big the smallest such layout is
      local top
      for _, c in ipairs(found) do
        if not top or c.both < top.both or (c.both == top.both and c.ePref < top.ePref) then top = c end
      end
      local smallest
      for _, c in ipairs(found) do
        if c.both == top.both and c.ePref == top.ePref and (not smallest or c.area < smallest.area) then smallest = c end
      end
      local allow = smallest.area + math.max(smallest.shape.w, smallest.shape.h)
      local best, bestKey
      for _, c in ipairs(found) do
        local near = c.area <= allow
        local sym = c.centred and near
        local key = {c.both, c.ePref, near and 0 or 1, sym and 0 or 1, sym and c.area or 0, c.small, c.area, c.lines,
          c.eSide, c.off}
        if not best or better(key, bestKey) then best, bestKey = c, key end
      end
      best.shape.tx, best.shape.ty = centreName(best.shape, best.fitted)
      best.shape.ptx, best.shape.pty = placeName(best.shape, best.fitted, true)
      return best.shape
    end
  end
end

-- The block's art at rotation 0 in one icon style, as tilecircuit.png cells:
-- grid[gy][gx] = {row, column}, rows counted across the whole sheet.
local COL = {t = 1, r = 2, b = 3, l = 4}
local STEP_START = {t = 7, r = 6, b = 3, l = 4}   -- flush before, deep after
local STEP_END = {t = 1, r = 2, b = 5, l = 8}     -- deep before, flush after
local END_STEP = {t = {7, 1}, r = {6, 2}, b = {3, 5}, l = {4, 8}}  -- flush end beside a deep side
local PERP = {t = {"l", "first", "r", "first"}, b = {"l", "last", "r", "last"},
              l = {"t", "first", "b", "first"}, r = {"t", "last", "b", "last"}}

function subGrid(shape, style)
  local W, H, so = shape.w, shape.h, (style or 0) * 21
  local g = {}
  for y = 0, H - 1 do
    g[y] = {}
    for x = 0, W - 1 do g[y][x] = {1 + so, 9} end
  end
  local function deepAt(side, p)
    local d = shape.sides[side].deep
    return d[p] == true
  end
  local function endP(side, which) return which == "first" and 1 or sideLength(side, W, H) end
  for _, side in ipairs(SIDES) do
    local s, Ls = shape.sides[side], sideLength(side, W, H)
    local at = {}
    for _, pin in ipairs(s.pins) do at[pin.p] = pin end
    for p = 1, Ls do
      local ex, ey = edgeCell(side, p, W, H)
      local bx, by = bandCell(side, p, W, H)
      local node, d = at[p], deepAt(side, p)
      local startStep = d and p > 1 and not deepAt(side, p - 1)
      local endStep = d and p < Ls and not deepAt(side, p + 1)
      local edge
      if node then
        if node.kind == "e" then edge = {20, COL[side]}
        elseif d then edge = {node.kind == "in" and 17 or 16, COL[side]}
        else edge = {node.kind == "in" and 19 or 18, COL[side]} end
      elseif d then
        if startStep then edge = {s.base, STEP_START[side]}
        elseif endStep then edge = {s.base, STEP_END[side]}
        else edge = {s.base + 1, COL[side]} end
      else
        local pp = PERP[side]
        if p == 1 and deepAt(pp[1], endP(pp[1], pp[2])) then edge = {s.base + 3, END_STEP[side][1]}
        elseif p == Ls and deepAt(pp[3], endP(pp[3], pp[4])) then edge = {s.base + 3, END_STEP[side][2]}
        else edge = {s.base + 2, COL[side]} end
      end
      g[ey][ex] = {edge[1] + so, edge[2]}
      if d then
        local band
        if startStep then band = {13, STEP_START[side]}
        elseif endStep then band = {13, STEP_END[side]}
        elseif node and node.kind ~= "e" then band = {15, COL[side]}
        else band = {12, COL[side]} end
        g[by][bx] = {band[1] + so, band[2]}
      end
    end
  end
  -- corners, and the corner cells inside them where two deep sides meet
  for n, c in ipairs(CORNERS) do
    local ds = deepAt(c[1], endP(c[1], c[2]))
    local do_ = deepAt(c[3], endP(c[3], c[4]))
    local cx, cy = (n == 1 or n == 4) and 0 or W - 1, (n <= 2) and 0 or H - 1
    g[cy][cx] = {(ds or do_) and 1 + so or 2 + so, n}
    if ds and do_ then
      g[cy == 0 and 1 or H - 2][cx == 0 and 1 or W - 2] = {11 + so, n}
    end
  end
  return g
end

-- A grid turned a quarter clockwise (as the block's rotation turns it).
local function turnColumn(c)
  if c <= 4 then return c % 4 + 1 elseif c <= 8 then return 5 + (c - 5 + 3) % 4 end
  return c
end
function subTurnGrid(g, H, W)
  local o = {}
  for x = 0, W - 1 do o[x] = {} end
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local t = g[y][x]
      o[x][H - 1 - y] = {t[1], turnColumn(t[2])}
    end
  end
  return o
end

-- A grid flipped top to bottom (as a mirrored block is, after turning).
-- Columns 1-4 of the tile sheet and 5-8 are each other's flips.
function subFlipGrid(g, H, W)
  local o = {}
  for y = 0, H - 1 do
    o[H - 1 - y] = {}
    for x = 0, W - 1 do
      local t = g[y][x]
      local c = t[2] <= 8 and (t[2] + 3) % 8 + 1 or t[2]
      o[H - 1 - y][x] = {t[1], c}
    end
  end
  return o
end

-- A short code for a layout, so blocks laid out alike share a type.
local function layoutCode(shape)
  local parts = {shape.w, "x", shape.h, table.concat(shape.lines or {}, "/"),
    shape.tx or 0, shape.ty or 0, shape.ptx or 0, shape.pty or 0}
  for _, side in ipairs(SIDES) do
    local s = shape.sides[side]
    parts[#parts + 1] = side .. s.base
    for _, pin in ipairs(s.pins) do parts[#parts + 1] = pin.p .. pin.kind:sub(1, 1) .. pin.num end
    for p, d in ipairs(s.deep) do if d then parts[#parts + 1] = "d" .. p end end
  end
  local text, h = table.concat(parts, ","), 5381
  for i = 1, #text do h = (h * 33 + text:byte(i)) % 4294967296 end
  return string.format("%08x", h)
end

function subTypeName(shape)
  return string.format("sub2_%d_%d_%dx%d_%s", shape.ins, shape.outs, shape.w, shape.h, layoutCode(shape))
end

-- Makes sure the component type for a shape exists; returns its name.
function registerSubCircuitType(shape)
  local name = subTypeName(shape)
  if component[name] then return name end
  local W, H = shape.w, shape.h
  local ox, oy = math.floor((W - 1) / 2), math.floor((H - 1) / 2)
  local x0, y0, w, h = -ox, oy - (H - 1), W - 1, H - 1
  local def = {
    data = {inputLevel = {}, outputLevel = {}},
    inputPosition = {}, outputPosition = {}, inputName = {}, outputName = {},
    area = {x0, y0, w, h}, anchor = {x0 * 5, y0 * 5},
    -- rotation: pins turn with the block and are shifted back into its
    -- swapped rectangle (see setComponentPins in pins.lua)
    ori = {{0, 2 * x0 + w}, {2 * x0 + w, 2 * y0 + h}, {2 * y0 + h, 0}},
    sub = true, shape = shape,
    mirror = true   -- Shift + Page Up / Down flips it top to bottom
  }
  for _, side in ipairs(SIDES) do
    for _, pin in ipairs(shape.sides[side].pins) do
      local gx, gy = edgeCell(side, pin.p, W, H)
      local at = {x0 + gx, oy - gy}
      if pin.kind == "out" then
        def.data.outputLevel[pin.num] = false
        def.outputPosition[pin.num] = at
        def.outputName[pin.num] = tostring(pin.num)
      else
        def.data.inputLevel[pin.num] = false
        def.inputPosition[pin.num] = at
        def.inputName[pin.num] = pin.kind == "e" and "E" or tostring(pin.num)
      end
    end
  end
  for _, key in ipairs({"area", "anchor", "inputPosition", "outputPosition"}) do
    setmetatable(def[key], subMeta)
  end
  component[name] = def
  return name
end

-- Registers the types of every sub-circuit in a netlist (after loading).
function registerSubCircuitParts(netlist)
  for _, part in pairs(netlist or {}) do
    if type(part.shape) == "table" then
      -- blocks laid out before the tile-sheet art are laid out again
      if part.shape.v ~= 2 and type(part.sub) == "table" then part.shape = subShape(part.sub, part.subName) end
      local name = registerSubCircuitType(part.shape)
      part.name = name
    end
  end
end

-- SHARED LIBRARY
-- Each truth table is stored once per Macrochip (storage.subLibrary), per
-- open editor (self.subLibrary), per Circuit Datastick (savedData.subLibrary)
-- and per Sub-Circuit Datastick (sub.lib), keyed by its logic alone: two
-- tables with the same inputs, outputs and rows are one entry, whatever the
-- blocks holding them are called or how they are laid out. A table in a
-- network names its entry (lib); one just built holds its table itself (tbl)
-- until it is stored.

-- A table's library key, from its logic.
function subTableId(tbl)
  local text = tbl.k.."|"..tbl.m.."|"..tbl.rows
  local h1, h2 = 2166136261, 5381
  -- (a big table is long: inside a build, pause now and then)
  local pausing = coroutine.isyieldable and coroutine.isyieldable()
  for i = 1, #text do
    local b = text:byte(i)
    h1 = ((h1 ~ b) * 16777619) & 0xFFFFFFFF
    h2 = ((h2 * 33) + b) & 0xFFFFFFFF
    if pausing and i % 8192 == 0 then coroutine.yield() end
  end
  return string.format("%08x%08x", h1, h2)
end

-- Every library key a netlist's blocks use.
function subLibraryUses(netlist, used)
  used = used or {}
  for _, part in pairs(netlist or {}) do
    local net = type(part.sub) == "table" and part.sub.net
    if type(net) == "table" and type(net.tables) == "table" then
      for _, t in ipairs(net.tables) do if t.lib then used[t.lib] = true end end
    end
  end
  return used
end

-- Moves a network's tables into lib (each stored once).
function subStoreTables(net, lib)
  for _, t in ipairs(net.tables or {}) do
    if type(t.tbl) == "table" then
      local id = subTableId(t.tbl)
      lib[id] = lib[id] or t.tbl
      t.lib, t.tbl = id, nil
    end
  end
  return lib
end

-- The entries of lib a netlist still uses (nil when none).
function subPruneLibrary(netlist, lib)
  if type(lib) ~= "table" then return nil end
  local kept, any = {}, false
  for id in pairs(subLibraryUses(netlist)) do
    if lib[id] then kept[id], any = lib[id], true end
  end
  local removed = {}
  for id in pairs(lib) do if not kept[id] then removed[#removed + 1] = id end end
  if #removed > 0 then
    table.sort(removed)
    subLog("sublibrary", {action = "prune", removed = removed, kept = #sortedKeys(kept)})
  end
  return any and kept or nil
end

-- A table's outputs for a list of input levels.
function subTableLookup(t, levels)
  local r = 0
  for i = 1, t.k do
    if levels[i] then r = r + (1 << (i - 1)) end
  end
  local w = t.width
  local value = tonumber(t.rows:sub(r * w + 1, r * w + w), 16) or 0
  local out = {}
  for i = 1, t.m do out[i] = (value >> (i - 1)) & 1 == 1 end
  return out
end

-- A network back to how it starts (on a cold start, and when first placed).
function subResetNet(net)
  net.levels, net.last = {}, {}
end

-- One evaluation of a network. Its input wires take the block's input
-- levels, then the tables run in order (a table whose inputs did not change
-- since it last ran is skipped: its outputs still stand). The block's
-- outputs show at once: each is high when any wire driving it is.
-- Returns the outputs, and whether anything changed inside.
local holdSets = setmetatable({}, {__mode = "k"})
local function runNetwork(net, levels, lib, stat)
  if type(net.levels) ~= "table" then subResetNet(net) end
  local L, last = net.levels, net.last
  for i, list in ipairs(net.ins) do
    for _, w in ipairs(list) do L[w] = levels[i] == true end
  end
  -- one evaluation runs the tables in order: a wire from an earlier table is
  -- read as it is now, a wire that closes a loop as it was before this
  -- evaluation (so a part never sees half of a change, the way a stored bit
  -- would latch a passing glitch)
  local before, changed = {}, false
  local hold = holdSets[net]
  if hold == nil then
    hold = {}
    for _, w in ipairs(net.hold or {}) do hold[w] = true end
    holdSets[net] = hold
  end
  local lookupsBefore = stat and stat.lookups
  if stat then stat.evals = stat.evals + 1 end
  for ti, t in ipairs(net.tables) do
    local r = 0
    for i, w in ipairs(t.ins) do
      local v = L[w]
      -- a loop wire: as it was before this evaluation
      if hold[w] and before[w] ~= nil then v = before[w] end
      if v then r = r + (1 << (i - 1)) end
    end
    if last[ti] ~= r then
      last[ti] = r
      if stat then stat.lookups, stat.ran[ti] = stat.lookups + 1, true end
      local tbl = t.tbl or (type(lib) == "table" and lib[t.lib])
      if stat and type(tbl) ~= "table" then stat.missing[ti] = t.lib or "?" end
      if type(tbl) == "table" then
        local width = tbl.width
        local value = tonumber(tbl.rows:sub(r * width + 1, r * width + width), 16) or 0
        for k, w in ipairs(t.outs) do
          local v = (value >> (k - 1)) & 1 == 1
          if (L[w] == true) ~= v then
            if before[w] == nil then before[w] = L[w] == true end
            L[w], changed = v, true
          end
        end
      end
    end
  end
  local now = {}
  for i, list in ipairs(net.outs) do
    local level = false
    for _, w in ipairs(list) do
      if L[w] then level = true break end
    end
    now[i] = level
  end
  if stat then stat.skipped = stat.skipped + #net.tables - (stat.lookups - lookupsBefore) end
  return now, changed
end

-- blocks' counts for subcircuitTraceLog (kept beside each network, never
-- saved with it)
local traceStats = setmetatable({}, {__mode = "k"})

-- A placed block's gate: its network (or, on a stick from before
-- sub-components, its single truth table).
function subCircuitGate(pos, levels, dt)
  local part = self.netlist[pos]
  if not (part and type(part.sub) == "table") then return {} end
  -- Enable (the input after the table's): wired and low turns every output
  -- off, and the network holds still until it is enabled again
  local e = #part.sub.inputs + 1
  if part.inputPins and part.inputPins[e] and not isEnabled(pos, levels, e) then
    local out = {}
    for i = 1, #part.sub.outputs do out[i] = false end
    return out
  end
  if type(part.sub.net) == "table" and part.sub.net.v == 5 then
    if not subTraceOn() then
      return runNetwork(part.sub.net, levels, self.subLibrary or part.sub.lib)
    end
    local net = part.sub.net
    local stat = traceStats[net]
    if not stat then
      stat = {evals = 0, lookups = 0, skipped = 0, ran = {}, missing = {}, shown = "", since = world.time(),
        total = {evals = 0, lookups = 0, skipped = 0}}
      traceStats[net] = stat
    end
    local started = os.clock()
    local out, changed = runNetwork(net, levels, self.subLibrary or part.sub.lib, stat)
    -- the real time spent (the clock is coarse, but its average over many
    -- evaluations is true)
    stat.time = (stat.time or 0) + (os.clock() - started)
    stat.timeEvals = (stat.timeEvals or 0) + 1
    local nIn, nOut = #part.sub.inputs, #part.sub.outputs
    local shown = subLevelText(out, nOut)
    if next(stat.missing) then
      local list = {}
      for ti, id in pairs(stat.missing) do list[#list + 1] = ti..":"..tostring(id) end
      table.sort(list)
      subTrace("submissing", {block = pos, name = part.subName, tables = list})
      stat.missing = {}
    end
    if shown ~= stat.shown then
      local ran = sortedKeys(stat.ran)
      subTrace("subpublish", {block = pos, name = part.subName, ins = subLevelText(levels, nIn),
        outs = shown, was = stat.shown, ran = ran, evals = stat.evals, lookups = stat.lookups,
        skipped = stat.skipped, operations = #net.tables})
      stat.shown, stat.ran = shown, {}
      for _, k in ipairs({"evals", "lookups", "skipped"}) do
        stat.total[k], stat[k] = stat.total[k] + stat[k], 0
      end
    end
    if world.time() - stat.since >= 5 then
      local e = stat.total.evals + stat.evals
      -- only blocks that actually worked something out (idle evaluations
      -- that skip every table are not worth a line)
      if stat.total.lookups + stat.lookups > 0 then
        subTrace("subbusy", {block = pos, name = part.subName, evals = e,
          lookups = stat.total.lookups + stat.lookups, skipped = stat.total.skipped + stat.skipped,
          seconds = math.floor((world.time() - stat.since) * 10 + 0.5) / 10,
          avgUs = stat.timeEvals and stat.timeEvals > 0
            and math.floor(stat.time / stat.timeEvals * 1e7 + 0.5) / 10 or nil})
      end
      stat.since, stat.total = world.time(), {evals = 0, lookups = 0, skipped = 0}
    end
    return out, changed
  end
  return subCircuitLookup(part.sub, levels)
end

-- Builds a sub-circuit within the server's storage budget: at the table
-- size set, then smaller, until it fits. Returns the stick's sub-circuit
-- data (its tables in sub.lib, its storage and budget noted), or nil and
-- the reason. Runs as a coroutine body, like buildSubCircuit.
function subBuildWithinBudget(plan, netlist, pins, rowsPerStep)
  local budget = (plan.budget or 64) * 1024
  local need, first = nil, true
  -- each retry caps tables below the widest one the last try made (a lower
  -- cap that every table already meets would build the same stick again)
  local bits = plan.bits or 12
  -- the first try fills most of the bar; each retry fills most of what is left
  local tries = 0
  self.subProgressSpan = {0, 0.9}
  while bits >= 4 do
    if not first then
      tries = tries + 1
      local at = self.subProgress and self.subProgress.fraction or 0.9
      self.subProgressSpan = {at, at + (1 - at) * 0.9}
      subProgressSet("Too big for "..(plan.budget or 64).." KB: try "..(tries + 1)..", smaller tables ("..bits.." inputs)", 0)
      coroutine.yield()
    end
    local sub, why, report = buildSubCircuit(plan, netlist, pins, rowsPerStep, bits)
    if not sub then
      subLog("subbuild", {result = "refused", reason = why, bits = bits})
      return nil, why
    end
    if first then
      -- what went in, and how each part became logic (once: the parts are
      -- the same at every table size)
      subLog("subparts", {inputs = #plan.inputs, outputs = #plan.outputs, parts = report.parts})
      first = false
    end
    -- table sizes, alike ones counted together
    local sizes, order = {}, {}
    for _, t in ipairs(sub.net.tables) do
      local key = t.tbl.k.." in, "..t.tbl.m.." out, "..#t.tbl.rows.." B"
      if not sizes[key] then sizes[key] = 0; order[#order + 1] = key end
      sizes[key] = sizes[key] + 1
    end
    for i, key in ipairs(order) do order[i] = sizes[key].." of "..key end
    sizes = order
    subProgressSet("Checking storage", 1)
    sub.lib = subStoreTables(sub.net, {})
    local bytes = subStorageBytes(sub)
    local fits = bytes <= budget
    subLog("subbuild", {bits = bits, tables = #sub.net.tables, stored = #sortedKeys(sub.lib),
      sizes = sizes, loopWires = report.loopWires, splits = report.splits,
      operations = report.operations, merges = report.merges,
      mergedInputs = report.mergedInputs, constants = report.constants, unused = report.unused,
      repeats = report.repeats, folded = report.folded, passes = report.passes,
      storageKB = math.floor(bytes / 102.4 + 0.5) / 10, budgetKB = plan.budget or 64,
      result = fits and "fits" or "over budget, trying smaller tables"})
    if fits then
      self.subProgressSpan = nil
      subProgressSet("Done", 1)
      sub.storage, sub.budget = bytes, plan.budget or 64
      -- each stored table, and how many of the network's tables use it
      local uses = {}
      for _, t in ipairs(sub.net.tables) do uses[t.lib] = (uses[t.lib] or 0) + 1 end
      subLog("sublibrary", {action = "stick", tables = #sub.net.tables, stored = uses})
      return sub
    end
    need = need and math.min(need, bytes) or bytes
    local widest = 0
    for _, entry in ipairs(sub.net.tables) do
      local tbl = entry.tbl or sub.lib[entry.lib]
      if tbl then widest = math.max(widest, tbl.k) end
    end
    bits = math.min(bits, report.limitBits or bits, widest) - 1
  end
  self.subProgressSpan = nil
  local reason = string.format("Cannot eject as sub-circuit. Too complex. Requires %.1f KB while this server allows a hard limit of %s KB.",
    need / 1024, tostring(plan.budget or 64))
  subLog("subbuild", {result = "refused", reason = reason})
  return nil, reason
end

-- "12.4 KB of 64 KB", and "3", for tooltips and screens.
function subStorageText(sub)
  if type(sub) ~= "table" or not sub.storage then return "-" end
  return string.format("%.1f KB of %s KB", sub.storage / 1024, tostring(sub.budget or 64))
end
-- (a block with no tables still has one operation, as a Buffer does:
-- its own step, taking its inputs in and putting its outputs out)
function subOperationsText(sub)
  local n = type(sub) == "table" and (sub.operations or (type(sub.net) == "table" and type(sub.net.tables) == "table"
    and #sub.net.tables)) or nil
  return n and tostring(math.max(1, n)) or "-"
end


-- LAYOUT EDITING (the MCE Pilec Assembly)
-- A stored shape can be edited: resized, and its pins (E included) moved
-- to any edge cell that is not a corner. Each edit rebuilds the shape from
-- where its pins are, so the art always follows them: the panel's depths,
-- the edge rows, and the name's place are worked out again. An edit is
-- checked against the MUST and MUST NOT rules only (see the design
-- document); a refused one gives the reason, for the Pilec's info strip.
-- Pin cells: shape.sides[side].pins = {p, kind, num}, p 1..side length
-- from the top or the left (corners are never cells).

SUB_MAX_SIZE = 25

-- The pins of a shape as at[side][p] = {kind, num}: a fresh copy to edit.
function subShapeAt(shape)
  local at = {}
  for _, side in ipairs(SIDES) do
    at[side] = {}
    for _, pin in ipairs(shape.sides[side].pins) do at[side][pin.p] = {kind = pin.kind, num = pin.num} end
  end
  return at
end

-- The side length (cells a pin can use) of a side of a W x H block.
function subSideLength(side, W, H)
  return sideLength(side, W, H)
end

-- The name's ways to be drawn: the stored lines first, then the other way
-- (one line or two) if the stored way no longer fits.
local function editLines(lines)
  local label = table.concat(lines or {}, " ")
  local options, seen = {}, {}
  local function add(ls)
    local key = table.concat(ls, "\n")
    if not seen[key] then seen[key], options[#options + 1] = true, ls end
  end
  if lines and #lines > 0 then add(lines) end
  for _, ls in ipairs(nameLines(label)) do add(ls) end
  return options
end

-- Every set of sides whose pins may be drawn small, fewest first.
SMALL_SIDE_SETS = {}
for mask = 0, 15 do
  local set, n = {}, 0
  for i, side in ipairs({"t", "r", "b", "l"}) do
    if math.floor(mask / 2 ^ (i - 1)) % 2 == 1 then set[side], n = true, n + 1 end
  end
  SMALL_SIDE_SETS[#SMALL_SIDE_SETS + 1] = {set = set, n = n, mask = mask}
end
table.sort(SMALL_SIDE_SETS, function(a, b) if a.n ~= b.n then return a.n < b.n end return a.mask < b.mask end)
for i, entry in ipairs(SMALL_SIDE_SETS) do SMALL_SIDE_SETS[i] = entry.set end

-- subLayoutFrom's shape for given panel depths, or nil if the name does
-- not fit.
local function layoutWithDepths(at, W, H, lines, ins, outs, deep)
  local count2 = {}
  for _, side in ipairs(SIDES) do
    count2[side] = 0
    for _ in pairs(at[side]) do count2[side] = count2[side] + 1 end
  end
  local lr, tb = count2.l + count2.r, count2.t + count2.b
  local base = {}
  base.l = (W == H or lr >= tb) and 3 or 7
  base.t = (W == H or tb >= lr) and 3 or 7
  base.r, base.b = base.l, base.t
  local sides = {}
  for _, side in ipairs(SIDES) do
    local pins = {}
    for p, node in pairs(at[side]) do pins[#pins + 1] = {p = p, kind = node.kind, num = node.num} end
    table.sort(pins, function(a, b) return a.p < b.p end)
    sides[side] = {pins = pins, deep = deep[side], base = base[side]}
  end
  local shape = {v = 2, w = W, h = H, ins = ins, outs = outs, sides = sides}
  -- the name, on at most two lines, with its margin all round
  for _, ls in ipairs(editLines(lines)) do
    local fitted = subLabelBlock(ls, H * 5)
    if fitted.w == 0 then
      shape.lines, shape.tx, shape.ty, shape.ptx, shape.pty = ls, 0, 0, 0, 0
      return shape
    end
    local tx, ty = centreName(shape, fitted)
    if not tx then tx, ty = placeName(shape, fitted, false, 6) end
    if tx then
      shape.lines, shape.tx, shape.ty = ls, tx, ty
      shape.ptx, shape.pty = placeName(shape, fitted, true, 6)
      if not shape.ptx then shape.ptx, shape.pty = 0, 0 end
      return shape
    end
  end
end

-- A shape built from pin cells (at, as subShapeAt gives) on a W x H block,
-- or nil and the reason it breaks a rule. lines is the name as drawn
-- (shape.lines); ins and outs are the table's input and output counts.
function subLayoutFrom(at, W, H, lines, ins, outs)
  if W > SUB_MAX_SIZE or H > SUB_MAX_SIZE then
    return nil, "A block is at most "..SUB_MAX_SIZE.." tiles a side"
  end
  -- rule: wide at rotation 0 (turning it is the orientation's job)
  if H > W then return nil, "Taller than wide: turn the block instead" end
  if W < 3 or H < 3 then return nil, "Too small for the name" end
  local seen, count = {}, 0
  for _, side in ipairs(SIDES) do
    local L = sideLength(side, W, H)
    for p, node in pairs(at[side] or {}) do
      if p < 1 or p > L then return nil, "No room for that pin" end
      local key = node.kind..node.num
      if seen[key] then return nil, "A pin cannot be placed twice" end
      seen[key], count = true, count + 1
    end
  end
  if count ~= ins + outs + 1 then return nil, "Every pin needs a place" end
  -- the panel's depths and the edge rows, as the generator draws them; when
  -- the name has no room, lone pins on some sides are drawn small (the
  -- panel stays flush there), fewest sides first
  for _, small in ipairs(SMALL_SIDE_SETS) do
    local shape = layoutWithDepths(at, W, H, lines, ins, outs, panelDepths(at, W, H, small))
    if shape then return shape end
  end
  return nil, "Too small for the name"
end

-- The shape with its pins moved (at, as subShapeAt gives, edited), or nil
-- and the reason.
function subMovePins(shape, at)
  return subLayoutFrom(at, shape.w, shape.h, shape.lines, shape.ins, shape.outs)
end

-- The shape one tile wider or narrower (dw = 1 or -1) or taller or shorter
-- (dh), or nil and the reason. It grows and shrinks evenly, alternating
-- ends: growing from length L adds the new cell at the right (bottom) end
-- when L is odd and at the left (top) end when it is even, and shrinking
-- takes back the cell the last growth would have added, or the other end's
-- if a pin sits there. A pin at both ends refuses the shrink.
local function resizeAt(shape, dw, dh)
  local at = subShapeAt(shape)
  local function shift(sides, by)
    for _, side in ipairs(sides) do
      local moved = {}
      for p, node in pairs(at[side]) do moved[p + by] = node end
      at[side] = moved
    end
  end
  local function change(a, b, L, d)
    -- a, b: the two sides that change length; L: their length now
    if d > 0 then
      if L % 2 == 0 then shift({a, b}, 1) end   -- the new cell at the start
      return true
    end
    local free = function(p) return not at[a][p] and not at[b][p] end
    local endFirst = (L - 1) % 2 == 1   -- the last growth added the end cell
    local order = endFirst and {"end", "start"} or {"start", "end"}
    for _, which in ipairs(order) do
      if which == "end" and free(L) then return true end
      if which == "start" and free(1) then shift({a, b}, -1) return true end
    end
    return false
  end
  local W, H = shape.w + (dw or 0), shape.h + (dh or 0)
  if (dw or 0) ~= 0 and not change("t", "b", sideLength("t", shape.w, shape.h), dw) then
    return nil, "A pin is in the way at both ends: move it first"
  end
  if (dh or 0) ~= 0 and not change("l", "r", sideLength("l", shape.w, shape.h), dh) then
    return nil, "A pin is in the way at both ends: move it first"
  end
  return at, W, H
end

function subResize(shape, dw, dh)
  local at, W, H = resizeAt(shape, dw, dh)
  if not at then return nil, W end
  return subLayoutFrom(at, W, H, shape.lines, shape.ins, shape.outs)
end

-- Pin cells of a W x H block turned a quarter clockwise (the turned block
-- is H x W). Paired with an orientation turned back a quarter, the block
-- looks the same.
local function turnAt(at, W, H)
  local turned, W2 = {t = {}, r = {}, b = {}, l = {}}, H   -- W2: the turned block's width
  for p, node in pairs(at.t) do turned.r[p] = node end
  for p, node in pairs(at.r) do turned.b[W2 - 1 - p] = node end
  for p, node in pairs(at.b) do turned.l[p] = node end
  for p, node in pairs(at.l) do turned.t[W2 - 1 - p] = node end
  return turned
end

-- A resize as the player sees the block: dw grows or shrinks it left and
-- right, dh up and down, whatever its orientation. The stored layout stays
-- wide (rule 10): where the edit leaves it taller than wide, it is stored
-- turned a quarter, with its orientation turned back a quarter, so the
-- block looks just as the player made it (its name then runs along the new
-- long side). Returns the new shape and orientation, or nil and the reason.
function subResizeSeen(shape, orient, dw, dh)
  orient = subOrient(orient)
  local sw, sh = dw or 0, dh or 0
  if orient.rot % 2 == 1 then sw, sh = sh, sw end
  local at, W, H = resizeAt(shape, sw, sh)
  if not at then return nil, W end
  if H > W then
    at, W, H = turnAt(at, W, H), H, W
    orient = {rot = (orient.rot + 3) % 4, mirror = orient.mirror}
  end
  local resized, why = subLayoutFrom(at, W, H, shape.lines, shape.ins, shape.outs)
  if not resized then return nil, why end
  return resized, orient
end

-- ORIENTATION
-- A block's orientation: {rot = 0..3 (quarter turns clockwise), mirror =
-- flipped top to bottom after turning}, as the editor places it. Stored on
-- a Sub-Circuit Datastick beside its (always wide) shape.

function subOrient(o)
  o = type(o) == "table" and o or {}
  local rot = tonumber(o.rot) or 0
  return {rot = math.floor(rot) % 4, mirror = o.mirror == true}
end

-- The orientation turned a quarter clockwise (dir 1) or anticlockwise
-- (dir -1), as the block looks; a flip reverses which way the turn counts.
function subTurnOrient(o, dir)
  o = subOrient(o)
  local step = o.mirror and -dir or dir
  return {rot = (o.rot + step) % 4, mirror = o.mirror}
end

-- The orientation flipped top to bottom (axis "v") or left to right ("h",
-- which is a top-to-bottom flip and a half turn).
function subFlipOrient(o, axis)
  o = subOrient(o)
  return {rot = axis == "h" and (o.rot + 2) % 4 or o.rot, mirror = not o.mirror}
end

-- The orientation in words: "0 deg", "90 deg, mirrored" (short: "90 deg flip",
-- for narrow columns).
function subOrientText(o, short)
  o = subOrient(o)
  -- (the game font draws "°" as the Chucklefish logo)
  return (o.rot * 90).." deg"..(o.mirror and (short and " flip" or ", mirrored") or "")
end

-- A block's size as it looks in an orientation: "12 x 8" (turned a quarter,
-- width and height swap).
function subDimensionsText(shape, o)
  if type(shape) ~= "table" or not shape.w then return "-" end
  o = subOrient(o)
  local w, h = shape.w, shape.h
  if o.rot % 2 == 1 then w, h = h, w end
  return w.." x "..h
end
