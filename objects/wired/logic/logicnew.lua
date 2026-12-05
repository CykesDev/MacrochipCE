function init()
  self.gates = config.getParameter("gates")
  self.truthtable = config.getParameter("truthtable")
  storage.style = storage.style or 1
  onNodeConnectionChange()
  self.anim = "off"
  setAnimation()
  if string.find(object.name(),"foundry") then object.setInteractive(false) end
end

function output(state)
  if storage.state ~= state then
    storage.state = state
    object.setAllOutputNodes(state)
    setAnimation()
  end
end

function onInteraction()
  storage.style = storage.style + 1
  if storage.style == 7 then storage.style = 1 end
  setAnimation()
end

function setAnimation(state)
  local styles = {"default","service","cool","avian","avali","hidden"}
  animator.setGlobalTag("style",styles[storage.style])
  animator.setAnimationState("switchState", storage.style == 6 and "hidden" or self.anim)
end

function onNodeConnectionChange(args)
  self.connected = false
  for i = 1,object.inputNodeCount() do
    if object.isInputNodeConnected(i-1) then self.connected = true break end
  end
  for o = 1,object.outputNodeCount() do
    if object.isOutputNodeConnected(o-1) then self.connected = true break end
  end
  object.setInteractive(not self.connected)
end

function toIndex(truth)
  return truth and 2 or 1
end

function update(dt)
  if self.gates == 1 then
    local i1 = toIndex(object.getInputNodeLevel(0))
    self.anim = self.connected and i1 or "off"
    output(self.truthtable[i1],i1)
  elseif self.gates == 2 then
    local i1,i2 = toIndex(object.getInputNodeLevel(0)),toIndex(object.getInputNodeLevel(1))
    self.anim = self.connected and table.concat({i1,i2}) or "off"
    output(self.truthtable[i1][i2])
  elseif self.gates == 3 then
    local i1,i2,i3 = toIndex(object.getInputNodeLevel(0)),toIndex(object.getInputNodeLevel(1)),toIndex(object.getInputNodeLevel(2))
    self.anim = self.connected and table.concat({i1,i2,i3}) or "off"
    output(self.truthtable[i1][i2][i3])
  end
end