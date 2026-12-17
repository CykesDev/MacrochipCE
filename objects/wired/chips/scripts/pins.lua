-- Setting new pins and board occupied areas

function setPins(setNew)
  self.pins = setNew and {} or self.pins
  for pos in pairs(self.netlist) do
    local comp = self.netlist[pos]
    local oldIn, oldOut = comp.inputPins, comp.outputPins
    self.netlist[pos].inputPos,self.netlist[pos].outputPos = nil,nil
    self.netlist[pos].inputConnection,self.netlist[pos].outputConnection = nil,nil
    if component[comp.name] then
      comp.inputPins, comp.outputPins = setComponentPins(comp.name,comp.ori or 0,pos,setNew,comp.mirror)
      if not setNew then
        addMissingPins(comp, comp.inputPins, oldIn, "input")
        addMissingPins(comp, comp.outputPins, oldOut, "output")
      end
    end
  end
  if self.wireData then sb.logInfo("Translating WireData...") translateWireData() end
  if setNew then setWiring() end
end

-- Parts saved before CE gave them new pins (Enable, Master Reset) have no
-- pin entry for those nodes. Add them, unwired. A pin whose spot changed
-- (the 4-bit Shift Register's E moved) moves too, unless it is wired; a
-- wired one stays where its wires are.
function addMissingPins(part, list, old, kind)
  local def = component[part.name].data
  local levelKey = kind == "input" and "inputLevel" or "outputLevel"
  local dir = kind == "input" and "from" or "to"
  part[levelKey] = part[levelKey] or {}
  for node, new in ipairs(list) do
    local prev = old and old[node]
    local prevPin = prev and prev ~= new and self.pins[prev]
    if prevPin and prevPin.node == kind and prevPin.num == node
        and prevPin.connections and next(prevPin.connections[dir] or {}) then
      list[node] = prev
    elseif not self.pins[new] then
      if prevPin and prevPin.node == kind and prevPin.num == node then self.pins[prev] = nil end
      local level = part[levelKey][node]
      if level == nil then
        level = def[levelKey] and def[levelKey][node] or false
        part[levelKey][node] = level
      end
      if kind == "input" then
        self.pins[new] = {node = "input", num = node, connections = {from = {}}, level = level, OC = {}}
      else
        self.pins[new] = {node = "output", num = node, connections = {to = {}}, level = level, IC = {}}
      end
    end
  end
end

function setWiring()
  self.wiring = {}
  local order = {}

  for pos in pairs(self.pins) do
    local steps,OC = 0,{}
    steps,OC = checkBackwards(pos,steps,OC)
    if steps > 0 then
      self.wiring[#self.wiring+1] = pos
      order[pos]=steps
    end
    if self.pins[pos].node == "input" then
      self.pins[pos].OC = OC
      for outputPos in pairs (self.pins[pos].OC) do
        if not self.pins[outputPos].IC then self.pins[outputPos].IC = {} end
        self.pins[outputPos].IC[pos] = self.pins[pos].OC[outputPos]
      end
    end
  end

  -- sort wire draw order
  table.sort(self.wiring,function(a,b)
    return order[a] < order[b]
  end)
end

-- Mirroring (Shift + Page Up / Page Down) flips a part top to bottom as it
-- is shown, after its rotation; its art is frame ori + 4 of its sheet. Only
-- parts with mirrored art (mirror = true in components.lua) mirror. A
-- mirrored part keeps the cells it covers: its pins flip within them.
function isMirrored(name,mirror)
  return mirror == true and component[name] ~= nil and component[name].mirror == true
end

function partFrame(name,ori,mirror,mode)
  ori = ori or 0
  local comp = component[name]
  if comp and comp.modeFrames then
    -- Columns 5-8 hold a second mode (the Edge Switch's Falling setting).
    -- The art reads the same mirrored, so a mirrored part keeps its frame;
    -- turned on its side, a top-to-bottom flip shows the opposite turn.
    if isMirrored(name,mirror) and (ori == 1 or ori == 3) then ori = (ori + 2) % 4 end
    return ori + (mode and 4 or 0)
  end
  return ori + (isMirrored(name,mirror) and 4 or 0)
end

-- the pin row a mirrored part puts a pin on (rotated area flipped in place)
local function mirrorRow(comp,ori,ny)
  local ax,ay,aw,ah = comp.area()
  if ori == 1 or ori == 3 then ay,ah = ax,aw end
  return 2*ay + ah - ny
end

function setComponentPins(name,ori,pos,setNew,mirror)
  local comp = component[name]
  local flip = isMirrored(name,mirror)
  local cx,cy = getXY(pos)
  local inputPins,outputPins = {},{}
  for node in ipairs(comp.inputPosition) do
    local nx,ny = table.unpack(comp.inputPosition[node])
    if ori ~= 0 then
      if ori == 1 then nx,ny = ny,-nx elseif ori == 2 then nx,ny = -nx,-ny elseif ori == 3 then nx,ny = -ny,nx end
      if type(comp.ori) == "table" then
        nx,ny = nx + comp.ori[ori][1],ny + comp.ori[ori][2]
      end
    end
    if flip then ny = mirrorRow(comp,ori,ny) end
    local npos = table.concat({cx+nx,",",cy+ny})
    inputPins[#inputPins+1] = npos
    if setNew then
      self.pins[npos]={node="input",num=node,connections={from={}},level=comp.data.inputLevel[node],OC={}}
    end
  end
  for node in ipairs(comp.outputPosition) do
    local nx,ny = table.unpack(comp.outputPosition[node])
    if ori ~= 0 then
      if ori == 1 then nx,ny = ny,-nx elseif ori == 2 then nx,ny = -nx,-ny elseif ori == 3 then nx,ny = -ny,nx end
      if type(comp.ori) == "table" then
        nx,ny = nx + comp.ori[ori][1],ny + comp.ori[ori][2]
      end
    end
    if flip then ny = mirrorRow(comp,ori,ny) end
    local npos = table.concat({cx+nx,",",cy+ny})
    outputPins[#outputPins+1] = npos
    local level = false
    if not self.netlist[pos] then
      level = comp.data.outputLevel[node]
    else
      level = self.netlist[pos].outputLevel[node]
    end
    if setNew then
      self.pins[npos]={node="output",num=node,connections={to={}},level=level,IC={}}
    end
  end
  return inputPins,outputPins
end

function checkBackwards(pos,steps,OC)
  local pin = self.pins[pos]
  local connections = pin.connections
  if connections.from then
    steps = steps + 1
    for connection in pairs (connections.from) do
      if not self.pins[connection] then
        pin.connections.from[connection] = nil
        return steps-1,OC
      elseif not self.pins[connection].node then
        steps,OC = checkBackwards(connection,steps,OC)
      elseif self.pins[connection].node == "input" then
        -- invalid connection!
      else
        OC[connection]=steps
      end
    end
  end
  return steps,OC
end

function checkForwards(pos,steps,IC)
  local pin = self.pins[pos]
  local connections = pin.connections
  if connections.to then
    for connection in pairs (connections.to) do
      if not self.pins[connection] then
        pin.connections.to[connection] = nil
        return steps-1,OC
      elseif not self.pins[connection].node then
        steps,IC = checkForwards(connection,steps,IC)
      elseif self.pins[connection].node == "output" then
        -- invalid connection!
      else
        IC[connection]=true
      end
    end
  end
  return steps,IC
end

function setOccupied()
  self.occupied = {}
  for pos in pairs(self.netlist) do
    local name,x,y = self.netlist[pos].name,getXY(pos)
    local compArea = {component[name].area()}
    local ax,ay,aw,ah,ori = compArea[1],compArea[2],compArea[3],compArea[4],self.netlist[pos].ori or 0
    if ori == 1 or ori == 3 then ax,ay,aw,ah = ay,ax,ah,aw end
    self.occupied[pos] = {x+ax,y+ay,aw,ah}
  end
end

-- Translate old WireData format to new pins/wiring format

function translateWireData()
  for w in pairs(self.wireData) do
    -- wire color
    local wire = self.wireData[w]
    local color = wire.color
    local color = table.concat({string.format("%02x",color[1]),string.format("%02x",color[2]),string.format("%02x",color[3]),string.format("%02x",color[4])})
    if     color == "ff00007a" then color = 1
    elseif color == "00ff007a" then color = 2
    elseif color == "00ffff7a" then color = 3
    elseif color == "ffff007a" then color = 4
    elseif color == "6400ff7a" then color = 5
    end
    -- wire points translation
    for p in ipairs(wire.points) do
      --sb.logInfo(sb.printJson(self.wireData[wire].points[p]))
      local p1 = wire.points[p][1]
      local p2 = wire.points[p][2]
      if type(p1)~="table" then
        if not self.pins[p1] then self.pins[p1]={connections={to={},from={}}} end
        if type(p2)~="table" then
          if not self.pins[p2] then self.pins[p2]={connections={to={},from={}}} end
          self.pins[p1].connections.to[p2] = color
          self.pins[p2].connections.from[p1] = color
        else
          for node in pairs(p2) do
            if not self.pins[p2[node]] then self.pins[p2[node]]={connections={to={},from={}}} end
            self.pins[p1].connections.to[p2[node]] = color
            self.pins[p2[node]].connections.from[p1] = color
          end
        end
      else
        if not self.pins[p2] then self.pins[p2]={connections={to={},from={}}} end
        for node in pairs(p1) do
          if not self.pins[p1[node]] then self.pins[p1[node]]={connections={to={},from={}}} end
          self.pins[p1[node]].connections.to[p2] = color
          self.pins[p2].connections.from[p1[node]] = color
        end
      end
    end
  end
end
