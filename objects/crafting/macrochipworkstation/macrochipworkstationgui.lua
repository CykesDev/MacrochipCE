require "/scripts/vec2.lua"
require "/scripts/Storm_UI/table.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"
require "/objects/wired/chips/scripts/subcircuit.lua"

-- The workstation has two slots:
--   Insert Chip   Macrochips: upload their circuit, write to them, erase them
--   Mount Data    Datasticks: upload their circuit (read-only, never written)
-- Download writes the selected stored circuit to the inserted chip(s); for a
-- sub-circuit, or with no chip inserted, it ejects a new Datastick of it
-- instead (they cost nothing). Write To copies the mounted Datastick's
-- circuit straight onto the chip. Sub-circuits are stored as truth tables
-- only, so they are never written to a chip: they are placed in the editor.

SLOT_CHIP, SLOT_DATA = "itemSlot_chip", "itemSlot_data"
EMPTY_NAME = "^gray;<Empty>"
VALID_ICON = "/objects/crafting/macrochipworkstation/gui/validitem.png:"
DEFAULT_HELP = "Insert a chip or mount a Datastick"

function init()
  self.ID = pane.sourceEntity()
  self.position = world.entityPosition(self.ID)
  self.savedData = world.getObjectParameter(self.ID,"savedData",{})
  self.item = world.getObjectParameter(self.ID,"item",nil)    -- Insert Chip
  self.stick = world.getObjectParameter(self.ID,"stick",nil)  -- Mount Data
  self.circuitList = "circuitScrollArea.circuitList"
  self.storedCircuits = self.savedData.storedCircuits or {}
  self.slotHelp = {}
  sortCircuitList()
  widget.setItemSlotItem(SLOT_CHIP,self.item)
  widget.setItemSlotItem(SLOT_DATA,self.stick)
  if self.item then insertedChip(self.item,false) end
  if self.stick then insertedStick(self.stick,false) end
  enableButtons()
end

function update(dt)

end

-- ITEM SLOTS

function swapItem(slot)
  self.help = nil
  if self.awaitingConfirmation then closeConfirmPanel(true) end
  if self.renaming then closeRenameTextBox() end
  local held = player.swapSlotItem()
  if slot == SLOT_DATA then
    player.setSwapSlotItem(self.stick)
    self.stick = held
    saveSlot(SLOT_DATA)
    if held then insertedStick(held,true) else removed(SLOT_DATA) end
  else
    player.setSwapSlotItem(self.item)
    self.item = held
    saveSlot(SLOT_CHIP)
    if held then insertedChip(held,true) else removed(SLOT_CHIP) end
  end
  enableButtons()
end

-- Shows a slot's item and keeps it in the workstation (so it is still there
-- when the window is reopened, or the workstation is picked up).
function saveSlot(slot)
  if slot == SLOT_DATA then
    widget.setItemSlotItem(SLOT_DATA,self.stick)
    world.sendEntityMessage(self.ID,"saveItem",self.stick,"stick")
  else
    widget.setItemSlotItem(SLOT_CHIP,self.item)
    world.sendEntityMessage(self.ID,"saveItem",self.item,"item")
  end
end

function isChip(item) return item.name:sub(-9) == "macrochip" end
function isStick(item) return item.name == "vcdatastick" or item.name == "scdatastick" end

-- The circuit data a Datastick holds, or nil for a blank or damaged stick.
function stickData(item)
  local data = item.parameters and item.parameters.savedData
  if type(data) ~= "table" then return nil end
  if isSubCircuit(data) then
    return validSubCircuit(data.sub) and data or nil
  end
  return type(data.netlist) == "table" and data or nil
end

function wrongItemText(item)
  if item.name == "autochip" then
    return "^red;ERROR 404^white; - Wrong chip type"
  elseif item.name == "banana" then
    return "^yellow;ERROR 404.04^white; - Invalid banana"
  elseif item.name == "fishnchips" then
    return "^yellow;ERROR 404.03^white; - Not those kind"
  end
  return "^red;ERROR 404^white; - Invalid item"
end

function insertedChip(item,sfx)
  local valid
  if isChip(item) then
    valid = true
    self.slotHelp[SLOT_CHIP] = nil
  elseif isStick(item) then
    self.slotHelp[SLOT_CHIP] = "Datasticks go in the Mount Data slot"
  else
    self.slotHelp[SLOT_CHIP] = wrongItemText(item)
  end
  setValid(SLOT_CHIP, valid)
  self.chipValid = valid
  if sfx then playResult(valid) end
  -- circuits are never left unnamed
  local save = valid and item.parameters and item.parameters.savedData
  if save and (save.circuitName or "") == "" then
    save = copyData(save)
    save.circuitName = randomCircuitName()
    writeChip(save, true)
  end
