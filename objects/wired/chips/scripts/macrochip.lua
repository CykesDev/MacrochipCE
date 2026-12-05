require "/scripts/rect.lua"
require "/scripts/vec2.lua"
-- SUI scripts
require "/scripts/Storm_UI/table.lua"
-- Macrochip scripts
require "/objects/wired/chips/scripts/components.lua"
require "/objects/wired/chips/scripts/remotenodes.lua"
require "/objects/wired/chips/scripts/logicgates.lua"
require "/objects/wired/chips/scripts/pins.lua"

-- Reads a setting from /macrochipce.config, falling back to a default if the
-- file or the setting is missing.
function getSetting(name, default)
  local ok, settings = pcall(root.assetJson, "/macrochipce.config")
  if ok and type(settings) == "table" and settings[name] ~= nil then
    return settings[name]
  end
  return default
end

function init()
  self.sleepEnabled = getSetting("sleepEnabled", false)
  self.pos = table.concat({math.floor(object.position()[1]),",",math.floor(object.position()[2])})
  object.setUniqueId("MChip"..self.pos)
  --sb.logInfo(object.uniqueId())
  local worldMacrochips = world.getProperty("Macrochips",{})
  worldMacrochips[self.pos] = {}
  world.setProperty("Macrochips",worldMacrochips)
  --sb.logInfo("world property: Macrochips = "..sb.printJson(world.getProperty("Macrochips")))
  if not storage.state then
    storage.state = {}
    for i=1,object.inputNodeCount() do storage.state[i] = false end
	local savedData = config.getParameter("savedData")
	if savedData then
	  storage.netlist = savedData.netlist or {}
      if savedData.wireData then
        storage.wireData = savedData.wireData
      else
        storage.pins = savedData.pins or {}
        storage.wiring = savedData.wiring or {}
      end
	  storage.labelData = savedData.labelData or {}
	  storage.circuitName = savedData.circuitName or randCircuitName()
	  storage.hide,storage.camo = savedData.hide or false, savedData.camo or false
      storage.skin = savedData.skin or "default"
	else
	  storage.netlist, storage.pins, storage.wiring, storage.labelData = {},{},{},{}
	  storage.hide,storage.camo = false,false
      storage.hide,storage.camo = false,false
      storage.skin = "default"
	  storage.circuitName = randCircuitName()
	end
  end
  storage.pane = storage.pane or {width = 500, height = 350}

  self.mainInputs = storage.state
  self.mainOutputs = {}
  if object.inputNodeCount() > 1 then
    for o=1, object.outputNodeCount() do self.mainOutputs[o] = false end
  end
  getInputs()
  getWorldRemoteInputs()
  getWorldRemoteOutputs()

  self.netlist = storage.netlist

  -- data management
  message.setHandler("saveData", function(_,_,data)
    saveData(data)
  end)
  message.setHandler("uploadData", function(_,_,init)
    return uploadData(init or false)
  end)

  -- inputs / remote nodes
  message.setHandler("getInputs", function(_,_)
    local data = { mainInputs = self.mainInputs }
    if self.remotesChanged then
      data.remoteOutputs,data.remoteInputs = self.remoteOutputs,self.remoteInputs
      self.remotesChanged = false
    end
    return data
  end)
  message.setHandler("getWorldRemoteInputs", function(_,_)
    getWorldRemoteInputs()
  end)
  message.setHandler("removeRemoteInput", function(_,_, pos)
    removeRemoteInput(pos)
  end)
  message.setHandler("getWorldRemoteOutputs", function(_,_)
    getWorldRemoteOutputs()
  end)
  message.setHandler("removeRemoteOutput", function(_,_,pos)
    removeRemoteOutput(pos)
  end)

  -- Convert from old wireData to new pins format
  if not storage.pins then
    self.wireData = storage.wireData
    setPins(true)
  else
    self.pins = storage.pins
    setWiring()
  end
  storage.pins, storage.wiring = self.pins, self.wiring
  storage.wireData,self.wireData = nil,nil

  -- set initial appearance/description
  matSpaces()
  setMacrochipAnim()
  camoflague()
