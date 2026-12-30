-- NODE POP-UP
-- Right-click on a placed Main, Remote or Multi-Remote Input or Output (in
-- Inspect mode) opens this panel over the board. While it is open it takes
-- every click and key, like the Options window.
--
-- Main Input / Main Output: one row per node number the chip has
-- (Minimacrochip 2, Macrochip 4, Megamacrochip 12, Gigamacrochip 16), each a number and that
-- number's name. Click a row to choose its number; click its name box (or
-- just start typing) to name it, up to NODE_NAME_MAX characters. Names
-- belong to node numbers, one per number in the circuit (see NODE NAMES in
-- boardscreen.lua). Accept saves the number and every name; Cancel keeps
-- nothing.
--
-- Remote / Multi-Remote: one row per remote node in reach (a Multi-Remote,
-- which listens to every node of a name, gets one row per name), showing
-- "[Category] Name", where it is from the chip and how many nodes share the
-- name. Typing filters the rows (in the editor only; nothing is sent until
-- Assign). Assign takes the chosen row; Cancel keeps nothing.
--
-- The panel can be dragged by its title, and the list by its scroll bar's
-- thumb. (The mouse wheel never reaches the editor: Starbound gives it to
-- the hotbar.)

NODE_POPUP_PARTS = {maininput = true, mainoutput = true, remoteinput = true, remoteoutput = true,
  multiremoteinput = true, multiremoteoutput = true}
NODE_POPUP_TITLES = {maininput = "MAIN INPUT", mainoutput = "MAIN OUTPUT",
  remoteinput = "REMOTE INPUT", remoteoutput = "REMOTE OUTPUT",
  multiremoteinput = "MULTI-REMOTE INPUT", multiremoteoutput = "MULTI-REMOTE OUTPUT"}
NODE_POPUP_ROW = 13
NODE_POPUP_MAX_ROWS = 10

local BG, EDGE = {14, 36, 72, 240}, {0, 0, 0, 255}
local BOX, HOVER, CHOSEN = {6, 18, 40, 255}, {60, 110, 180, 200}, {90, 150, 230, 230}
local DIM = {150, 150, 150}

-- text cut to fit width pixels, with "..." when cut
local function fitText(text, size, width)
  if hobo.getLength(text, size) <= width then return text end
  while #text > 1 and hobo.getLength(text.."...", size) > width do text = text:sub(1, -2) end
  return text.."..."
end

local function inside(r, x, y)
  return x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4]
end