end

function insertedStick(item,sfx)
  local valid
  self.stickData = nil
  if isStick(item) then
    if item.count ~= 1 then
      self.slotHelp[SLOT_DATA] = "Please mount a single Datastick"
    else
      self.stickData = stickData(item)
      if self.stickData then
        valid = true
        self.slotHelp[SLOT_DATA] = nil
      else
        -- read-only: a blank stick can never be written, so it is no use
        self.slotHelp[SLOT_DATA] = "This Datastick is blank"
      end
    end
  elseif isChip(item) then
    self.slotHelp[SLOT_DATA] = "Macrochips go in the Insert Chip slot"
  else
    self.slotHelp[SLOT_DATA] = wrongItemText(item)
  end
  setValid(SLOT_DATA, valid)
  self.stickValid = valid
  if sfx then playResult(valid) end
end

function removed(slot)
  setValid(slot, nil)
  if slot == SLOT_DATA then
    self.stickValid, self.stickData = nil, nil
  else
    self.chipValid = nil
  end
  self.slotHelp[slot] = nil
end

function setValid(slot, valid)
  local image = slot == SLOT_DATA and "validItemData" or "validItem"
  local state = valid == nil and "nil" or tostring(valid == true)
  if slot == SLOT_DATA and not self.stick then state = "nil" end
  if slot == SLOT_CHIP and not self.item then state = "nil" end
  widget.setImage(image, VALID_ICON..state)
end

function playResult(ok)
  widget.playSound(ok and "/sfx/interface/clickon_success.ogg" or "/sfx/interface/clickon_error.ogg", 0, 1)
end

-- What Upload would store: the chip's or the Datastick's circuit. With both
-- slots filled nothing is uploaded, so the choice is never a guess.
function uploadSource()
  if self.item and self.stick then return nil end
  if self.item then
    return self.chipValid and self.item.parameters and self.item.parameters.savedData or nil
  end
  if self.stick then return self.stickValid and self.stickData or nil end
end

-- The mounted Datastick's circuit, when Write To can copy it to the chip:
-- a full circuit (not a sub-circuit) and a valid chip inserted.
function writeToSource()
  if not (self.chipValid and self.stickValid) then return nil end
  if isSubCircuit(self.stickData) then return nil end
  return self.stickData
end

-- The help line: a problem with an item comes first, then the last thing
-- done (until the next item swap or row choice), then what the slots hold.
function statusText()
  local problem = self.slotHelp[SLOT_CHIP] or self.slotHelp[SLOT_DATA]
  if problem then return problem end
  if self.help then return self.help end
  local chip = self.item and self.chipValid
  local stick = self.stick and self.stickValid
  local sub = stick and isSubCircuit(self.stickData)
  local chips = chip and self.item.count ~= 1
  if chip and stick then
    if sub then return "Sub-circuits are placed in the editor" end
    return "Ready to Write To (remove one to upload)"
  elseif chip then
    return (chips and "Macrochips" or "Macrochip").." inserted (no Datastick)"
  elseif stick then
    return (sub and "Sub-Circuit Datastick" or "Datastick").." mounted (no Macrochip)"
  end
  return DEFAULT_HELP
end

-- The selected row: its list item, its widget data and its stored circuit.
function selectedRow()
  local listItem = widget.getListSelected(self.circuitList)
  if not listItem then return nil end
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
  if not data then return nil end
  local entry = self.storedCircuits[data.listPosition]
  return listItem, data, entry and entry.data
end