end

-- Sleep (experimental, off unless "sleepEnabled" is true in macrochipce.config):
-- once a whole tick changes nothing, the circuit has settled and every later
-- tick would compute the same result, so evaluation stops until something
-- outside the circuit changes (a main input, or an edit). Chips that read
-- remote inputs stay awake, since those have no wake signal.
function wake()
  self.awake = true
end

function update(dt)
  if self.awake ~= false then
    calcNetlist(dt)
  end
end

function die()
  local objName, chipName = "macrochip", "Macrochip"
  if object.inputNodeCount() <= 1 then objName, chipName = "remotemacrochip","Remote Macrochip" end
  if object.inputNodeCount() == 2 then objName, chipName = "minimacrochip", "Minimacrochip" end
  if object.inputNodeCount() == 12 then objName, chipName = "megamacrochip", "Megamacrochip" end
  if next(storage.netlist) then
    local circuitNamed = ""
    if storage.circuitName ~= "" then circuitNamed = " Holds circuit data titled ^darkcyan;"..storage.circuitName.."^white;." end
    local shortdesc, desc = "Programmed "..chipName, "A ^darkcyan;programmed^white; "..(chipName == "Megamacrochip" and "oversized " or "")..chipName.."."..circuitNamed
    if object.inputNodeCount() <= 1 then shortdesc = "Prog. Remote Macrochip" end
    if object.inputNodeCount() == 2 then shortdesc = "Prog. Minimacrochip" end
    if object.inputNodeCount() == 12 then shortdesc = "Prog. Megamacrochip" end
    world.spawnItem(objName,object.position(),1,{
      shortdescription = shortdesc, description = desc,
      savedData = {
        netlist = storage.netlist,
        pins = storage.pins,
        wiring = storage.wiring,
        labelData = storage.labelData,
        circuitName = storage.circuitName
      }
    })
  else
    world.spawnItem(objName,object.position(),1)
  end

  local worldMacrochips = world.getProperty("Macrochips",{})
  worldMacrochips[self.pos] = nil
  world.setProperty("Macrochips",worldMacrochips)
end

function onInteraction()
  local chipName = ""
  if object.inputNodeCount() <= 1 then chipName = "REMOTE " end
  if object.inputNodeCount() == 2 then chipName = "MINI" end
  if object.inputNodeCount() == 12 then chipName = "MEGA" end
  local paneSize = storage.pane.width.."x"..storage.pane.height

  local interactionConfig = {
    gui = {
      background = {
        zlevel = 0,
        type = "background",
        fileHeader = "/objects/wired/chips/console/consoleheader"..paneSize..".png",
        fileBody = "/objects/wired/chips/console/consolebody"..paneSize..".png",
        fileFooter = "/objects/wired/chips/console/consolefooter"..paneSize..".png"
      },
      windowtitle = {
        type = "title",
        title = chipName.."MACROCHIP",
        subtitle = "Virtual Circuitry",
        position = {0, (storage.pane.height-29)*2},
        icon = {
          type = "image",
          file = "/objects/wired/chips/console/macrochipicon.png",
          position = {0, -20},
        }
      },
      mainCanvas = {
        zlevel = 2,
        type = "canvas",
        rect = {1, 35, storage.pane.width+1, storage.pane.height+35},
        captureMouseEvents = true,
        captureKeyboardEvents = true
      },
      close = {
        zlevel = 2,
        type = "button",
        base = "/interface/x.png",
        hover = "/interface/xhover.png",
        pressed = "/interface/xpress.png",
        callback = "close",
        position = {storage.pane.width-20, storage.pane.height+44}
      }
    },
    canvasClickCallbacks = { mainCanvas = "canvasClickEvent" },
    canvasKeyCallbacks = { mainCanvas = "canvasKeyEvent" },
    scriptWidgetCallbacks = { "test" },
    scripts = {
      "/objects/wired/chips/scripts/console.lua"
    },
    scriptDelta = 1,
  }
  return {"ScriptPane", interactionConfig}
