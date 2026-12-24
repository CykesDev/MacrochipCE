require "/scripts/vec2.lua"
require "/scripts/Storm_UI/hobo.lua"
require "/scripts/Storm_UI/keyboard.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"
require "/objects/wired/chips/scripts/nodepopup.lua"

-- MCE PILEC ASSEMBLY (Pin-Insertion and Laser-Etching Cell)
-- Mount a Datastick to work on its nodes. Nothing is written until Save;
-- Revert puts back what the stick holds.
--
-- A Circuit Datastick (VC) shows three panels:
--   Main nodes     the Main Input and Output numbers its circuit uses (and
--                  any already named): click one and type its name, up to 5
--                  characters, as in the editor (nodeNames, "in<n>"/"out<n>")
--   Remote nodes   its Remote Inputs and Outputs, each with the node it is
--                  aimed at; click one to re-aim it with the editor's own
--                  pop-up (see nodepopup.lua), listing the nodes in this world
--   Multi-Remotes  its Multi-Remote Inputs and Outputs, each with the name
--                  and category it listens for; re-aimed the same way
-- Remote nodes are aimed by position in the world, so a stick taken to
-- another world needs re-aiming there; Multi-Remotes match by name.
--
-- A Sub-Circuit Datastick (SC) shows its pins to name in the first panel;
-- the other two give way to the block's dimensions and pin placement, not
-- available yet. The truth table is never changed here, and the circuit's
-- own name is the Datastick Labeler's.
--
-- Baseline window: drawn on pilecCanvas, to be skinned later.

PILEC_ROW = 11
BG, BOX, PANEL = {14, 36, 72, 255}, {6, 18, 40, 255}, {20, 46, 88, 255}
HOVER, CHOSEN, DIM = {60, 110, 180, 200}, {90, 150, 230, 230}, {150, 150, 150}
INPUT_COLOR, OUTPUT_COLOR = {104, 104, 201}, {204, 100, 100}
REMOTE_PARTS = {remoteinput = true, remoteoutput = true}
MULTI_PARTS = {multiremoteinput = true, multiremoteoutput = true}

-- The three panels: where each list sits (rows from its top), and its rows.
PANELS = {
  main   = {title = "Main nodes",    left = 12,  right = 196, top = 156, rows = 8},
  remote = {title = "Remote nodes",  left = 226, right = 392, top = 156, rows = 4},
  multi  = {title = "Multi-Remotes", left = 226, right = 392, top = 96,  rows = 4}
}

-- the editor's node-name rules, for the pop-up's search box (boardscreen.lua
-- is not loaded here)
NODE_NAME_MAX = NODE_NAME_MAX or 5
NODE_NAME_CHARS = NODE_NAME_CHARS or "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()<>[]=*/#"
nodeNameKey = nodeNameKey or function(kind, node) return (kind == "input" and "in" or "out")..tostring(node) end

function init()
  self.ID = pane.sourceEntity()
  self.position = world.entityPosition(self.ID)
  self.canvas = widget.bindCanvas("pilecCanvas")
  self.pane = {width = 420, height = 202}   -- the canvas, for the node pop-up
  self.screen = "pilec"                     -- for keyboard.lua
  mouse = {x = 0, y = 0}
  self.stick = world.getObjectParameter(self.ID, "stick", nil)
  widget.setItemSlotItem("itemSlot_stick", self.stick)
  loadStick()
end

-- ITEM SLOT

function swapItem()
  closeNodePopup()
  local held = player.swapSlotItem()
  player.setSwapSlotItem(self.stick)
  self.stick = held
  saveSlot()
  loadStick(true)
end

function saveSlot()
  widget.setItemSlotItem("itemSlot_stick", self.stick)
  world.sendEntityMessage(self.ID, "saveItem", self.stick)
end

