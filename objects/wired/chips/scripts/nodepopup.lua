-- NODE POP-UP (the node selector)
-- Right-click on a placed Main, Remote or Multi-Remote Input or Output (in
-- Inspect mode) opens this window over the board: a list of nodes at the
-- top, the part's current node in a strip below it, a button between the
-- two that makes the highlighted node the current one, and an info strip
-- along the bottom. While it is open it takes every click and key. Every
-- change is saved at once; the close button or a click outside the window
-- closes it.
--
-- Main Input / Main Output: the list holds this chip's nodes of that
-- direction (Minimacrochip 2, Macrochip 4, Megamacrochip 12,
-- Gigamacrochip 16), each a number and that number's name. Highlight one
-- and press Select to give the part that number. Rename (or just typing)
-- names the highlighted number in the info strip, up to NODE_NAME_MAX
-- characters; Enter saves it. Names belong to node numbers, one per number
-- in the circuit (see NODE NAMES in boardscreen.lua).
--
-- Remote / Multi-Remote: the list holds that direction's Remote nodes in
-- this world: one row per node with its position from the chip for a
-- Remote, one row per name with how many share it ("x2") for a
-- Multi-Remote. Highlight one and press Transmit to link it; Unlink clears
-- the link (INVALID) after asking. Typing filters the list by name.
-- Protected nodes (force field protection, see protection.lua) are left
-- out in "hidden" and greyed out, not selectable, in "view" and "refuse";
-- a link to one stays as it is and shows as current.
--
-- The window drags by its header and the list by its scroll bar's thumb.
-- (The mouse wheel never reaches the editor: Starbound gives it to the
-- hotbar.)
--
-- Positions below are in nodeselector.png's pixels, from its top-left
-- corner, rows down; toCanvas turns them into the canvas's.

NODE_POPUP_PARTS = {maininput = true, mainoutput = true, remoteinput = true, remoteoutput = true,
  multiremoteinput = true, multiremoteoutput = true}
NODE_POPUP_TITLES = {maininput = "MAIN INPUT", mainoutput = "MAIN OUTPUT",
  remoteinput = "REMOTE INPUT", remoteoutput = "REMOTE OUTPUT",
  multiremoteinput = "MULTI-REMOTE INPUT", multiremoteoutput = "MULTI-REMOTE OUTPUT"}
NODE_POPUP_ROW = 14
NODE_POPUP_MAX_ROWS = 10

