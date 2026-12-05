require "/scripts/rect.lua"

function init()
  self.pos = math.floor(object.position()[1])..","..math.floor(object.position()[2])
  object.setUniqueId("ROut"..self.pos)

  if not storage.original then
    randomName()
    storage.state,storage.hiddenState = false,"visible"
    storage.lit = false
    storage.cat = ""
  end
  setDescriptions()

  animator.setAnimationState("appearance",storage.hiddenState == "visible" and (storage.lit and "lit" or "visible") or "hidden")
  camoflague(storage.hiddenState == "camoflague" and true or false)

  -- output level
  message.setHandler("outputLevel",function(_,_,state)
    object.setOutputNodeLevel(0,state)
    storage.state = state
    --sb.logInfo(storage.name..": I'm being asked to set my state to "..tostring(storage.state).." ("..self.pos..")")
  end)

  -- data management
  message.setHandler("uploadData",function(_,_) return uploadData() end)

  -- Rename
  message.setHandler("changeName",function(_,_,name,cat)
    storage.name,storage.cat = name,cat
    setDescriptions()
    introduce()
    chipMessager()
  end)

  -- change Appearance
  message.setHandler("appearance",function(_,_,hidden,lit)
    storage.hiddenState,storage.lit = hidden,lit
    animator.setAnimationState("appearance",hidden == "visible" and (lit and "lit" or "visible") or "hidden")
    camoflague(hidden == "camoflague" and true or false)
  end)

  --sb.logInfo("I'm "..storage.name.." a remote output and my pos is "..self.pos)
  introduce(true)
  object.setInteractive(true)
end

function update()
  chipMessager(true)
  script.setUpdateDelta(0)
end

function introduce(messager)
  local remoteOutputs = world.getProperty("RemoteOutputs",{})
  remoteOutputs[self.pos] = {pos=self.pos,name=storage.name,cat=storage.cat}
  world.setProperty("RemoteOutputs",remoteOutputs)
  --sb.logInfo("world property: RemoteOutputs = "..sb.printJson(world.getProperty("RemoteOutputs")))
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
      world.sendEntityMessage(chip,"getWorldRemoteOutputs")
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
        value = "EDIT REMOTE OUTPUT"
      },
      imgIcon = {
        type = "image",
        position = {8,124},
        file = "/objects/wired/chips/remotes/output.png"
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
        position = {80,117},hAnchor = "mid",vAnchor = "top",
        centered = true,color = {180,180,180},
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

function uploadData()
  return {name = storage.name,cat = storage.cat,original = storage.original,lit = storage.lit,
          hiddenState = storage.hiddenState,nodeType = "output"}
end

function camoflague(state)
  local mat = state and world.material(object.position(),"background") or "metamaterial:empty"
  object.setMaterialSpaces({{{0,0},mat}})
  setDescriptions(state)
end

function die()
  local remoteOutputs = world.getProperty("RemoteOutputs",{})
  remoteOutputs[self.pos] = nil
  world.setProperty("RemoteOutputs",remoteOutputs)
  local Macrochips = world.getProperty("Macrochips",{})
  for chipPos in pairs(Macrochips) do
    local chip = "MChip"..chipPos
    world.loadUniqueEntity(chip)
    world.sendEntityMessage(chip,"removeRemoteOutput",self.pos)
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
    object.setConfigParameter("description","A remote Output node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("floranDescription","A remote Output node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("glitchDescription","Pleased. A remote Output node named ^darkcyan;"..storage.name.."^white;.")
    object.setConfigParameter("novakidDescription",nil)
    object.setConfigParameter("avaliDescription",nil)
  else
    local mat = world.material(entity.position(),"background")
    local matAsset = root.materialConfig(mat)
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
