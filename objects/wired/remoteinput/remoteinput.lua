require "/scripts/rect.lua"

function init()
  self.pos = math.floor(object.position()[1])..","..math.floor(object.position()[2])
  object.setUniqueId("RIn"..self.pos)

  if not storage.original then
    randomName()
    storage.state,storage.hiddenState = false,"visible"
    storage.lit = false
    storage.cat = ""
  end
  setDescriptions()

  animator.setAnimationState("appearance",storage.hiddenState == "visible" and (storage.lit and "lit" or "visible") or "hidden")
  camoflague(storage.hiddenState == "camoflague" and true or false)

  -- data management
  message.setHandler("uploadData",function(_,_) return uploadData() end)

  -- Rename
  message.setHandler("changeName",function(_,_,name,cat)
    storage.name,storage.cat = name,cat
    setDescriptions()
    onInputNodeChange()
    chipMessager()
  end)

  -- change Appearance
  message.setHandler("appearance",function(_,_,hidden,lit)
    storage.hiddenState,storage.lit = hidden,lit
    animator.setAnimationState("appearance",hidden == "visible" and (lit and "lit" or "visible") or "hidden")
    camoflague(hidden == "camoflague" and true or false)
  end)

  --sb.logInfo("I'm "..storage.name.." a remote input and my pos is "..self.pos)
  onInputNodeChange(true)
  object.setInteractive(true)
end

function update()
  chipMessager()
  script.setUpdateDelta(0)
end

function onInputNodeChange(messager)
  storage.state = object.getInputNodeLevel(0)
  local remoteInputs = world.getProperty("RemoteInputs",{})
  remoteInputs[self.pos] = {pos=self.pos,name=storage.name,cat=storage.cat,state=storage.state}
  world.setProperty("RemoteInputs",remoteInputs)
  --sb.logInfo("world property: RemoteInputs = "..sb.printJson(world.getProperty("RemoteInputs")))
  if messager then script.setUpdateDelta(1) end
end

function chipMessager()
  local Macrochips = world.getProperty("Macrochips",{})
  for chipPos in pairs (Macrochips) do
    local chip = "MChip"..chipPos
    local id = world.loadUniqueEntity(chip)
    if id == 0 then
      Macrochips[chip] = nil
      world.setProperty("Macrochips",Macrochips)
    else
      world.sendEntityMessage(chip,"getWorldRemoteInputs")
    end
  end
end

function onInteraction()
  local interactionConfig = {
    gui = {
      background = {
        zlevel = 0,
        type = "background",
        fileHeader = "/objects/wired/chips/remotes/header.png",
        fileBody = "/objects/wired/chips/remotes/body.png",
        fileFooter = "/objects/wired/chips/remotes/footer.png"
      },
      remoteCanvas = {
        zlevel = 1,
        type = "canvas",
        rect = {1,24,161,165},
        captureMouseEvents = true,
        captureKeyboardEvents = true
      },
      lblTitle = {
        type = "label",
        position = {80,147},hAnchor = "mid",vAnchor = "bottom",
        centered = true,fontSize = 14,
        value = "EDIT REMOTE INPUT"
      },
      imgIcon = {
        type = "image",
        position = {8,124},
        file = "/objects/wired/chips/remotes/input.png"
      },
      lblLit = {
        type = "label",
        position = {75,47},hAnchor = "mid",vAnchor = "bottom",
        color = {180,180,180},
        value = "LIT"
      },
      lblHide = {
        type = "label",
        position = {75,37},hAnchor = "mid",vAnchor = "bottom",
        color = {180,180,180},
        value = "HIDE"
      },
      lblCamo = {
        type = "label",
        position = {75,27},hAnchor = "mid",vAnchor = "bottom",
        color = {180,180,180},
        value = "CAMO"
      },
      lblEnterName = {
        type = "label",
        position = {80,117},hAnchor = "mid",vAnchor = "top",centered = true,
        color = {180,180,180},
        value = "Enter a name for this remote node."
      },
      lblEnterCat = {
        type = "label",
        position = {80,89},hAnchor = "mid",vAnchor = "top",centered = true,
        color = {180,180,180},
        value = "Enter a category type if desired."
      }
    },
    canvasClickCallbacks = {
      remoteCanvas = "canvasClickEvent"
    },
    canvasKeyCallbacks = {
      remoteCanvas = "canvasKeyEvent"
    },
    scripts = {
      "/objects/wired/chips/remotes/remoteconsole.lua"
    },
    scriptDelta = 1,
  }
  return {"ScriptPane",interactionConfig}
end

function camoflague(state)
  local mat = state and world.material(entity.position(),"background") or "metamaterial:empty"
  object.setMaterialSpaces({{{0,0},mat}})
  setDescriptions(state)
end

function uploadData()
  return {name = storage.name,cat = storage.cat,original = storage.original,lit = storage.lit,
          hiddenState = storage.hiddenState,nodeType = "input"}
end

function die()
  local remoteInputs = world.getProperty("RemoteInputs",{})
  remoteInputs[self.pos] = nil
  world.setProperty("RemoteInputs",remoteInputs)
  local Macrochips = world.getProperty("Macrochips",{})
  for chipPos in pairs(Macrochips) do
    local chip = "MChip"..chipPos
    world.loadUniqueEntity(chip)
    world.sendEntityMessage(chip,"removeRemoteInput",self.pos)
  end
end

function randomName()
  local a = {"Alpha","Bravo","Charlie","Delta","Echo","Foxtrot","Gamma","Hotel","India","Juliet","Kilo","Lima","Mike","November",
             "Oscar","Papa","Quebec","Romeo","Sierra","Tango","Uniform","Victor","Whiskey","X-ray","Yankee","Zulu"}
  local b = {"Blue","Red","Green","Yellow","Purple","Orange","Brown"}
  math.randomseed(os.time()*1000) math.random() math.random()
  storage.name = string.format("%s %s %02d",a[math.random(1,26)],b[math.random(1,7)],math.random(1,99))
  storage.original = storage.name
end

function setDescriptions(state)
  if not state then
    object.setConfigParameter("description","A remote Input node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("floranDescription","A remote Input node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("glitchDescription","Pleased. A remote Input node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("novakidDescription",nil)
    object.setConfigParameter("avaliDescription",nil)
  else
    local mat = world.material(entity.position(),"background")
    local matAsset = root.materialConfig(mat)
	sb.logInfo(sb.printJson(matAsset))
    object.setConfigParameter("description",matAsset.config.description.." Though... something seems amiss.")
    if matAsset.novakidDescription then
      object.setConfigParameter("novakidDescription",matAsset.config.novakidDescription.." Something don't sit right with me though.")
    end
    if matAsset.floranDescription then
      object.setConfigParameter("floranDescription",matAsset.config.floranDescription.." Sssomething is odd about it.")
    end
    if matAsset.glitchDescription then
      object.setConfigParameter("glitchDescription",matAsset.config.glitchDescription.." Unsure. Something seems amiss.")
    end
    if matAsset.avaliDescription then
      object.setConfigParameter("avaliDescription",matAsset.config.avaliDescription.." Odd. Something seems... wrong?")
    end
  end
end

function getXY(pos)
  x,y = pos:match("([^,]+),([^,]+)")
  return tonumber(x),tonumber(y)
end
