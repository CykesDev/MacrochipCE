-- Wire drawing

function drawTempWire(x,y)
  local pos = table.concat({x,",",y})
  local nxy = {x*5+2.5-self.offset.x,y*5+2.5-self.offset.y}
  local occupied = boardIsOccupied(x,y)

  local valid
  if occupied and self.pins[pos] then
    local pin = self.pins[pos]
    if self.tempWire.wire and self.tempWire.wire[pos] then
      valid = false
    elseif self.tempWire.mustEndAt == "either" then
      valid = not pin.node
    elseif pin.node then
      valid = pin.node == self.tempWire.mustEndAt
    elseif not pin.node then
      if (isPinRoot(pos) and mustEndAt == "output") or (isPinBranch(pos) and mustEndAt == "input") then
        valid = false
      else
        valid = self.tempWire.mustEndAt ~= "either"
      end
    else
      valid = false
    end
  end

  if valid == nil then
    self.canvas:drawImage(table.concat({self.dir,"components/wirenode.png"}),nxy,1,"white",true)
  elseif valid then
    self.canvas:drawImage(table.concat({self.dir,"components/node_sel.png"}),nxy,1,"white",true)
  else
    self.canvas:drawImage(table.concat({self.dir,"components/wirenode_err.png"}),nxy,1,"white",true)
  end

  -- wire color
  local colors = {{255,0,0,122},{0,255,0,122},{0,255,255,122},{255,255,0,122},{100,0,255,122}}
  local color = colors[self.wireColor+1]
  --if self.tempWire.editWire then color = self.wireData[self.tempWire.editWire].color end
  local red,blue,green,glow = color[1]/2,color[2]/2,color[3]/2,math.abs(math.sin(os.clock()*4))
  local tempcolor = {red+(red*glow),blue+(blue*glow),green+(green*glow),180}

  for point in ipairs(self.tempWire.points) do
    local x1,y1,x2,y2 = getXY(self.tempWire.points[point])
    local xy1,xy2 = {(x1*5)+2.5-self.offset.x,(y1*5)+2.5-self.offset.y}
    if point < #self.tempWire.points then
      x2,y2 = getXY(self.tempWire.points[point+1])
      xy2 = {(x2*5)+2.5-self.offset.x,(y2*5)+2.5-self.offset.y}
      self.canvas:drawImage(self.dir.."components/wirenode.png",xy2,1,"white",true)
    else
      xy2 = nxy
    end
    self.canvas:drawLine(xy1,xy2,tempcolor,6)
    self.canvas:drawLine(xy1,xy2,{255,255,255,122},2)
  end

  local from_x,from_y = getXY(self.tempWire.points[1])
  local from_xy = {(from_x*5)+2.5-self.offset.x,(from_y*5)+2.5-self.offset.y}
  self.canvas:drawImage(self.dir.."components/node_sel.png",from_xy,1,"white",true)
end

function drawWires()
  --sb.logInfo(sb.printJson(self.pins))
  local wireColor = {{255,0,0,122},{0,255,0,122},{0,255,255,122},{255,255,0,122},{100,0,255,122}}
  local changes
  for i in ipairs(self.wiring) do
    local pin = self.wiring[i]
    --sb.logInfo(pin.." = "..sb.printJson(wiring[wire]))
    --sb.logInfo(" self.pins["..pin.."] = "..sb.printJson(self.pins[pin]))
    if not self.pins[pin] then changes = true goto skip end
    --if connections.from and connections.to and not next(connections.from) and not next(connections.to) then
    --  self.pins[pin] = nil changes = true goto skip
    --end
    local connections = self.pins[pin].connections
    if connections.from and next(connections.from) then
      local level = false
      for connection in pairs(connections.from) do
        if not self.pins[connection] then
          connections.from[connection] = nil
          changes = true
        else
          local live = false
          local color = connections.from[connection]
          --sb.logInfo("> "..connection.." = "..sb.printJson(self.pins[connection]))
          if self.pins[connection].level then
            live = true
            level = level or live
          end
          drawWireLine(pin,connection,wireColor[color],live)
        end
      end
      self.pins[pin].level = level
    else
      if not self.pins[pin].node == "output" then self.pins[pin].level = false end
    end
    if self.defaults.greynodes and not self.pins[pin].node and not (self.moveNode and self.moveNode.pos == pin) then
      local x,y = getXY(pin)
      local xy = {(x*5)+2.5-self.offset.x,(y*5)+2.5-self.offset.y}
      self.canvas:drawImage(self.dir.."components/wirenode.png",xy,1,"white",true)
    end
    ::skip::
  end
  if changes then setWiring() end