function enableButtons()
  local listItem, data, stored = selectedRow()
  local chipData = self.chipValid and self.item and self.item.parameters and self.item.parameters.savedData
  local source = uploadSource()
  local both = self.item ~= nil and self.stick ~= nil
  if self.renaming or self.awaitingConfirmation then
    data, stored, source, chipData = nil, nil, nil, nil
  end
  widget.setButtonEnabled("btnRename", stored ~= nil)
  widget.setButtonEnabled("btnBinDelete", stored ~= nil)
  widget.setButtonEnabled("btnUpload", data ~= nil and source ~= nil)
  widget.setButtonEnabled("btnDownload", stored ~= nil)
  local busy = self.renaming or self.awaitingConfirmation
  widget.setButtonEnabled("btnWriteTo", not busy and writeToSource() ~= nil)
  widget.setButtonEnabled("btnErase", chipData ~= nil)

  -- the current circuit is the one Upload would store
  local text, bg = "", "disabled"
  if both then
    text = "^gray;Chip and Datastick inserted"
  elseif self.item and self.chipValid then
    local save = self.item.parameters and self.item.parameters.savedData
    text, bg = save and save.circuitName or EMPTY_NAME, save and "active" or "inactive"
  elseif self.stick and self.stickValid then
    text, bg = self.stickData.circuitName or "Unnamed", "active"
  end
  widget.setText("currentCircuitName", text)
  widget.setImage("currentCircuitBG","/objects/crafting/macrochipworkstation/gui/currentcircuit.png:"..bg)

  widget.setText("helpText", statusText())
end

-- STORED CIRCUITS

-- The circuit table's detail columns for one row: update delta and rest
-- interval (or, for a sub-circuit, its storage and operations)
-- and the circuit type. savedData is nil for an empty slot, which leaves them blank.
CIRCUIT_TYPE_ICON = "/objects/crafting/macrochipworkstation/gui/circuittypes.png"
function setRowDetails(listItem, savedData)
  local row = string.format("%s.%s.", self.circuitList, listItem)
  local deltaText, restText, typeIcon = "", "", ""
  if savedData then
    if isSubCircuit(savedData) and type(savedData.sub) == "table" then
      local storage = savedData.sub.storage
      deltaText = "^cyan;"..(storage and string.format("%.1f KB", storage / 1024) or "-").."^white;"
      restText = "^cyan;"..subOperationsText(savedData.sub).." ops^white;"
    else
      deltaText, restText = timingValues(savedData.updateDelta, savedData.restInterval)
    end
    local frame = CIRCUIT_TYPE_ICON..(isSubCircuit(savedData) and ":subcircuit" or ":circuit")
    -- until the icon art exists, leave the marker empty instead of erroring
    if pcall(root.imageSize, frame) then typeIcon = frame end
  end
  widget.setText(row.."updateDelta", deltaText)
  widget.setText(row.."restInterval", restText)
  widget.setImage(row.."circuitType", typeIcon)
end

function sortCircuitList()
  widget.clearListItems(self.circuitList)
  local named,unnamed = {},{}
  for i = 1,#self.storedCircuits do
    local circuit = self.storedCircuits[i]
    if circuit.name == "<Unassigned>" then
      table.insert(unnamed,self.storedCircuits[i])
    elseif circuit.name == EMPTY_NAME then
      -- nothin'
    else
      table.insert(named,self.storedCircuits[i])
    end
  end
  table.sort(named, function (a,b)
  	return a.name < b.name
  end)
  self.storedCircuits = SUI.table.combine(named,unnamed)
  if #self.storedCircuits < 20 then
    self.storedCircuits[#self.storedCircuits+1] = {name = EMPTY_NAME}
  end
  local i = 1
  for _,circuit in ipairs(self.storedCircuits) do
    local listItem = widget.addListItem(self.circuitList)
    widget.setText(string.format("%s.%s.circuitNumber", self.circuitList, listItem), i)
    widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), circuit.name)
    widget.setData(string.format("%s.%s", self.circuitList, listItem), {name = circuit.name, listPosition = i})
    setRowDetails(listItem, circuit.data)
    i = i + 1
  end
  enableButtons()
  saveData()
end

-- callbacks
function setStoredCircuitSelect()
  if self.awaitingConfirmation then
    if self.listItem then widget.setListSelected(self.circuitList, self.listItem) end
    return
  end
  if self.renaming then closeRenameTextBox(true) end
  widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  widget.setVisible("helpText",true)
  widget.setVisible("lblRename",false)
  widget.setVisible("renameTextbox",false)
  widget.blur("renameTextbox")
  local listItem, data = selectedRow()
  self.help = nil
  self.listItem = listItem
  self.listPosition = data and data.listPosition
  enableButtons()
end

function doRenameOption()
  if self.awaitingConfirmation then return end
  if self.renamed then self.renamed = nil return end
  widget.setVisible("helpText",false)
  widget.setVisible("lblRename",true)
  widget.setVisible("renameTextbox",true)
  widget.setText("renameTextbox","")
  widget.focus("renameTextbox")
  local _, data = selectedRow()
  self.oldName = data.name
  self.renaming = true
  enableButtons()
end

