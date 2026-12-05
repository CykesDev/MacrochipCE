function init()
  storage.timer = storage.timer or 0
  storage.timerDuration = storage.timerDuration or config.getParameter("duration", 5)

  if not storage.style then storage.style = 1 end
  onNodeConnectionChange()
  updateAnimation()
  object.setInteractive(true)
end

function update(dt)
  if object.getInputNodeLevel(0) then
    storage.timer = storage.timerDuration
  elseif storage.timer > 0 then
    storage.timer = storage.timer - dt
  end
  object.setOutputNodeLevel(0, storage.timer > 0)
  updateAnimation()
end

function onNodeConnectionChange(args)
  if string.find(object.name(),"foundry") then self.connected = true return end
  self.connected = object.isInputNodeConnected(0) or object.isOutputNodeConnected(0)
end

function updateAnimation()
  local styles = {"default","service","cool","avian","avali","hidden"}
  animator.setGlobalTag("style",styles[storage.style])
  if storage.style == 6 then
    animator.setAnimationState("timerState", "hidden")
  elseif storage.timer == storage.timerDuration then
    animator.setAnimationState("timerState", "on"..storage.timerDuration)
  elseif storage.timer > 0 then
    animator.setAnimationState("timerState", "count"..math.ceil(storage.timer))
  else
    animator.setAnimationState("timerState", "off"..storage.timerDuration)
  end
end

function onInteraction(args)
  if self.connected then
    storage.timer = 0
    storage.timerDuration = storage.timerDuration + 1
    if storage.timerDuration > 5 then storage.timerDuration = 1 end
  else
    storage.style = storage.style + 1
    if storage.style == 7 then storage.style = 1 end
  end
end
