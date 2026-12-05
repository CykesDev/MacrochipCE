require "/scripts/Storm_UI/table.lua"

function init()
  self.lock = config.getParameter("lock") or false
  if storage.key then
    if self.lock then
      --[[
      object.setConfigParameter("objectType",nil)
      object.setConfigParameter("tooltipKind",nil)
      object.setConfigParameter("openSounds",nil)
      object.setConfigParameter("closeSounds",nil)
      object.setConfigParameter("uiConfig",nil)
      object.setConfigParameter("slotCount",nil)
      object.setConfigParameter("autoCloseCooldown",nil)
      --]]
      object.setInteractive(false)
    else
      object.setInteractive(false)
      setDescription()
    end
  end
end

function scanFor(itemName)
  local pos = {entity.position()[1]+0.5,entity.position()[2]+0.5}

  local nearbyPlayers = world.playerQuery(pos,3)
  for pc, id in pairs(nearbyPlayers) do
    if world.entityHasCountOfItem(id,itemName) > 0 then return true end
  end

  local nearbyNPCs = world.npcQuery(pos,3)
  for npc, id in pairs(nearbyNPCs) do
    if world.entityHandItem(id,"primary") == itemName or world.entityHandItem(id,"alt") == itemName then return true end
  end

  local nearbyItems = world.itemDropQuery(pos,3)
  for item, id in pairs(nearbyItems) do
    if world.entityName(id) == itemName then return true end
  end

  local nearbyObjects = world.objectQuery(pos,3,{name = itemName, withoutEntityId = entity.id()})
  if next(nearbyObjects) ~= nil then return true end
end

function update(dt)
  if not storage.key then
    local key = world.containerItems(entity.id())
    if not key[1] then
      object.setOutputNodeLevel(0, false)
      animator.setAnimationState("sensorState", "empty")
      object.setInteractive(true)
      return
    end
    item, qty = key[1].name, key[1].count
    world.containerConsume(entity.id(),{name = item, count = qty, data = {}})
    world.spawnItem(item,entity.position(),qty)
    if root.itemConfig(item).config.liquid or root.itemConfig(item).config.materialId then
      animator.playSound("error")
      return
    end
    storage.key = item
    if self.lock then
      sb.logInfo("Should be a lock now")
      --[[
      object.setConfigParameter("objectType",nil)
      object.setConfigParameter("tooltipKind",nil)
      object.setConfigParameter("openSounds",nil)
      object.setConfigParameter("closeSounds",nil)
      object.setConfigParameter("uiConfig",nil)
      object.setConfigParameter("slotCount",nil)
      object.setConfigParameter("autoCloseCooldown",nil)
      --]]
      object.setInteractive(false)
    else
      object.setInteractive(false)
      setDescription()
    end
  elseif not self.lock then
    local found = scanFor(storage.key)
    if found then
      object.setOutputNodeLevel(0, true)
      animator.setAnimationState("sensorState", "on")
    else
      object.setOutputNodeLevel(0, false)
      animator.setAnimationState("sensorState", "off")
    end
  end
end

function onInteraction(args)
  if storage.key and self.lock then
    if world.entityHasCountOfItem(args.sourceId, storage.key) then
      object.setOutputLevel(0, not object.getOutputLevel(0))
      object.setAnimationState("sensorState", object.getOutputLevel(0) and "on" or "off")
      animator.playSound(object.getOutputLevel(0) and "on" or "off")
    else
      animator.playSound("error")
    end
  end
end

function setDescription()
  if self.lock then
    object.setConfigParameter("description","A sensor which locks or unlocks with a specific item.")
    object.setConfigParameter("floranDescription","Thisss locks or unlockss with ssspecific item.")
    object.setConfigParameter("glitchDescription","Curious. A sensor locks or unlocks with a specific item.")
  else
    object.setConfigParameter("description","A sensor which has been set to scan for a specific item.")
    object.setConfigParameter("floranDescription","Thisss turns on when ssspecific item is nearby.")
    object.setConfigParameter("glitchDescription","Curious. A sensor which has been set to scan for a specific item.")
  end
end