function doRename()
  if self.awaitingConfirmation then return end
  if self.textboxEnter then
    self.textboxEnter = nil
    closeRenameTextBox()
    return
  end
  widget.setVisible("helpText",false)
  widget.setVisible("lblRename",true)
  widget.setVisible("renameTextbox",true)
end

function saveData()
  local data = {storedCircuits = self.storedCircuits}
  world.sendEntityMessage(self.ID,"setData",data)
end

function doRenameEnter()
  if self.awaitingConfirmation then return end
  local enteredText = widget.getText("renameTextbox")
  local listItem, data = selectedRow()
  enteredText = enteredText:match("^%s*(.-)%s*$") -- remove any leading/trailing whitespace
  if enteredText == "" then enteredText = self.oldName end
  data.name = enteredText
  widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), enteredText)
  widget.setData(string.format("%s.%s", self.circuitList, listItem), data)
  widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  self.storedCircuits[data.listPosition].name = enteredText
  self.storedCircuits[data.listPosition].data.circuitName = enteredText
  self.textboxEnter = true
  saveData()
end

function closeRenameTextBox(forced)
  widget.setText("renameTextbox","")
  widget.blur("renameTextbox")
  widget.setVisible("helpText",true)
  widget.setVisible("lblRename",false)
  widget.setVisible("renameTextbox",false)
  self.renaming = nil
  enableButtons()
end

function doBinDelete()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox() end
  askForConfirmation("binDelete")
end

-- UPLOAD: the chip's or the Datastick's circuit into the selected row
function doUpload()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  local listItem, data = selectedRow()
  if not data or not uploadSource() then return end
  if data.name ~= EMPTY_NAME then
    askForConfirmation("uploadOverwrite")
    return
  end
  storeUpload(listItem, data)
end

function storeUpload(listItem, data)
  local save = storableData(uploadSource())
  local circuitName = save.circuitName
  if not circuitName or circuitName == "" then circuitName = "<Unassigned>" end
  local wasEmpty = data.name == EMPTY_NAME
  self.storedCircuits[data.listPosition] = { name = circuitName, data = save }
  widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), circuitName)
  widget.setData(string.format("%s.%s", self.circuitList, listItem), { name = circuitName, listPosition = data.listPosition })
  setRowDetails(listItem, save)
  if wasEmpty and data.listPosition < 20 then
    local addEmptyItem = widget.addListItem(self.circuitList)
    widget.setText(string.format("%s.%s.circuitNumber", self.circuitList, addEmptyItem), data.listPosition+1)
    widget.setText(string.format("%s.%s.circuitName", self.circuitList, addEmptyItem), EMPTY_NAME)
    widget.setData(string.format("%s.%s", self.circuitList, addEmptyItem), { name = EMPTY_NAME, listPosition = data.listPosition+1 })
    setRowDetails(addEmptyItem, nil)
    self.storedCircuits[data.listPosition+1] = { name = EMPTY_NAME }
  end
  self.help = (isSubCircuit(save) and "Sub-circuit" or "Circuit").." uploaded"
  enableButtons()
  widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
  saveData()
end

-- DOWNLOAD: writes the selected circuit to the inserted chip(s). For a
-- sub-circuit (never written to a chip) or with no chip inserted, it ejects
-- a new Datastick of the circuit instead: Datasticks are read-only and free,
-- so a new one is made every time and none is ever overwritten.
function doDownload()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  local _, _, stored = selectedRow()
  if not stored then return end
  if self.chipValid and not isSubCircuit(stored) then
    if self.item.parameters and self.item.parameters.savedData then
      askForConfirmation("downloadOverwrite")
      return
    end
    writeChip(copyData(stored))
    return
  end
  ejectStick(stored)
end

function ejectStick(stored)
  local item, parameters = datastickItem(stored)
  world.spawnItem(item, vec2.add(self.position, {0, 2}), 1, parameters)
  widget.playSound("/sfx/objects/chest_small_open.ogg", 0, 0.4)
  self.help = item == "scdatastick" and "Ejected a Sub-Circuit Datastick" or "Ejected a Circuit Datastick"
  enableButtons()
end

-- WRITE TO: the mounted Datastick's circuit straight onto the inserted
-- chip(s), without storing it first. Not for sub-circuits.
function doWriteTo()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  if not writeToSource() then return end
  if self.item.parameters and self.item.parameters.savedData then
    askForConfirmation("writeOverwrite")
    return
  end
  writeChip(storableData(writeToSource()))
end

