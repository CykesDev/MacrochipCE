-- GUI scripts
require "/scripts/Storm_UI/stormGUI.lua"
-- Macrochip scripts
require "/objects/wired/chips/scripts/boardscreen.lua"
require "/objects/wired/chips/scripts/nodepopup.lua"
--require "/objects/wired/chips/scripts/menuscreen.lua"
require "/objects/wired/chips/scripts/manualscreen.lua"
require "/objects/wired/chips/scripts/components.lua"
require "/objects/wired/chips/scripts/tooltips.lua"
require "/objects/wired/chips/scripts/logicgates.lua"
require "/objects/wired/chips/scripts/wiring.lua"
require "/objects/wired/chips/scripts/labels.lua"
require "/objects/wired/chips/scripts/pins.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"
require "/objects/wired/chips/scripts/protection.lua"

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

  -- Force field protection (see protection.lua): a protected chip opens
  -- view-only, or not at all, as macrochipce.config says. Refused: the
  -- player is told why (unless "hidden"), and nothing is loaded or saved.
  local access = windowAccess(pane.sourceEntity())
  if access == "refuse" or access == "hidden" then
    -- ("hidden": the same, without the message)
    self.refused = true
    editorLog("protected", {result = access})
    if access == "refuse" then player.interact("ShowPopup", {message = PROTECTED_MESSAGE.chip}) end
    pane.dismiss()
    return
  end
  self.readOnly = access == "view"
  if self.readOnly then editorLog("protected", {result = "view only"}) end
  self.remoteIn,self.remoteOut = 1,1
  self.remInputCat,self.remOutputCat = 1,1

  local initialDefaults = {wizard=true,iec=false,iconstyle=0,greynodes=true}
  local getDefaults = world.sendEntityMessage(player.id(),"getDefaults","macrochip",initialDefaults)
  if getDefaults:finished() and getDefaults:succeeded() then
    self.defaults = getDefaults:result()
    --sb.logInfo("Defaults are :"..sb.printJson(self.defaults))
  else
    --sb.logError("Macrochip could not obtain default settings!")
    self.defaults = initialDefaults
  end
  keyboard.setLayout(self.defaults.keyboard)

  self.hinted = { jokes = 0 }
  widget.focus("mainCanvas")
end