function openNodePopup(pos)
  local part = self.netlist[pos]
  if not part or not NODE_POPUP_PARTS[part.name] then return end
  local name = part.name
  local p = {pos = pos, part = name, rows = {}, search = "", scroll = 0, dx = 0, dy = 0}
  if name == "maininput" or name == "mainoutput" then
    p.main = true
    p.kind = name == "maininput" and "input" or "output"
    local count = p.kind == "input" and #self.mainInputs or #self.mainOutputs
    p.names = {}
    for key, value in pairs(self.nodeNames or {}) do p.names[key] = value end
    for n = 1, count do
      p.rows[n] = {node = n, number = tostring(p.kind == "output" and n + #self.mainInputs or n),
        key = nodeNameKey(p.kind, n)}
    end
    if count > 0 then p.selected = (part.node >= 1 and part.node <= count) and part.node or 1 end
    p.empty = "This chip has no "..p.kind.." nodes."
  else
    local input = name == "remoteinput" or name == "multiremoteinput"
    local list = (input and self.remoteInputsList or self.remoteOutputsList) or {}
    p.multi = name == "multiremoteinput" or name == "multiremoteoutput"
    local shared = {}
    for _, e in ipairs(list) do shared[e.name] = (shared[e.name] or 0) + 1 end
    local byName = {}
    for _, e in ipairs(list) do
      local cat = (e.cat and e.cat ~= "") and e.cat or "(All)"
      local dist = world.distance({getXY(e.pos)}, self.position)
      local where = math.floor(dist[1])..","..math.floor(dist[2])
      if p.multi then
        -- one row per name; its category if all of them share one
        local row = byName[e.name]
        if row then
          row.count, row.where = row.count + 1, ""
          if row.cat ~= cat then row.cat = "(All)" end
        else
          row = {name = e.name, cat = cat, count = 1, where = where}
          byName[e.name] = row
          p.rows[#p.rows + 1] = row
        end
      else
        p.rows[#p.rows + 1] = {pos = e.pos, name = e.name, cat = cat, count = shared[e.name], where = where}
      end
    end
    for i, row in ipairs(p.rows) do
      row.text = "["..row.cat.."] "..row.name
      if (p.multi and row.name == part.remoteName) or (not p.multi and row.pos == part.remotePos) then
        p.selected = i
      end
    end
    p.empty = "No remote "..(input and "inputs" or "outputs").." in reach."
  end
  self.nodePopup = p
  filterNodePopup()
  showNodePopupRow()
  pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
end

function closeNodePopup()
  self.nodePopup = nil
end

-- The rows that match the search, as indexes into p.rows.
function filterNodePopup()
  local p = self.nodePopup
  local find = p.search:lower()
  p.view = {}
  for i, row in ipairs(p.rows) do
    if find == "" or (row.text or ""):lower():find(find, 1, true) then p.view[#p.view + 1] = i end
  end
end

function nodePopupLayout()
  local p = self.nodePopup
  local width = p.main and 200 or 300
  local maxRows = math.max(3, math.min(NODE_POPUP_MAX_ROWS, math.floor((self.pane.height - 110) / NODE_POPUP_ROW)))
  local shown = math.max(1, math.min(#p.view, maxRows))
  local header = 16 + (p.main and 0 or 16) + 12   -- title, search box, column titles
  local height = header + shown * NODE_POPUP_ROW + 26
  -- centred, then moved by dragging, but never off the editor
  local left = math.floor((self.pane.width - width) / 2) + p.dx
  local bottom = math.floor((self.pane.height - height) / 2) + p.dy
  left = math.max(2, math.min(left, self.pane.width - width - 2))
  bottom = math.max(2, math.min(bottom, self.pane.height - height - 2))
  local right, top = left + width, bottom + height
  local rowsTop = top - header
  local mid = left + width / 2
  local m = {left = left, right = right, top = top, bottom = bottom, width = width,
    rowsTop = rowsTop, rowsBottom = rowsTop - shown * NODE_POPUP_ROW, shown = shown,
    scrollable = #p.view > shown, bar = {right - 12, rowsTop - shown * NODE_POPUP_ROW, right - 4, rowsTop},
    title = {left, top - 16, right, top},
    search = {left + 8, top - 31, right - 8, top - 19},
    ok = {mid - 66, bottom + 6, mid - 6, bottom + 20}, cancel = {mid + 6, bottom + 6, mid + 66, bottom + 20},
    nameBox = left + 44}
  -- the scroll bar's track (between its arrows) and thumb
  local b = m.bar
  m.trackTop, m.trackBottom = b[4] - 10, b[2] + 10
  local track = m.trackTop - m.trackBottom
  m.thumbSize = math.max(6, track * shown / math.max(1, #p.view))
  local thumbTop = m.trackTop - (track - m.thumbSize) * p.scroll / math.max(1, #p.view - shown)
  m.thumb = {b[1] + 1, thumbTop - m.thumbSize, b[3] - 1, thumbTop}
  return m
end

-- While the title or the thumb is held, the panel or the list follows the
-- mouse (called each frame from drawNodePopup).
local function followDrag(p)
  local d = p.drag
  if not d then return end
  if d.kind == "panel" then
    p.dx, p.dy = mouse.x - d.x, mouse.y - d.y
  else
    local m = nodePopupLayout()
    local room = (m.trackTop - m.trackBottom) - m.thumbSize
    local thumbTop = mouse.y - d.grab
    local share = room > 0 and (m.trackTop - thumbTop) / room or 0
    local last = math.max(0, #p.view - m.shown)
    p.scroll = math.max(0, math.min(last, math.floor(share * last + 0.5)))
  end
end

-- The left button let go: a drag ends.
function nodePopupRelease()
  if self.nodePopup then self.nodePopup.drag = nil end
end

-- Keeps the chosen row on screen.
function showNodePopupRow()
  local p = self.nodePopup
  local m = nodePopupLayout()
  local at
  for j, i in ipairs(p.view) do if i == p.selected then at = j end end
  if at then
    if at <= p.scroll then p.scroll = at - 1 end
    if at > p.scroll + m.shown then p.scroll = at - m.shown end
  end
  p.scroll = math.max(0, math.min(p.scroll, #p.view - m.shown))
end

function drawNodePopup()
  local p = self.nodePopup
  if not p then return end
  followDrag(p)
  local m = nodePopupLayout()
  local c = self.canvas
  c:drawRect({m.left - 1, m.bottom - 1, m.right + 1, m.top + 1}, EDGE)
  c:drawRect({m.left, m.bottom, m.right, m.top}, BG)
  hobo.drawText("^shadow;"..NODE_POPUP_TITLES[p.part], (m.left + m.right) / 2, m.top - 8, "mid", "mid", 8, "white")
  local blink = os.clock() % 1 < 0.5
  if not p.main then
    c:drawRect(m.search, BOX)
    if p.search == "" then
      hobo.drawText("^shadow;Type to search"..(blink and "_" or ""), m.search[1] + 3, m.search[2] + 6, "left", "mid", 7, DIM)
    else
      hobo.drawText("^shadow;"..fitText(p.search, 7, m.width - 30)..(blink and "_" or ""),
        m.search[1] + 3, m.search[2] + 6, "left", "mid", 7, "white")
    end
  end
  -- column titles
  local ty = m.rowsTop + 6
  if p.main then
    hobo.drawText("^shadow;Node", m.left + 24, ty, "mid", "mid", 7, DIM)
    hobo.drawText("^shadow;Name", m.nameBox + 3, ty, "left", "mid", 7, DIM)
  else
    hobo.drawText("^shadow;[Category] Name", m.left + 10, ty, "left", "mid", 7, DIM)
    hobo.drawText("^shadow;Position", m.right - 62, ty, "mid", "mid", 7, DIM)
    hobo.drawText("^shadow;Count", m.right - 27, ty, "mid", "mid", 7, DIM)
  end
  -- rows
  if #p.view == 0 then
    local text = #p.rows == 0 and p.empty or "Nothing matches."
    hobo.drawText("^shadow;"..text, (m.left + m.right) / 2, m.rowsTop - NODE_POPUP_ROW / 2, "mid", "mid", 8, DIM)
  end
  local rowRight = m.scrollable and m.right - 14 or m.right - 2
  for j = 1, m.shown do
    local i = p.view[p.scroll + j]
    local row = i and p.rows[i]
    if row then
      local top = m.rowsTop - (j - 1) * NODE_POPUP_ROW
      local bottom, y = top - NODE_POPUP_ROW, top - NODE_POPUP_ROW / 2
      if i == p.selected then
        c:drawRect({m.left + 2, bottom, rowRight, top}, CHOSEN)
      elseif mouse.x >= m.left + 2 and mouse.x <= rowRight and mouse.y >= bottom and mouse.y < top then
        c:drawRect({m.left + 2, bottom, rowRight, top}, HOVER)
      end
      if p.main then
        hobo.drawText("^shadow;"..row.number, m.left + 24, y, "mid", "mid", 8, "white")
        c:drawRect({m.nameBox, bottom + 1, rowRight - 4, top - 1}, BOX)
        local name = p.names[row.key] or ""
        local editing = p.edit == i
        if name == "" and not editing then
          hobo.drawText("^shadow;(no name)", m.nameBox + 3, y, "left", "mid", 7, DIM)
        else
          hobo.drawText("^shadow;"..name..((editing and blink) and "_" or ""), m.nameBox + 3, y, "left", "mid", 8,
            editing and {255, 255, 160} or "white")
        end
      else
        if not row.fit then row.fit = fitText(row.text, 8, m.width - 110) end
        hobo.drawText("^shadow;"..row.fit, m.left + 10, y, "left", "mid", 8, "white")
        hobo.drawText("^shadow;"..row.where, m.right - 62, y, "mid", "mid", 7, {170, 200, 255})
        hobo.drawText("^shadow;x"..row.count, m.right - 27, y, "mid", "mid", 8, row.count > 1 and {255, 220, 120} or "white")
      end
    end
  end
  -- scroll bar: arrows at its ends, a thumb between
  if m.scrollable then
    local b = m.bar
    c:drawRect(b, BOX)
    -- arrows built from rows of pixels
    local mx = (b[1] + b[3]) / 2
    for r = 0, 2 do
      c:drawRect({mx - 3 + r, b[4] - 8 + r, mx + 3 - r, b[4] - 7 + r}, {255, 255, 255, 255})
      c:drawRect({mx - 3 + r, b[2] + 7 - r, mx + 3 - r, b[2] + 8 - r}, {255, 255, 255, 255})
    end
    local held = p.drag and p.drag.kind == "thumb"
    c:drawRect(m.thumb, (held or inside(m.thumb, mouse.x, mouse.y)) and {170, 200, 245, 255} or {120, 160, 220, 255})
  end
  -- buttons
  local okLabel = p.main and "Accept" or "Assign"
  local canOk = p.selected ~= nil
  local function button(r, label, enabled)
    local hover = enabled and inside(r, mouse.x, mouse.y)
    c:drawRect(r, hover and {80, 130, 210, 255} or {40, 80, 140, 255})
    hobo.drawText("^shadow;"..label, (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, "mid", "mid", 8, enabled and "white" or DIM)
  end
  button(m.ok, okLabel, canOk)
  button(m.cancel, "Cancel", true)
end

function acceptNodePopup()
  local p = self.nodePopup
  local part = self.netlist[p.pos]
  local row = p.selected and p.rows[p.selected]
  if not part or not row then closeNodePopup() return end
  if p.main then
    part.node = row.node
    local names = {}
    for key, value in pairs(p.names) do
      value = tostring(value):match("^%s*(.-)%s*$")
      if value ~= "" then names[key] = value end
    end
    self.nodeNames = names
    saveData({netlist = self.netlist, pins = self.pins, wiring = self.wiring, nodeNames = self.nodeNames})
    editorLog("nodenames", {node = row.node, kind = p.kind})
  else
    if p.multi then
      part.remoteName, part.cat, part.matches = row.name, row.cat, nil
    else
      -- (targetName: the node's name, shown where the node is not in reach,
      -- as in the Pilec on another world)
      part.remotePos, part.cat, part.targetName = row.pos, row.cat, row.name
    end
    saveData()
  end
  pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  closeNodePopup()
end

-- A left click while the panel is open. Always true: the panel takes every
-- click, wherever it lands.
function nodePopupClick()
  local p = self.nodePopup
  if not p then return false end
  local m = nodePopupLayout()
  local x, y = mouse.x, mouse.y
  if inside(m.ok, x, y) then
    if p.selected then acceptNodePopup() end
    return true
  end
  if inside(m.cancel, x, y) then
    pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
    closeNodePopup()
    return true
  end
  if inside(m.title, x, y) then
    p.drag = {kind = "panel", x = x - p.dx, y = y - p.dy}
    return true
  end
  if m.scrollable and inside(m.thumb, x, y) and y < m.trackTop and y > m.trackBottom then
    p.drag = {kind = "thumb", grab = y - m.thumb[4]}
    return true
  end
  if m.scrollable and inside(m.bar, x, y) then
    local step
    if y >= m.trackTop then step = -1
    elseif y <= m.trackBottom then step = 1
    else
      -- the track pages toward the click
      step = y > m.thumb[4] and -m.shown or m.shown
    end
    p.scroll = math.max(0, math.min(p.scroll + step, #p.view - m.shown))
    pane.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
    return true
  end
  if x >= m.left and x <= m.right and y < m.rowsTop and y >= m.rowsBottom then
    local j = math.floor((m.rowsTop - y) / NODE_POPUP_ROW) + 1
    local i = p.view[p.scroll + j]
    if i then
      p.selected = i
      p.edit = (p.main and x >= m.nameBox) and i or nil
      pane.playSound("/sfx/interface/actionbar_select.ogg", 0, 1)
    end
  end
  return true
end

-- A key while the panel is open. Every key stops here.
function nodePopupKey(key)
  local p = self.nodePopup
  if not p then return end
  local moves = {up = -1, down = 1, pageup = -NODE_POPUP_MAX_ROWS, pagedown = NODE_POPUP_MAX_ROWS,
    home = -math.huge, ["end"] = math.huge}
  if moves[key] then
    if #p.view == 0 then return end
    local at = 1
    for j, i in ipairs(p.view) do if i == p.selected then at = j end end
    if p.selected then
      local target = at + moves[key]
      at = target < 1 and 1 or (target > #p.view and #p.view or target)
    end
    p.selected, p.edit = p.view[at], nil
    showNodePopupRow()
    return
  end
  if key == "return" or key == "enter" then
    if p.edit then p.edit = nil
    elseif p.selected then acceptNodePopup() end
    return
  end
  local typed = #key == 1 and NODE_NAME_CHARS:find(key, 1, true)
  if p.main then
    -- typing names the chosen row's node
    if not p.edit and p.selected and (typed or key == "backspace") then p.edit = p.selected end
    local row = p.edit and p.rows[p.edit]
    if not row then return end
    local name = p.names[row.key] or ""
    if key == "backspace" then
      name = name:sub(1, -2)
    elseif typed and #name < NODE_NAME_MAX then
      name = name..key
    end
    p.names[row.key] = name ~= "" and name or nil
  else
    if key == "backspace" then
      p.search = p.search:sub(1, -2)
    elseif typed and #p.search < 24 then
      p.search = p.search..key
    else
      return
    end
    filterNodePopup()
    -- keep the choice if it still shows, else take the first match
    local shown = false
    for _, i in ipairs(p.view) do if i == p.selected then shown = true end end
    if not shown then p.selected = p.view[1] end
    p.scroll = 0
    showNodePopupRow()
  end
end
