-- GUI scripts
require "/scripts/Storm_UI/stormGUI.lua"
-- Macrochip scripts
require "/objects/wired/chips/scripts/boardscreen.lua"
--require "/objects/wired/chips/scripts/menuscreen.lua"
require "/objects/wired/chips/scripts/manualscreen.lua"
require "/objects/wired/chips/scripts/components.lua"
require "/objects/wired/chips/scripts/tooltips.lua"
require "/objects/wired/chips/scripts/logicgates.lua"
require "/objects/wired/chips/scripts/wiring.lua"
require "/objects/wired/chips/scripts/labels.lua"
require "/objects/wired/chips/scripts/pins.lua"

function init()
  self.canvas = widget.bindCanvas("mainCanvas")
  self.action,self.selectedComponent,self.ori = "inspect","not",0
  self.main,self.interval = 1,1.0
  self.wireColor = 0
  self.selectedWire = {}
  self.tempLabel = { text = "Label",x = 1,y = 1,backing = "white",color = "black",h = 1 }
  self.screen,self.dir = "board","/objects/wired/chips/console/"
  self.tooltips = true
  self.hint = {timer=0}
  self.position = world.entityPosition(pane.sourceEntity())
  self.remoteIn,self.remoteOut = 1,1
  self.remInputCat,self.remOutputCat = 1,1

  local initialDefaults = {wizard=true,iec=false,greynodes=true}
  local getDefaults = world.sendEntityMessage(player.id(),"getDefaults","macrochip",initialDefaults)
  if getDefaults:finished() and getDefaults:succeeded() then
    self.defaults = getDefaults:result()
    --sb.logInfo("Defaults are :"..sb.printJson(self.defaults))
  else
    --sb.logError("Macrochip could not obtain default settings!")
    self.defaults = initialDefaults
  end

  self.hinted = { jokes = 0 }
  widget.focus("mainCanvas")
end

function update(dt)
  if not self.initialized then initialUpload() return end
  self.canvas:clear()

  if self.lastgrab == nil then
    getInputs = world.sendEntityMessage(pane.sourceEntity(),"getInputs")
    self.lastgrab = getInputs:succeeded()
  elseif not self.lastgrab then
    self.lastgrab = getInputs:succeeded()
  elseif self.lastgrab then
    loadData(getInputs:result())
    self.lastgrab = nil
  end

  if not self.boardLoaded or not self.mainInputs then return end

  mouse.position()
  self.ROutsUsed = {}
  self.worldRemoteInputs = world.getProperty("RemoteInputs",{})
  netlistCalculation(dt)

  if self.screen == "board" then
    drawBoard()
    boardActions()
  elseif self.screen == "menu" then
    drawMenu()
    menuActions()
  elseif self.screen == "manual" then
    drawManual()
  end

  if self.hint.text then
    if not self.hint.timer then self.hint.timer = 0 end
    self.hint.timer = self.hint.timer + dt
    if self.hint.chat and self.hint.timer < 0.5 then self.hint.chat = nil end
    if self.hint.timer > (self.hint.text:len()/30)+1 then self.hint = {} end
  end

  keyboard.repeatKey(dt)
end

function initialUpload()
  if self.uploadingInitialData == nil then
    self.getInitialData = world.sendEntityMessage(pane.sourceEntity(),"uploadData",true)
    self.uploadingInitialData = self.getInitialData:succeeded()
    return
  elseif not self.uploadingInitialData then
    self.uploadingInitialData = self.getInitialData:succeeded()
    return
  elseif self.uploadingInitialData and not self.initialized then
    loadData(self.getInitialData:result())
    setOccupied()
    initBoard()
    self.mainOutputs = {}
      if #self.mainInputs > 1 then
      for o=1,#self.mainInputs do self.mainOutputs[o] = false end
    end
    self.remoteInputs = world.getProperty("RemoteInputs",{})
    self.remoteOutputs = world.getProperty("RemoteOutputs",{})
    sortRemoteInputs()
    sortRemoteOutputs()
    self.paneSize = self.pane.width.."x"..self.pane.height
    self.oldSize, self.newSize = self.pane, self.pane
    self.offset,self.drag = {x = -self.pane.width/2,y = -self.pane.height/2},{x = 0,y = 0}
    self.initialized = true
    SUI.screen.board.element.options_skin.selectedFrame = self.skin
    SUI.screen.board.element.options_winsize.selectedFrame = self.pane.width.."x"..self.pane.height
    SUI.screen.board.element.options_winsize_small.selected = self.pane.width == 400
    SUI.screen.board.element.options_winsize_medium.selected = self.pane.width == 500
    SUI.screen.board.element.options_winsize_large.selected = self.pane.width == 600
    SUI.screen.board.element.options_circuitName.text = self.circuitName ~= "" and self.circuitName or "<No circuit name assigned>"
  end
end

function test()
end

function vcdataEject(alt)
  if self.eject and os.clock() < self.eject then return end
  local circuitNamed = ""
  if self.circuitName ~= "" then circuitNamed = "^darkcyan;["..self.circuitName.."]^white;" end
  local desc = "A read-only datastick from a macrochip.\n"..circuitNamed
  local savedData = {
      circuitName = self.circuitName,
      netlist = self.netlist,
      pins = self.pins,
      wiring = self.wiring,
      labelData = self.labelData
    }
  pane.playSound("/sfx/objects/chest_small_open.ogg",0,0.4)
  world.spawnItem("vcdatastick",self.position,1,{ description = desc, savedData = savedData })
  if alt then
    local vctext = "\nVC Datastick Infomation______________\nIn admin mode,use:\n/spawnitem vcdatastick 1 '{\"description\":"..sb.printJson(desc)..",\"savedData\":"..sb.printJson(savedData).."}'\n"
    sb.logInfo(vctext)
  end
  self.eject = os.clock()+10