-- the window (nodeselector.png is 199 x 273 with its shadow; the window
-- itself is 187 x 254)
local IMAGE_H, WIN_W, WIN_H = 273, 187, 254
local HEADER = {0, 0, 186, 24}
-- the list: its rows (left edge, width, first row's top) and scroll bar
local LIST = {x = 9, w = 159, top = 44, bar = {171, 43, 179, 184}}
-- the current node's strip (one row)
local CURRENT = {x = 9, y = 201, w = 169}
-- the tabs' middles: the list's, and the current node's
local TAB_X, LIST_TAB_Y, CURRENT_TAB_Y = 41, 36, 193
local STRIP = {17, 224, 169, 233}
-- buttons {x, y, width, height}: Rename on the list's tab row; Select, or
-- Transmit and Unlink, on the current node's
local BUTTONS = {
  rename = {137, 30, 43, 10},
  select = {123, 186, 57, 13},
  transmit = {88, 188, 49, 9},
  unlink = {139, 187, 41, 10}
}
-- the close button (the game's own), in the header's top-right corner
local CLOSE_IMAGE = "/interface/x"
local function closeRect()
  local size = root.imageSize(CLOSE_IMAGE..".png")
  local x, y = 176 - size[1] + 1, math.floor((25 - size[2]) / 2)
  return {x, y, x + size[1] - 1, y + size[2] - 1}, size
end
local MAIN_BUTTONS = {"rename", "select"}
local REMOTE_BUTTONS = {"transmit", "unlink"}
-- the confirmation panel (over the list, the current node and their tabs),
-- and Yes/No in its black box
local CONFIRM_AT = {6, 30}
local CONFIRM_TEXT_Y = 112
local YES, NO = {52, 137, 35, 9}, {99, 137, 35, 9}

local INPUT_COLOR, OUTPUT_COLOR = {104, 104, 201}, {204, 100, 100}
local DIM, WARN, BAD = {150, 150, 150}, {255, 170, 80}, {255, 90, 90}
local NAMING = {255, 255, 160}

local function img(file) return self.dir.."options/"..file end

-- text cut to fit width pixels, with "..." when cut
local function fitText(text, size, width)
  text = tostring(text or "")
  if hobo.getLength(text, size) <= width then return text end
  while #text > 1 and hobo.getLength(text.."...", size) > width do text = text:sub(1, -2) end
  return text.."..."
end

local function inside(r, x, y)
  return x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4]
end

-- The window's top-left corner on the canvas: centred, then moved by
-- dragging, but never off the editor.
local function corner(p)
  local left = math.floor((self.pane.width - WIN_W) / 2) + p.dx
  local top = math.floor((self.pane.height + WIN_H) / 2) + p.dy
  left = math.max(2, math.min(left, self.pane.width - WIN_W - 2))
  top = math.max(WIN_H + 2, math.min(top, self.pane.height - 2))
  return left, top
end

-- An image rectangle (x1, y1, x2, y2, pixels inclusive) on the canvas.
local function toCanvas(p, r)
  local left, top = corner(p)
  return {left + r[1], top - r[4] - 1, left + r[3] + 1, top - r[2]}
end

-- The mouse in image pixels.
local function mouseAt(p)
  local left, top = corner(p)
  return math.floor(mouse.x - left), math.floor(top - mouse.y)
end

local function drawAt(p, file, x, y, h)
  local left, top = corner(p)
  self.canvas:drawImage(file, {left + x, top - y - h}, 1)
end

local function text(p, s, x, y, h, size, color)
  local left, top = corner(p)
  hobo.drawText("^shadow;"..s, left + x + 0.5, top - y - 0.5, h or "left", "mid", size or 8, color or "white")
end

local function rowRect(j)
  local top = LIST.top + (j - 1) * NODE_POPUP_ROW
  return {LIST.x, top, LIST.x + LIST.w - 1, top + NODE_POPUP_ROW - 1}
end

local function buttonRect(b)
  return {b[1], b[2], b[1] + b[3] - 1, b[2] + b[4] - 1}
end

-- REMOTE NODES

-- The Remote nodes a part's direction can link to (this world's).
local function remoteList(p)
  return (p.dir == "input" and self.remoteInputsList or self.remoteOutputsList) or {}
end

local function remoteNodeAt(p, pos)
  local nodes = p.dir == "input" and self.remoteInputs or self.remoteOutputs
  local node = nodes and pos and nodes[pos]
  return type(node) == "table" and node or nil
end

local function whereFrom(pos)
  local dist = world.distance({getXY(pos)}, self.position)
  return math.floor(dist[1])..","..math.floor(dist[2])
end