end

function drawWireLine(pos1,pos2,wireColor,live,drawingWire)
  local x1,y1 = getXY(pos1)
  local x2,y2 = getXY(pos2)
  local clocktest = {os.clock}
  -- draw line
  local moving
  if self.action == "selectedWire" and drawingWire == self.selectedWire[1].wire then
    if (self.selectedWire[1].nodePos == pos1 and self.selectedWire[2].nodePos == pos2) or
       (self.selectedWire[2].nodePos == pos1 and self.selectedWire[1].nodePos == pos2) then
      --local red,blue,green,glow = wireColor[1]/2,wireColor[2]/2,wireColor[3]/2,math.abs(math.sin(os.clock()*4))
      --wireColor = {red+(red*glow),blue+(blue*glow),green+(green*glow),180}
      local n1 = {x1*5+2.5-self.offset.x,y1*5+2.5-self.offset.y}
      local n2 = {x2*5+2.5-self.offset.x,y2*5+2.5-self.offset.y}
      self.canvas:drawImage(table.concat({self.dir,"components/node_sel.png"}),n1,1,"white",true)
      self.canvas:drawImage(table.concat({self.dir,"components/node_sel.png"}),n2,1,"white",true)
    end
  end
  if self.moveNode and (self.moveNode.pos == pos1 or self.moveNode.pos == pos2) then
    local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
    local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
    if self.moveNode.pos == pos1 then
      x1,y1 = board_x,board_y
    elseif self.moveNode.pos == pos2 then
      x2,y2 = board_x,board_y
    end
    local red,blue,green,glow = wireColor[1]/2,wireColor[2]/2,wireColor[3]/2,math.abs(math.sin(os.clock()*4))
    wireColor = {red+(red*glow),blue+(blue*glow),green+(green*glow),180}
    moving = true
  elseif not (self.tempWire and not self.tempWire.editWire) and not live then
    wireColor = {25,25,25,122}
  elseif self.tempWire and (self.tempWire.editWire and self.tempWire.editWire == drawingWire) then
    local colors = {{255,0,0,122},{0,255,0,122},{0,255,255,122},{255,255,0,122},{100,0,255,122}}
    wireColor = colors[self.wireColor+1]
  end
  local xy1 = {(x1*5)+2.5-self.offset.x,(y1*5)+2.5-self.offset.y}
  local xy2 = {(x2*5)+2.5-self.offset.x,(y2*5)+2.5-self.offset.y}
  self.canvas:drawLine(xy1,xy2,wireColor,6)
  self.canvas:drawLine(xy1,xy2,{255,255,255,122},2)
end

function drawIOWire(x,y,level,color)
  -- draw energy lines on main input or output component at x,y
  local wireColor = {25,25,25,122}
  if level then
    local colors = {{255,0,0,122},{0,255,0,122},{0,255,255,122},{255,255,0,122},{100,0,255,122}}
    wireColor = colors[color+1]
  end
  local xo = {-12.5,-0.5,1,3.5,6.0,8.5,10.5,22.5}
  local yo = {2.5,2.5,8.5,-3.5,8.5,-3.5,2.5,2.5}
  for p=1,7 do self.canvas:drawLine({x+xo[p],y+yo[p]},{x+xo[p+1],y+yo[p+1]},wireColor,6) end
  for p=1,7 do self.canvas:drawLine({x+xo[p],y+yo[p]},{x+xo[p+1],y+yo[p+1]},{255,255,255,122},2) end
end

-- Wiring

function startWire(x,y)
  local pointPos = table.concat({x,",",y})
  local occupied = boardOccupied(x,y)
  wizardHint("Wirecolor")

  if not occupied then
    self.dragging,self.endDrag = "board","wiring"
    action("drag")
    return
  elseif component[occupied.byName] then
    -- x,y occupied byName'd component
    if occupied.nodeType and (occupied.nodeType == "output" or occupied.nodeType == "input") then
      if occupied.nodeType == "output" then
        self.tempWire = { points = {pointPos}, mustEndAt = "input", wire = wireConnections(pointPos) }
      else
        self.tempWire = { points = {pointPos}, mustEndAt = "output", wire = wireConnections(pointPos) }
      end
      --sb.logInfo(sb.printJson(self.tempWire))
    else
      pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
      return
    end
  elseif occupied.byName == "node" then
    local mustEndAt = "either"
    if isPinRoot(pointPos) then
      mustEndAt = "output"
    elseif isPinBranch(pointPos) then
      mustEndAt = "input"
    end
    self.tempWire = { points = {pointPos}, mustEndAt = mustEndAt, wire = wireConnections(pointPos) }
    --sb.logInfo(sb.printJson(self.tempWire))
  else
    self.dragging,self.endDrag = "board","wiring"
    action("drag")
    return
  end

  self.action = "laywire"
  pane.playSound("/sfx/tools/wiretool.ogg",0,1)
