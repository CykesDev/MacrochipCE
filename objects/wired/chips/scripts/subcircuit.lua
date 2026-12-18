-- Sub-circuits, phase 1 (see the design document).
--
-- A circuit with no internal state and no special timing can be saved as a
-- sub-circuit: a single block whose outputs come from a truth table, worked
-- out once when the Datastick is ejected, in one evaluation.
--
-- What a circuit may contain (Katherine's test: does the part add internal
-- state to the truth table, or need special timing?):
--   stateless parts     used as they are
--   Delay, Countdown    act as plain buffers (their time is dropped)
--   switches, buttons   frozen as they were when E was pressed; a frozen
--                       control still obeys its input (unwired: a constant;
--                       wired: input AND its frozen state)
--   encoders            with no input high they show all outputs low (a
--                       placed encoder holds its last output instead)
--   lights, displays    ignored
--   main inputs/outputs the block's pins, numbered by node; remote inputs
--   and remote outputs  and outputs become ordinary pins numbered after them
-- Anything else (memory, flip-flops, latches, timers, edge detectors,
-- counters, shift registers, the randomizer) or any loop disqualifies it.

SUBCIRCUIT_MAX_PINS = 12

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
local ENCODERS = {["4to2encoder"] = true, ["8to3encoder"] = true, ["16to4encoder"] = true}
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

