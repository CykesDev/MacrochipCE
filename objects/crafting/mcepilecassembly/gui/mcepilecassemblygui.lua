require "/scripts/vec2.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"
require "/objects/wired/chips/scripts/protection.lua"
require "/scripts/Storm_UI/hobo.lua"

-- MCE PILEC ASSEMBLY (Pin-Insertion and Laser-Etching Cell)
-- Mount a Datastick to work on its nodes. Every change is etched onto the
-- stick at once, so pulling it never loses work; Reset puts it back as it
-- was when it was mounted (until it is taken out), and Erase clears it;
-- both ask first.
--
-- Circuit Nodes (left) lists what the mounted circuit has:
--   Circuit Datastick      its Main Input and Output numbers, then its
--                          Remote and Multi-Remote components
--   Sub-Circuit Datastick  its pins
-- Choose a Main node (or pin) and press Rename to type its name in the
-- info strip (an empty name clears it).
-- Remote Nodes (right) lists the Remote nodes placed in this world. With a
-- Remote component chosen on the left, it lists that direction's nodes one
-- by one (its current one highlighted); with a Multi-Remote, one row per
-- name (and its count). Highlight one and press Transmit to assign it, or
-- Unlink to clear the component's assignment (INVALID). With no Remote
-- component chosen the rows are disabled: there is nothing to assign. For
-- a Sub-Circuit Datastick this panel will hold the block's size and pin
-- placement controls (not available yet).
--
-- Buttons make their own click, so their callbacks play no sound.
-- Names follow the editor's rules: up to 5 characters of NODE_NAME_CHARS.
-- (Every printable character but ^, which starts a colour code.)
-- The truth table and the circuit's own name are never changed here.

SLOT = "itemSlot_data"
NODE_LIST = "nodeScrollArea.nodeList"
REMOTE_LIST = "remoteScrollArea.remoteList"
REMOTE_ROW_IMAGE = "/objects/crafting/mcepilecassembly/gui/listremotenode.png:"
VALID_ICON = "/objects/crafting/mcepilecassembly/gui/validitem.png:"
NODE_NAME_MAX = 5
NODE_NAME_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()<>[]=*/#'\"`~_&%$\\|{}@"
INPUT_COLOR, OUTPUT_COLOR, ENABLE_COLOR = "^#6868c9;", "^#cc6464;", "^#4fc4a6;"
NODE_ROW_IMAGE = "/objects/crafting/mcepilecassembly/gui/listdatanode.png:"
REMOTE_PARTS = {remoteinput = "input", remoteoutput = "output"}
MULTI_PARTS = {multiremoteinput = "input", multiremoteoutput = "output"}

function init()
  self.ID = pane.sourceEntity()
  self.stick = world.getObjectParameter(self.ID, "stick", nil)
  self.snapshot = world.getObjectParameter(self.ID, "snapshot", nil)
  widget.setItemSlotItem(SLOT, self.stick)
  loadStick(false)
end

function update(dt)
  scUpdate()
end

-- Only Enter etches a name being typed. Anything else drops it: choosing
-- another row, Erase or Reset, swapping the stick, Esc, or closing the
-- window by any means.
function uninit()
  self.naming = nil
  -- a pin in hand is dropped back: only putting it on a free slot saves
  self.held = nil
end

