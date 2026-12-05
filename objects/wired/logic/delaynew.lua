function init()
  self.queueSize = math.floor(config.getParameter("delay", 1.0) / script.updateDt() + 0.5)

  self.queue = {}
  for i = 1, self.queueSize do
    self.queue[i] = false
  end
  self.index = 1
  
  if not storage.style then 
    storage.style = 1
    animator.setGlobalTag("style","default")
  end
  onNodeConnectionChange()
  output(false)
end

function setAnimation(state)
  local styles = {"default","service","cool","avian","avali","hidden"}
  animator.setGlobalTag("style",styles[storage.style])
  if storage.style == 6 then
    animator.setAnimationState("switchState", "hidden")
  else
    animator.setAnimationState("switchState", self.connected and (state and "2" or "1") or "off")
  end
end

function onInteraction()
  storage.style = storage.style + 1
  if storage.style == 7 then storage.style = 1 end
  setAnimation(self.state)
end

function onNodeConnectionChange()
  if string.find(object.name(),"foundry") then
    self.connected = true
  else
    self.connected = object.isInputNodeConnected(0) or object.isOutputNodeConnected(0)
  end
  object.setInteractive(not self.connected)
  setAnimation(self.state)
end

function update(dt)
  local delayed = self.queue[self.index]
  if delayed ~= self.state then
    output(delayed)
  end
  self.queue[self.index] = object.getInputNodeLevel(0)

  self.index = self.index % self.queueSize + 1
end

function output(state)
  self.state = state
  object.setOutputNodeLevel(0, state)
  setAnimation(state)
end
