function init()
  storage.style = storage.style or 1
  storage.timer = storage.timer or 0
  self.interval = config.getParameter("interval")
  if self.interval > 5 then
    self.interval = self.interval/66
  end
  output(storage.state or false)
  onNodeConnectionChange()
end

function output(state)
  if storage.state ~= state then
    storage.state = state
    object.setAllOutputNodes(state)
    setAnimation(state)
  end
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
  setAnimation()
end

function onNodeConnectionChange()
  if string.find(object.name(),"foundry") then
    self.connected = true
  else
    self.connected = object.isInputNodeConnected(0) or object.isOutputNodeConnected(0)
  end
  object.setInteractive(not self.connected)
  setAnimation(storage.state)
end

function update(dt)
  if (not object.isInputNodeConnected(0)) or object.getInputNodeLevel(0) then
    if storage.timer <= 0 then
      storage.timer = self.interval + storage.timer
      output(not storage.state)
    else
      storage.timer = storage.timer - dt
	end
  else
    storage.timer = 0
    output(false)
  end
end
