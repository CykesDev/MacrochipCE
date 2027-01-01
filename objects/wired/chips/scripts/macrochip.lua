require "/scripts/rect.lua"
require "/scripts/vec2.lua"
-- SUI scripts
require "/scripts/Storm_UI/table.lua"
-- Macrochip scripts
require "/objects/wired/chips/scripts/components.lua"
require "/objects/wired/chips/scripts/remotenodes.lua"
require "/objects/wired/chips/scripts/logicgates.lua"
require "/objects/wired/chips/scripts/pins.lua"
-- getSetting, timing, circuit text and naming helpers
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"
require "/objects/wired/chips/scripts/protection.lua"
require "/objects/wired/chips/scripts/scantext.lua"

-- Sleep level, like a graphics preset: "off", "low" or "high" (see
-- macrochipce.config). Configs from before sleepLevel existed used two
-- switches, sleepEnabled (now "low") and timedSleep (now "high").
SLEEP_LEVELS = {off = true, low = true, high = true}
function getSleepLevel()
  local level = getSetting("sleepLevel", nil)
  if level == nil then
    if getSetting("timedSleep", false) then return "high" end
    if getSetting("sleepEnabled", false) then return "low" end
    -- old configs with both switches off asked for the original behaviour
    if getSetting("sleepEnabled", nil) == false or getSetting("timedSleep", nil) == false then return "off" end
    return "high"
  end
  if not SLEEP_LEVELS[level] then
    sb.logWarn("[MCE] Unknown sleepLevel %s in macrochipce.config, using \"off\"", sb.printJson(level))
    return "off"
  end
  return level
end

-- Per-chip timing (update delta and rest interval) is described in circuitinfo.lua.
MAX_QUEUED_INPUTS = 128

-- Status shown in scans. A chip's state can change every few ticks, so a
-- quiet state (resting or asleep) is only shown once the chip has gone
-- STATUS_HOLD seconds without evaluating; any evaluation shows Active at
-- once (see updateStatus).
STATUS_HOLD = 1
STATUS_LABELS = {
  active = "Active", resting = "Resting", asleep = "Asleep",
  timed = "Timed Sleep", deep = "Deep Sleep", scanning = "Passively Scanning"
}
STATUS_COLORS = {
  Active = "^green;", Resting = "^yellow;", Asleep = "^cyan;",
  ["Timed Sleep"] = "^cyan;", ["Deep Sleep"] = "^cyan;", ["Passively Scanning"] = "^cyan;",
  Paused = "^orange;", ["Powered Off"] = "^red;"
}

-- Power states, chosen in the editor (see setPower):
--   on     runs normally
--   pause  stops evaluating; inputs and outputs hold their levels. Only
--          while an editor is open: if the editor stops checking in for
--          PAUSE_TIMEOUT seconds (closed, disconnected, crashed), the chip
--          powers back on by itself
--   off    stops evaluating, ignores its inputs, and every output goes low.
--          Stays off until someone selects Power On, which is a cold start
POWER_LABELS = {pause = "Paused", off = "Powered Off"}
PAUSE_TIMEOUT = 1
-- One editor at a time: another player who tries to open a chip whose
-- editor has checked in within this many seconds is told it is in use.
EDITOR_TIMEOUT = 1.5

-- Applies the chip's timing. Verification mode checks sleep against a chip
-- that evaluates every tick, so it always runs with delta 1 and no rest.
function applyTiming()
  local defaultDelta, defaultRest = timingDefaults()
  storage.updateDelta = validTiming(storage.updateDelta, UPDATE_DELTAS, defaultDelta)
  storage.restInterval = validTiming(storage.restInterval, REST_INTERVALS, defaultRest)
  self.stepTicks, self.rest = storage.updateDelta, storage.restInterval
  if self.sleepVerify then self.stepTicks, self.rest = 1, 0 end
  -- inputs are queued whenever the chip does not look at them every tick,
  -- so a pulse shorter than a rest or an update delta is never lost
  self.queueInputs = self.stepTicks > 1 or self.rest > 0
  self.restTicks = math.max(self.stepTicks, math.ceil(self.rest * 60 - 1e-9))
  self.inputQueue = self.inputQueue or {}
  if not self.queueInputs and #self.inputQueue > 0 then applyInputQueue(true) end
  if self.state ~= "deep" then script.setUpdateDelta(self.stepTicks) end
end