end

function layWire(x,y)
  local pointPos,mustEndAt = table.concat({x,",",y}),self.tempWire.mustEndAt

  -- check node doesn't already exist in the wire being laid
  if self.tempWire.wire[pointPos] then
    self.hint.text,self.hint.timer = "You can't connect to a node that exists\nin the same wire or two component nodes\n that are already connected.",0
    pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
    return
  end

  local occupied = boardOccupied(x,y)
  -- check if area is occupied by a component
  if occupied then
    if occupied.nodeType then
      if self.tempWire.mustEndAt == "either" or occupied.nodeType == mustEndAt then
        table.insert(self.tempWire.points,pointPos)
        endWire(occupied.nodeType)
        return
      elseif occupied.nodeType ~= mustEndAt then
        self.hint.text = table.concat({"You will have to end this new wire at either\n an ",(mustEndAt == "input" and "^#9696FF;Input" or "^#FF6464;Output"),"^white; node or a suitable wire node."})
        self.hint.timer = 0
      end
      pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
      return
    elseif occupied.byName == "node" then
      if mustEndAt == "either" then
        self.hint.text,self.hint.timer = "You can't connect to this wire grey node from\nanother wires grey node.",0
        pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
        return
      elseif (isPinRoot(pointPos) and mustEndAt == "output") or (isPinBranch(pointPos) and mustEndAt == "input") then
        self.hint.text = table.concat({"That wire node is in a branch ",(mustEndAt ~= "input" and "from" or "to"),"\nmultiple ",(mustEndAt == "input" and "^#9696FF;Inputs" or "^#FF6464;Outputs"),"^white; so you cannot connect\nan ",(mustEndAt ~= "input" and "^#9696FF;Input" or "^#FF6464;Output"),"^white; node to it."})
        self.hint.timer = 0
        pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
        return
      else
        table.insert(self.tempWire.points,pointPos)
        endWire(mustEndAt)
        return
      end
    else
      pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
      return
    end
  elseif not occupied then
    -- area was not occupied so place a 'grey node'
    table.insert(self.tempWire.points,pointPos)
    self.tempWire.wire[pointPos] = "node"
    pane.playSound("/sfx/tools/wiretool.ogg",0,1)
    return
  end
  pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
  return
end

function endWire(ending)
  --sb.logInfo(sb.printJson(self.tempWire))
  --sb.logInfo("Ending wire at an "..ending..".")

  local newWire,color = self.tempWire,self.wireColor + 1
  if ending == "output" then
    newWire.points = SUI.table.reverse(newWire.points)
  end
  local points = newWire.points
  for p in ipairs(points) do
    if not self.pins[points[p]] then
      self.pins[points[p]] = { connections = { from = {}, to = {} } }
    end
    if p > 1       then self.pins[points[p]].connections.from[points[p-1]] = color end
    if p < #points then self.pins[points[p]].connections.to[points[p+1]]   = color end
  end
  pane.playSound("/sfx/tools/wiretool.ogg",0,1)
  self.tempWire = nil
  setWiring()
  -- every edit reaches the chip at once: in Power On the editor shows the
  -- chip's own state, so an unsaved wire would look dead until the next save
  saveData()
  self.action = "wiring"
end

-- Pin/Wire checks

function isPinRoot(pos)
  local pin = self.pins[pos]
  if pin.node then return false end
  local count = 0
  for i in pairs(pin.connections.from) do
    count = count + 1
    if count == 2 then return true end
  end
  for o in pairs(pin.connections.to) do
    if isPinRoot(o) then return true end
  end
  return false
end

function isPinBranch(pos)
  local pin = self.pins[pos]
  if pin.node then return false end
  local count = 0,false
  for o in pairs(pin.connections.to) do
    count = count + 1
    if count == 2 then return true end
  end
  for i in pairs(pin.connections.from) do
    if isPinBranch(i) then return true end
  end
  return false
end