end

function getInputs()
  self.mainInputs = {}
  for i = 1, object.inputNodeCount() do
    self.mainInputs[i] = object.getInputNodeLevel(i-1) or false
  end
end

function onInputNodeChange(args)
  self.mainInputs[args.node+1]=args.level
  wake()
end

function usesRemoteInputs()
  for _, part in pairs(self.netlist or {}) do
    if part.name == "remoteinput" or part.name == "multiremoteinput" then
      return true
    end
  end
  return false
end

function saveData(data)
  for key in pairs(data) do
    storage[key] = data[key]
  end
  self.remotesChanged = true
  self.netlist = storage.netlist
  self.pins = storage.pins
  self.wiring = storage.wiring
  if data.netlist or data.skin then
    setMacrochipAnim()
  end
  if type(data.hide) == "boolean" then
    if storage.hide then storage.camo = false end
    setMacrochipAnim()
    camoflague()
  end
  if type(data.camo) == "boolean" then
    if storage.camo then storage.hide = false end
    setMacrochipAnim()
    camoflague()
  end
  wake()
end

function uploadData(init)
  local data = {
    netlist = storage.netlist,
    pins = storage.pins,
    wiring = storage.wiring,
    labelData = storage.labelData,
    mainInputs = self.mainInputs,
    circuitName = storage.circuitName,
    hide = storage.hide,
    camo = storage.camo,
    skin = storage.skin
  }
  if init then data.pane = storage.pane end
  return data
end

function calcNetlist(dt)
  self.worldRemoteInputs = world.getProperty("RemoteInputs",{})
  for o = 1,#self.mainOutputs do
    self.mainOutputs[o] = false
  end
  self.ROutsUsed = {}
  local previousOutputs = self.lastMainOutputs or {}
  local changed = netlistCalculation(dt)
  for o = 1,#self.mainOutputs do
    if self.mainOutputs[o] ~= previousOutputs[o] then changed = true end
  end
  self.lastMainOutputs = {table.unpack(self.mainOutputs)}
  self.awake = (not self.sleepEnabled) or changed or usesRemoteInputs()
  self.remotesChanged = false
  for o = 1,#self.mainOutputs do
    object.setOutputNodeLevel(o-1,self.mainOutputs[o])
  end

  for pos in pairs(self.ROutsUsed) do
    local remoteOutput = self.remoteOutputs[pos]
    if remoteOutput.newState ~= remoteOutput.prevState then
      setRemoteOutput(table.concat({"ROut",pos}),remoteOutput.newState)
      self.remoteOutputs[pos].prevState = remoteOutput.newState
    end
    remoteOutput.newState = nil
  end
end

function camoflague()
  matSpaces()
  object.setMaterialSpaces(storage.camo and self.camoflagued or self.uncamoflagued)
end

function matSpaces()
  local spaces = object.spaces()
  local pos = entity.position()
  self.camoflagued = {}
  self.uncamoflagued = {}
  for i, space in ipairs(spaces) do
    local mat = world.material(vec2.add(pos, space), "background")
    if not mat then mat = "metamaterial:empty" end
    table.insert(self.camoflagued,{space,mat})
    table.insert(self.uncamoflagued,{space,"metamaterial:empty"})
  end
end