function init()
  self.sleepLevel = getSleepLevel()
  self.sleepEnabled = self.sleepLevel == "low"
  self.timedSleep = self.sleepLevel == "high"
  -- Verification mode runs every chip every tick (sleep forced off) and logs
  -- when each chip would sleep and wake at the chosen sleep level, so sleep
  -- can be checked against the real behaviour of real circuits. See
  -- verifyTick below.
  self.sleepVerify = getSetting("sleepVerify", false)
  self.shadowTimed = self.timedSleep
  if self.sleepVerify then self.sleepEnabled, self.timedSleep = false, false end
  self.tick = 0
  self.remoteNodes = {}
  self.state = "active"
  self.statusShown, self.statusCandidate, self.statusSince = "Active", "Active", world.time()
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
	  storage.nodeNames = savedData.nodeNames or {}
	  storage.subLibrary = savedData.subLibrary
	  storage.circuitName = (savedData.circuitName ~= "" and savedData.circuitName) or randomCircuitName()
	  storage.pane = savedData.pane
	  storage.updateDelta, storage.restInterval = savedData.updateDelta, savedData.restInterval
	  storage.hide,storage.camo = savedData.hide or false, savedData.camo or false
	  storage.power = savedData.power
      storage.skin = savedData.skin or "default"
	else
	  storage.netlist, storage.pins, storage.wiring, storage.labelData = {},{},{},{}
	  storage.nodeNames = {}
	  storage.hide,storage.camo = false,false
      storage.hide,storage.camo = false,false
      storage.skin = "default"
	  storage.circuitName = randomCircuitName()
	end
  end
  storage.pane = storage.pane or {width = 500, height = 370}
  -- the small and medium editors grew taller (room for the Sub-circuits
  -- button); chips saved at the old sizes open at the new ones
  local grown = {[250] = 290, [350] = 370}
  storage.pane.height = grown[storage.pane.height] or storage.pane.height
  applyTiming()

  self.mainInputs = storage.state
  self.mainOutputs = {}
  if object.inputNodeCount() > 1 then
    for o=1, object.outputNodeCount() do self.mainOutputs[o] = false end
  end
  getInputs()
  getWorldRemoteInputs()
  getWorldRemoteOutputs()

  -- timed components saved with old or too-fast settings move to the
  -- nearest valid one (see validInterval in circuitinfo.lua)
  normalizeTiming(storage.netlist, storage.updateDelta)
  registerSubCircuitParts(storage.netlist)
  self.netlist = storage.netlist
  self.subLibrary = storage.subLibrary
  -- a chip paused by an editor that is gone resumes; Power Off stays
  storage.power = storage.power == "off" and "off" or "on"
  -- a circuit holding parts the mod no longer has cannot run: the chip
  -- powers off until the editor removes them
  local missing = unknownParts(storage.netlist)
  if #missing > 0 then holdForReview("missing", missing) end

  -- data management
  message.setHandler("saveData", function(_,_,data)
    saveData(data)
  end)
  message.setHandler("uploadData", function(_,_,init)
    return uploadData(init or false)
  end)
  message.setHandler("setPower", function(_,_,power,data,cause)
    return setPower(power, data, cause or "editor")
  end)
  -- Power On: a click on an in-editor switch or button (see pressControl).
  -- It counts as an edit, so it ends a rest at once.
  message.setHandler("press", function(_,_,pos,index)
    if storage.power ~= "on" then
      chipLog("press", {pos = pos, index = index, result = "ignored: power "..tostring(storage.power)})
      return
    end
    local part = self.netlist[pos]
    local done = pressControl(self.netlist, self.pins, pos, index)
    chipLog("press", {pos = pos, part = part and part.name, index = index,
      result = done and "applied" or (part and "ignored: already pressed or not a control" or "ignored: no part here"),
      on = part and part.on, levels = part and part.name == "switchbank" and part.outputLevel or nil})
    if done then
      wake("edit")
      if self.sleepVerify then
        verifyLog("snap", {cause = "edit", state = verifyState()})
        verifyNoteWake({c = "edit"})
      end
    end
  end)
  -- force field protection changed, or the walls behind a camouflaged or
  -- invisible chip did (a player nearby saw it): the scan text is set again
  -- (see protectionWatch in protection.lua)
  message.setHandler("protectionChanged", function()
    -- a camouflaged chip also re-copies the walls behind it to its front
    if storage.camo then camoflague() else setDescription() end
  end)
  message.setHandler("editorClosed", function(_,_,playerId)
    if self.editor and self.editor.id == playerId then
      self.editor = nil
      chipLog("lock", {result = "released", player = playerId})
    end
  end)

  -- inputs / remote nodes
  message.setHandler("getInputs", function(_,_,playerId,live)
    -- the open editor checks in here every couple of frames
    local now = world.time()
    self.lastHeartbeat = now
    if self.editor and self.editor.id == playerId then self.editor.last = now end
    local data = { mainInputs = self.mainInputs }
    -- Power On: the editor draws the chip's real state (see liveDiff)
    if live then
      local full = self.liveSent == nil
      data.live, self.liveSent = liveDiff(self.netlist, self.pins, self.liveSent)
      if mceVerbose ~= false then
        local parts, pins = 0, 0
        for _ in pairs(data.live.parts) do parts = parts + 1 end
        for _ in pairs(data.live.pins) do pins = pins + 1 end
        -- idle reports (nothing changed) are not logged
        if full or parts > 0 or pins > 0 then
          chipLog("live", {report = full and "full" or "changes", parts = parts, pins = pins})
        end
      end
    else
      self.liveSent = nil
    end
    if self.remotesChanged then
      data.remoteOutputs,data.remoteInputs = self.remoteOutputs,self.remoteInputs
      self.remotesChanged = false
    end
    return data
  end)
  message.setHandler("getWorldRemoteInputs", function(_,_)
    getWorldRemoteInputs()
    remotesTouched()
  end)
  message.setHandler("removeRemoteInput", function(_,_, pos)
    removeRemoteInput(pos)
    remotesTouched()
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
    setPins(false)   -- gives parts saved before they gained pins (E, MR) those pins
    setWiring()
  end
  storage.pins, storage.wiring = self.pins, self.wiring
  storage.wireData,self.wireData = nil,nil

  -- parts whose behaviour changed since the circuit was saved, in a way that
  -- can show: the chip powers off until a player switches it back on, which
  -- accepts the change. Parts the change cannot affect are accepted now.
  -- When parts are missing too, the chip is already held for those: the
  -- changed parts ride along, so the editor names both and switching on
  -- (after the editor removes the missing ones) accepts the changes knowingly.
  local changed = changedParts(storage.netlist, self.pins)
  if #missing > 0 then
    if #changed > 0 then
      storage.review.changed = changed
      sb.logWarn("[MCE] Macrochip %s (%s): parts whose behaviour changed, also held: %s",
        self.pos, storage.circuitName, table.concat(changed, ", "))
      chipLog("changedparts", {parts = table.concat(changed, ",")})
    end
  elseif #changed > 0 then
    holdForReview("changed", changed)
  else
    stampRevisions(storage.netlist)
    storage.review = nil
  end
  reseedChaos()

  -- set initial appearance/description
  matSpaces()
  setMacrochipAnim()
  camoflague()

  if storage.power == "off" then powerOff() end

  if self.sleepVerify then
    self.shadow = "active"
    verifyLog("snap", {cause = "load", world = world.type(), state = verifyState()})
    verifyNoteWake({c = "load"})
  end
end

-- Sleep. A chip is in one of four states:
--   active  the whole circuit is evaluated every tick, like the original
--   asleep  (sleepLevel "low") a tick changed nothing at all, so the circuit
--           has settled; nothing is evaluated until something wakes it
--   timed   (sleepLevel "high") a tick changed nothing but running clocks, so
--           only the clocks are advanced each tick; the circuit is evaluated
--           again on the tick a clock reaches its event
--   deep    (sleepLevel "high") a tick changed nothing and no clock is running,
--           so the engine stops calling the chip entirely
--   scanning a chip that reads Remote Inputs, where asleep or deep would
--           apply: remote inputs send no wake signal, so instead of sleeping
--           the chip only looks at the remote inputs it reads, once per rest
--           interval (once per update delta without one), and evaluates the
--           circuit only when one of them changed. In timed sleep it looks
--           at them between clock events
--   resting a settled chip with a rest interval waits that long before it
--           responds again; input changes during a rest are queued and
--           handled when it ends, and edits end it at once (a remote input
--           change is seen when it ends; one that comes and goes within the
--           rest is missed)
-- Main input changes and edits wake a chip from any other state, and so do
-- remote inputs being placed, renamed or removed.
function wake(cause)
  if storage.power ~= "on" then return end
  if self.state == "resting" and cause ~= "edit" then return end
  if self.state == "deep" or self.state == "resting" or self.state == "scanning" then
    script.setUpdateDelta(self.stepTicks)
  end
  self.state = "active"
end

-- Applies queued main input changes in arrival order, one change per input
-- per evaluation, so every pulse reaches the circuit even when it was shorter
-- than the time between evaluations. With all set, applies everything.
function applyInputQueue(all)
  local queue = self.inputQueue
  if #queue == 0 then return end
  local touched, n = {}, 0
  for _, event in ipairs(queue) do
    if not all and touched[event.node] then break end
    touched[event.node] = true
    self.mainInputs[event.node] = event.level
    n = n + 1
  end
  for _ = 1, n do table.remove(queue, 1) end
end

-- The end of a rest. Queued inputs are handled now. With nothing queued, a
-- sleeping chip goes back to sleep, and a chip without sleep checks again.
-- Returns true when the chip should evaluate this update.
function endRest()
  script.setUpdateDelta(self.stepTicks)
  if #self.inputQueue == 0 then
    if self.remote and (self.timedSleep or self.sleepEnabled) then
      -- a remote input that changed during the rest is handled now;
      -- otherwise the chip goes on watching them
      if remotesMoved() then
        self.state = "active"
        return true
      end
      self.state = "scanning"
      script.setUpdateDelta(self.restTicks)
      scanLog("started")
      return false
    elseif self.timedSleep then
      self.state = "deep"
      script.setUpdateDelta(0)
      return false
    elseif self.sleepEnabled then
      self.state = "asleep"
      return false
    end
  end
  self.state = "active"
  return true
end

function update(dt)
  if storage.power ~= "on" then
    -- a paused chip whose editor stopped checking in powers back on
    if storage.power == "pause" and world.time() - (self.lastHeartbeat or 0) > PAUSE_TIMEOUT then
      setPower("on", nil, "editor stopped checking in")
    end
    return
  end
  updateChip(dt)
  updateStatus()
end

-- Sets the power state (see POWER_LABELS). data, if given, is saved first,
-- as an edit: leaving Pause pastes the editor's circuit and state exactly.
-- Returns the chip's circuit and state, which the editor simulates from
-- while paused.
function setPower(power, data, cause)
  if data then saveData(data) end
  if not (power == "on" or power == "pause" or power == "off") then
    chipLog("power", {result = "rejected: unknown state", to = tostring(power), cause = cause})
    return
  end
  if power ~= "off" and #unknownParts(storage.netlist) > 0 then
    -- parts the mod no longer has: the editor must remove them first
    chipLog("power", {result = "rejected: unknown parts", to = power, cause = cause})
    return uploadData(false)
  end
  local old = storage.power
  storage.power = power
  chipLog("power", {from = old, to = power, cause = cause or "chip",
    start = (old == "off" and power ~= "off" and "cold") or (old == "pause" and power == "on" and "warm") or nil,
    pasted = data and true or nil})
  self.ringing = false
  if old == "off" and power ~= "off" then
    -- switching on accepts any behaviour changes the chip was held for
    stampRevisions(storage.netlist)
    storage.review = nil
    -- leaving Power Off, to Power On or to Pause, is a cold start: all
    -- activity wiped, every part back to its start
    coldStart(storage.netlist, self.pins)
    self.remoteNodes = {}
    reseedChaos()
    local parts = 0
    for _ in pairs(storage.netlist or {}) do parts = parts + 1 end
    chipLog("coldstart", {parts = parts})
    for o = 1, #self.mainOutputs do self.mainOutputs[o] = false end
    self.lastMainOutputs = nil
  end
  if power == "on" then
    -- read the real inputs; changes seen while paused or off are not replayed
    getInputs()
    chipLog("inputs", {read = self.mainInputs, dropped = #self.inputQueue})
    self.inputQueue = {}
    self.restUntil = nil
    self.state = "active"
    script.setUpdateDelta(self.stepTicks)
  elseif power == "pause" then
    self.lastHeartbeat = world.time()
    script.setUpdateDelta(15)
  else
    powerOff()
  end
  self.statusShown = POWER_LABELS[power] or "Active"
  self.statusCandidate, self.statusSince = self.statusShown, world.time()
  setMacrochipAnim()
  return uploadData(false)
end

-- Powers the chip off until a player switches it on in the editor, and
-- records why, so the editor can tell them. reason is "missing" (parts the
-- mod no longer has; the editor removes them) or "changed" (parts whose
-- behaviour changed; switching on accepts it). parts is a list of names.
function holdForReview(reason, parts)
  storage.power = "off"
  storage.review = {reason = reason, parts = parts}
  local list = table.concat(parts, ", ")
  if reason == "missing" then
    sb.logWarn("[MCE] Macrochip %s (%s): unknown parts, powered off until the editor removes them: %s",
      self.pos, storage.circuitName, list)
    chipLog("missingparts", {parts = table.concat(parts, ",")})
  else
    sb.logWarn("[MCE] Macrochip %s (%s): parts whose behaviour changed, powered off until switched on: %s",
      self.pos, storage.circuitName, list)
    chipLog("changedparts", {parts = table.concat(parts, ",")})
  end
end

-- Restarts the release race's random rolls (see chaosRandom in
-- logicgates.lua). With fixedChaosSeed the chip's own generator is seeded
-- from its circuit, so a load or a cold start replays the same rolls.
function reseedChaos()
  local seedText
  if getSetting("fixedChaosSeed", false) == true then
    seedText = chaosSeedText(storage.circuitName, self.pos, storage.netlist)
  end
  self.chaosState = chaosSeedState(seedText)
end

-- Bug-report logging for this chip (see mceLog in circuitinfo.lua).
function chipLog(event, fields)
  fields = fields or {}
  fields.id, fields.n = self.pos, storage.circuitName
  mceLog("chip", event, fields)
end

-- Power Off: outputs low (main and remote), nothing to update.
function powerOff()
  for o = 1, #(self.mainOutputs or {}) do
    self.mainOutputs[o] = false
    object.setOutputNodeLevel(o - 1, false)
  end
  self.lastMainOutputs = nil
  for pos in pairs(self.ROutsUsed or {}) do
    local remoteOutput = self.remoteOutputs and self.remoteOutputs[pos]
    if remoteOutput and remoteOutput.prevState then
      setRemoteOutput(table.concat({"ROut",pos}), false)
      remoteOutput.prevState = false
    end
  end
  self.statusShown = POWER_LABELS.off
  setDescription()
  script.setUpdateDelta(0)
end

function updateChip(dt)
  self.tick = self.tick + 1
  if self.sleepVerify then verifyPreTick(dt) end
  local state = self.state
  if state == "resting" then
    -- the engine can call a little early after an update delta change, so
    -- the rest is timed by the world clock; call again when it is over
    local left = self.restUntil - world.time()
    if left > 0.5 / 60 then
      script.setUpdateDelta(math.max(1, math.ceil(left * 60 - 0.5)))
      return
    end
    if endRest() then calcNetlist(self.stepTicks / 60) end
    return
  elseif state == "scanning" then
    -- only the remote inputs are looked at, unless one changed
    if not remotesMoved() then return end
    self.state = "active"
    script.setUpdateDelta(self.stepTicks)
    calcNetlist(self.stepTicks / 60)
    return
  elseif state == "timed" then
    if self.remote and remotesMoved() then state = "active" end
    for _, c in ipairs(self.clocks) do
      if state == "active" then break end
      if clockFires(c, dt) then state = "active" break end
    end
    if state == "timed" then
      for _, c in ipairs(self.clocks) do
        clockAdvance(c, dt)
        clockStore(c)
      end
      return
    end
  elseif state ~= "active" then
    return
  end
  calcNetlist(dt)
end

-- Shows the chip's status in scans. Runs after every update.
-- Active wins: a chip that evaluated its circuit in the last STATUS_HOLD
-- seconds shows Active at once, however briefly it was awake, so a busy chip
-- that keeps dropping into a rest or a sleep between evaluations still reads
-- as Active. Any other state shows once the chip has gone STATUS_HOLD
-- seconds without evaluating and has stayed in that state as long.
-- A resting or deep sleeping chip is not updated often enough (a deep
-- sleeping one not at all) to notice when that time is up, so it is called
-- back once when it is; a deep sleeping chip then goes straight back to sleep.
function updateStatus()
  local now = world.time()
  if self.evaluated then self.evaluated, self.lastEval = false, now end
  local state = STATUS_LABELS[self.state]
  if state ~= self.statusCandidate then
    self.statusCandidate, self.statusSince = state, now
  end
  local quietSince = math.max(self.statusSince, self.lastEval or -math.huge)
  local due = quietSince + STATUS_HOLD - now
  local label = state
  if self.lastEval and due > 0.5 / 60 then label = "Active" end
  if label ~= self.statusShown and (label == "Active" or due <= 0.5 / 60) then
    self.statusShown = label
    setDescription()
  end
  -- call back when a different status is due
  local ticks = math.max(1, math.ceil(due * 60 - 0.5))
  if self.state == "deep" then
    script.setUpdateDelta(self.statusShown ~= state and ticks or 0)
  elseif self.state == "resting" and self.statusShown ~= state then
    local left = math.ceil((self.restUntil - now) * 60 - 0.5)
    if ticks < left then script.setUpdateDelta(ticks) end
  end
end

-- Called when the chip unloads (world shutdown, chunk unload, or removal).
-- In verification mode it closes this chip's record, so a chip that slept
-- quietly until the end still has its full run counted.
function uninit()
  if self.sleepVerify then
    verifyLog("end", {state = self.shadow or "active"})
  end
end

function die()
  local objName, chipName = "macrochip", "Macrochip"
  if object.inputNodeCount() <= 1 then objName, chipName = "remotemacrochip","Remote Macrochip" end
  if object.inputNodeCount() == 2 then objName, chipName = "minimacrochip", "Minimacrochip" end
  if object.inputNodeCount() == 12 then objName, chipName = "megamacrochip", "Megamacrochip" end
  if object.inputNodeCount() == 16 then objName, chipName = "gigamacrochip", "Gigamacrochip" end
  if next(storage.netlist) then
    local shortdesc = "Programmed "..chipName
    local size = (chipName == "Megamacrochip" and "oversized ") or (chipName == "Gigamacrochip" and "colossal ") or ""
    local desc = "A ^darkcyan;programmed^white; "..size..chipName.."."
      ..circuitDetails(storage.circuitName, nil, storage.updateDelta, storage.restInterval)
    if object.inputNodeCount() <= 1 then shortdesc = "Prog. Remote Macrochip" end
    if object.inputNodeCount() == 2 then shortdesc = "Prog. Minimacrochip" end
    if object.inputNodeCount() == 12 then shortdesc = "Prog. Megamacrochip" end
    if object.inputNodeCount() == 16 then shortdesc = "Prog. Gigamacrochip" end
    world.spawnItem(objName,object.position(),1,nodeTooltip({
      shortdescription = shortdesc, description = desc,
      savedData = {
        netlist = storage.netlist,
        pins = storage.pins,
        wiring = storage.wiring,
        labelData = storage.labelData,
        nodeNames = storage.nodeNames,
        subLibrary = storage.subLibrary,
        circuitName = storage.circuitName,
        pane = storage.pane,
        updateDelta = storage.updateDelta,
        restInterval = storage.restInterval,
        power = storage.power == "off" and "off" or nil
      }
    }, storage))
  else
    world.spawnItem(objName,object.position(),1)
  end

  local worldMacrochips = world.getProperty("Macrochips",{})
  worldMacrochips[self.pos] = nil
  world.setProperty("Macrochips",worldMacrochips)
end

function onInteraction(args)
  -- one editor at a time
  local now, playerId = world.time(), args and args.sourceId
  if self.editor and self.editor.id ~= playerId and now - self.editor.last < EDITOR_TIMEOUT then
    chipLog("lock", {result = "refused", player = playerId, holder = self.editor.id})
    return {"ShowPopup", {message = "Someone else is editing this Macrochip. Try again once they close it."}}
  end
  chipLog("lock", {result = self.editor and self.editor.id ~= playerId and "granted (previous editor stopped checking in)" or "granted",
    player = playerId, power = storage.power})
  self.editor = {id = playerId, last = now}
  local chipName = ""
  if object.inputNodeCount() <= 1 then chipName = "REMOTE " end
  if object.inputNodeCount() == 2 then chipName = "MINI" end
  if object.inputNodeCount() == 12 then chipName = "MEGA" end
  if object.inputNodeCount() == 16 then chipName = "GIGA" end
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
  -- protected: the gate decides (see protection.lua)
  return gatedWindow("chip", interactionConfig)
end

function getInputs()
  self.mainInputs = {}
  for i = 1, object.inputNodeCount() do
    self.mainInputs[i] = object.getInputNodeLevel(i-1) or false
  end
end

function onInputNodeChange(args)
  -- paused or off: inputs are ignored; Power On reads them fresh
  if storage.power ~= "on" then
    chipLog("input", {node = args.node + 1, level = args.level, result = "ignored: power "..storage.power})
    return
  end
  if self.queueInputs then
    local queue = self.inputQueue
    queue[#queue + 1] = {node = args.node + 1, level = args.level}
    -- inputs changing faster than the chip evaluates, for a long time: merge
    -- the oldest changes so the queue (and the delay it adds) stays bounded
    if #queue > MAX_QUEUED_INPUTS then
      while #queue > MAX_QUEUED_INPUTS / 2 do
        local event = table.remove(queue, 1)
        self.mainInputs[event.node] = event.level
      end
    end
  else
    self.mainInputs[args.node+1]=args.level
  end
  wake("input")
  if self.sleepVerify then
    verifyNoteWake({c = "input", node = args.node + 1, level = args.level})
  end
end

function usesRemoteInputs()
  for _, part in pairs(self.netlist or {}) do
    if part.name == "remoteinput" or part.name == "multiremoteinput" then
      return true
    end
  end
  return false
end

-- REMOTE INPUT LEVELS
-- Each Remote Input object numbers every change of its level and keeps its
-- last few changes, in a world property of its own (REMOTE_PROPERTY..pos,
-- see remoteinput.lua). A chip remembers, for each node it reads, the last
-- change it has seen, and queues the newer ones, so it catches every change,
-- even one that came and went during a rest, as main inputs do. Nobody
-- clears anything: every chip reads at its own pace. World properties do not
-- care which chunks are loaded. The shared RemoteInputs table is still the
-- list of nodes (read when nodes are placed, renamed or removed), but a
-- chip no longer reads it to evaluate.
--
-- self.remoteNodes[pos] = {seq = last change seen, level = level the
-- circuit sees, queue = levels still to apply, used = read this evaluation}
REMOTE_PROPERTY = "MCE.RIn."
MAX_QUEUED_REMOTE = 16

function remoteRecord(pos)
  local record = world.getProperty(REMOTE_PROPERTY..pos)
  if type(record) == "table" and record.seq then return record end
end

-- The level the circuit sees for a remote input (logicgates.lua asks through
-- remoteLevel). A node read for the first time starts at its level now.
function remoteNodeLevel(pos)
  local node = self.remoteNodes[pos]
  if not node then
    local record = remoteRecord(pos)
    if record then
      node = {seq = record.seq, level = record.state or false, queue = {}}
    else
      -- a node not loaded since this update: the list's last known level
      local listed = self.remoteInputs and self.remoteInputs[pos]
      node = {level = (listed and listed.state) or false, queue = {}}
    end
    self.remoteNodes[pos] = node
  end
  node.used = true
  return node.level
end

-- Looks at every remote input the chip reads and queues the changes it has
-- not seen. Returns true if any change waits.
-- Logged (verboseLog) as "remote": node, seen (last change number the chip
-- had seen), now (the node's number), queued (changes queued); and, when
-- they apply, lost (changes older than the node keeps, so never seen),
-- merged (oldest queued changes applied at once to keep the queue short),
-- restarted (the node was placed again and counts from 1), first (the node
-- had no record when the chip first read it).
function pollRemotes()
  local waiting = false
  for pos, node in pairs(self.remoteNodes) do
    local record = remoteRecord(pos)
    if record and record.seq ~= node.seq then
      local queued, lost, merged = 0, 0, 0
      local fresh = node.seq == nil
      local restarted = not fresh and record.seq < node.seq
      if not fresh and not restarted then
        local oldest
        for _, change in ipairs(record.hist or {}) do
          if change.s > node.seq then
            node.queue[#node.queue + 1] = change.l == true
            queued = queued + 1
            oldest = oldest or change.s
          end
        end
        if not oldest then
          -- nothing kept that is newer: take the level it has now
          node.queue[#node.queue + 1] = record.state == true
          queued, oldest = 1, record.seq
        end
        lost = oldest - node.seq - 1
      else
        -- first seen, or a node placed again (its count started over)
        node.queue[#node.queue + 1] = record.state == true
        queued = 1
      end
      while #node.queue > MAX_QUEUED_REMOTE do
        node.level = table.remove(node.queue, 1)
        merged = merged + 1
      end
      chipLog("remote", {node = pos, name = record.name, seen = node.seq, now = record.seq, queued = queued,
        lost = lost > 0 and lost or nil, merged = merged > 0 and merged or nil,
        restarted = restarted or nil, first = fresh or nil})
      node.seq = record.seq
    end
    if #node.queue > 0 then waiting = true end
  end
  return waiting
end

-- Logs (verboseLog) a chip starting or stopping passive scanning, as "scan":
-- result "started" with nodes (how many it watches) and every (ticks between
-- looks), or "woke" with cause.
function scanLog(result, cause)
  local nodes = 0
  for _ in pairs(self.remoteNodes) do nodes = nodes + 1 end
  chipLog("scan", {result = result, cause = cause, nodes = result == "started" and nodes or nil,
    every = result == "started" and self.restTicks or nil})
end

-- At the start of an evaluation: one queued change per remote input, as
-- main inputs get. Returns true if more changes wait after these.
function applyRemoteQueue()
  local more = false
  for _, node in pairs(self.remoteNodes) do
    if #node.queue > 0 then node.level = table.remove(node.queue, 1) end
    if #node.queue > 0 then more = true end
    node.used = false
  end
  return more
end

-- After an evaluation: nodes the circuit no longer reads are forgotten.
function pruneRemoteNodes()
  for pos, node in pairs(self.remoteNodes) do
    if not node.used and #node.queue == 0 then self.remoteNodes[pos] = nil end
  end
end

-- Logs (verboseLog), after the chip's first evaluation since loading and
-- after every edit, as "remotes": cause ("load" or "edit"), how many remote
-- inputs it reads, reads (each as "x,y name"), how many have their own
-- record, and the ones that have none yet (nodes not loaded since this
-- update, or in chunks not loaded): unrecorded. A node with no record is
-- read from the shared list until it loads.
function remoteSummaryLog()
  if self.remoteSummaryDone then return end
  self.remoteSummaryDone = true
  local nodes, records, reads, unrecorded = 0, 0, {}, {}
  for pos, node in pairs(self.remoteNodes) do
    nodes = nodes + 1
    local listed = self.remoteInputs and self.remoteInputs[pos]
    local entry = pos.." "..tostring(listed and listed.name or "?")
    reads[#reads + 1] = entry
    if node.seq then
      records = records + 1
    else
      unrecorded[#unrecorded + 1] = entry
    end
  end
  local cause = self.remoteSummaryCause or "load"
  self.remoteSummaryCause = nil
  -- after an edit that removed every remote input, say so
  if nodes == 0 and cause ~= "edit" then return end
  table.sort(reads)
  chipLog("remotes", {cause = cause, nodes = nodes, records = records, reads = table.concat(reads, "; "),
    unrecorded = #unrecorded > 0 and table.concat(unrecorded, "; ") or nil})
end

-- PASSIVE SCANNING (see the states above wake)
-- Whether a remote input the chip reads has changed since it last looked,
-- or remote inputs were placed, renamed or removed (which can change what a
-- Multi-Remote matches). The changes found are queued.
function remotesMoved()
  local waiting = pollRemotes()
  if self.state == "scanning" or self.state == "resting" or self.state == "timed" then
    if self.remoteWake then
      scanLog("woke", "remote inputs placed, renamed or removed")
    elseif waiting then
      scanLog("woke", "remote input changed")
    end
  end
  return self.remoteWake or waiting
end

-- For verification: the change counts of the remote inputs the chip reads,
-- and whether any has moved on since.
function remoteSeqs()
  local seqs = {}
  for pos, node in pairs(self.remoteNodes) do seqs[pos] = node.seq or false end
  return seqs
end

function remoteSeqsMoved(seqs)
  for pos, seq in pairs(seqs) do
    local record = remoteRecord(pos)
    if record and record.seq ~= seq then return true end
  end
  return false
end

-- Remote inputs were placed, renamed or removed: a chip that reads them
-- looks again.
function remotesTouched()
  if not self.remote then return end
  self.remoteWake = true
  wake("remote")
  if self.sleepVerify then verifyNoteWake({c = "remote"}) end
end

function saveData(data)
  if data.subLibrary then
    local ids = {}
    for id in pairs(data.subLibrary) do ids[#ids + 1] = id end
    table.sort(ids)
    chipLog("sublibrary", {action = "received from editor", tables = ids})
  end
  -- a running chip keeps what is happening inside its sub-circuit blocks:
  -- the editor only shows the blocks from outside, so its copies of their
  -- networks are as old as its view (when paused, the editor's are exact)
  if data.netlist and storage.power == "on" and type(storage.netlist) == "table" then
    for pos, part in pairs(data.netlist) do
      local old = storage.netlist[pos]
      if type(part.sub) == "table" and type(part.sub.net) == "table" and type(old) == "table"
        and type(old.sub) == "table" and type(old.sub.net) == "table"
        and subLogicKey(old.sub) == subLogicKey(part.sub) then
        part.sub.net = old.sub.net
      end
    end
  end
  for key in pairs(data) do
    storage[key] = data[key]
  end
  self.remotesChanged = true
  self.remoteNodes = {}   -- an edit reads every remote input afresh
  if data.netlist then
    -- the remote inputs read are logged again after the edit's evaluation
    self.remoteSummaryDone, self.remoteSummaryCause = nil, "edit"
  end
  self.liveSent = nil   -- the editor's copy was replaced: next report is full
  if data.netlist then registerSubCircuitParts(data.netlist) end
  self.subLibrary = storage.subLibrary
  -- edits to a running chip are made under the current behaviour
  if data.netlist and storage.power ~= "off" then stampRevisions(storage.netlist) end
  self.netlist = storage.netlist
  self.pins = storage.pins
  self.wiring = storage.wiring
  if data.updateDelta ~= nil or data.restInterval ~= nil then
    applyTiming()
    normalizeTiming(storage.netlist, storage.updateDelta)
    setMacrochipAnim()
  end
  if data.nodeNames or data.netlist then setDescription() end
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
  wake("edit")
  if self.sleepVerify then
    verifyLog("snap", {cause = "edit", state = verifyState()})
    verifyNoteWake({c = "edit"})
  end
end

function uploadData(init)
  local settings = subServerSettings()
  local libCount = 0
  for _ in pairs(storage.subLibrary or {}) do libCount = libCount + 1 end
  chipLog("upload", {tables = libCount, subcircuitTableBits = settings.subcircuitTableBits,
    subcircuitStorageKB = settings.subcircuitStorageKB})
  local data = {
    netlist = storage.netlist,
    pins = storage.pins,
    wiring = storage.wiring,
    labelData = storage.labelData,
    nodeNames = storage.nodeNames or {},
    subLibrary = storage.subLibrary or {},
    serverSettings = settings,
    mainInputs = self.mainInputs,
    circuitName = storage.circuitName,
    hide = storage.hide,
    camo = storage.camo,
    skin = storage.skin,
    updateDelta = storage.updateDelta,
    restInterval = storage.restInterval,
    power = storage.power,
    review = storage.review
  }
  if init then data.pane = storage.pane end
  return data
end

-- Which state a chip enters after a full evaluation.
function nextState(timed, plain, changed, real, remote)
  local state = "active"
  if timed then
    if real then
      state = "active"
    elseif not changed then
      state = "deep"
    else
      -- only clocks changed; deep if none of them is still running
      state = #findClocks() > 0 and "timed" or "deep"
    end
  elseif plain and not changed then
    state = "asleep"
  end
  -- remote inputs send no wake signal: the chip watches them instead
  if remote and (state == "deep" or state == "asleep") then state = "scanning" end
  return state
end

function calcNetlist(dt)
  self.evaluated = true -- for the status shown in scans
  if self.queueInputs then applyInputQueue() end
  -- remote inputs: catch up on their changes, then one change each
  pollRemotes()
  local remoteWaiting = applyRemoteQueue()
  for o = 1,#self.mainOutputs do
    self.mainOutputs[o] = false
  end
  self.ROutsUsed = {}
  local previousOutputs = self.lastMainOutputs or {}
  local changes = self.sleepVerify and {} or nil
  local changed, real = netlistCalculation(dt, changes)
  for o = 1,#self.mainOutputs do
    if self.mainOutputs[o] ~= previousOutputs[o] then
      changed, real = true, true
      if changes then
        changes[#changes + 1] = {p = "main", c = "mainoutput", f = "out" .. o, o = previousOutputs[o] or false, v = self.mainOutputs[o]}
      end
    end
  end
  self.lastMainOutputs = {table.unpack(self.mainOutputs)}
  local remote = usesRemoteInputs()
  local previousState = self.state
  self.remote, self.remoteWake = remote, nil
  pruneRemoteNodes()
  remoteSummaryLog()
  -- queued inputs still to apply count as a change, so the chip keeps going
  if #self.inputQueue > 0 or remoteWaiting then changed, real = true, true end
  if self.rest > 0 and not changed then
    self.state = "resting"
    self.restUntil = world.time() + self.restTicks / 60
    script.setUpdateDelta(self.restTicks)
  else
    self.state = nextState(self.timedSleep, self.sleepEnabled, changed, real, remote)
  end
  if self.state == "timed" then
    self.clocks = findClocks()
  elseif self.state == "deep" then
    script.setUpdateDelta(0)
  elseif self.state == "scanning" then
    script.setUpdateDelta(self.restTicks)
    if previousState ~= "scanning" then scanLog("started") end
  end
  -- a ringing latch (see latchRelease) runs the chip every tick, whatever
  -- its update delta and rest interval, until it settles. self.ringing is
  -- read by the next evaluation: it follows a one-tick gap when set.
  if self.metastable then
    self.state = "active"
    script.setUpdateDelta(1)
    self.ringing = true
  elseif self.ringing then
    self.ringing = false
    if self.state == "active" then script.setUpdateDelta(self.stepTicks) end
  end
  if self.sleepVerify then verifyTick(changed, real, changes, remote) end
  self.remotesChanged = false
  for o = 1,#self.mainOutputs do
    object.setOutputNodeLevel(o-1,self.mainOutputs[o])
  end

  for pos in pairs(self.ROutsUsed) do
    local remoteOutput = self.remoteOutputs[pos]
    -- (a node removed during this evaluation is skipped)
    if remoteOutput then
      if remoteOutput.newState ~= remoteOutput.prevState then
        setRemoteOutput(table.concat({"ROut",pos}),remoteOutput.newState)
        remoteOutput.prevState = remoteOutput.newState
      end
      remoteOutput.newState = nil
    end
  end
end

function camoflague()
  matSpaces()
  object.setMaterialSpaces(storage.camo and self.camoflagued or self.uncamoflagued)
  setDescription()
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


function chipName()
  if object.outputNodeCount() <= 1 then return "remote macrochip" end
  if object.outputNodeCount() == 2 then return "minimacrochip" end
  if object.outputNodeCount() == 12 then return "megamacrochip" end
  if object.outputNodeCount() == 16 then return "gigamacrochip" end
  return "macrochip"
end

function isProgrammed()
  return next(storage.netlist) ~= nil and next(storage.wiring) ~= nil
end

function setMacrochipAnim()
  animator.setGlobalTag("skin",storage.skin)
  -- the Megamacrochip's art (which the Gigamacrochip uses for now) has a frame per facing
  if object.outputNodeCount() >= 12 then
    animator.setGlobalTag("facing",object.direction() == -1 and "left" or "right")
  end
  if not storage.camo then
    if isProgrammed() then
      local working = "working"
      if self.skin == "avali" or self.skin == "avian" or (object.outputNodeCount() >= 12 and self.skin == "station") then
        working = "working6"
      end
      if storage.power == "off" then working = "off" end   -- unlit: no glow
      animator.setAnimationState("chipState", storage.hide and "hidden" or working)
      object.setConfigParameter("retainObjectParametersInItem",true)
    else
      animator.setAnimationState("chipState", storage.hide and "hidden" or "idle")
      object.setConfigParameter("retainObjectParametersInItem",false)
    end
  else
    animator.setAnimationState("chipState", "hidden")
  end
  setDescription()
end

-- The scan text. Programmed chips also show their status (see updateStatus).
-- A chip under force field protection shows no circuit name, node names or
-- remote nodes (see protection.lua; checked each time the text is set, and
-- when a player nearby sees the protection change).
PROTECTED_SCAN = "\n\n^orange;Protected by a force field: its circuitry can't be read.^white;"
-- Camouflaged, invisible or protected chips may say something else (see
-- objectScan in scantext.lua).
function setDescription()
  local chipname = chipName()
  self.scanConcealed = scanConcealed()
  -- lets the player's protection watch know to follow the walls behind it
  object.setConfigParameter("mceDisguised", (storage.camo or storage.hide) and true or false)
  local scan = objectScan({kind = "chip", what = chipname, skin = storage.skin, camo = storage.camo,
    invisible = storage.hide, pos = entity.position(), spaces = object.spaces()})
  if type(scan) == "table" then setScan(scan) return end
  local programmed = isProgrammed()
  local details
  if scan == "protected" then
    details = PROTECTED_SCAN
  elseif programmed then
    local status = self.statusShown and (STATUS_COLORS[self.statusShown] or "")..self.statusShown.."^white;" or "^red;ERROR: Status not found!^white;"
    details = circuitDetails(storage.circuitName, status, storage.updateDelta, storage.restInterval)
      ..nodeNamesText(storage)
      ..remoteNodesText(storage.netlist, world.getProperty("RemoteInputs", {}), world.getProperty("RemoteOutputs", {}))
  else
    -- a blank chip still has a name, but no circuit to show it for
    details = circuitDetails(nil, "^gray;No Circuitry^white;", storage.updateDelta, storage.restInterval)
  end
  -- opens with the panel line for its skin, in the scanner's race's voice
  -- (see panelScan in scantext.lua)
  -- races without a line of their own see what the chip is instead (the
  -- skin's generic lines are kept for disguises in "hidden")
  local texts = panelScan("chip", storage.skin, entity.position())
  texts.default = string.format(programmed and "A programmed %s." or "A programmable %s.", chipname)
  for race, line in pairs(texts) do texts[race] = line..details end
  setScan(texts)
end

function getXY(pos)
  x,y = pos:match("([^,]+),([^,]+)")
  return tonumber(x),tonumber(y)
end

-- Verification mode ("sleepVerify" : true in macrochipce.config).
-- Every line goes to starbound.log as "[MCE] {json}" with:
--   e  event: snap | in | chg | sleep | wake | mis | end
--   t  world time in milliseconds (can read 0 during load), k  this chip's
--      tick count since it loaded (the precise clock)
--   id chip position "x,y" (unique per world), n  circuit name
-- Events:
--   snap  full circuit state, on load and after every edit (cause: load | edit)
--   in    a main input changed (node, level)
--   chg   everything that changed in one tick (d = list of changes)
--   sleep the chip would go to sleep from here (state: asleep | timed | deep)
--   wake  something woke a would-be-asleep chip (causes, asleep since tick s)
--   evt   a clock reached its event and woke a chip in timed sleep
--   end   the chip unloaded (state = its shadow state at that moment)
--   mis   MISMATCH: the circuit changed in a way the chip's sleep state did
--         not predict (any change while asleep or deep; a non-clock change,
--         or a clock off its predicted value, in timed sleep).
-- Each change in d: p = component position (or "main" / a pin id),
--   c = component name, f = field, o = old value, v = new value.
function verifyLog(event, fields)
  local line = {e = event, t = math.floor(world.time() * 1000), k = self.tick, id = self.pos, n = storage.circuitName}
  for key, value in pairs(fields or {}) do line[key] = value end
  sb.logInfo("[MCE] %s", sb.printJson(line))
end

function verifyState()
  return {netlist = self.netlist, pins = self.pins, mainInputs = self.mainInputs, mainOutputs = self.mainOutputs}
end

function verifyNoteWake(cause)
  if cause.c == "input" then
    verifyLog("in", {node = cause.node, level = cause.level})
  end
  self.verifyWakes = self.verifyWakes or {}
  self.verifyWakes[#self.verifyWakes + 1] = cause
end

-- Verification keeps a shadow state that follows exactly the rule real
-- sleep uses (level "high" if set, level "low" otherwise),
-- while the chip itself still evaluates every tick.
-- Runs before each tick's evaluation: applies wakes, and for a chip in shadow
-- timed sleep, predicts whether a clock fires this tick (if not, advances
-- the shadow clocks so they can be checked against the real ones).
function verifyPreTick(dt)
  if (self.shadow == "scanning" or self.shadow == "timed") and self.shadowRemoteSeen
    and remoteSeqsMoved(self.shadowRemoteSeen) then
    verifyNoteWake({c = "remote"})
  end
  local wakes = self.verifyWakes
  self.verifyWakes = nil
  if wakes and self.shadow ~= "active" then
    verifyLog("wake", {causes = wakes, s = self.shadowSince, state = self.shadow})
    self.shadow = "active"
  end
  self.shadowEvent = false
  if self.shadow == "timed" then
    for _, c in ipairs(self.shadowClocks) do
      if clockFires(c, dt) then self.shadowEvent = true break end
    end
    if not self.shadowEvent then
      for _, c in ipairs(self.shadowClocks) do clockAdvance(c, dt) end
    end
  end
end

local function sameClock(expected, actual)
  if type(expected) == "table" then
    if type(actual) ~= "table" or #actual ~= #expected then return false end
    for i = 1, #expected do if expected[i] ~= actual[i] then return false end end
    return true
  end
  return expected == actual
end

-- Runs after each tick's evaluation: checks the tick against the shadow
-- state's prediction, then decides the next shadow state.
function verifyTick(changed, real, changes, remote)
  local state = self.shadow
  if state == "timed" then
    if self.shadowEvent then
      verifyLog("evt", {s = self.shadowSince})
      if #changes > 0 then verifyLog("chg", {d = changes}) end
      self.shadow = "active"
    elseif real then
      verifyLog("mis", {d = changes, s = self.shadowSince, state = "timed"})
      self.shadow = "active"
    else
      local wrong = {}
      for _, c in ipairs(self.shadowClocks) do
        local actual = clockActual(c)
        local expected = c.kind == "delay" and c.lefts or c.v
        if not sameClock(expected, actual) then
          wrong[#wrong + 1] = {p = c.pos, c = c.kind, f = "clock", o = expected, v = actual}
        end
      end
      if #wrong > 0 then
        verifyLog("mis", {d = wrong, s = self.shadowSince, state = "timed"})
        self.shadow = "active"
      elseif #changes > 0 then
        verifyLog("chg", {d = changes})
      end
    end
  elseif state ~= "active" then
    if changed then
      verifyLog("mis", {d = changes, s = self.shadowSince, state = state})
      self.shadow = "active"
    end
  elseif #changes > 0 then
    verifyLog("chg", {d = changes})
  end

  if self.shadow == "active" then
    local nextS = nextState(self.shadowTimed, not self.shadowTimed, changed, real, remote)
    if nextS ~= "active" then
      self.shadow = nextS
      self.shadowSince = self.tick
      self.shadowRemoteSeen = remote and remoteSeqs() or nil
      if nextS == "timed" then self.shadowClocks = findClocks() end
      verifyLog("sleep", {state = nextS})
    end
  end
end