function wireConnections(pos,wire)
  local start = wire == nil
  local wire = wire or {}
  if wire[pos] or not self.pins[pos] then return wire end
  local pin = self.pins[pos]
  wire[pos] = pin.node or "node"
  if pin.node and not start then return wire end
  if pin.connections.from then
    for i in pairs(pin.connections.from) do
      if not wire[i] then wire = wireConnections(i,wire) end
    end
  end
  if pin.connections.to then
    for o in pairs(pin.connections.to) do
      if not wire[o] then wire = wireConnections(o,wire) end
    end
  end
  return wire
end

-- Move pins

function movePins(name,ori,pos,mirror)
  local oldInputPins = self.moveComponent.data.inputPins
  local oldOutputPins = self.moveComponent.data.outputPins
  local newInputPins,newOutputPins = setComponentPins(name,ori,pos,nil,mirror)

  local newPins = {}

  for i in ipairs(oldInputPins) do
    local oldInputPin = self.pins[oldInputPins[i]]
    newPins[newInputPins[i]] = SUI.table.deepcopy(oldInputPin)
  end

  for o in ipairs(oldOutputPins) do
    local oldOutputPin = self.pins[oldOutputPins[o]]
    newPins[newOutputPins[o]] = SUI.table.deepcopy(oldOutputPin)
  end

  for pin in ipairs(oldInputPins) do
    self.pins[oldInputPins[pin]] = nil
  end

  for pin in ipairs(oldOutputPins) do
    self.pins[oldOutputPins[pin]] = nil
  end

  for pin in pairs(newPins) do
    self.pins[pin] = newPins[pin]
  end

  for i in pairs(newInputPins) do
    local pin = newInputPins[i]
    for pos in pairs(self.pins[pin].OC) do
      if self.pins[pos] then self.pins[pos].IC = {} end
    end
  end

  for i in pairs(self.pins) do
    local pin = self.pins[i]
    if pin.connections.to then
      local newTo = {}
      for connection in pairs(pin.connections.to) do
        local check = SUI.table.contains(oldInputPins,connection)
        if check then
          newTo[newInputPins[check]] = pin.connections.to[connection]
        else
          newTo[connection] = pin.connections.to[connection]
        end
      end
      pin.connections.to = newTo
    end
    if pin.connections.from then
      local newFrom = {}
      for connection in pairs(pin.connections.from) do
        local check = SUI.table.contains(oldOutputPins,connection)
        if check then
          newFrom[newOutputPins[check]] = pin.connections.from[connection]
        else
          newFrom[connection] = pin.connections.from[connection]
        end
      end
      pin.connections.from = newFrom
    end
  end
  setWiring()
  return newInputPins,newOutputPins
end

function drawMoveNode(pos,x,y)
  local xy = {(x*5)+2.5-self.offset.x,(y*5)+2.5-self.offset.y}
  if boardIsOccupied(x,y,0,0,getXY(pos)) and pos ~= table.concat({x,",",y}) then
    self.canvas:drawImage(self.dir.."components/wirenode_err.png",xy,1,"white",true)
  else
    self.canvas:drawImage(self.dir.."components/wirenode_sel.png",xy,1,"white",true)
  end
end

function reinsertNode(x,y)
  local reinsertAt = table.concat({x,",",y})
  local occupied = boardIsOccupied(x,y,0,0,self.moveNode.pos)
  if occupied and reinsertAt ~= self.moveNode.pos then
    pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
    return
  elseif reinsertAt == self.moveNode.pos then
    pane.playSound("/sfx/tools/wiretool.ogg",0,1)
    action("move")
    return
  end

  self.pins[reinsertAt],self.pins[self.moveNode.pos] = self.pins[self.moveNode.pos],nil
  local pin = self.pins[reinsertAt]
  if pin.connections.from then
    for connection in pairs(pin.connections.from) do
      self.pins[connection].connections.to[reinsertAt] = self.pins[connection].connections.to[self.moveNode.pos]
      self.pins[connection].connections.to[self.moveNode.pos] = nil
    end
  end
  if pin.connections.to then
    for connection in pairs(pin.connections.to) do
      self.pins[connection].connections.from[reinsertAt] = self.pins[connection].connections.from[self.moveNode.pos]
      self.pins[connection].connections.from[self.moveNode.pos] = nil
    end
  end
  for i in ipairs(self.wiring) do
    if self.wiring[i]==self.moveNode.pos then self.wiring[i]=reinsertAt break end
  end

  pane.playSound("/sfx/tools/wiretool.ogg",0,1)
  setWiring()
  saveData()
  action("move")
end

-- Delete pins