-- The list's rows: one per node (with its position from the chip) for a
-- Remote, one per name (with how many share it) for a Multi-Remote.
local function remoteRows(p)
  local rows, byName = {}, {}
  for _, e in ipairs(remoteList(p)) do
    local cat = (e.cat and e.cat ~= "") and e.cat or "(All)"
    local access = remoteAccess(e.pos)
    if access ~= "hide" then
      local locked = access == "grey"
      if p.multi then
        -- a name is greyed out only when every node by it is
        local row = byName[e.name]
        if row then
          row.count = row.count + 1
          if row.cat ~= cat then row.cat = "(All)" end
          row.locked = row.locked and locked
        else
          row = {name = e.name, cat = cat, count = 1, locked = locked}
          byName[e.name] = row
          rows[#rows + 1] = row
        end
      else
        rows[#rows + 1] = {pos = e.pos, name = e.name, cat = cat, where = whereFrom(e.pos), locked = locked}
      end
    end
  end
  return rows
end

-- What a Remote part is linked to: its name and colour, and the last cell
-- (position or count); nil name when it is not linked.
local function currentLink(p)
  local part = self.netlist[p.pos]
  if not part then return nil end
  if p.multi then
    if not part.remoteName then return nil end
    local count = 0
    for _, e in ipairs(remoteList(p)) do
      if e.name == part.remoteName then count = count + 1 end
    end
    return part.remoteName, count > 0 and "white" or WARN, "x"..count
  end
  if not part.remotePos then return nil end
  local node = remoteNodeAt(p, part.remotePos)
  if node and node.name then return node.name, "white", whereFrom(part.remotePos) end
  -- a real node, not in this world: its name if known, else its position
  return part.targetName or tostring(part.remotePos), WARN, "?"
end

local function isLink(p, row)
  local part = self.netlist[p.pos]
  if not (part and row) then return false end
  if p.multi then return part.remoteName == row.name end
  return part.remotePos == row.pos
end

-- OPENING AND CLOSING

function openNodePopup(pos)
  local part = self.netlist[pos]
  if not part or not NODE_POPUP_PARTS[part.name] then return end
  local name = part.name
  local p = {pos = pos, part = name, rows = {}, search = "", dx = 0, dy = 0, scroll = 0}
  p.dir = (name == "maininput" or name == "remoteinput" or name == "multiremoteinput") and "input" or "output"
  if name == "maininput" or name == "mainoutput" then
    p.main = true
    local count = p.dir == "input" and #self.mainInputs or #self.mainOutputs
    for n = 1, count do
      p.rows[n] = {node = n, number = tostring(p.dir == "output" and n + #self.mainInputs or n),
        key = nodeNameKey(p.dir, n)}
    end
    -- the current number starts highlighted
    if part.node and part.node >= 1 and part.node <= count then p.pick = part.node end
  else
    p.multi = name == "multiremoteinput" or name == "multiremoteoutput"
    p.rows = remoteRows(p)
    for i, row in ipairs(p.rows) do
      if isLink(p, row) then p.pick = i end
    end
  end
  self.nodePopup = p
  filterNodePopup()
  showNodePopupRow()
  pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
end

function closeNodePopup()
  self.nodePopup = nil
end

-- The rows the list shows, as indexes into p.rows: every number for a Main
-- part, the ones matching the search for a Remote.
function filterNodePopup()
  local p = self.nodePopup
  local find = p.search:lower()
  p.view = {}
  for i, row in ipairs(p.rows) do
    if p.main or find == "" or row.name:lower():find(find, 1, true) then p.view[#p.view + 1] = i end
  end
end

local function scrollInfo(p)
  local bar = LIST.bar
  local m = {scrollable = #p.view > NODE_POPUP_MAX_ROWS, track = bar[4] - bar[2] + 1}
  m.last = math.max(0, #p.view - NODE_POPUP_MAX_ROWS)
  m.thumbSize = math.max(8, math.floor(m.track * NODE_POPUP_MAX_ROWS / math.max(1, #p.view)))
  m.room = m.track - m.thumbSize
  local top = bar[2] + (m.last > 0 and math.floor(m.room * p.scroll / m.last + 0.5) or 0)
  m.thumb = {bar[1] + 1, top, bar[3] - 1, top + m.thumbSize - 1}
  return m
end

-- Keeps the highlighted row on screen.
function showNodePopupRow()
  local p = self.nodePopup
  local at
  for j, i in ipairs(p.view) do if i == p.pick then at = j end end
  if at then
    if at <= p.scroll then p.scroll = at - 1 end
    if at > p.scroll + NODE_POPUP_MAX_ROWS then p.scroll = at - NODE_POPUP_MAX_ROWS end
  end
  p.scroll = math.max(0, math.min(p.scroll, scrollInfo(p).last))
end

-- BUTTONS: whether each can be pressed now

local function canPress(p, b)
  if p.confirm then return false end
  local part = self.netlist[p.pos]
  if not part then return false end
  local row = p.pick and p.rows[p.pick]
  if b == "rename" then return p.main and row ~= nil end
  if b == "select" then return p.main and row ~= nil and part.node ~= row.node end
  if p.main then return false end
  if b == "transmit" then return row ~= nil and not row.locked and not isLink(p, row) end
  if b == "unlink" then
    if p.multi then return part.remoteName ~= nil end
    return part.remotePos ~= nil
  end
  return false
end

-- DRAWING

-- While the header or the thumb is held, the window or the list follows the
-- mouse (called each frame from drawNodePopup).
local function followDrag(p)
  local d = p.drag
  if not d then return end
  if d.kind == "window" then
    p.dx, p.dy = mouse.x - d.x, mouse.y - d.y
  else
    local m = scrollInfo(p)
    local _, y = mouseAt(p)
    local share = m.room > 0 and (y - d.grab - LIST.bar[2]) / m.room or 0
    p.scroll = math.max(0, math.min(m.last, math.floor(share * m.last + 0.5)))
  end
end

local function hovering(p, r)
  if p.confirm then return false end
  local x, y = mouseAt(p)
  return inside(r, x, y)
end

-- A Main node's number and name cells. (x: the row's left edge; width: the
-- name cell's room)
local function drawMainCells(p, row, x, y, width, naming)
  local dirColor = p.dir == "input" and INPUT_COLOR or OUTPUT_COLOR
  text(p, row.number, x + 13, y, "mid", 8, dirColor)
  local name = (self.nodeNames or {})[row.key] or ""
  if naming then
    text(p, fitText(naming.text, 8, width), x + 31, y, "left", 8, NAMING)
  elseif name == "" then
    text(p, "(undefined)", x + 31, y, "left", 7, DIM)
  else
    text(p, fitText(name, 8, width), x + 31, y, "left", 8, "white")
  end
end

function drawNodePopup()
  local p = self.nodePopup
  if not p then return end
  followDrag(p)
  local left, top = corner(p)
  self.canvas:drawImage(img("nodeselector.png"), {left, top - IMAGE_H}, 1)
  local blink = os.clock() % 1 < 0.5
  local dirColor = p.dir == "input" and INPUT_COLOR or OUTPUT_COLOR
  local part = self.netlist[p.pos]

  -- title, and the tabs (67 pixels wide; a label too wide is drawn smaller)
  text(p, NODE_POPUP_TITLES[p.part], WIN_W / 2, 12, "mid", 8, "white")
  local function tab(label, y)
    text(p, label, TAB_X, y, "mid", hobo.getLength(label, 7) <= 64 and 7 or 6, "white")
  end
  tab(p.main and "CIRCUIT NODES" or "REMOTE NODES", LIST_TAB_Y)
  tab("CURRENT", CURRENT_TAB_Y)

  -- the close button
  local cr, csize = closeRect()
  local closeState = ""
  if hovering(p, cr) then closeState = p.held == "close" and "press" or "hover" end
  drawAt(p, CLOSE_IMAGE..closeState..".png", cr[1], cr[2], csize[2])

  -- the list
  local listMiddle = LIST.top + 5 * NODE_POPUP_ROW
  if #p.view == 0 then
    local msg
    if p.main then msg = "No "..p.dir.." nodes"
    elseif #p.rows == 0 then msg = "No Remote "..(p.dir == "input" and "Inputs" or "Outputs").." in this world"
    else msg = "Nothing matches" end
    text(p, msg, LIST.x + LIST.w / 2, listMiddle, "mid", 8, DIM)
  end
  for j = 1, NODE_POPUP_MAX_ROWS do
    local i = p.view[p.scroll + j]
    local row = i and p.rows[i]
    if row then
      local r = rowRect(j)
      local file = p.main and "listdatanode.png" or "listremotenode.png"
      local state = row.locked and "disabled" or (i == p.pick and "active" or "inactive")
      drawAt(p, img(file..":"..state), r[1], r[2], NODE_POPUP_ROW)
      if i ~= p.pick and not row.locked and hovering(p, r) then
        self.canvas:drawRect(toCanvas(p, r), {255, 255, 255, 28})
      end
      local y = r[2] + 7
      if p.main then
        drawMainCells(p, row, LIST.x, y, 124, p.naming and p.naming.row == i and p.naming)
      else
        text(p, p.dir == "input" and "I" or "O", LIST.x + 6, y, "mid", 8, row.locked and DIM or dirColor)
        if not row.fit then row.fit = fitText(row.name, 8, 92) end
        local nameColor = row.locked and DIM or (isLink(p, row) and {150, 230, 255} or "white")
        text(p, row.fit, LIST.x + 16, y, "left", 8, nameColor)
        if p.multi then
          text(p, "x"..row.count, LIST.x + 135, y, "mid", 8, row.locked and DIM or (row.count > 1 and {255, 220, 120} or "white"))
        else
          text(p, fitText(row.where, 7, 44), LIST.x + 135, y, "mid", 7, row.locked and DIM or {170, 200, 255})
        end
      end
    end
  end
  local m = scrollInfo(p)
  if m.scrollable then
    local held = p.drag and p.drag.kind == "thumb"
    local color = (held or hovering(p, m.thumb)) and {170, 200, 245, 255} or {90, 140, 210, 255}
    self.canvas:drawRect(toCanvas(p, m.thumb), color)
  end

  -- the current node
  local cy = CURRENT.y + 7
  if p.main then
    local row = part and p.rows[part.node]
    drawAt(p, img("listcurrentdatanode.png:"..(row and "inactive" or "disabled")), CURRENT.x, CURRENT.y, NODE_POPUP_ROW)
    if row then
      drawMainCells(p, row, CURRENT.x, cy, 134)
    else
      text(p, "None", CURRENT.x + 31, cy, "left", 8, BAD)
    end
  else
    local name, color, last = currentLink(p)
    drawAt(p, img("listcurrentremotenode.png:"..(name and "inactive" or "disabled")), CURRENT.x, CURRENT.y, NODE_POPUP_ROW)
    text(p, (p.multi and "M" or "R")..(p.dir == "input" and "I" or "O"), CURRENT.x + 6, cy, "mid", 6, dirColor)
    if name then
      text(p, fitText(name, 8, 102), CURRENT.x + 16, cy, "left", 8, color)
      text(p, last, CURRENT.x + 145, cy, "mid", p.multi and 8 or 7, p.multi and "white" or {170, 200, 255})
    else
      text(p, "INVALID", CURRENT.x + 16, cy, "left", 8, BAD)
    end
  end

  -- the buttons
  for _, name in ipairs(p.main and MAIN_BUTTONS or REMOTE_BUTTONS) do
    local b = BUTTONS[name]
    local state = "disabled"
    if canPress(p, name) then
      state = "base"
      if hovering(p, buttonRect(b)) then state = (p.held == name) and "pressed" or "hover" end
    end
    drawAt(p, img(name..".png:"..state), b[1], b[2], b[4])
  end

  -- the info strip: the name being typed, the search, or a hint
  local sy = (STRIP[2] + STRIP[4]) / 2
  local stripMid = (STRIP[1] + STRIP[3]) / 2
  if p.naming then
    local row = p.rows[p.naming.row]
    text(p, "Name "..row.number..":", STRIP[1] + 4, sy, "left", 7, DIM)
    text(p, p.naming.text..(blink and "_" or ""), STRIP[1] + 46, sy, "left", 8, NAMING)
    text(p, "Enter saves", STRIP[3] - 4, sy, "right", 7, DIM)
  elseif not p.main and p.search ~= "" then
    text(p, "Search:", STRIP[1] + 4, sy, "left", 7, DIM)
    text(p, fitText(p.search, 8, 100)..(blink and "_" or ""), STRIP[1] + 40, sy, "left", 8, "white")
  else
    local hint = p.help or (p.main and "Highlight a number, then Select" or "Highlight a node, then Transmit")
    text(p, fitText(hint, 7, STRIP[3] - STRIP[1] - 8), stripMid, sy, "mid", 7, DIM)
  end

  -- the confirmation panel
  if p.confirm then
    drawAt(p, img("confirmationpanel.png"), CONFIRM_AT[1], CONFIRM_AT[2], 187)
    local lines = p.confirm.lines
    for k, line in ipairs(lines) do
      text(p, line, 93, CONFIRM_TEXT_Y + (k - (#lines + 1) / 2) * 10, "mid", 8, "white")
    end
    local x, y = mouseAt(p)
    drawAt(p, img(inside(buttonRect(YES), x, y) and "yeshover.png" or "yes.png"), YES[1], YES[2], YES[4])
    drawAt(p, img(inside(buttonRect(NO), x, y) and "nohover.png" or "no.png"), NO[1], NO[2], NO[4])
  end
end

-- ACTIONS (each saves at once)

local function click() pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1) end

local function saveMain()
  saveData({netlist = self.netlist, pins = self.pins, wiring = self.wiring, nodeNames = self.nodeNames})
end

-- Gives the Main part the highlighted number.
local function selectNumber(p)
  local part = self.netlist[p.pos]
  local row = p.pick and p.rows[p.pick]
  if not (part and row) or part.node == row.node then return end
  part.node = row.node
  saveMain()
  p.help = "This node is now "..row.number
end

local function openNaming(p)
  local row = p.pick and p.rows[p.pick]
  if not row then return end
  p.naming = {row = p.pick, text = (self.nodeNames or {})[row.key] or ""}
  p.help = nil
end

-- Saves the typed name (empty clears it).
local function saveName(p)
  local naming = p.naming
  p.naming = nil
  local row = naming and p.rows[naming.row]
  if not row then return end
  local name = naming.text:match("^%s*(.-)%s*$")
  local names = self.nodeNames or {}
  if (names[row.key] or "") == name then return end
  names[row.key] = name ~= "" and name or nil
  self.nodeNames = names
  saveMain()
  editorLog("nodenames", {node = row.node, kind = p.dir})
  p.help = name ~= "" and "Named "..row.number.." "..name or "Cleared the name of "..row.number
  pane.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
end

local function transmit(p)
  local part = self.netlist[p.pos]
  local row = p.pick and p.rows[p.pick]
  if not (part and row) or isLink(p, row) then return end
  if p.multi then
    part.remoteName, part.cat, part.matches = row.name, row.cat, nil
  else
    -- (targetName: the node's name, shown where the node is not in reach,
    -- as in the Pilec on another world)
    part.remotePos, part.cat, part.targetName = row.pos, row.cat, row.name
  end
  saveData()
  p.help = "Transmitted "..row.name
end

local function unlink(p)
  local part = self.netlist[p.pos]
  if not part then return end
  if p.multi then
    part.remoteName, part.cat, part.matches = nil, nil, nil
  else
    part.remotePos, part.cat, part.targetName = nil, nil, nil
  end
  saveData()
  p.help = "Unlinked: INVALID until linked again"
end

local function press(p, name)
  if not canPress(p, name) then return end
  p.held = name
  click()
  if name == "rename" then openNaming(p)
  elseif name == "select" then selectNumber(p)
  elseif name == "transmit" then transmit(p)
  elseif name == "unlink" then
    p.confirm = {about = "unlink", lines = {"Unlink this node?", "It will be INVALID", "until linked again."}}
  end
end

-- The left button let go: a drag or a press ends.
function nodePopupRelease()
  local p = self.nodePopup
  if p then p.drag, p.held = nil, nil end
end

-- A left click while the window is open. Always true: the window takes
-- every click, wherever it lands.
function nodePopupClick()
  local p = self.nodePopup
  if not p then return false end
  local x, y = mouseAt(p)

  if p.confirm then
    if inside(buttonRect(YES), x, y) then
      p.confirm = nil
      click()
      unlink(p)
    elseif inside(buttonRect(NO), x, y) then
      p.confirm = nil
      click()
    end
    return true
  end

  -- outside the window: close (a name being typed is dropped)
  if x < 0 or x >= WIN_W or y < 0 or y >= WIN_H then
    click()
    closeNodePopup()
    return true
  end

  if inside(closeRect(), x, y) then
    click()
    closeNodePopup()
    return true
  end

  for _, name in ipairs(p.main and MAIN_BUTTONS or REMOTE_BUTTONS) do
    if inside(buttonRect(BUTTONS[name]), x, y) then
      press(p, name)
      return true
    end
  end

  -- anything but a button or the strip drops a name being typed
  if not inside(STRIP, x, y) then p.naming = nil end

  if inside(HEADER, x, y) then
    p.drag = {kind = "window", x = mouse.x - p.dx, y = mouse.y - p.dy}
    return true
  end

  local m = scrollInfo(p)
  if m.scrollable and inside(LIST.bar, x, y) then
    if inside(m.thumb, x, y) then
      p.drag = {kind = "thumb", grab = y - m.thumb[2]}
    else
      -- the track pages toward the click
      local step = y < m.thumb[2] and -NODE_POPUP_MAX_ROWS or NODE_POPUP_MAX_ROWS
      p.scroll = math.max(0, math.min(p.scroll + step, m.last))
      pane.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
    end
    return true
  end

  for j = 1, NODE_POPUP_MAX_ROWS do
    if inside(rowRect(j), x, y) then
      local i = p.view[p.scroll + j]
      if i and p.rows[i].locked then
        p.help = "Protected by a force field"
        pane.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
      elseif i then
        p.pick, p.help = i, nil
        pane.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
      end
      return true
    end
  end
  return true
end

-- A key while the window is open. Every key stops here.
function nodePopupKey(key)
  local p = self.nodePopup
  if not p then return end
  if p.confirm then
    if key == "return" or key == "enter" then
      p.confirm = nil
      unlink(p)
    elseif key == "escape" or key == "esc" then
      p.confirm = nil
    end
    return
  end
  if key == "escape" or key == "esc" then
    if p.naming then p.naming = nil else closeNodePopup() end
    return
  end
  local typed = #key == 1 and NODE_NAME_CHARS:find(key, 1, true)

  if p.naming then
    if key == "return" or key == "enter" then
      saveName(p)
    elseif key == "backspace" then
      p.naming.text = p.naming.text:sub(1, -2)
    elseif typed and #p.naming.text < NODE_NAME_MAX then
      p.naming.text = p.naming.text..key
    end
    return
  end

  local moves = {up = -1, down = 1, pageup = -NODE_POPUP_MAX_ROWS, pagedown = NODE_POPUP_MAX_ROWS,
    home = -math.huge, ["end"] = math.huge}
  if moves[key] then
    if #p.view == 0 then return end
    local at = 1
    for j, i in ipairs(p.view) do if i == p.pick then at = j end end
    if p.pick then
      local target = at + moves[key]
      at = target < 1 and 1 or (target > #p.view and #p.view or target)
    end
    -- (greyed-out nodes are stepped over)
    local dir = moves[key] < 0 and -1 or 1
    while p.view[at] and p.rows[p.view[at]].locked do
      at = at + dir
    end
    if not p.view[at] then return end
    p.pick, p.help = p.view[at], nil
    showNodePopupRow()
    return
  end

  -- Enter presses Select or Transmit
  if key == "return" or key == "enter" then
    local b = p.main and "select" or "transmit"
    if canPress(p, b) then press(p, b) p.held = nil end
    return
  end

  if p.main then
    if p.pick and (typed or key == "backspace") then
      -- typing names the highlighted number
      openNaming(p)
      if typed then p.naming.text = (p.naming.text..key):sub(1, NODE_NAME_MAX)
      else p.naming.text = p.naming.text:sub(1, -2) end
    end
    return
  end

  if key == "backspace" then
    p.search = p.search:sub(1, -2)
  elseif typed and #p.search < 24 then
    p.search = p.search..key
  else
    return
  end
  filterNodePopup()
  p.scroll = 0
  showNodePopupRow()
end
