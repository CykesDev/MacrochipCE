require "/scripts/vec2.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"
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
-- The truth table and the circuit's own name are never changed here.

SLOT = "itemSlot_data"
NODE_LIST = "nodeScrollArea.nodeList"
REMOTE_LIST = "remoteScrollArea.remoteList"
REMOTE_ROW_IMAGE = "/objects/crafting/mcepilecassembly/gui/listremotenode.png:"
VALID_ICON = "/objects/crafting/mcepilecassembly/gui/validitem.png:"
NODE_NAME_MAX = 5
NODE_NAME_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()<>[]=*/#"
INPUT_COLOR, OUTPUT_COLOR = "^#6868c9;", "^#cc6464;"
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
end

-- Only Enter etches a name being typed. Anything else drops it: choosing
-- another row, Erase or Reset, swapping the stick, Esc, or closing the
-- window by any means.
function uninit()
  self.naming = nil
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
  closeNameBox()
  self.help = nil
  local i = selectedNode()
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
      if type(node) == "table" and node.name then
        local cat = (node.cat and node.cat ~= "") and node.cat or "(All)"
        list[#list + 1] = {dir = dir, pos = pos, name = node.name, cat = cat}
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
        else
          r = {dir = dir, name = e.name, cat = e.cat, count = shared[e.name]}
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
  widget.setVisible("remoteScrollArea", not sc)
  widget.setVisible("lblNotAvailable", sc)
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
    widget.setText(path..".remoteCat", fitText(r.cat, REMOTE_TEXT_WIDTH))
    widget.setText(path..".remoteName", fitText(r.name, REMOTE_TEXT_WIDTH))
    -- the last column: a Multi-Remote's count of nodes by that name, or a
    -- node's position
    widget.setText(path..".remotePos", multi and "x"..(r.count or 1) or fitText("^gray;"..r.pos, REMOTE_LAST_WIDTH))
    if not part then widget.setImage(path..".background", REMOTE_ROW_IMAGE.."disabled") end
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
    self.help = nil
    widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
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
  if not r or isTarget(row, part, r) then return end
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
  if not (self.data and self.snapshot) or deepEqual(self.data, self.snapshot) then return end
  askForConfirmation("reset", "Undo every change made since this Datastick was mounted?")
end

function reset()
  self.naming = nil
  self.data = copyData(self.snapshot)
  writeStick()
  rebuildLists()
  self.help = "Reset to how it was when mounted"
  refresh()
end

-- CONFIRMATION PANEL (Erase and Reset). While it is open it covers both
-- lists; they and the buttons on their tabs are hidden so nothing under it
-- can be clicked.
CONFIRM_HIDES = {"nodeScrollArea", "remoteScrollArea", "btnRename", "btnTransmit", "btnUnlink"}

function askForConfirmation(about, text)
  closeNameBox()
  self.confirming = about
  for _, name in ipairs(CONFIRM_HIDES) do widget.setVisible(name, false) end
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
  for _, name in ipairs(CONFIRM_HIDES) do widget.setVisible(name, true) end
  -- (a Sub-Circuit Datastick keeps its right panel hidden)
  widget.setVisible("remoteScrollArea", self.kind ~= "sc")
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
  -- a sub-circuit runs at the pace of the chip it is placed in, so it has no
  -- timing of its own: its lines stay, greyed, to keep the same layout (and
  -- the room for anything of a sub-circuit's own later)
  local delta, rest = "^gray;-^white;", "^gray;-^white;"
  if self.kind ~= "sc" then delta, rest = timingValues(data.updateDelta, data.restInterval) end
  lines[#lines + 1] = "Update Delta: "..delta
  lines[#lines + 1] = "Rest Interval: "..rest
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
  if self.kind == "sc" then return "Choose a pin, then Rename it" end
  if #(self.nodeRows or {}) == 0 then return "This circuit has no nodes to work on" end
  local _, row = selectedNode()
  if row and (row.kind == "remote" or row.kind == "multi") then
    return "Highlight a Remote "..(row.dir == "input" and "Input" or "Output")..", then Transmit"
  end
  if row then return "Rename this node (an empty name clears it)" end
  return "Choose a node under Circuit Nodes"
end