function update(dt)
  if self.refused then return end
  if not self.initialized then initialUpload() return end
  self.canvas:clear()

  checkPowerRequest()
  continueSubJob()
  -- Sub-Circuit Datasticks in the inventory: on opening, then once a second
  self.subScanTimer = (self.subScanTimer or 0) - dt
  if self.subScanTimer <= 0 then
    self.subScanTimer = 1
    scanSubCircuits()
  end

  if self.lastgrab == nil then
    -- also the editor's heartbeat: a paused chip powers back on, and the
    -- editor lock is released, if these stop arriving
    getInputs = world.sendEntityMessage(pane.sourceEntity(),"getInputs",player.id(),(self.power or "on") == "on")
    self.lastgrab = getInputs:succeeded()
  elseif not self.lastgrab then
    self.lastgrab = getInputs:succeeded()
  elseif self.lastgrab then
    local data = getInputs:result()
    local live = data.live
    data.live = nil
    if data.mainInputs then
      -- Power On: the chip's own inputs. Paused: inputs hold their levels.
      -- Off: inputs are all off
      if (self.power or "on") == "on" then self.mainInputs = data.mainInputs end
      data.mainInputs = nil
    end
    -- Power On: draw the chip's real state (a report from before a power
    -- change is ignored)
    if live and (self.power or "on") == "on" and self.netlist then
      local unmatched = applyLive(self.netlist, self.pins, live)
      -- a part the editor no longer has, or has replaced, at that spot
      if unmatched > 0 then editorLog("live", {result = "unmatched parts", count = unmatched}) end
    elseif live and live.parts and next(live.parts) then
      editorLog("live", {result = "ignored: power "..tostring(self.power)})
    end
    loadData(data)
    self.lastgrab = nil
  end

  if not self.boardLoaded or not self.mainInputs then return end

  mouse.position()
  self.ROutsUsed = {}
  self.worldRemoteInputs = world.getProperty("RemoteInputs",{})
  -- the editor simulates only while the chip is paused or off; in Power On
  -- it shows the chip's real state
  if (self.power or "on") ~= "on" then previewStep(dt) end

  if self.screen == "board" then
    drawBoard()
    -- the board is locked while a sub-circuit is worked out
    if not self.subJob then boardActions() end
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
    if self.hint.timer > (self.hint.text:len()/30)+1+(self.hint.hold or 0) then self.hint = {} end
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
    registerSubCircuitParts(self.netlist)
    -- parts the mod no longer has go, with their wires; the chip stays off
    -- until it is switched back on
    local removed = removeUnknownParts()
    if #removed > 0 then
      local list = table.concat(removed, ", ")
      sb.logWarn("[MCE] Editor removed %s unknown part(s): %s", #removed, list)
      editorLog("missingparts", {removed = list})
      saveData()
      local text = "^orange;"..#removed.." unknown component"..(#removed == 1 and "" or "s")
        .." removed:^white; "..list.."."
      -- parts whose behaviour changed were held along with the missing ones
      local changed = self.review and self.review.changed
      if changed and #changed > 0 then
        local names = table.concat(partDisplayNames(changed), ", ")
        editorLog("changedparts", {parts = names})
        text = text.." ^orange;Behaviour changed:^white; "..names.." now work"
          ..(#changed == 1 and "s" or "").." differently (see the Manual)."
      end
      self.hint = {text = wrapHint(text.." The chip stays off until you switch it on.", 40),
        timer = 0, hold = changed and #changed > 0 and 9 or 6, always = true}
    elseif self.review and self.review.reason == "changed" then
      -- parts whose behaviour changed (see BEHAVIOUR_CHANGES in circuitinfo.lua)
      local list = table.concat(partDisplayNames(self.review.parts), ", ")
      editorLog("changedparts", {parts = list})
      self.hint = {text = wrapHint("^orange;Behaviour changed:^white; "..list.." now work"
        ..(#self.review.parts == 1 and "s" or "").." differently (see the Manual). The chip stays off until you switch it on.", 40),
        timer = 0, hold = 6, always = true}
    end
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
    self.newDelta, self.newRest = self.updateDelta, self.restInterval
    showTiming()
    SUI.screen.board.element.options_winsize.selectedFrame = self.pane.width.."x"..self.pane.height
    SUI.screen.board.element.options_winsize_small.selected = self.pane.width == 400
    SUI.screen.board.element.options_winsize_medium.selected = self.pane.width == 500
    SUI.screen.board.element.options_winsize_large.selected = self.pane.width == 600
    SUI.screen.board.element.options_circuitName.text = self.circuitName ~= "" and self.circuitName or "<No circuit name assigned>"
  end
end

function test()
end

-- Bug-report logging from the editor (see mceLog in circuitinfo.lua).
function editorLog(event, fields)
  fields = fields or {}
  local pos = self.position or {0, 0}
  fields.id, fields.n = math.floor(pos[1])..","..math.floor(pos[2]), self.circuitName
  mceLog("editor", event, fields)
end

-- E: eject the circuit on a Circuit Datastick (always, as in the original
-- mod). Shift+E: eject it as a Sub-Circuit Datastick (see subcircuit.lua),
-- or say why it cannot be one.
function vcdataEject(asSub)
  if self.eject and os.clock() < self.eject then return end
  if self.subJob then return end
  self.eject = os.clock()+10
  if not asSub then
    ejectDatastick()
    return
  end
  local plan, reason = analyzeSubCircuit(self.netlist, self.pins, self.remoteInputs, self.remoteOutputs)
  if not plan then
    subEjectRefused(reason)
    return
  end
  -- a big circuit is worked out over several frames (see continueSubJob),
  -- from a copy, with the board locked and a progress overlay shown
  local netlist, pins = SUI.table.deepcopy(self.netlist), SUI.table.deepcopy(self.pins)
  self.subJob = coroutine.create(function()
    return subBuildWithinBudget(plan, netlist, pins, 64)
  end)
  self.subJobPlan = plan
  self.subProgress, self.subProgressSpan = nil, nil
  subProgressSet("Reading the circuit", 0)
  continueSubJob()
end

-- Backspace while a sub-circuit is being worked out: stop, eject nothing.
function cancelSubJob()
  if not self.subJob then return end
  self.subJob, self.subProgress, self.subProgressSpan = nil, nil, nil
  self.eject = nil
  pane.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
  editorLog("eject", {item = "none", reason = "cancelled"})
end

function continueSubJob()
  local job = self.subJob
  if not job then return end
  -- as many steps as fit in a few milliseconds each frame, so the editor
  -- stays responsive and the overlay keeps moving
  -- (each step is small; a cap on steps as well as time keeps any one
  -- frame well inside Starbound's limit on how long a script may run)
  local started, resumes = os.clock(), 0
  local ok, result, why
  repeat
    ok, result, why = coroutine.resume(job)
    resumes = resumes + 1
  until not ok or coroutine.status(job) == "dead" or os.clock() - started > 0.006 or resumes >= 12
  if not ok then
    self.subJob, self.subProgress, self.subProgressSpan = nil, nil, nil
    -- (Starbound's own errors arrive as userdata: say what they are)
    local text = type(result) == "string" and result or tostring(result)
    if type(result) == "userdata" then text = "the build ran too long in one go ("..text..")" end
    sb.logError("[MCE] Sub-circuit could not be worked out: %s\n%s", text, (debug and debug.traceback) and debug.traceback(job) or "")
    subEjectRefused("It could not be worked out (see starbound.log).")
    return
  end
  if coroutine.status(job) == "dead" then
    self.subJob, self.subProgress, self.subProgressSpan = nil, nil, nil
    if not result then
      subEjectRefused(why)
      return
    end
    ejectDatastick(result, self.subJobPlan.notes)
  end
end

-- Shift+E on a circuit that cannot be a sub-circuit: nothing is ejected,
-- and the wizard says why.
function subEjectRefused(reason)
  pane.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
  -- nothing came out, so ejecting again need not wait
  self.eject = nil
  self.hint = {text = wrapHint("Not ejected. "..tostring(reason), 40), timer = 0}
  editorLog("eject", {item = "none", reason = reason})
end

function ejectDatastick(sub, notes)
  local savedData = {
      circuitName = self.circuitName,
      netlist = self.netlist,
      pins = self.pins,
      wiring = self.wiring,
      labelData = self.labelData,
      nodeNames = self.nodeNames,
      updateDelta = self.updateDelta,
      restInterval = self.restInterval,
      subLibrary = subPruneLibrary(self.netlist, self.subLibrary)
    }
  if sub then
    -- each Main Input and Output pin keeps its node's name as it is now
    for kind, set in pairs({input = sub.inputs, output = sub.outputs}) do
      for _, pin in ipairs(set) do
        local node = type(pin.key) == "string" and tonumber(pin.key:match("^m(%d+)$"))
        pin.name = node and nodeName(kind, node) or nil
      end
    end
    savedData.subCircuit, savedData.sub = true, sub
    -- the block's layout is worked out once, here, and travels on the stick
    local name = (self.circuitName and self.circuitName ~= "") and self.circuitName or "Unnamed"
    savedData.shape = subShape(sub, name)
  end
  -- a sub-circuit stick keeps only the name and the truth table
  local item, parameters = datastickItem(savedData)
  local desc = parameters.description
  savedData = parameters.savedData
  pane.playSound("/sfx/objects/chest_small_open.ogg",0,0.4)
  world.spawnItem(item,self.position,1,parameters)
  editorLog("eject", {item = item, notes = notes,
    inputs = sub and #sub.inputs or nil, outputs = sub and #sub.outputs or nil,
    operations = sub and sub.operations or nil,
    storage = sub and sub.storage or nil})

  -- the wizard says what came out
  local lines = {sub and "Ejected a ^cyan;Sub-Circuit Datastick^white;." or "Ejected a ^cyan;Circuit Datastick^white;."}
  for _, note in ipairs(notes or {}) do lines[#lines + 1] = note end
  self.hint = {text = wrapHint(table.concat(lines, " "), 40), timer = 0}

  -- with verboseLog on, the stick as an admin command (to share or recreate it)
  if getSetting("verboseLog", false) == true then
    local kind = sub and "Sub-Circuit Datastick" or "Circuit Datastick"
    local vctext = "\n"..kind.." Information______________\nIn admin mode, use:\n/spawnitem "..item.." 1 '{\"description\":"..sb.printJson(desc)..",\"savedData\":"..sb.printJson(savedData).."}'\n"
    sb.logInfo(vctext)
  end
end

-- Breaks hint text into lines of about width characters, at spaces.
function wrapHint(text, width)
  local lines, line = {}, ""
  for word in text:gmatch("%S+") do
    local plain = line:gsub("%^[^;]*;", "")
    if line ~= "" and #plain + 1 + #word:gsub("%^[^;]*;", "") > width then
      lines[#lines + 1] = line
      line = word
    else
      line = line == "" and word or line.." "..word
    end
  end
  if line ~= "" then lines[#lines + 1] = line end
  return table.concat(lines, "\n")
end

function canvasKeyEvent(key,isKeyDown)
  keyboard.keyEvent(key,isKeyDown)
end

function canvasClickEvent(pos,button,buttonDown)
  -- the board is locked while a sub-circuit is being built (the build works
  -- from a copy, so an edit now would silently miss the stick)
  if self.subJob and self.screen == "board" then return end
  mouse.clickEvent[self.screen](pos,button,buttonDown)
end

function saveData(data)
  -- view-only (force field protection): nothing reaches the chip
  if self.readOnly then return end
  -- an edit ends a rest at once, on the chip and in the preview
  self.previewRestUntil, self.previewCounter, self.previewAsleep = nil, 0, false
  self.previewRinging = false
  local data = data or {netlist = self.netlist, pins = self.pins, wiring = self.wiring}
  if data.netlist then withLibrary(data) end
  world.sendEntityMessage(pane.sourceEntity(),"saveData",data)
end

-- Adds the tables the circuit's sub-circuits use (and only those) to data
-- sent to the chip.
function withLibrary(data)
  self.subLibrary = subPruneLibrary(self.netlist, self.subLibrary)
  data.subLibrary = self.subLibrary or {}
  return data
end

function loadData(data)
  local name = world.entityName(pane.sourceEntity())
  for key in pairs(data) do
    self[key] = data[key]
  end
  if type(data.serverSettings) == "table" then
    local libCount = 0
    for _ in pairs(data.subLibrary or {}) do libCount = libCount + 1 end
    editorLog("settings", {from = "chip", tables = libCount,
      subcircuitTableBits = data.serverSettings.subcircuitTableBits,
      subcircuitStorageKB = data.serverSettings.subcircuitStorageKB})
  end
  if data.remoteInputs then sortRemoteInputs() end
  if data.remoteOutputs then sortRemoteOutputs() end
end

function dismissed()
  if self.refused then
    -- refused at the force field: free the chip's editor lock, save nothing
    world.sendEntityMessage(pane.sourceEntity(),"editorClosed",player.id())
    return
  end
  if self.readOnly then
    -- view-only: the chip keeps everything as it was
    world.sendEntityMessage(pane.sourceEntity(),"editorClosed",player.id())
    return
  end
  --sb.logInfo("* Macrochip console dismissed.")
  local data = {
             circuitName = entered,
             netlist = self.netlist,
             pins = self.pins,
             wiring = self.wiring,
             labelData = self.labelData,
             nodeNames = self.nodeNames,
             pane = self.newSize,
             skin = self.skin,
             hide = self.hide,
             camo = self.camo
           }
  withLibrary(data)
  if self.power == "pause" then
    -- closing a paused editor powers the chip on with the edited circuit
    -- and state exactly (a warm start)
    world.sendEntityMessage(pane.sourceEntity(),"setPower","on",data,"editor closed while paused")
    editorLog("power", {from = "pause", to = "on", cause = "editor closed"})
  else
    saveData(data)
  end
  world.sendEntityMessage(pane.sourceEntity(),"editorClosed",player.id())
end

-- Power states (see setPower in macrochip.lua). While the chip is paused or
-- off, the editor simulates the circuit on its own: paused, with the inputs
-- held at their levels; off, with every main input off, as a test bench.
function setEditorPower(power)
  -- view-only (force field protection): the chip's power is not ours to change
  if self.readOnly then return end
  local old = self.power or "on"
  if power == old then return end
  self.power = power
  editorLog("power", {from = old, to = power, cause = "button"})
  local chip = pane.sourceEntity()
  if old == "off" then
    -- leaving Power Off, to Power On or to Pause, is a cold start, here and
    -- on the chip
    coldStart(self.netlist, self.pins)
    editorLog("coldstart", {})
  end
  if power == "pause" then
    -- simulate from the chip's exact state at the moment it paused
    self.powerRequest = world.sendEntityMessage(chip,"setPower","pause")
  elseif power == "off" then
    world.sendEntityMessage(chip,"setPower","off")
    for i in ipairs(self.mainInputs or {}) do self.mainInputs[i] = false end
    self.previewQueue, self.previewSeen = {}, nil
  else
    if old == "off" then
      -- the cold start was done above; the chip does its own
      world.sendEntityMessage(chip,"setPower","on")
    else
      -- from pause: the chip takes this circuit and state exactly
      world.sendEntityMessage(chip,"setPower","on",withLibrary({netlist = self.netlist, pins = self.pins, wiring = self.wiring}))
    end
    self.previewQueue, self.previewSeen = {}, nil
  end
  self.previewRestUntil, self.previewCounter, self.previewAsleep = nil, 0, false
  self.previewRinging = false
end

-- The chip's answer to Pause: copy its part states, pin levels and inputs
-- into the editor's copy (the layout is the editor's and is unchanged).
function checkPowerRequest()
  local request = self.powerRequest
  if not request or not request:finished() then return end
  self.powerRequest = nil
  if not request:succeeded() then
    editorLog("pausestate", {result = "failed: no answer from the chip"})
    return
  end
  if self.power ~= "pause" then
    editorLog("pausestate", {result = "ignored: power changed to "..tostring(self.power)})
    return
  end
  local data = request:result()
  if type(data) ~= "table" then return end
  local applied, missing = 0, 0
  for pos, part in pairs(data.netlist or {}) do
    local mine = self.netlist and self.netlist[pos]
    if mine and mine.name == part.name then
      for key, value in pairs(part) do mine[key] = value end
      applied = applied + 1
    else
      missing = missing + 1
    end
  end
  editorLog("pausestate", {result = "applied", parts = applied, unmatched = missing})
  for id, pin in pairs(data.pins or {}) do
    if self.pins and self.pins[id] and type(pin) == "table" then self.pins[id].level = pin.level end
  end
  if data.mainInputs then self.mainInputs = data.mainInputs end
  self.previewQueue, self.previewSeen = {}, nil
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

-- The editor runs its own copy of the circuit as a preview. It follows the
-- chip's accepted update delta and rest interval the same way the chip does
-- (macrochip.lua): one evaluation every update delta ticks, a rest after the
-- circuit settles, and main input changes queued whenever the chip would
-- queue them. At delta 1 and rest 0 it runs every frame, as it always did.
function previewTiming()
  local delta, rest = self.updateDelta or 2, self.restInterval or 0.25
  self.stepTicks = delta
  return delta, rest
end

function previewInputs(levels)
  local delta, rest = previewTiming()
  self.previewQueue = self.previewQueue or {}
  if not self.mainInputs or (delta == 1 and rest == 0) then
    self.mainInputs, self.previewQueue = levels, {}
    self.previewSeen = {table.unpack(levels)}
    return
  end
  self.previewSeen = self.previewSeen or {table.unpack(self.mainInputs)}
  for i, level in ipairs(levels) do
    if level ~= self.previewSeen[i] then
      self.previewQueue[#self.previewQueue + 1] = {node = i, level = level}
      self.previewSeen[i] = level
    end
  end
end

function previewSleeps()
  if self.previewSleepLevel == nil then
    local ok, settings = pcall(root.assetJson, "/macrochipce.config")
    local level = ok and type(settings) == "table" and settings.sleepLevel
    if level == nil and ok and type(settings) == "table" then
      level = (settings.timedSleep and "high") or (settings.sleepEnabled and "low")
        or ((settings.timedSleep == false or settings.sleepEnabled == false) and "off") or nil
    end
    self.previewSleepLevel = level or "high"
  end
  return self.previewSleepLevel ~= "off"
end

function previewUsesRemotes()
  for _, part in pairs(self.netlist or {}) do
    if part.name == "remoteinput" or part.name == "multiremoteinput" then return true end
  end
  return false
end

function previewStep(dt)
  local delta, rest = previewTiming()
  -- a ringing latch (see latchRelease) runs the preview every frame, as
  -- though the update delta and rest interval were both instant, as on the
  -- chip; the next normal evaluation is a full update delta after it settles
  if self.previewRinging then
    self.previewClock = (self.previewClock or 0) + dt
    self.previewRestUntil, self.previewAsleep = nil, false
    applyPreviewQueue()
    previewEvaluate(dt)
    self.previewCounter = delta
    return
  end
  if delta == 1 and rest == 0 and #(self.previewQueue or {}) == 0 then
    self.previewRestUntil = nil
    previewEvaluate(dt)
    return
  end
  self.previewClock = (self.previewClock or 0) + dt
  local queue = self.previewQueue or {}
  if self.previewRestUntil then
    if self.previewClock < self.previewRestUntil then return end
    self.previewRestUntil, self.previewCounter = nil, 0
    -- a sleeping chip goes back to sleep after its rest when nothing waits
    -- (one that reads Remote Inputs keeps evaluating once per rest instead,
    -- as the chip scans them: an evaluation with nothing changed is a scan)
    if #queue == 0 and previewSleeps() and not previewUsesRemotes() then self.previewAsleep = true end
  end
  if self.previewAsleep then
    if #queue == 0 then return end
    -- an input wakes a sleeping chip, which responds at once
    self.previewAsleep, self.previewCounter = false, 0
  end
  self.previewCounter = (self.previewCounter or 0) - 1
  if self.previewCounter > 0 then return end
  self.previewCounter = delta

  applyPreviewQueue()
  local changed = previewEvaluate(delta / 60)
  if #queue > 0 then changed = true end
  if rest > 0 and not changed and not self.previewRinging then
    self.previewRestUntil = self.previewClock + math.max(delta, math.ceil(rest * 60 - 1e-9)) / 60
  end
end

-- One queued change per input per evaluation, in arrival order.
function applyPreviewQueue()
  local queue = self.previewQueue or {}
  local touched, n = {}, 0
  for _, event in ipairs(queue) do
    if touched[event.node] then break end
    touched[event.node] = true
    self.mainInputs[event.node] = event.level
    n = n + 1
  end
  for _ = 1, n do table.remove(queue, 1) end
end

-- One evaluation of the preview. self.ringing tells Delays the evaluation
-- came one tick after the last (see the delay in logicgates.lua).
function previewEvaluate(dt)
  self.ringing = self.previewRinging or false
  local changed = netlistCalculation(dt)
  self.previewRinging = self.metastable
  return changed
end

-- Finds the Sub-Circuit Datasticks in the player's inventory (they carry the
-- item tag "macrochipsubcircuit"). Sticks holding the same circuit appear
-- once. The list is sorted by circuit name.
function scanSubCircuits()
  local ok, items = pcall(player.itemsWithTag, "macrochipsubcircuit")
  if not ok or type(items) ~= "table" then
    if not self.subScanFailed then
      self.subScanFailed = true
      sb.logWarn("[MCE] Could not look through the inventory for Sub-Circuit Datasticks: %s", tostring(items))
    end
    items = {}
  end
  local list, seen = {}, {}
  for _, item in ipairs(items) do
    local data = type(item) == "table" and item.parameters and item.parameters.savedData
    local sub = type(data) == "table" and data.sub
    -- blank sticks (spawned, never written) and damaged data are skipped
    if validSubCircuit(sub) then
      local name = (data.circuitName and data.circuitName ~= "") and data.circuitName or "Unnamed"
      -- (an edited layout or orientation makes a different entry)
      local shape, orient = data.shape, subOrient(data.orient)
      local key = name.."|"..#sub.inputs.."|"..#sub.outputs.."|"..subLogicKey(sub)
        ..((type(shape) == "table" and shape.v == 2) and "|"..subTypeName(shape) or "")
        .."|"..orient.rot..(orient.mirror and "m" or "")
      if not seen[key] then
        seen[key] = true
        list[#list + 1] = {key = key, name = name, sub = sub, shape = shape, orient = orient, savedData = data}
      end
    end
  end
  table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
  if self.subList and #self.subList ~= #list then
    editorLog("subcircuit", {result = "inventory scan", sticks = #list})
  end
  self.subList = list
end
