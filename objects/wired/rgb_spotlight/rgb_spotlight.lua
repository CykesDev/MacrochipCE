function init()
  if storage.state == nil then storage.state = "on" storage.direction = "down" end
  storage.color = {255,255,255}
  self.interactive = config.getParameter("interactive", true)
  object.setInteractive(self.interactive)
  if config.getParameter("inputNodes") then
    processWireInput()
  end
end

function onNodeConnectionChange(args)
  processWireInput()
end

function onInputNodeChange(args)
  processWireInput()
end

function onInteraction(args)
  if not config.getParameter("inputNodes") or not object.isInputNodeConnected(1) then
    setLightState(not storage.state)
  end
end

function processWireInput()
  if object.isInputNodeConnected(1) then
    object.setInteractive(false)
    storage.state = object.getInputNodeLevel(1)
    setLightState(storage.state)
  elseif self.interactive then
    object.setInteractive(true)
  end
  
  local color = (object.getInputNodeLevel(3) and 1 or 0)+(object.getInputNodeLevel(4) and 2 or 0)+(object.getInputNodeLevel(5) and 4 or 0)+1
  -- R-- -G- RG- --B R-B -GB RGB 
  local colors = {{100,100,100},{255,88,88},{88,255,0},{255,230,0},{0,88,255},{255,88,255},{0,230,255},{255,255,255}}
  storage.color = colors[color] 
  animator.setGlobalTag("bulb",color)
  animator.setLightColor("beam", storage.color)
  
  local direction = (object.getInputNodeLevel(0) and 1 or 0)+(object.getInputNodeLevel(2) and 2 or 0)
  if direction == 1 then
    storage.direction = "downleft"
    animator.setLightPosition("beam", {2,1})
    animator.setLightPointAngle("beam", 225)
  elseif direction == 2 then
    storage.direction = "downright"
    animator.setLightPosition("beam", {1,1})
    animator.setLightPointAngle("beam", 315)
  else
    storage.direction = "down"
    animator.setLightPosition("beam", {1.5,1.25})
    animator.setLightPointAngle("beam", 270)
  end    
  animator.setAnimationState("light", storage.direction..(storage.state and "on" or "off"))
end

function setLightState(newState)
  if newState then
    animator.setAnimationState("light", storage.direction.."on")
    object.setSoundEffectEnabled(true)
    if animator.hasSound("on") and newState ~= storage.state then
      animator.playSound("on")
      storage.state = not storage.state
    end
    animator.setLightColor("beam", storage.color)
    animator.setLightActive("beam", true)
  else
    animator.setAnimationState("light", storage.direction.."off")
    object.setSoundEffectEnabled(false)
    if animator.hasSound("off") and newState ~= storage.state then
      animator.playSound("off")
      storage.state = not storage.state
    end
    
    animator.setLightActive("beam", false)
  end

end
