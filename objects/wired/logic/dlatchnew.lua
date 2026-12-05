function init()
  if not storage.style then 
    storage.style = 1
    animator.setGlobalTag("style","default")
  end
  if storage.state == nil then
    output(false)
  else
    output(storage.state)
  end
  onNodeConnectionChange()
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
  setAnimation(storage.state)
end

function onNodeConnectionChange()
  self.connected = object.isInputNodeConnected(0) or object.isInputNodeConnected(1) or object.isOutputNodeConnected(0)
  object.setInteractive(not self.connected)
  setAnimation(storage.state)
end

function output(state)
  if storage.state ~= state then
    storage.state = state
    object.setAllOutputNodes(state)
    setAnimation(state)
  end
end

function update(dt)
  if object.getInputNodeLevel(1) then
    output(object.getInputNodeLevel(0))
  end
end