function writeChip(save, quiet)
  local shortDesc, chipKind
  if self.item.name == "macrochip" then
    shortDesc, chipKind = "Programmed Macrochip", "Macrochip"
  elseif self.item.name == "minimacrochip" then
    shortDesc, chipKind = "Prog. Minimacrochip", "Minimacrochip"
  elseif self.item.name == "remotemacrochip" then
    shortDesc, chipKind = "Prog. Remote Macrochip", "Remote Macrochip"
  elseif self.item.name == "megamacrochip" then
    shortDesc, chipKind = "Prog. Megamacrochip", "oversized Megamacrochip"
  elseif self.item.name == "gigamacrochip" then
    shortDesc, chipKind = "Prog. Gigamacrochip", "colossal Gigamacrochip"
  end
  -- the same text a programmed chip item gets when it is picked up
  local desc = "A ^darkcyan;programmed^white; "..(chipKind or "Macrochip").."."
    ..circuitDetails(save.circuitName, nil, save.updateDelta, save.restInterval)
  self.item.parameters = nodeTooltip({
    shortdescription = shortDesc, description = desc,
    savedData = save
  }, save)
  saveSlot(SLOT_CHIP)
  if not quiet then
    widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
    self.help = self.item.count == 1 and "Circuit written to the chip" or "Circuit written to the chips"
  end
  enableButtons()
end

function doErase()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  if not (self.chipValid and self.item.parameters and self.item.parameters.savedData) then return end
  askForConfirmation("erase")
end

-- CONFIRMATION PANEL FUNCTIONS
function askForConfirmation(about)
  local text = "Are you sure you wish to\n"
  local chips = self.item and self.item.count ~= 1
  if about == "binDelete" then
    text = text.."delete the current data\nin that workstation slot?"
  elseif about == "erase" then
    text = text.."erase the current circuit\n data on "..(chips and "these macrochips?" or "this macrochip?")
  elseif about == "writeOverwrite" or about == "downloadOverwrite" then
    text = text.."overwrite the circuit data\nof "..(chips and "these macrochips?" or "this macrochip?")
  elseif about == "uploadOverwrite" then
    text = text.."overwrite the circuit data\nin that workstation slot?"
  end
  openConfirmPanel(text)
  self.awaitingConfirmation = about
  enableButtons()
end

function openConfirmPanel(text)
  if self.renaming then closeRenameTextBox() end
  widget.setVisible("confirmationPanelBG",true)
  widget.setText("confirmationPanelText", text)
  widget.setVisible("confirmationPanelText",true)
  widget.setVisible("btnConfirmationYes",true)
  widget.setVisible("btnConfirmationNo",true)
  widget.setButtonEnabled("btnConfirmationYes",true)
  widget.setButtonEnabled("btnConfirmationNo",true)
end

function closeConfirmPanel(forced)
  if forced then widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1) end
  widget.setVisible("confirmationPanelBG",false)
  widget.setVisible("confirmationPanelText",false)
  widget.setVisible("btnConfirmationYes",false)
  widget.setVisible("btnConfirmationNo",false)
  widget.setButtonEnabled("btnConfirmationYes",false)
  widget.setButtonEnabled("btnConfirmationNo",false)
  self.awaitingConfirmation = nil
  enableButtons()
end

function doConfirmYes()
  local about = self.awaitingConfirmation
  closeConfirmPanel()
  confirmedYes(about)
end

function doConfirmNo()
  closeConfirmPanel()
end

function confirmedYes(about)
  if about == "binDelete" then
    local _, data = selectedRow()
    if not data then return end
    table.remove(self.storedCircuits, data.listPosition)
    widget.playSound("/sfx/interface/nav_computer_off.ogg", 0, 1)
    self.listItem = nil
    sortCircuitList()
  elseif about == "uploadOverwrite" then
    local listItem, data = selectedRow()
    if data and uploadSource() then storeUpload(listItem, data) end
  elseif about == "downloadOverwrite" then
    local _, _, stored = selectedRow()
    if stored and not isSubCircuit(stored) and self.chipValid then writeChip(copyData(stored)) end
  elseif about == "writeOverwrite" then
    if writeToSource() then writeChip(storableData(writeToSource())) end
  elseif about == "erase" then
    if not self.chipValid then return end
    widget.playSound("/sfx/interface/nav_computer_off.ogg", 0, 1)
    local count = self.item.count
    self.item = root.createItem(self.item.name)
    self.item.count = count
    saveSlot(SLOT_CHIP)
    self.help = count == 1 and "Macrochip erased" or "Macrochips erased"
    enableButtons()
  end
end