-- Reads the mounted stick into the panels' rows.
function loadStick(sfx)
  self.lists, self.data, self.kind, self.netlist = {}, nil, nil, {}
  self.selected, self.scrolls, self.dirty = nil, {main = 0, remote = 0, multi = 0}, false
  setNameBox("")
  local item = self.stick
  if not item then
    self.status = "Mount a Datastick to work on its nodes"
    return
  end
  local data = item.parameters and item.parameters.savedData
  if item.name ~= "vcdatastick" and item.name ~= "scdatastick" then
    self.status = "^red;Only Datasticks fit here"
  elseif item.count ~= 1 then
    self.status = "^orange;Mount a single Datastick"
  elseif type(data) ~= "table" then
    self.status = "^orange;This Datastick is blank"
  elseif isSubCircuit(data) then
    if not validSubCircuit(data.sub) then
      self.status = "^red;This Datastick's sub-circuit is damaged"
    else
      self.kind, self.data = "sc", copyData(data)
      self.lists.main = pinRows(self.data.sub)
    end
  elseif type(data.netlist) == "table" then
    self.kind, self.data = "vc", copyData(data)
    self.netlist = self.data.netlist        -- the pop-up works on self.netlist
    self.lists.main = nodeRows(self.data)
    self.lists.remote, self.lists.multi = remoteRows(self.netlist)
    readWorldRemotes()
  else
    self.status = "^red;This Datastick is damaged"
  end
  if self.kind then
    self.status = self.kind == "sc" and "Click a pin to name it" or "Click a node to name or re-aim it"
  end
  if sfx then
    widget.playSound(self.kind and "/sfx/interface/clickon_success.ogg" or "/sfx/interface/clickon_error.ogg", 0, 1)
  end
end