-- Cuts text to fit a cell (width in pixels, at the labels' font size),
-- ending it with "..." when it is cut. A leading colour code is kept.
LABEL_FONT_SIZE = 8
function fitText(text, width, size)
  size = size or LABEL_FONT_SIZE
  text = tostring(text or "")
  local prefix, body = text:match("^(%^[^;]*;)(.*)$")
  if not prefix then prefix, body = "", text end
  body = body:gsub("%^[^;]*;", "")
  if hobo.getLength(body, size) <= width then return prefix..body end
  while #body > 0 and hobo.getLength(body.."...", size) > width do body = body:sub(1, -2) end
  return prefix..body.."..."
end
NODE_NAME_WIDTH, REMOTE_TEXT_WIDTH, REMOTE_LAST_WIDTH = 86, 90, 44
INFO_WIDTH = 157   -- the big screen's

-- ITEM SLOT

function swapItem()
  cancelHold()
  closeConfirmPanel()
  closeNameBox()
  self.help = nil
  local held = player.swapSlotItem()
  player.setSwapSlotItem(self.stick)
  self.stick = held
  self.snapshot = nil
  saveSlot()
  loadStick(true)
end

-- Shows the stick and keeps it (and its Reset snapshot) in the station, so
-- both are still there when the window is reopened.
function saveSlot()
  widget.setItemSlotItem(SLOT, self.stick)
  world.sendEntityMessage(self.ID, "saveItem", self.stick)
  world.sendEntityMessage(self.ID, "saveSnapshot", self.snapshot)
end

function wrongItemText(item)
  if item.name == "banana" then return "^yellow;ERROR 404.04^white; - Invalid banana" end
  if item.name:sub(-9) == "macrochip" then return "Macrochips go in the Macrochip CE Workstation" end
  return "^red;ERROR 404^white; - Only Datasticks fit here"
end

-- Reads the mounted stick. A stick mounted now (fresh) has its snapshot
-- taken for Reset; one already mounted keeps the snapshot it had.
function loadStick(fresh)
  self.data, self.kind, self.problem = nil, nil, nil
  closeNameBox()
  local item = self.stick
  local valid
  if item then
    local data = item.parameters and item.parameters.savedData
    if item.name ~= "vcdatastick" and item.name ~= "scdatastick" then
      self.problem = wrongItemText(item)
    elseif item.count ~= 1 then
      self.problem = "Please mount a single Datastick"
    elseif type(data) ~= "table" then
      self.problem = "This Datastick is blank"
    elseif isSubCircuit(data) then
      if validSubCircuit(data.sub) then
        self.kind, self.data = "sc", storableData(data)
        scEnsureShape()
      else
        self.problem = "^red;This Datastick's sub-circuit is damaged"
      end
    elseif type(data.netlist) == "table" then
      self.kind, self.data = "vc", storableData(data)
    else
      self.problem = "^red;This Datastick is damaged"
    end
    valid = self.kind ~= nil
  end
  if valid and (fresh or not self.snapshot) then
    self.snapshot = copyData(self.data)
    world.sendEntityMessage(self.ID, "saveSnapshot", self.snapshot)
  end
  widget.setImage("validItemData", VALID_ICON..(item and tostring(valid == true) or "nil"))
  if fresh and item then
    widget.playSound(valid and "/sfx/interface/clickon_success.ogg" or "/sfx/interface/clickon_error.ogg", 0, 1)
  end
  scLoad()
  readWorldRemotes()
  buildNodeList()
  buildRemoteList()
  refresh()
end

-- CIRCUIT NODES

-- The left-hand rows. Each is {kind = "main"|"pin"|"remote"|"multi",
-- dir = "input"|"output", ...}: a Main number (key "in<n>"/"out<n>"), a
-- pin (its index), or a Remote or Multi-Remote part (its netlist position).
function nodeRows()
  local rows = {}
  local data = self.data
  if self.kind == "sc" then
    -- E first: every block has one, and its name cannot be changed
    rows[1] = {kind = "enable", dir = "input", number = "E"}
    for _, dir in ipairs({"input", "output"}) do
      for i, pin in ipairs(dir == "input" and data.sub.inputs or data.sub.outputs) do
        rows[#rows + 1] = {kind = "pin", dir = dir, pin = i, number = pin.label}
      end
    end
  elseif self.kind == "vc" then
    local numbers = {input = {}, output = {}}
    for _, part in pairs(data.netlist) do
      if type(part) == "table" and part.node then
        if part.name == "maininput" then numbers.input[part.node] = true end
        if part.name == "mainoutput" then numbers.output[part.node] = true end
      end
    end
    for key in pairs(data.nodeNames or {}) do
      local kind, n = tostring(key):match("^(%a+)(%d+)$")
      if kind == "in" then numbers.input[tonumber(n)] = true end
      if kind == "out" then numbers.output[tonumber(n)] = true end
    end
    for _, dir in ipairs({"input", "output"}) do
      local list = {}
      for n in pairs(numbers[dir]) do list[#list + 1] = n end
      table.sort(list)
      for _, n in ipairs(list) do
        rows[#rows + 1] = {kind = "main", dir = dir, number = n, key = (dir == "input" and "in" or "out")..n}
      end
    end
    -- Remote parts, then Multi-Remotes; inputs first, in a steady order
    for _, group in ipairs({{"remote", REMOTE_PARTS}, {"multi", MULTI_PARTS}}) do
      local list = {}
      for pos, part in pairs(data.netlist) do
        local dir = type(part) == "table" and group[2][part.name]
        if dir then list[#list + 1] = {kind = group[1], dir = dir, pos = pos} end
      end
      table.sort(list, function(a, b)
        if a.dir ~= b.dir then return a.dir == "input" end
        return comparePos(a.pos, b.pos)
      end)
      for _, row in ipairs(list) do rows[#rows + 1] = row end
    end
  end
  return rows
end

function getXY(pos)
  local x, y = tostring(pos):match("([^,]+),([^,]+)")
  return tonumber(x) or 0, tonumber(y) or 0
end

function comparePos(a, b)
  local ax, ay = getXY(a)
  local bx, by = getXY(b)
  if ax ~= bx then return ax < bx end
  return ay < by
end

-- A row's two cells: its label ("I3", "RO", ...) and its name or target.
function nodeRowText(row)
  if row.kind == "enable" then return ENABLE_COLOR.."E", "^gray;Enable" end
  local color = row.dir == "input" and INPUT_COLOR or OUTPUT_COLOR
  local io = row.dir == "input" and "I" or "O"
  if row.kind == "main" or row.kind == "pin" then
    local name = nodeName(row)
    return color..io..tostring(row.number), name ~= "" and name or "^gray;(undefined)"
  end
  local part = self.data.netlist[row.pos]
  local label = color..(row.kind == "multi" and "M" or "R")..io
  if row.kind == "multi" then
    if not part.remoteName then return label, "^red;INVALID" end
    -- no node by that name (and category) in this world
    if not reachable(row.dir, part, true) then return label, "^orange;"..part.remoteName end
    return label, part.remoteName
  end
  if not part.remotePos then return label, "^red;INVALID" end
  if not reachable(row.dir, part) then
    -- a real node, not in this world: its name if known, else its position
    return label, "^orange;"..(part.targetName or part.remotePos)
  end
  return label, remoteNodes(row.dir)[part.remotePos].name
end

-- Whether an assigned Remote part's node stands in this world; for a
-- Multi-Remote, whether any node of its name (and category, unless it
-- listens to all) does.
function reachable(dir, part, multi)
  if multi then
    for _, node in pairs(remoteNodes(dir)) do
      if type(node) == "table" and node.name == part.remoteName then
        local cat = (node.cat and node.cat ~= "") and node.cat or "(All)"
        if not part.cat or part.cat == "(All)" or part.cat == cat then return true end
      end
    end
    return false
  end
  local node = part.remotePos and remoteNodes(dir)[part.remotePos]
  return type(node) == "table" and node.name ~= nil
end

-- How many assigned Remote parts point at nodes not in this world.
function unreachableCount()
  local count = 0
  if self.kind ~= "vc" then return 0 end
  for _, row in ipairs(self.nodeRows or {}) do
    local part = (row.kind == "remote" or row.kind == "multi") and self.data.netlist[row.pos]
    if part and ((row.kind == "remote" and part.remotePos and not reachable(row.dir, part))
      or (row.kind == "multi" and part.remoteName and not reachable(row.dir, part, true))) then
      count = count + 1
    end
  end
  return count
end

function nodeName(row)
  local name
  if row.kind == "pin" then
    local pins = row.dir == "input" and self.data.sub.inputs or self.data.sub.outputs
    name = pins[row.pin].name
  else
    name = self.data.nodeNames and self.data.nodeNames[row.key]
  end
  return type(name) == "string" and name or ""
end

function buildNodeList()
  self.building = true
  widget.clearListItems(NODE_LIST)
  self.nodeRows = nodeRows()
  self.nodeItems = {}
  for i, row in ipairs(self.nodeRows) do
    local listItem = widget.addListItem(NODE_LIST)
    local path = NODE_LIST.."."..listItem
    widget.setData(path, {index = i})
    self.nodeItems[i] = listItem
    local label, name = nodeRowText(row)
    widget.setText(path..".nodeLabel", label)
    widget.setText(path..".nodeName", fitText(name, NODE_NAME_WIDTH))
    -- E's row is disabled: its name cannot be changed
    if row.kind == "enable" then widget.setImage(path..".background", NODE_ROW_IMAGE.."disabled") end
  end
  self.selected = nil
  self.building = false
  widget.setVisible("lblNoNodes", self.kind ~= nil and #self.nodeRows == 0)
end

function refreshNodeRow(i)
  local listItem = self.nodeItems and self.nodeItems[i]
  if not listItem then return end
  local label, name = nodeRowText(self.nodeRows[i])
  widget.setText(NODE_LIST.."."..listItem..".nodeLabel", label)
  widget.setText(NODE_LIST.."."..listItem..".nodeName", fitText(name, NODE_NAME_WIDTH))
end

function selectedNode()
  local listItem = widget.getListSelected(NODE_LIST)
  local data = listItem and widget.getData(NODE_LIST.."."..listItem)
  return data and data.index, data and self.nodeRows[data.index]
end

function setNodeSelect()
  if self.building or self.confirming then return end
  cancelHold()
  closeNameBox()
  self.help = nil
  local i, row = selectedNode()
  if row and row.kind == "enable" then
    -- a disabled row: undo the click
    buildNodeList()
    self.help = "E's name cannot be changed; its place is set on the block"
    widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
    refresh()
    return
  end
  self.selected = i
  closeNameBox()
  buildRemoteList()
  widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  refresh()
end

-- NAMING (Main nodes and pins), in the info strip

function namedRow()
  local _, row = selectedNode()
  return row and (row.kind == "main" or row.kind == "pin") and row or nil
end

function doRename()
  cancelHold()
  local row = namedRow()
  if not row then return end
  self.help = nil
  openNameBox(row)
  refresh()
end

function openNameBox(row)
  self.naming = {row = row, was = nodeName(row)}
  self.settingBox = true
  widget.setText("nameBox", self.naming.was)
  self.settingBox = false
  widget.setVisible("helpText", false)
  widget.setVisible("lblName", true)
  widget.setVisible("nameBox", true)
  widget.setVisible("lblNameHint", true)
  widget.focus("nameBox")
end

function closeNameBox()
  self.naming = nil
  widget.blur("nameBox")
  widget.setVisible("nameBox", false)
  widget.setVisible("lblName", false)
  widget.setVisible("lblNameHint", false)
  widget.setVisible("helpText", true)
end

-- Only the editor's name characters, up to NODE_NAME_MAX.
function nameChanged()
  if self.settingBox or not self.naming then return end
  local typed = widget.getText("nameBox")
  local text = ""
  for c in typed:gmatch(".") do
    if #text < NODE_NAME_MAX and NODE_NAME_CHARS:find(c, 1, true) then text = text..c end
  end
  if text ~= typed then
    self.settingBox = true
    widget.setText("nameBox", text)
    self.settingBox = false
  end
end

-- Enter etches the name (if it changed) and closes the box; Rename opens
-- it again.
function nameEnter()
  if commitName() then
    widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
  end
  closeNameBox()
  refresh()
end

-- Esc drops the typing (the game may close the window too; see uninit).
function nameEscape()
  self.naming = nil
  closeNameBox()
  refresh()
end

-- Etches the typed name onto the stick, if it changed. True if it did.
function commitName()
  local naming = self.naming
  if not naming or not self.data then return false end
  local name = (widget.getText("nameBox") or ""):match("^%s*(.-)%s*$")
  if name == nodeName(naming.row) then return false end
  setNodeName(naming.row, name)
  return true
end

-- Etches a node's name (empty clears it) and updates its row.
function setNodeName(row, name)
  if row.kind == "pin" then
    local pins = row.dir == "input" and self.data.sub.inputs or self.data.sub.outputs
    pins[row.pin].name = name ~= "" and name or nil
  else
    self.data.nodeNames = self.data.nodeNames or {}
    self.data.nodeNames[row.key] = name ~= "" and name or nil
  end
  for i, r in ipairs(self.nodeRows) do
    if r == row then refreshNodeRow(i) end
  end
  local label = (row.dir == "input" and "I" or "O")..row.number
  self.help = name ~= "" and "Etched "..label.." as "..name or "Cleared the name of "..label
  writeStick()
end

-- REMOTE NODES (the world's)

function readWorldRemotes()
  remoteAccessReset()
  self.worldRemotes = {
    input = world.getProperty("RemoteInputs", {}) or {},
    output = world.getProperty("RemoteOutputs", {}) or {}
  }
end

function remoteNodes(dir)
  return self.worldRemotes and self.worldRemotes[dir] or {}
end

-- The right-hand rows for the chosen left row: that direction's nodes one
-- by one for a Remote part, one per name for a Multi-Remote, and every node
-- (both directions, nothing to assign) otherwise. Each row knows how many
-- nodes share its name, as in the editor's pop-up.
function remoteRows(row)
  local dirs = row and (row.kind == "remote" or row.kind == "multi") and {row.dir} or {"input", "output"}
  local multi = row and row.kind == "multi"
  local rows = {}
  for _, dir in ipairs(dirs) do
    local list, shared = {}, {}
    for pos, node in pairs(remoteNodes(dir)) do
      -- force field protection (see protection.lua): protected nodes are
      -- left out ("hidden") or greyed out ("view", "refuse")
      local access = type(node) == "table" and node.name and remoteAccess(pos)
      if access and access ~= "hide" then
        local cat = (node.cat and node.cat ~= "") and node.cat or "(All)"
        list[#list + 1] = {dir = dir, pos = pos, name = node.name, cat = cat, locked = access == "grey"}
        shared[node.name] = (shared[node.name] or 0) + 1
      end
    end
    table.sort(list, function(a, b)
      if a.name ~= b.name then return a.name < b.name end
      if a.cat ~= b.cat then return a.cat < b.cat end
      return comparePos(a.pos, b.pos)
    end)
    if multi then
      local byName = {}
      for _, e in ipairs(list) do
        local r = byName[e.name]
        if r then
          if r.cat ~= e.cat then r.cat = "(All)" end
          -- a name is greyed out only when every node by it is
          r.locked = r.locked and e.locked
        else
          r = {dir = dir, name = e.name, cat = e.cat, count = shared[e.name], locked = e.locked}
          byName[e.name] = r
          rows[#rows + 1] = r
        end
      end
    else
      for _, e in ipairs(list) do
        e.count = shared[e.name]
        rows[#rows + 1] = e
      end
    end
  end
  return rows, multi
end

function buildRemoteList()
  self.settingRemote = true
  widget.clearListItems(REMOTE_LIST)
  self.settingRemote = false
  self.remoteRows = {}
  local sc = self.kind == "sc"
  setPanels()
  if sc or not self.kind then
    widget.setVisible("lblRemoteEmpty", false)
    return
  end
  local _, row = selectedNode()
  local rows, multi = remoteRows(row)
  self.remoteRows = rows
  local part = row and (row.kind == "remote" or row.kind == "multi") and self.data.netlist[row.pos]
  self.remoteEnabled = part ~= nil
  local current
  for i, r in ipairs(rows) do
    local listItem = widget.addListItem(REMOTE_LIST)
    local path = REMOTE_LIST.."."..listItem
    widget.setData(path, {index = i})
    widget.setText(path..".remoteDir", r.dir == "input" and INPUT_COLOR.."I" or OUTPUT_COLOR.."O")
    local grey = r.locked and "^gray;" or ""
    widget.setText(path..".remoteCat", grey..fitText(r.cat, REMOTE_TEXT_WIDTH))
    widget.setText(path..".remoteName", grey..fitText(r.name, REMOTE_TEXT_WIDTH))
    -- the last column: a Multi-Remote's count of nodes by that name, or a
    -- node's position
    widget.setText(path..".remotePos", multi and "x"..(r.count or 1) or fitText("^gray;"..r.pos, REMOTE_LAST_WIDTH))
    if not part or r.locked then widget.setImage(path..".background", REMOTE_ROW_IMAGE.."disabled") end
    if part and ((multi and r.name == part.remoteName) or (not multi and r.pos == part.remotePos)) then
      current = listItem
    end
  end
  -- the chosen part's current target shows as selected
  if current then
    self.settingRemote = true
    widget.setListSelected(REMOTE_LIST, current)
    self.settingRemote = false
  end
  local empty = #rows == 0
  widget.setVisible("lblRemoteEmpty", empty)
  if empty then
    widget.setText("lblRemoteEmpty", row and (row.kind == "remote" or row.kind == "multi")
      and "^gray;No Remote "..(row.dir == "input" and "Inputs" or "Outputs").." in this world"
      or "^gray;No Remote nodes in this world")
  end
end

-- A click on a world node highlights it, ready for Transmit. With no Remote
-- component chosen the rows are disabled, so the click is undone.
function setRemoteSelect()
  if self.settingRemote or self.confirming then return end
  if not self.remoteEnabled then
    if widget.getListSelected(REMOTE_LIST) then
      self.help = "Choose a Remote node under Circuit Nodes first"
      widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
      buildRemoteList()
    end
  else
    local listItem = widget.getListSelected(REMOTE_LIST)
    local data = listItem and widget.getData(REMOTE_LIST.."."..listItem)
    local r = data and self.remoteRows[data.index]
    if r and r.locked then
      -- a protected node: undo the click
      self.help = "That Remote node is protected by a force field"
      widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
      buildRemoteList()
    else
      self.help = nil
      widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
    end
  end
  refresh()
end

-- The highlighted world node, and the chosen Remote part (row, its index,
-- its netlist part), when there is one of each.
function transmitChoice()
  local listItem = widget.getListSelected(REMOTE_LIST)
  local data = listItem and widget.getData(REMOTE_LIST.."."..listItem)
  local r = data and self.remoteRows[data.index]
  local i, row = selectedNode()
  if not (r and row) or (row.kind ~= "remote" and row.kind ~= "multi") then return nil end
  return r, row, i, self.data.netlist[row.pos]
end

function isTarget(row, part, r)
  if row.kind == "multi" then return part.remoteName == r.name and part.cat == r.cat end
  return part.remotePos == r.pos
end

-- Assigns the highlighted node to the chosen Remote or Multi-Remote.
function doTransmit()
  local r, row, i, part = transmitChoice()
  if not r or r.locked or isTarget(row, part, r) then return end
  if row.kind == "multi" then
    part.remoteName, part.cat, part.matches = r.name, r.cat, nil
  else
    part.remotePos, part.cat, part.targetName = r.pos, r.cat, r.name
  end
  refreshNodeRow(i)
  self.help = "Transmitted ["..r.cat.."] "..r.name
  writeStick()
end

-- Clears the chosen Remote or Multi-Remote's assignment (INVALID).
function doUnlink()
  local i, row = selectedNode()
  if not row or (row.kind ~= "remote" and row.kind ~= "multi") then return end
  local part = self.data.netlist[row.pos]
  if row.kind == "multi" then
    if not part.remoteName then return end
    part.remoteName, part.cat, part.matches = nil, nil, nil
  else
    if not part.remotePos then return end
    part.remotePos, part.cat, part.targetName = nil, nil, nil
  end
  refreshNodeRow(i)
  buildRemoteList()
  self.help = "Unlinked "..(row.kind == "multi" and "M" or "R")..(row.dir == "input" and "I" or "O")
  writeStick()
end

-- WRITING, ERASE AND RESET

-- Etches self.data onto the mounted stick: its data, description and
-- tooltip, as an eject would write them.
function writeStick()
  if not (self.stick and self.data) then return end
  local _, parameters = datastickItem(self.data)
  self.stick.parameters = self.stick.parameters or {}
  for key, value in pairs(parameters) do self.stick.parameters[key] = value end
  self.data = storableData(parameters.savedData)
  saveSlot()
  refresh()
end

-- Whether Erase has anything to clear: a name, or (on a Circuit Datastick)
-- an assigned Remote or Multi-Remote.
function erasable()
  local data = self.data
  if not data then return false end
  if self.kind == "sc" then
    for _, pins in ipairs({data.sub.inputs, data.sub.outputs}) do
      for _, pin in ipairs(pins) do
        if pin.name and pin.name ~= "" then return true end
      end
    end
    return false
  end
  if next(data.nodeNames or {}) then return true end
  for _, part in pairs(data.netlist) do
    if type(part) == "table" and ((REMOTE_PARTS[part.name] and part.remotePos)
      or (MULTI_PARTS[part.name] and part.remoteName)) then
      return true
    end
  end
  return false
end

-- Clears every name, and every Remote and Multi-Remote assignment (they
-- show as INVALID until assigned again). Reset undoes it.
function doErase()
  cancelHold()
  if not (self.data and erasable()) then return end
  askForConfirmation("erase", self.kind == "sc" and "Erase every pin name on this Datastick?"
    or "Erase every node name and unlink every Remote node on this Datastick?")
end

function erase()
  self.naming = nil
  local data = self.data
  if self.kind == "sc" then
    for _, pins in ipairs({data.sub.inputs, data.sub.outputs}) do
      for _, pin in ipairs(pins) do pin.name = nil end
    end
  else
    data.nodeNames = {}
    for _, part in pairs(data.netlist) do
      if type(part) == "table" then
        if REMOTE_PARTS[part.name] then part.remotePos, part.cat, part.targetName = nil, nil, nil end
        if MULTI_PARTS[part.name] then part.remoteName, part.cat, part.matches = nil, nil, nil end
      end
    end
  end
  writeStick()
  rebuildLists()
  self.help = "Erased the Datastick's names"..(self.kind == "vc" and " and Remote assignments" or "")
  refresh()
end

-- Puts the stick back as it was when it was mounted.
function doReset()
  cancelHold()
  if not (self.data and self.snapshot) or deepEqual(self.data, self.snapshot) then return end
  askForConfirmation("reset", "Undo every change made since this Datastick was mounted?")
end

function reset()
  self.naming = nil
  self.data = copyData(self.snapshot)
  self.scDirty = true
  writeStick()
  rebuildLists()
  self.help = "Reset to how it was when mounted"
  refresh()
end

-- CONFIRMATION PANEL (Erase and Reset). While it is open it covers both
-- lists; they and the buttons on their tabs are hidden so nothing under it
-- can be clicked.
function askForConfirmation(about, text)
  closeNameBox()
  self.confirming = about
  setPanels()
  for _, name in ipairs({"confirmationPanelBG", "confirmationPanelText", "btnConfirmationYes", "btnConfirmationNo"}) do
    widget.setVisible(name, true)
  end
  widget.setText("confirmationPanelText", text)
  refresh()
end

function closeConfirmPanel()
  if not self.confirming then return end
  self.confirming = nil
  for _, name in ipairs({"confirmationPanelBG", "confirmationPanelText", "btnConfirmationYes", "btnConfirmationNo"}) do
    widget.setVisible(name, false)
  end
  setPanels()
  refresh()
end

function doConfirmYes()
  local about = self.confirming
  closeConfirmPanel()
  if about == "erase" then erase() elseif about == "reset" then reset() end
end

function doConfirmNo()
  closeConfirmPanel()
end

function rebuildLists()
  closeNameBox()
  readWorldRemotes()
  buildNodeList()
  buildRemoteList()
end

function deepEqual(a, b)
  if type(a) ~= type(b) then return false end
  if type(a) ~= "table" then return a == b end
  for k, v in pairs(a) do
    if not deepEqual(v, b[k]) then return false end
  end
  for k in pairs(b) do
    if a[k] == nil then return false end
  end
  return true
end

-- THE SCREEN, THE INFO STRIP AND THE BUTTONS

function refresh()
  local naming = namedRow()
  widget.setButtonEnabled("btnRename", naming ~= nil and not self.naming)
  local r, row, _, part = transmitChoice()
  widget.setButtonEnabled("btnTransmit", r ~= nil and not isTarget(row, part, r))
  local _, chosen = selectedNode()
  local linked = chosen and self.data and self.data.netlist and self.data.netlist[chosen.pos or ""]
  widget.setButtonEnabled("btnUnlink", linked ~= nil and ((chosen.kind == "remote" and linked.remotePos ~= nil)
    or (chosen.kind == "multi" and linked.remoteName ~= nil)))
  widget.setButtonEnabled("btnErase", not self.confirming and erasable())
  widget.setButtonEnabled("btnReset", not self.confirming and self.data ~= nil and self.snapshot ~= nil and not deepEqual(self.data, self.snapshot))
  widget.setText("stickInfo", stickInfo())
  widget.setText("helpText", helpText())
end

-- The big screen: the stick's type, circuit name, nodes and timing.
function stickInfo()
  local data = self.data
  if not data then return "" end
  local name = (data.circuitName and data.circuitName ~= "") and fitText(data.circuitName, INFO_WIDTH)
    or "^gray;Unnamed^white;"
  local lines = {}
  if self.kind == "sc" then
    local ins, outs = #data.sub.inputs, #data.sub.outputs
    lines[1] = "^cyan;Sub-Circuit Datastick^white;"
    lines[2] = name
    lines[3] = "Pins: "..INPUT_COLOR..ins..(ins == 1 and " input" or " inputs").."^white;, "
      ..OUTPUT_COLOR..outs..(outs == 1 and " output" or " outputs").."^white;"
  else
    -- inputs/outputs of each kind: Main 1/0 - Remote 2/0 - Multi 1/1
    local counts = {main = {input = 0, output = 0}, remote = {input = 0, output = 0}, multi = {input = 0, output = 0}}
    for _, row in ipairs(self.nodeRows or {}) do
      local kind = counts[row.kind]
      if kind then kind[row.dir] = kind[row.dir] + 1 end
    end
    local function pair(kind)
      return INPUT_COLOR..counts[kind].input.."^white;-"..OUTPUT_COLOR..counts[kind].output.."^white;"
    end
    lines[1] = "^cyan;Circuit Datastick^white;"
    lines[2] = name
    lines[3] = "Main: "..pair("main").." / Remote: "..pair("remote").." / Multi: "..pair("multi")
  end
  -- a sub-circuit runs at the pace of the chip it is placed in, so in place
  -- of timing it shows what it costs to carry and to run
  if self.kind == "sc" then
    lines[#lines + 1] = "Storage: ^cyan;"..subStorageText(data.sub).."^white;"
    lines[#lines + 1] = "Cost: ^cyan;"..subCostLine(data.sub).."^white;"
  else
    local delta, rest = timingValues(data.updateDelta, data.restInterval)
    lines[#lines + 1] = "Update Delta: "..delta
    lines[#lines + 1] = "Rest Interval: "..rest
  end
  return table.concat(lines, "\n")
end

-- The info strip: a problem with the item first, then the last thing done,
-- then what to do next.
function helpText()
  if self.problem then return self.problem end
  if self.help then return self.help end
  if not self.stick then return "Mount a Datastick to work on its nodes" end
  local missing = unreachableCount()
  if missing > 0 then
    return "^orange;Warning:^white; "..missing..(missing == 1 and " Remote node is" or " Remote nodes are").." not in this world"
  end
  if self.kind == "sc" then return "Rename a pin from the list, or click one on the block's frame to move it" end
  if #(self.nodeRows or {}) == 0 then return "This circuit has no nodes to work on" end
  local _, row = selectedNode()
  if row and (row.kind == "remote" or row.kind == "multi") then
    return "Highlight a Remote "..(row.dir == "input" and "Input" or "Output")..", then Transmit"
  end
  if row then return "Rename this node (an empty name clears it)" end
  return "Choose a node under Circuit Nodes"
end

-- THE SUB-CIRCUIT LAYOUT PANEL
-- With a Sub-Circuit Datastick mounted, the right-hand panel (scpanel.png)
-- shows the block on its 25 x 25 grid, as it will be placed (turned and
-- flipped by its orientation), with its pins on the slot frame around it.
-- Width is always left and right and height up and down, as the player
-- sees the block. The layout and orientation are edited through
-- subcircuit.lua (subResizeSeen, subTurnOrient, subFlipOrient, subMovePins),
-- which checks each edit against the block layout rules; a refused edit
-- plays the error sound and says why in the info strip. Each accepted edit
-- is etched onto the stick at once.
--
-- Pins: click a pin's slot to pick it up. Clicking a free slot puts it down
-- and saves every pin's place at once; clicking another pin's slot swaps
-- them, leaving that one in hand, and saves nothing. Anything else (a
-- button, a list row, Erase, Reset, swapping the stick, closing the window)
-- drops the pin back where it was when it was picked up.
--
-- Pixel positions are those of body.png and scpanel.png (top-left origin):
-- slots are 9 x 9 on a 10-pixel pitch, 23 to a side; the grid's tiles are
-- 5 x 5 from (221, 91).

SC_CANVAS = "scCanvas"
SC_WIDGETS = {"scPanel", SC_CANVAS, "btnMirrorV", "btnMirrorH", "btnGrowW", "btnShrinkW",
  "btnGrowH", "btnShrinkH", "btnRotCCW", "btnRotCW"}
SC_GRID_LEFT, SC_GRID_TOP, SC_GRID_TILES = 221, 91, 25
SC_SLOTS = 23
SC_SLOT = {t = {x = 169, y = 28, step = "x"}, b = {x = 169, y = 270, step = "x"},
  l = {x = 158, y = 39, step = "y"}, r = {x = 400, y = 39, step = "y"}}
SC_LABEL = {t = {dx = 0, dy = -10}, b = {dx = 0, dy = 10}, l = {dx = -10, dy = 0}, r = {dx = 10, dy = 0}}
SC_CANVAS_LEFT, SC_CANVAS_BOTTOM_ROW = 148, 288   -- the canvas's left column and bottom row
SLOT_IMAGE = "/objects/crafting/mcepilecassembly/gui/nodetypes.png:"
TILE_SHEET = "/objects/wired/chips/console/components/tilecircuit.png:"
TILE_FONT = "/objects/wired/chips/console/components/tilefont.png:"
LABEL_DIRECTIVES = {["in"] = "?multiply=8a8aff", out = "?multiply=e07070", e = "?multiply=4fc4a6"}

function scLoad()
  self.held, self.heldAt = nil, nil
  self.scDirty = true
  if self.kind == "sc" then
    -- the player's icon style, as the editor draws blocks
    local defaults = world.sendEntityMessage(player.id(), "getDefaults", "macrochip", {iconstyle = 0})
    self.iconStyle = 0
    if defaults:finished() and defaults:succeeded() and type(defaults:result()) == "table" then
      self.iconStyle = defaults:result().iconstyle or 0
    end
  end
end

-- A stick laid out before layouts were stored gets one now (before its
-- Reset snapshot is taken; written at its first edit).
function scEnsureShape()
  local shape = self.data.shape
  if not (type(shape) == "table" and shape.v == 2 and shape.ins == #self.data.sub.inputs
    and shape.outs == #self.data.sub.outputs) then
    local name = (self.data.circuitName and self.data.circuitName ~= "") and self.data.circuitName or "Unnamed"
    self.data.shape = subShape(self.data.sub, name)
  end
end

-- Which panel shows: the Remote list (Circuit Datasticks), the layout panel
-- (Sub-Circuit Datasticks), or nothing; all hidden under the confirmation
-- panel.
function setPanels()
  local sc, vc, open = self.kind == "sc", self.kind == "vc", not self.confirming
  widget.setVisible("nodeScrollArea", open)
  widget.setVisible("btnRename", open)
  widget.setVisible("remoteScrollArea", open and not sc)
  widget.setVisible("btnTransmit", open and not sc)
  widget.setVisible("btnUnlink", open and not sc)
  for _, name in ipairs(SC_WIDGETS) do widget.setVisible(name, open and sc) end
  widget.setVisible("lblNotAvailable", false)
  widget.setText("lblRemoteNodes", sc and "CIRCUIT LAYOUT" or "REMOTE NODES")
  self.scDirty = true
end

-- Drops a pin in hand back: the layout is as it was when it was picked up.
function cancelHold()
  if self.held then
    self.held, self.heldAt = nil, nil
    self.scDirty = true
  end
end

-- ORIENTATION: stored pin cells to and from the block as it looks.

-- The block's size as it looks.
function seenSize()
  local shape, o = self.data.shape, subOrient(self.data.orient)
  if o.rot % 2 == 1 then return shape.h, shape.w end
  return shape.w, shape.h
end

-- A stored cell (x, y) of the W x H layout, as it looks.
function toSeen(x, y)
  local shape, o = self.data.shape, subOrient(self.data.orient)
  local w, h = shape.w, shape.h
  for _ = 1, o.rot do x, y, w, h = h - 1 - y, x, h, w end
  if o.mirror then y = h - 1 - y end
  return x, y
end

-- A cell as it looks, back to the stored layout's cell.
function toStored(x, y)
  local shape, o = self.data.shape, subOrient(self.data.orient)
  local w, h = seenSize()
  if o.mirror then y = h - 1 - y end
  for _ = 1, o.rot do x, y, w, h = y, w - 1 - x, h, w end
  return x, y
end

-- A stored edge cell as side and place, or nil for a corner or inside.
function storedSidePlace(x, y)
  local W, H = self.data.shape.w, self.data.shape.h
  if (x == 0 or x == W - 1) and (y == 0 or y == H - 1) then return nil end
  if y == 0 then return "t", x elseif y == H - 1 then return "b", x
  elseif x == 0 then return "l", y elseif x == W - 1 then return "r", y end
end

function storedCell(side, p)
  local W, H = self.data.shape.w, self.data.shape.h
  if side == "t" then return p, 0 elseif side == "b" then return p, H - 1
  elseif side == "l" then return 0, p else return W - 1, p end
end

-- The block's top-left grid tile, centred on the grid.
function blockOrigin()
  local w, h = seenSize()
  return math.floor((SC_GRID_TILES - w) / 2), math.floor((SC_GRID_TILES - h) / 2)
end

-- A frame slot (side, n = 1..23) as the seen edge cell it stands for, or
-- nil where the block has no such cell.
function slotCell(side, n)
  local w, h = seenSize()
  local ox, oy = blockOrigin()
  if side == "t" or side == "b" then
    local x = n - ox
    if x < 1 or x > w - 2 then return nil end
    return x, side == "t" and 0 or h - 1
  end
  local y = n - oy
  if y < 1 or y > h - 2 then return nil end
  return side == "l" and 0 or w - 1, y
end

-- The slot for a seen edge cell.
function cellSlot(x, y)
  local w, h = seenSize()
  local ox, oy = blockOrigin()
  if y == 0 then return "t", ox + x elseif y == h - 1 then return "b", ox + x
  elseif x == 0 then return "l", oy + y else return "r", oy + y end
end

-- The pin cells being shown: the ones in hand while a pin is held, else
-- the stored layout's.
function currentAt()
  return self.heldAt or subShapeAt(self.data.shape)
end

-- The pin in a slot (side, n), from at: the node and its stored side and
-- place, or nil.
function slotPin(at, side, n)
  local x, y = slotCell(side, n)
  if not x then return nil end
  local sx, sy = toStored(x, y)
  local s, p = storedSidePlace(sx, sy)
  if not s then return nil end
  return at[s][p], s, p
end

-- SAVING

-- Etches a new layout and orientation onto the stick.
function saveLayout(shape, orient, help)
  self.data.shape, self.data.orient = shape, subOrient(orient)
  self.held, self.heldAt = nil, nil
  self.help = help
  self.scDirty = true
  writeStick()
end

function scRefuse(why)
  self.help = "^orange;"..(why or "Not allowed")
  widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
  refresh()
end

-- THE BUTTONS

function scResize(dw, dh, what)
  cancelHold()
  if self.kind ~= "sc" then return end
  local shape, orient = subResizeSeen(self.data.shape, self.data.orient, dw, dh)
  if not shape then return scRefuse(orient) end
  local w, h = subDimensionsText(shape, orient)
  saveLayout(shape, orient, what.." "..subDimensionsText(shape, orient))
end

function doGrowW() scResize(1, 0, "Widened to") end
function doShrinkW() scResize(-1, 0, "Narrowed to") end
function doGrowH() scResize(0, 1, "Heightened to") end
function doShrinkH() scResize(0, -1, "Shortened to") end

function scOrient(orient, what)
  cancelHold()
  if self.kind ~= "sc" then return end
  saveLayout(self.data.shape, orient, what..": "..subOrientText(orient))
end

function doRotCW() if self.data then scOrient(subTurnOrient(self.data.orient, 1), "Turned clockwise") end end
function doRotCCW() if self.data then scOrient(subTurnOrient(self.data.orient, -1), "Turned anticlockwise") end end
function doMirrorV() if self.data then scOrient(subFlipOrient(self.data.orient, "v"), "Mirrored top to bottom") end end
function doMirrorH() if self.data then scOrient(subFlipOrient(self.data.orient, "h"), "Mirrored left to right") end end

-- PICKING UP AND PUTTING DOWN PINS

function pinText(node)
  if node.kind == "e" then return "E" end
  return (node.kind == "in" and "I" or "O")..node.num
end

-- The slot under the mouse (canvas coordinates), or nil.
function slotAt(mx, my)
  local x, y = mx + SC_CANVAS_LEFT, SC_CANVAS_BOTTOM_ROW - my
  for side, s in pairs(SC_SLOT) do
    for n = 1, SC_SLOTS do
      local sx = s.step == "x" and s.x + (n - 1) * 10 or s.x
      local sy = s.step == "y" and s.y + (n - 1) * 10 or s.y
      if x >= sx and x < sx + 9 and y >= sy and y < sy + 9 then return side, n end
    end
  end
end

function scCanvasClick(position, button, down)
  if button ~= 0 or not down or self.kind ~= "sc" or self.confirming then return end
  local side, n = slotAt(position[1], position[2])
  if not side then return end
  local x, y = slotCell(side, n)
  if not self.held then
    local at = currentAt()
    local node, s, p = slotPin(at, side, n)
    if not node then return end
    -- pick it up: the layout in hand starts as the saved one, minus this pin
    closeNameBox()
    self.heldAt = at
    self.heldAt[s][p] = nil
    self.held = node
    self.help = "Holding "..pinText(node)..": click a free slot to put it down"
    widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
    self.scDirty = true
    refresh()
    return
  end
  if not x then return scRefuse("No pin can go there") end
  local occupant, s, p = slotPin(self.heldAt, side, n)
  if not s then return scRefuse("No pin can go there") end
  if occupant then
    -- swap: this one goes down, that one comes up; nothing is saved yet
    self.heldAt[s][p] = self.held
    self.held = occupant
    self.help = "Swapped; holding "..pinText(occupant)..": click a free slot to put it down"
    widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
    self.scDirty = true
    refresh()
    return
  end
  -- a free slot: put it down and save every pin's place, if the rules allow
  local at = self.heldAt
  at[s][p] = self.held
  local shape, why = subMovePins(self.data.shape, at)
  if not shape then
    at[s][p] = nil
    return scRefuse(why)
  end
  local placed = self.held
  saveLayout(shape, self.data.orient, "Placed "..pinText(placed))
end

-- DRAWING

-- A body.png pixel position (top-left of an image h pixels tall) on the
-- canvas.
local function canvasPos(x, y, h)
  return {x - SC_CANVAS_LEFT, SC_CANVAS_BOTTOM_ROW + 1 - y - h}
end

-- A short label (a pin's number, or E) in the block font, centred on a
-- 9 x 9 cell whose top-left is (x, y).
local function drawLabel(c, text, x, y, directives)
  local w = 0
  for ch in text:gmatch(".") do w = w + subTextWidth(ch) + 1 end
  w = w - 1
  local cx = x + math.floor((9 - w) / 2)
  for ch in text:gmatch(".") do
    local i = ch:byte() - 31
    local frame = TILE_FONT..(math.floor((i - 1) / 8) + 1).."."..(((i - 1) % 8) * 2 + 1)..directives
    c:drawImage(frame, canvasPos(cx, y + 1, 7), 1)
    cx = cx + subTextWidth(ch) + 1
  end
end

function scUpdate()
  if self.kind ~= "sc" or self.confirming then return end
  if not (self.scDirty or self.held) then return end
  self.scDirty = false
  local c = widget.bindCanvas(SC_CANVAS)
  c:clear()
  local shape, orient = self.data.shape, subOrient(self.data.orient)
  local style = self.iconStyle or 0
  -- the block, turned and flipped as it will be placed
  local g, W, H = subGrid(shape, style), shape.w, shape.h
  for _ = 1, orient.rot do g = subTurnGrid(g, H, W); W, H = H, W end
  if orient.mirror then g = subFlipGrid(g, H, W) end
  local ox, oy = blockOrigin()
  local left, top = SC_GRID_LEFT + ox * 5, SC_GRID_TOP + oy * 5
  for gy = 0, H - 1 do
    for gx = 0, W - 1 do
      local t = g[gy][gx]
      c:drawImage(TILE_SHEET..t[1].."."..t[2], canvasPos(left + gx * 5, top + gy * 5, 5), 1)
    end
  end
  drawBlockName(c, shape, orient, style, left, top, W, H)
  -- the slots: nospace, empty, or the pin there, with its label outside
  local at = currentAt()
  for side, s in pairs(SC_SLOT) do
    for n = 1, SC_SLOTS do
      local sx = s.step == "x" and s.x + (n - 1) * 10 or s.x
      local sy = s.step == "y" and s.y + (n - 1) * 10 or s.y
      local state = "nospace"
      local node = slotPin(at, side, n)
      if slotCell(side, n) then state = "empty" end
      if node then state = node.kind == "e" and "enable" or (node.kind == "in" and "input" or "output") end
      c:drawImage(SLOT_IMAGE..state, canvasPos(sx, sy, 9), 1)
      if node then
        local l = SC_LABEL[side]
        drawLabel(c, node.kind == "e" and "E" or tostring(node.num), sx + l.dx, sy + l.dy, LABEL_DIRECTIVES[node.kind])
      end
    end
  end
  -- the pin in hand follows the mouse
  if self.held then
    local m = c:mousePosition()
    local state = self.held.kind == "e" and "enable" or (self.held.kind == "in" and "input" or "output")
    c:drawImage(SLOT_IMAGE..state, {m[1] - 4, m[2] - 4}, 1)
    drawLabel(c, self.held.kind == "e" and "E" or tostring(self.held.num),
      m[1] + SC_CANVAS_LEFT + 6, SC_CANVAS_BOTTOM_ROW - m[2] - 12, LABEL_DIRECTIVES[self.held.kind])
  end
end

-- The block's name, as the editor draws it (drawSubBlock in boardscreen.lua):
-- centred on the panel, or where its layout moved it, upright or reading
-- from bottom to top, never mirrored (only its place flips).
function drawBlockName(c, shape, orient, style, left, top, W, H)
  local lines = shape.lines or {}
  if #lines == 0 then return end
  local block = subLabelBlock(lines, shape.h * 5)
  if block.w == 0 then return end
  local BW, BH = shape.w * 5, shape.h * 5
  local tx, ty = shape.tx or 0, shape.ty or 0
  if style == 2 then tx, ty = shape.ptx or 0, shape.pty or 0 end
  local x, y, w, h = math.floor((BW - block.w) / 2) + tx, math.floor((BH - block.h) / 2) + ty, block.w, block.h
  for _ = 1, orient.rot do
    x, y, w, h = BH - (y + h), x, h, w
    BW, BH = BH, BW
  end
  if orient.mirror then y = BH - (y + h) end
  local cl, ct = left - SC_CANVAS_LEFT, SC_CANVAS_BOTTOM_ROW + 1 - top
  for _, glyph in ipairs(block.glyphs) do
    local i = glyph.i
    local frame = TILE_FONT..(math.floor((i - 1) / 8) + style * 12 + 1).."."..(((i - 1) % 8) * 2 + 1)
    if orient.rot % 2 == 0 then
      c:drawImage(frame, {cl + x + glyph.x, ct - (y + glyph.y + 7)}, 1)
    else
      local cx, cy = x + glyph.y + 3.5, y + (block.w - glyph.x - 7) + 3.5
      c:drawImageDrawable(frame, {cl + cx, ct - cy}, 1, {255, 255, 255, 255}, math.pi / 2)
    end
  end
end