-- Checks a circuit. Returns a plan for buildSubCircuit, or nil and the
-- reason it cannot be a sub-circuit (shown to the player).
function analyzeSubCircuit(netlist, pins, remoteInputs, remoteOutputs)
  local pinOwner = {}
  for pos, part in pairs(netlist) do
    for _, pin in ipairs(part.outputPins or {}) do pinOwner[pin] = pos end
  end

  -- what is in it
  local notes, inputs, outputs, keys = {}, {}, {}, {}
  local seenIn, seenOut = {}, {}
  local buffered, frozen, encoders = 0, 0, 0
  for pos, part in pairs(netlist) do
    local name = part.name
    if INPUTS[name] or OUTPUTS[name] then
      local key, label, remote
      if name == "maininput" or name == "mainoutput" then
        key, label = "m"..tostring(part.node), part.node
      else
        local list = INPUTS[name] and remoteInputs or remoteOutputs
        remote = remoteName(part, list, pos)
        key = "r"..tostring(remote)
      end
      keys[pos] = key
      local set, seen = INPUTS[name] and inputs or outputs, INPUTS[name] and seenIn or seenOut
      if not seen[key] then
        seen[key] = true
        set[#set + 1] = {key = key, node = label, remote = remote}
      end
    elseif BUFFERED[name] then
      buffered = buffered + 1
    elseif FROZEN[name] then
      frozen = frozen + 1
    elseif ENCODERS[name] then
      encoders = encoders + 1
    elseif component[name] and component[name].sub then
      -- a sub-circuit inside: one more table, looked up as it stands
    elseif not STATELESS[name] and not IGNORED[name] then
      return nil, "Contains a "..partTitle(name).." (memory or timing)."
    end
  end
  if #outputs == 0 then return nil, "Has no outputs." end
  if #inputs > SUBCIRCUIT_MAX_PINS then
    return nil, "Has "..#inputs.." inputs; a sub-circuit can have up to "..SUBCIRCUIT_MAX_PINS.."."
  end
  if #outputs > SUBCIRCUIT_MAX_PINS then
    return nil, "Has "..#outputs.." outputs; a sub-circuit can have up to "..SUBCIRCUIT_MAX_PINS.."."
  end

  -- pin numbers: main nodes keep their numbers, remote ones follow
  local function number(set)
    local top = 0
    for _, pin in ipairs(set) do if pin.node then top = math.max(top, pin.node) end end
    table.sort(set, function(a, b)
      if (a.node ~= nil) ~= (b.node ~= nil) then return a.node ~= nil end
      if a.node then return a.node < b.node end
      return tostring(a.remote) < tostring(b.remote)
    end)
    for _, pin in ipairs(set) do
      if not pin.node then top = top + 1; pin.label = top else pin.label = pin.node end
    end
  end
  number(inputs)
  number(outputs)

  -- wiring order, and loops: a part runs after every part that feeds it
  local order, state = {}, {}
  local function feeders(pos)
    local list = {}
    for _, pin in ipairs(netlist[pos].inputPins or {}) do
      local p = pins[pin]
      for src in pairs(p and p.OC or {}) do
        local owner = pinOwner[src]
        if owner then list[#list + 1] = owner end
      end
    end
    return list
  end
  local looped = false
  local function visit(pos)
    if state[pos] == "done" then return end
    if state[pos] == "open" then looped = true return end
    state[pos] = "open"
    for _, src in ipairs(feeders(pos)) do
      visit(src)
      if looped then return end
    end
    state[pos] = "done"
    order[#order + 1] = pos
  end
  local positions = {}
  for pos in pairs(netlist) do positions[#positions + 1] = pos end
  table.sort(positions)
  for _, pos in ipairs(positions) do
    visit(pos)
    if looped then return nil, "Contains a loop (a signal feeds back into itself)." end
  end

  if buffered > 0 then notes[#notes + 1] = "Delays and Countdown Timers act as plain buffers." end
  if frozen > 0 then notes[#notes + 1] = "Switches and buttons are frozen as they are now." end
  if encoders > 0 then notes[#notes + 1] = "Encoders show all outputs low when no input is high." end
  return {order = order, inputs = inputs, outputs = outputs, notes = notes, keys = keys}
end

-- Works out the truth table for a plan from analyzeSubCircuit. Runs as a
-- coroutine body: yields every rowsPerStep rows so a big table (up to 4,096
-- rows) is spread over several frames. Returns the table description saved
-- on the Datastick: rows is a string of hex digits, width digits per row,
-- row r (counting from 0) holding the outputs for input bits r (input pin i
-- = bit i-1; output pin i = bit i-1 of the row's value).
function buildSubCircuit(plan, netlist, pins, rowsPerStep)
  local inputs, outputs = plan.inputs, plan.outputs
  local inIndex, outIndex = {}, {}
  for i, pin in ipairs(inputs) do inIndex[pin.key] = i end
  for i, pin in ipairs(outputs) do outIndex[pin.key] = i end
  local width = math.max(1, math.ceil(#outputs / 4))
  local rowCount = 2 ^ #inputs
  local rows = {}

  for r = 0, rowCount - 1 do
    local value, result = {}, 0
    local function levelsOf(part)
      local levels = {}
      for i, pin in ipairs(part.inputPins or {}) do
        local level = false
        for src in pairs((pins[pin] and pins[pin].OC) or {}) do
          if value[src] then level = true break end
        end
        levels[i] = level
      end
      return levels
    end
    for _, pos in ipairs(plan.order) do
      local part = netlist[pos]
      local name = part.name
      local levels = levelsOf(part)
      local out
      if INPUTS[name] then
        local i = inIndex[plan.keys[pos]]
        out = {i and (math.floor(r / 2 ^ (i - 1)) % 2 == 1) or false}
      elseif OUTPUTS[name] then
        local i = outIndex[plan.keys[pos]]
        if i and levels[1] then result = result | math.floor(2 ^ (i - 1)) end
      elseif BUFFERED[name] then
        out = {levels[1]}
      elseif name == "switchbank" then
        out = {}
        for i = 1, 4 do out[i] = (part.outputLevel or {})[i] or false end
      elseif FROZEN[name] then
        local on = part.on == true or part.held == true
        local wired = part.inputPins and part.inputPins[1] and pins[part.inputPins[1]]
          and next(pins[part.inputPins[1]].connections.from)
        out = {on and (not wired or levels[1])}
      elseif ENCODERS[name] and not SUI.table.contains(levels, true) then
        out = {}
        for i = 1, #(part.outputPins or {}) do out[i] = false end
      elseif STATELESS[name] or (component[name] and component[name].sub) then
        out = gateFunction(name)(pos, levels, 0)
      end
      if out then
        for i, pin in ipairs(part.outputPins or {}) do value[pin] = out[i] == true end
      end
    end
    rows[r + 1] = string.format("%0"..width.."x", result)
    if rowsPerStep and (r + 1) % rowsPerStep == 0 then coroutine.yield((r + 1) / rowCount) end
  end

  local function labels(set)
    local list = {}
    for i, pin in ipairs(set) do list[i] = {label = pin.label, key = pin.key, remote = pin.remote} end
    return list
  end
  return {inputs = labels(inputs), outputs = labels(outputs), width = width, rows = table.concat(rows)}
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
-- Blocks with up to SUB_SMALL_MAX pins on each side use the two-ring look:
-- an outer ring carrying the pins, one empty space between pins, and an
-- inner ring with a wire to each pin. Bigger blocks use one ring with a pin
-- on every row. Either way, one row above and below the pins.
SUB_SMALL_MAX = 5

local subMeta = {__call = function(t) return table.unpack(t) end}

-- The shape for a sub-circuit whose name needs nameCells grid spaces.
function subShape(sub, nameCells)
  local ins, outs = #sub.inputs, #sub.outputs
  local m = math.max(ins, outs, 1)
  local small = m <= SUB_SMALL_MAX
  local fill = math.max(nameCells or 0, 2)
  if small then
    return {ins = ins, outs = outs, small = true, w = fill + 4, h = 2 * m + 3}
  end
  return {ins = ins, outs = outs, small = false, w = fill + 2, h = m + 2}
end

-- Rows (counting from the top, 0 = top edge) that carry pins.
function subPinRows(shape)
  local rows, m = {}, math.max(shape.ins, shape.outs, 1)
  for k = 1, m do rows[k] = shape.small and (2 * k) or k end
  return rows
end

function subTypeName(shape)
  return string.format("sub_%d_%d_%d_%d", shape.ins, shape.outs, shape.w, shape.h)
end

-- Makes sure the component type for a shape exists; returns its name.
function registerSubCircuitType(shape)
  local name = subTypeName(shape)
  if component[name] then return name end
  local W, H = shape.w, shape.h
  local ox, oy = math.floor((W - 1) / 2), math.floor((H - 1) / 2)
  local x0, y0, w, h = -ox, oy - (H - 1), W - 1, H - 1
  local rows = subPinRows(shape)
  local def = {
    data = {inputLevel = {}, outputLevel = {}},
    inputPosition = {}, outputPosition = {}, inputName = {}, outputName = {},
    area = {x0, y0, w, h}, anchor = {x0 * 5, y0 * 5},
    -- rotation: pins turn with the block and are shifted back into its
    -- swapped rectangle (see setComponentPins in pins.lua)
    ori = {{0, 2 * x0 + w}, {2 * x0 + w, 2 * y0 + h}, {2 * y0 + h, 0}},
    sub = true, shape = shape
  }
  for k = 1, shape.ins do
    def.data.inputLevel[k] = false
    def.inputPosition[k] = {x0, oy - rows[k]}
    def.inputName[k] = tostring(k)
  end
  for k = 1, shape.outs do
    def.data.outputLevel[k] = false
    def.outputPosition[k] = {x0 + w, oy - rows[k]}
    def.outputName[k] = tostring(k)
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
      local name = registerSubCircuitType(part.shape)
      part.name = name
    end
  end
end

-- A placed block's gate: its truth table.
function subCircuitGate(pos, levels)
  local part = self.netlist[pos]
  if not (part and type(part.sub) == "table") then return {} end
  return subCircuitLookup(part.sub, levels)
end