-- A circuit's Main rows: every Main Input and Output number it uses, and any
-- number already named, inputs first.
function nodeRows(data)
  local numbers = {input = {}, output = {}}
  for _, part in pairs(data.netlist or {}) do
    if part.name == "maininput" and part.node then numbers.input[part.node] = true end
    if part.name == "mainoutput" and part.node then numbers.output[part.node] = true end
  end
  for key in pairs(data.nodeNames or {}) do
    local kind, n = tostring(key):match("^(%a+)(%d+)$")
    if kind == "in" then numbers.input[tonumber(n)] = true end
    if kind == "out" then numbers.output[tonumber(n)] = true end
  end
  local rows = {}
  for _, kind in ipairs({"input", "output"}) do
    local list = {}
    for n in pairs(numbers[kind]) do list[#list + 1] = n end
    table.sort(list)
    for _, n in ipairs(list) do
      local key = (kind == "input" and "in" or "out")..n
      local name = data.nodeNames and data.nodeNames[key]
      rows[#rows + 1] = {kind = kind, number = n, key = key, name = type(name) == "string" and name or ""}
    end
  end
  return rows
end

-- A sub-circuit's rows: its pins, inputs first.
function pinRows(sub)
  local rows = {}
  for _, kind in ipairs({"input", "output"}) do
    for i, pin in ipairs(kind == "input" and sub.inputs or sub.outputs) do
      rows[#rows + 1] = {kind = kind, number = pin.label, pin = i, name = type(pin.name) == "string" and pin.name or ""}
    end
  end
  return rows
end

-- A circuit's Remote and Multi-Remote parts, inputs first, in a steady order.
function remoteRows(netlist)
  local remote, multi = {}, {}
  for pos, part in pairs(netlist) do
    local row = {pos = pos, kind = part.name:find("input") and "input" or "output"}
    if REMOTE_PARTS[part.name] then remote[#remote + 1] = row end
    if MULTI_PARTS[part.name] then multi[#multi + 1] = row end
  end
  local function order(a, b)
    if a.kind ~= b.kind then return a.kind == "input" end
    return a.pos < b.pos
  end
  table.sort(remote, order)
  table.sort(multi, order)
  return remote, multi
end

-- The remote nodes of this world, sorted as the editor sorts them, for the
-- pop-up (self.remoteInputsList and self.remoteOutputsList).
function readWorldRemotes()
  local function list(property)
    local nodes = world.getProperty(property, {}) or {}
    local sorted = {}
    for pos, node in pairs(nodes) do
      if type(node) == "table" and node.name then
        sorted[#sorted + 1] = {pos = pos, name = node.name, cat = (node.cat and node.cat ~= "") and node.cat or "(All)"}
      end
    end
    table.sort(sorted, function(a, b)
      if a.name ~= b.name then return a.name < b.name end
      if a.cat ~= b.cat then return a.cat < b.cat end
      local ax, ay = getXY(a.pos)
      local bx, by = getXY(b.pos)
      if ax ~= bx then return (ax or 0) < (bx or 0) end
      return (ay or 0) < (by or 0)
    end)
    return nodes, sorted
  end
  self.worldRemoteInputs, self.remoteInputsList = list("RemoteInputs")
  self.worldRemoteOutputs, self.remoteOutputsList = list("RemoteOutputs")
end

-- What a Remote or Multi-Remote part is aimed at, as text and colour.
function aimText(part)
  if MULTI_PARTS[part.name] then
    if not part.remoteName then return "(not aimed)", DIM end
    local cat = (part.cat and part.cat ~= "") and part.cat or "(All)"
    return "["..cat.."] "..part.remoteName, "white"
  end
  if not part.remotePos then return "(not aimed)", DIM end
  local nodes = part.name == "remoteinput" and self.worldRemoteInputs or self.worldRemoteOutputs
  local node = nodes and nodes[part.remotePos]
  if not node then return "(not in this world) "..part.remotePos, {255, 140, 100} end
  local cat = (node.cat and node.cat ~= "") and node.cat or "(All)"
  return "["..cat.."] "..node.name, "white"
end

-- THE NODE POP-UP (nodepopup.lua) works here as in the editor: it reads
-- self.netlist and the remote lists, and calls these when it is done.
function getXY(pos)
  local x, y = tostring(pos):match("([^,]+),([^,]+)")
  return tonumber(x), tonumber(y)
end

function saveData()
  -- a re-aimed part: the stick has unsaved changes
  self.dirty = true
  self.status = "Re-aimed; Save to write it to the Datastick"
end

function editorLog() end

-- NAME BOX (Main nodes only)

function setNameBox(text)
  self.settingBox = true
  widget.setText("nameBox", text)
  self.settingBox = false
end

function nameChanged()
  if self.settingBox then return end
  local row = self.selected and self.lists.main and self.lists.main[self.selected]
  if not row then
    setNameBox("")
    return
  end
  -- only the editor's name characters, up to NODE_NAME_MAX
  local typed = widget.getText("nameBox")
  local text = ""
  for c in typed:gmatch(".") do
    if #text < NODE_NAME_MAX and NODE_NAME_CHARS:find(c, 1, true) then text = text..c end
  end
  if text ~= typed then setNameBox(text) end
  if text ~= row.name then
    row.name = text
    self.dirty = true
  end
end

function nameEnter()
  widget.blur("nameBox")
end

-- Escape puts back the name the row had when it was chosen.
function nameEscape()
  local row = self.selected and self.lists.main and self.lists.main[self.selected]
  if row and self.selectedWas then
    row.name = self.selectedWas
    setNameBox(row.name)
  end
  widget.blur("nameBox")
end

-- SAVE AND REVERT

function save()
  if not (self.data and self.dirty) then return end
  local data = self.data
  local function clean(name) return (tostring(name or ""):gsub("%^", ""):match("^%s*(.-)%s*$")) end
  if self.kind == "vc" then
    local names = {}
    for _, row in ipairs(self.lists.main) do
      local name = clean(row.name)
      if name ~= "" then names[row.key] = name end
    end
    data.nodeNames = names
    -- (re-aimed parts are already in data.netlist)
  else
    for _, row in ipairs(self.lists.main) do
      local pins = row.kind == "input" and data.sub.inputs or data.sub.outputs
      local name = clean(row.name)
      pins[row.pin].name = name ~= "" and name or nil
    end
  end
  -- the stick's data and description, as an eject would write them
  local _, parameters = datastickItem(data)
  self.stick.parameters = self.stick.parameters or {}
  for key, value in pairs(parameters) do self.stick.parameters[key] = value end
  saveSlot()
  self.dirty = false
  self.status = "^green;Etched onto the Datastick"
  widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
end

function revert()
  loadStick()
  self.status = "Put back as the Datastick holds it"
  widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
end

-- LAYOUT AND CLICKS

BUTTONS = {save = {300, 28, 346, 44}, revert = {350, 28, 396, 44}}
NAME_BOX = {48, 28, 116, 44}

local function inside(r, p)
  return p[1] >= r[1] and p[1] <= r[3] and p[2] >= r[2] and p[2] <= r[4]
end

-- A panel's scroll buttons, when its rows do not fit.
function panelArrows(id)
  local p = PANELS[id]
  local bottom = p.top - p.rows * PILEC_ROW
  return {p.right + 4, p.top - 12, p.right + 16, p.top}, {p.right + 4, bottom, p.right + 16, bottom + 12}
end

function selectMain(i)
  self.selected = i
  local row = self.lists.main[i]
  self.selectedWas = row.name
  setNameBox(row.name)
  -- focused next frame: the click that chose the row may still hand focus
  -- to the canvas after this
  self.focusName = true
end

-- A click on one of a panel's rows, or its scroll buttons. Returns true if
-- the click was the panel's.
function panelClick(id, position)
  local p, rows = PANELS[id], self.lists[id]
  if not rows then return false end
  local scroll = self.scrolls[id]
  local up, down = panelArrows(id)
  if #rows > p.rows then
    if inside(up, position) then
      self.scrolls[id] = math.max(0, scroll - 1)
      widget.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
      return true
    elseif inside(down, position) then
      self.scrolls[id] = math.min(#rows - p.rows, scroll + 1)
      widget.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
      return true
    end
  end
  local bottom = p.top - p.rows * PILEC_ROW
  if position[1] < p.left or position[1] > p.right or position[2] > p.top or position[2] <= bottom then return false end
  local i = scroll + math.floor((p.top - position[2]) / PILEC_ROW) + 1
  local row = rows[i]
  if not row then return true end
  widget.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
  if id == "main" then
    selectMain(i)
  else
    -- re-aim: the editor's pop-up, listing this world's nodes
    readWorldRemotes()
    widget.blur("nameBox")
    widget.focus("pilecCanvas")
    openNodePopup(row.pos)
  end
  return true
end

function canvasClick(position, button, down)
  mouse.x, mouse.y = position[1], position[2]
  if self.nodePopup then
    if button == 0 and down then nodePopupClick()
    elseif button == 0 then nodePopupRelease() end
    return
  end
  if button ~= 0 or not down then return end
  if inside(BUTTONS.save, position) then
    if self.dirty then save() end
    return
  end
  if inside(BUTTONS.revert, position) then
    if self.kind then revert() end
    return
  end
  if panelClick("main", position) then return end
  if self.kind == "vc" then
    if panelClick("remote", position) then return end
    panelClick("multi", position)
  end
end

-- Keys reach the canvas only while the pop-up is open (it searches as you
-- type); the name box takes its own.
function canvasKey(key, down)
  if not self.nodePopup then return end
  keyboard.keyEvent(key, down)
end

keyboardEvent = keyboardEvent or {}
function keyboardEvent.pilec(key)
  if self.nodePopup then nodePopupKey(key) end
end

-- DRAWING

local function text(s, x, y, h, size, color)
  self.canvas:drawText(s, {position = {x, y}, horizontalAnchor = h or "left", verticalAnchor = "mid"}, size or 8, color or "white")
end

local function fit(s, size, width)
  if hobo.getLength(s, size) <= width then return s end
  while #s > 1 and hobo.getLength(s.."...", size) > width do s = s:sub(1, -2) end
  return s.."..."
end

local function button(r, label, enabled, mousePos)
  local hover = enabled and inside(r, mousePos)
  self.canvas:drawRect(r, hover and {80, 130, 210, 255} or {40, 80, 140, 255})
  text(label, (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, "mid", 8, enabled and "white" or DIM)
end

-- A scroll button with an arrow built from rows of pixels ("^" would be
-- taken for a colour code).
local function arrowButton(r, up, enabled, mousePos)
  button(r, "", enabled, mousePos)
  local mx, my = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
  local color = enabled and {255, 255, 255, 255} or {150, 150, 150, 255}
  for k = 0, 2 do
    local y = up and (my - 2 + k) or (my + 1 - k)
    self.canvas:drawRect({mx - 3 + k, y, mx + 3 - k, y + 1}, color)
  end
end

-- One panel: its title, box, rows and scroll buttons.
function drawPanel(id, mousePos, describe)
  local p, rows = PANELS[id], self.lists[id] or {}
  local bottom = p.top - p.rows * PILEC_ROW
  text(p.title, p.left, p.top + 8, "left", 8, {200, 210, 230})
  self.canvas:drawRect({p.left - 2, bottom - 2, p.right + 2, p.top + 2}, BOX)
  if #rows == 0 then
    text(id == "main" and "No Main Inputs or Outputs" or "None in this circuit", (p.left + p.right) / 2,
      p.top - PILEC_ROW, "mid", 7, DIM)
  end
  local scroll = self.scrolls[id] or 0
  for j = 1, math.min(p.rows, #rows - scroll) do
    local i = scroll + j
    local row = rows[i]
    local top = p.top - (j - 1) * PILEC_ROW
    local y = top - PILEC_ROW / 2
    if id == "main" and i == self.selected then
      self.canvas:drawRect({p.left, top - PILEC_ROW, p.right, top}, CHOSEN)
    elseif mousePos[1] >= p.left and mousePos[1] <= p.right and mousePos[2] >= top - PILEC_ROW and mousePos[2] < top then
      self.canvas:drawRect({p.left, top - PILEC_ROW, p.right, top}, HOVER)
    end
    describe(row, p, y)
  end
  if #rows > p.rows then
    local up, down = panelArrows(id)
    arrowButton(up, true, scroll > 0, mousePos)
    arrowButton(down, false, scroll < #rows - p.rows, mousePos)
  end
end

function update(dt)
  keyboard.repeatKey(dt)
  if self.focusName then
    self.focusName = nil
    widget.focus("nameBox")
  end
  local c = self.canvas
  c:clear()
  local mousePos = c:mousePosition()
  mouse.x, mouse.y = mousePos[1], mousePos[2]
  -- (the title is two labels above the canvas, so the window can be
  -- dragged by its top strip)

  -- the mounted stick
  local data = self.data
  if data then
    local name = (data.circuitName and data.circuitName ~= "") and data.circuitName or "Unnamed"
    text(name, 38, 190, "left", 8, {150, 220, 220})
    text(self.kind == "sc" and string.format("Sub-Circuit: %d in, %d out", #data.sub.inputs, #data.sub.outputs)
      or "Circuit", 38, 180, "left", 7, DIM)
  else
    text("No Datastick mounted", 38, 185, "left", 8, DIM)
  end

  -- Main nodes (or pins)
  if self.kind == "sc" then PANELS.main.title = "Pins" else PANELS.main.title = "Main nodes" end
  drawPanel("main", mousePos, function(row, p, y)
    local input = row.kind == "input"
    text((input and "In " or "Out ")..tostring(row.number), p.left + 4, y, "left", 8, input and INPUT_COLOR or OUTPUT_COLOR)
    if row.name ~= "" then text(row.name, p.left + 50, y, "left", 8, "white")
    else text("(no name)", p.left + 50, y, "left", 7, DIM) end
  end)
  text("Name:", 12, 36, "left", 8, self.selected and "white" or DIM)
  c:drawRect(NAME_BOX, BOX)

  -- Remote and Multi-Remote nodes, or the sub-circuit's layout (later)
  if self.kind == "vc" then
    local function describe(row, p, y)
      local part = self.netlist[row.pos]
      if not part then return end
      local input = row.kind == "input"
      text(input and "In" or "Out", p.left + 4, y, "left", 8, input and INPUT_COLOR or OUTPUT_COLOR)
      local aim, color = aimText(part)
      text(fit(aim, 8, p.right - p.left - 30), p.left + 26, y, "left", 8, color)
    end
    drawPanel("remote", mousePos, describe)
    drawPanel("multi", mousePos, describe)
  else
    local p, q = PANELS.remote, PANELS.multi
    local bottom = q.top - q.rows * PILEC_ROW
    text(self.kind == "sc" and "Dimensions and pin placement" or "Remote nodes", p.left, p.top + 8, "left", 8, {200, 210, 230})
    c:drawRect({p.left - 2, bottom - 2, p.right + 2, p.top + 2}, PANEL)
    text(self.kind == "sc" and "Not available yet" or "Mount a Datastick", (p.left + p.right) / 2, (p.top + bottom) / 2, "mid", 8, DIM)
  end

  -- buttons and status
  button(BUTTONS.save, "Save", self.dirty, mousePos)
  button(BUTTONS.revert, "Revert", self.kind ~= nil, mousePos)
  if self.dirty then text("Unsaved changes", 300, 12, "left", 7, {255, 220, 120}) end
  text(self.status or "", 12, 10, "left", 7, "white")

  -- the node pop-up, over everything
  drawNodePopup()
end