function deletePin(pos)
  if not self.pins[pos] then
    sb.logInfo("*Macrochip: Attempted to delete missing pin.")
    return false
  end

  local connections = self.pins[pos].connections
  local countIn,countOut = 0,0
  local In,Out

  for pin in pairs(connections.from) do
    In,countIn = pin,countIn + 1
    if countIn == 2 then In = nil break end
  end
  for pin in pairs(connections.to) do
    Out,countOut = pin,countOut + 1
    if countOut == 2 then Out = nil break end
  end

  if countIn == 0 and CountOut == 0 then -- Lone ●
    --
  elseif In and Out then --              ○──►──●──►──○
    self.pins[In].connections.to[Out] = connections.to[Out]
    self.pins[Out].connections.from[In] = connections.to[Out]
    self.pins[In].connections.to[pos] = nil
    self.pins[Out].connections.from[pos] = nil
  elseif In and countOut == 0 then --    ○──►──● End
    self.pins[In].connections.to[pos] = nil
  elseif countIn == 0 and Out then --      End ●──►──○
    self.pins[Out].connections.from[pos] = nil
  elseif In and countOut > 1 then --           ┌──►──○
    --                                   ○──►──●──►──○
    -- check In pin isn't a 'root' branch      └──►──○
    if not self.pins[In].node then -- check if In is an actual Input
      local branch = 0
      for pin in pairs(self.pins[In].connections.from) do
        branch = branch + 1
        if branch == 2 then return false end
      end
    end
    -- move connections back
    for Outs in pairs(connections.to) do
      self.pins[In].connections.to[Outs] = connections.to[Outs]
      self.pins[Outs].connections.from[In] = connections.to[Outs]
      self.pins[Outs].connections.from[pos] = nil
    end
    self.pins[In].connections.to[pos] = nil
  elseif countIn > 1 and Out then --         ○──►──┐
    --                                       ○──►──●──►──○
    -- check Out pin isn't a 'leaf' branch   ○──►──┘
    if not self.pins[Out].node then -- check if Out is an actual Output
      local branch = 0
      for pin in pairs(self.pins[Out].connections.to) do
        branch = branch + 1
        if branch == 2 then return false end
      end
    end
    -- move connections forward
    for Ins in pairs(connections.from) do
      self.pins[Ins].connections.to[Out] = connections.from[Ins]
      self.pins[Ins].connections.to[pos] = nil
      self.pins[Out].connections.from[Ins] = connections.from[Ins]
    end
    self.pins[Out].connections.from[pos] = nil
  end

  self.pins[pos] = nil
  return true
end

function deleteInput(pos)
  local connections = self.pins[pos].connections
  if not next(connections.from) then return end
  for pin in pairs(connections.from) do
    local pinConnections = self.pins[pin].connections
    pinConnections.to[pos] = nil
    setPins()
    if pinConnections.from and next(pinConnections.from) and not next(self.pins[pin].connections.to) then deleteInput(pin) end
  end
  self.pins[pos].connections.from = {}
  if connections.from and connections.to then self.pins[pos] = nil end
  return true
end

function deleteOutput(pos)
  local connections = self.pins[pos].connections
  if not next(connections.to) then return end
  for pin in pairs(connections.to) do
    local pinConnections = self.pins[pin].connections
    pinConnections.from[pos] = nil
    setPins()
    if pinConnections.to and next(pinConnections.to) and not next(self.pins[pin].connections.from) then deleteOutput(pin) end
  end
  self.pins[pos].connections.to = {}
  if connections.from and connections.to then self.pins[pos] = nil end
  return true
end

-- UI Pin utilities

function middlePin(pos1,pos2)
  for p1 in pairs(pin1.to) do
    for p2 in pairs(pin2.from) do
      if p1 == p2 then -- found a middle pin
        return p1
      end
    end
  end
  return false
end

function connectedPins(pos1,pos2)
  if self.pins[pos1].node ~= "output" then
    if self.pins[pos1].connections.from[pos2] then return true end
  elseif self.pins[pos1].node ~= "input" then
    if self.pins[pos1].connections.to[pos2] then return true end
  end
end

function deleteMiddlePin(pos1,pos2)
  local middlepin = middlePin(pos1,pos2)
  if middlepin then
    pin1 = self.pins[pos1].connections
    pin2 = self.pins[pos2].connections
    color = pin1.to[p2]
    pin1.to[p2] = nil
    pin1.to[pin2] = color
    pin2.from[p1] = nil
    pin2.from[pin1] = color
  end
end

-- Logger

function wireLog()
  sb.logInfo("\n\n  * WIRE DATA *\n  !\n")
end