end

function canvasKeyEvent(key,isKeyDown)
  keyboard.keyEvent(key,isKeyDown)
end

function canvasClickEvent(pos,button,buttonDown)
  mouse.clickEvent[self.screen](pos,button,buttonDown)
end

function saveData(data)
  local data = data or {netlist = self.netlist, pins = self.pins, wiring = self.wiring}
  world.sendEntityMessage(pane.sourceEntity(),"saveData",data)
end

function loadData(data)
  local name = world.entityName(pane.sourceEntity())
  for key in pairs(data) do
    self[key] = data[key]
  end
  if data.remoteInputs then sortRemoteInputs() end
  if data.remoteOutputs then sortRemoteOutputs() end
end

function dismissed()
  --sb.logInfo("* Macrochip console dismissed.")
  saveData({
             circuitName = entered,
             netlist = self.netlist,
             pins = self.pins,
             wiring = self.wiring,
             labelData = self.labelData,
             pane = self.newSize,
             skin = self.skin,
             hide = self.hide,
             camo = self.camo
           })
end

function sortRemoteInputs()
  self.remoteInputsList = {}
  self.remoteInputCats = {"(All)"}
  for pos in pairs(self.remoteInputs) do
    if type(pos) == "number" then
      self.remoteInputs[pos] = nil
    else
      local cat = self.remoteInputs[pos].cat ~= "" and self.remoteInputs[pos].cat or "(All)"
      table.insert(self.remoteInputsList,{ pos = pos,name = self.remoteInputs[pos].name,cat = cat } )
      if cat and cat ~= "(All)" then
        local subCat = cat:find("/")
        if subCat then
          while subCat do
            table.insert(self.remoteInputCats,cat:sub(1,subCat-1))
            subCat = cat:find("/",subCat+1)
          end
        end
        table.insert(self.remoteInputCats,cat)
      end
    end
  end
  -- sort remote input list
  table.sort(self.remoteInputsList,function(a,b)
  	if a.name ~= b.name then
      return a.name < b.name
  	elseif a.cat ~= b.cat then
      return a.cat < b.cat
    else
      local ax,ay = getXY(a.pos)
      local bx,by = getXY(b.pos)
      if ax ~= bx then return ax < bx end
      return ay < by
    end
  end)
  -- sort remote input categories
  table.sort(self.remoteInputCats)
  for c in ipairs(self.remoteInputCats) do
    local extra = 0
    for cf=c+1,#self.remoteInputCats do
      if self.remoteInputCats[cf] == self.remoteInputCats[c] then
        extra = extra + 1
      else
        for i=extra,1,-1 do
          table.remove(self.remoteInputCats,c+i)
        end
        break
      end
    end
  end
  if self.remInputCat > #self.remoteInputCats then self.remInputCat = #self.remoteInputCats end
  --sb.logInfo("Remote inputs: "..sb.printJson(self.remoteInputsList))
  --sb.logInfo("Remote incats: "..sb.printJson(self.remoteInputCats))
end

function sortRemoteOutputs()
  self.remoteOutputsList = {}
  self.remoteOutputCats = {"(All)"}
  for pos in pairs(self.remoteOutputs) do
    if type(pos) == "number" then
      self.remoteOutputs[pos] = nil
    else
      local cat = self.remoteOutputs[pos].cat ~= "" and self.remoteOutputs[pos].cat or "(All)"
      table.insert(self.remoteOutputsList,{ pos = pos,name = self.remoteOutputs[pos].name,cat = cat } )
      if cat and cat ~= "(All)" then
        local subCat = cat:find("/")
        if subCat then
          while subCat do
            table.insert(self.remoteOutputCats,cat:sub(1,subCat-1))
            subCat = cat:find("/",subCat+1)
          end
        end
        table.insert(self.remoteOutputCats,cat)
      end
    end
  end
  -- sort remote output list
  table.sort(self.remoteOutputsList,function(a,b)
  	if a.name ~= b.name then
      return a.name < b.name
  	elseif a.cat ~= b.cat then
      return a.cat < b.cat
    else
      local ax,ay = getXY(a.pos)
      local bx,by = getXY(b.pos)
      if ax ~= bx then return ax < bx end
      return ay < by
    end
  end)
  -- sort remote output categories
  table.sort(self.remoteOutputCats)
  for c in ipairs(self.remoteOutputCats) do
    local extra = 0
    for cf=c+1,#self.remoteOutputCats do
      if self.remoteOutputCats[cf] == self.remoteOutputCats[c] then
        extra = extra + 1
      else
        for i=extra,1,-1 do
          table.remove(self.remoteOutputCats,c+i)
        end
        break
      end
    end
  end
  if self.remOutputCat > #self.remoteOutputCats then self.remOutputCat = #self.remoteOutputCats end
  --sb.logInfo("Remote outputs: "..sb.printJson(self.remoteOutputsList))
  --sb.logInfo("Remote outcats: "..sb.printJson(self.remoteOutputCats))
end