function setMacrochipAnim()
  animator.setGlobalTag("skin",storage.skin)
  local chipname = "macrochip"
  if object.outputNodeCount() <= 1 then chipname = "remote macrochip" end
  if object.outputNodeCount() == 2 then chipname = "minimacrochip" end
  if object.outputNodeCount() == 12 then chipname = "megamacrochip"
    animator.setGlobalTag("facing",object.direction() == -1 and "left" or "right")
  end
  if not storage.camo then
    if next(storage.netlist) and next(storage.wiring) then
      local working = "working"
      if self.skin == "avali" or self.skin == "avian" or (object.outputNodeCount() == 12 and self.skin == "station") then
        working = "working6"
      end
      animator.setAnimationState("chipState", storage.hide and "hidden" or working)
      local descEnd = storage.circuitName ~= "" and ", running circuitry titled ^darkcyan;"..storage.circuitName.."^white;." or "."
      object.setConfigParameter("description","A programmed "..chipname..descEnd)
      object.setConfigParameter("glitchDescription","Pleased. A programmed "..chipname..descEnd)
      object.setConfigParameter("floranDescription","A "..chipname.." is doing ssmart circuit ssstuff"..descEnd)
      object.setConfigParameter("retainObjectParametersInItem",true)
    else
      animator.setAnimationState("chipState", storage.hide and "hidden" or "idle")
      object.setConfigParameter("description","A programmable "..chipname..".")
      object.setConfigParameter("glitchDescription","Pleased. A programmable "..chipname..".")
      object.setConfigParameter("floranDescription","A macrochip for doing ssmart circuit ssstuff.")
      object.setConfigParameter("retainObjectParametersInItem",false)
    end
  else
    object.setConfigParameter("description","This wall conceals a "..chipname..".")
    object.setConfigParameter("glitchDescription","Pleased. A "..chipname.." has been hidden behind this wall.")
    object.setConfigParameter("floranDescription","A "..chipname.." for ssmart circuit ssstuff is hidden behind thiss wall.")
    animator.setAnimationState("chipState", "hidden")
  end
end

function setMacrochipAnim()
  animator.setGlobalTag("skin",storage.skin)
  local chipname = "macrochip"
  if object.outputNodeCount() <= 1 then chipname = "remote macrochip" end
  if object.outputNodeCount() == 2 then chipname = "minimacrochip" end
  if object.outputNodeCount() == 12 then chipname = "megamacrochip"
    animator.setGlobalTag("facing",object.direction() == -1 and "left" or "right")
  end
  if not storage.camo then
    if next(storage.netlist) and next(storage.wiring) then
      local working = "working"
      if self.skin == "avali" or self.skin == "avian" or (object.outputNodeCount() == 12 and self.skin == "station") then
        working = "working6"
      end
      animator.setAnimationState("chipState", storage.hide and "hidden" or working)
      local descEnd = storage.circuitName ~= "" and ", running circuitry titled ^darkcyan;"..storage.circuitName.."^white;." or "."
      object.setConfigParameter("description","A programmed "..chipname..descEnd)
      object.setConfigParameter("glitchDescription","Pleased. A programmed "..chipname..descEnd)
      object.setConfigParameter("floranDescription","A "..chipname.." is doing ssmart circuit ssstuff"..descEnd)
      object.setConfigParameter("retainObjectParametersInItem",true)
    else
      animator.setAnimationState("chipState", storage.hide and "hidden" or "idle")
      object.setConfigParameter("description","A programmable "..chipname..".")
      object.setConfigParameter("glitchDescription","Pleased. A programmable "..chipname..".")
      object.setConfigParameter("floranDescription","A macrochip for doing ssmart circuit ssstuff.")
      object.setConfigParameter("retainObjectParametersInItem",false)
    end
  else
    object.setConfigParameter("description","This wall conceals a "..chipname..".")
    object.setConfigParameter("glitchDescription","Pleased. A "..chipname.." has been hidden behind this wall.")
    object.setConfigParameter("floranDescription","A "..chipname.." for ssmart circuit ssstuff is hidden behind thiss wall.")
    animator.setAnimationState("chipState", "hidden")
  end
end

function randCircuitName()
  -- give it a random name XXXXX-XXXXX-XXXXX
  math.randomseed(os.time()*1000) math.random() math.random()
  local name = ""
  local rc = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
  for i=1,15 do
    local rn = math.random(61)
    name = name..string.sub(rc,rn,rn)
    if i == 5 or i == 10 then name =name.."-" end
  end
  return name
end

function getXY(pos)
  x,y = pos:match("([^,]+),([^,]+)")
  return tonumber(x),tonumber(y)
end
