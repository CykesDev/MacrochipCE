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
--   lights, displays    ignored
--   main inputs/outputs the block's pins, numbered by node
--   remote nodes        disqualify it: a circuit with Remote or Multi-Remote
--                       Inputs or Outputs always ejects as a Circuit
--                       Datastick, since remote nodes could give a block more
--                       pins than it can hold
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
  local buffered, frozen = 0, 0
  for pos, part in pairs(netlist) do
    local name = part.name
    if (INPUTS[name] or OUTPUTS[name]) and name ~= "maininput" and name ~= "mainoutput" then
      return nil, "Has Remote nodes; it stays a full circuit."
    elseif INPUTS[name] or OUTPUTS[name] then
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

-- A placed block's gate: its truth table.
function subCircuitGate(pos, levels)
  local part = self.netlist[pos]
  if not (part and type(part.sub) == "table") then return {} end
  -- Enable (the input after the table's): wired and low turns every output off
  local e = #part.sub.inputs + 1
  if part.inputPins and part.inputPins[e] and not isEnabled(pos, levels, e) then
    local out = {}
    for i = 1, #part.sub.outputs do out[i] = false end
    return out
  end
  return subCircuitLookup(part.sub, levels)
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
