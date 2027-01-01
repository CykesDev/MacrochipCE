require "/scripts/rect.lua"
require "/objects/wired/chips/scripts/protection.lua"
require "/objects/wired/chips/scripts/scantext.lua"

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
  -- force field protection changed, or the wall behind a camouflaged or
  -- invisible node did (see protectionWatch in protection.lua)
  message.setHandler("protectionChanged",function()
    -- a camouflaged node also re-copies the wall behind it to its front
    if storage.hiddenState == "camoflague" then camoflague(true) else setDescriptions() end
  end)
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

-- Every change of level is numbered, and the last REMOTE_HISTORY changes
-- kept, in this node's own world property (REMOTE_PROPERTY..pos). Each chip
-- that reads the node remembers the last number it has seen and catches up
-- from the list, so no chip misses a change, however briefly it lasted, and
-- no chip has to be told (see REMOTE INPUT LEVELS in macrochip.lua).
REMOTE_PROPERTY = "MCE.RIn."
REMOTE_HISTORY = 8

-- Bug-report logging ("verboseLog" : true in macrochipce.config), in the
-- same form as the chips' (see mceLog in circuitinfo.lua):
--   [MCE:log] {"src":"remote","e":"change","id":<x,y>,"n":<name>,"seq":<n>,"level":<bool>}
-- "change" is a level change; "record" is the node writing its record
-- without a change (loading, renaming); "removed" is the node being removed.
function remoteLog(event, fields)
  if remoteVerbose == nil then
    remoteVerbose = mceSetting("verboseLog") == true
  end
  if not remoteVerbose then return end
  local line = {src = "remote", e = event, t = math.floor(world.time() * 1000), id = self.pos, n = storage.name}
  for key, value in pairs(fields or {}) do line[key] = value end
  sb.logInfo("[MCE:log] %s", sb.printJson(line))
end

function onInputNodeChange(messager)
  local level = object.getInputNodeLevel(0) == true
  if level ~= storage.state or not storage.seq then
    storage.seq = (storage.seq or 0) + 1
    storage.hist = storage.hist or {}
    table.insert(storage.hist, {s = storage.seq, l = level})
    while #storage.hist > REMOTE_HISTORY do table.remove(storage.hist, 1) end
    remoteLog("change", {seq = storage.seq, level = level})
  else
    remoteLog("record", {seq = storage.seq, level = level, cat = storage.cat})
  end
  storage.state = level
  world.setProperty(REMOTE_PROPERTY..self.pos, {name = storage.name, cat = storage.cat, state = level,
    seq = storage.seq, hist = storage.hist})
  local remoteInputs = world.getProperty("RemoteInputs",{})
  remoteInputs[self.pos] = {pos=self.pos,name=storage.name,cat=storage.cat,state=storage.state}
  world.setProperty("RemoteInputs",remoteInputs)
  --sb.logInfo("world property: RemoteInputs = "..sb.printJson(world.getProperty("RemoteInputs")))
  -- only init passes true: Starbound calls this with a table on every wire
  -- change, which used to message every chip in the world each time
  if messager == true then script.setUpdateDelta(1) end
end

-- Tells the chips that are loaded that the list of remote inputs changed
-- (placed or renamed). Chips are not loaded for it: an unloaded chip reads
-- the list when it next loads.
function chipMessager()
  local Macrochips = world.getProperty("Macrochips",{})
  for chipPos in pairs (Macrochips) do
    world.sendEntityMessage("MChip"..chipPos,"getWorldRemoteInputs")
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
  -- protected: the gate decides (see protection.lua)
  return gatedWindow("remote",interactionConfig)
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
  remoteLog("removed", {seq = storage.seq})
  world.setProperty(REMOTE_PROPERTY..self.pos, nil)
  local remoteInputs = world.getProperty("RemoteInputs",{})
  remoteInputs[self.pos] = nil
  world.setProperty("RemoteInputs",remoteInputs)
  local Macrochips = world.getProperty("Macrochips",{})
  -- loaded chips only (see chipMessager)
  for chipPos in pairs(Macrochips) do
    world.sendEntityMessage("MChip"..chipPos,"removeRemoteInput",self.pos)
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

-- Camouflaged, invisible or protected nodes may say something else (see
-- objectScan in scantext.lua). state is unused: storage.hiddenState says.
function setDescriptions(state)
  self.scanConcealed = scanConcealed()
  local camo = storage.hiddenState == "camoflague"
  local invisible = storage.hiddenState ~= "visible" and not camo
  -- lets the player's protection watch know to follow the wall behind it
  object.setConfigParameter("mceDisguised", camo or invisible)
  local scan = objectScan({kind = "remote", what = "Remote Input Node", camo = camo,
    invisible = invisible, pos = entity.position(), spaces = object.spaces()})
  if type(scan) == "table" then setScan(scan) return end
  -- the wording is in /racescantext.config (see scantext.lua)
  local vars = {type = "Input", name = storage.name, category = storage.cat}
  if scan == "protected" then
    setScan(fillScan(scanSection("remoteProtected"), vars))
    return
  end
  local texts = fillScan(scanSection("remoteNamed"), vars)
  if storage.cat and storage.cat ~= "" then
    local categories = fillScan(scanSection("remoteCategory"), vars)
    for race in pairs(categories) do texts[race] = texts[race] or texts.default end
    for race, text in pairs(texts) do texts[race] = text..(categories[race] or categories.default or "") end
  end
  setScan(texts)
end

function getXY(pos)
  x,y = pos:match("([^,]+),([^,]+)")
  return tonumber(x),tonumber(y)
end
