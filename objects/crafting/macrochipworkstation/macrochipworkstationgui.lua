require "/scripts/Storm_UI/table.lua"
require "/objects/wired/chips/scripts/circuitinfo.lua"

function init()
  self.ID = pane.sourceEntity()
  self.savedData = world.getObjectParameter(self.ID,"savedData",{})
  self.item = world.getObjectParameter(self.ID,"item",nil)
  self.circuitList = "circuitScrollArea.circuitList"
  self.storedCircuits = self.savedData.storedCircuits or {}
  self.circuitName = ""
  sortCircuitList()
  self.validItem = false
  widget.setButtonEnabled("btnRename", false)
  widget.setButtonEnabled("btnUpload", false)
  widget.setButtonEnabled("btnDownload", false)
  widget.setItemSlotItem("itemSlot_chip",self.item)
  if self.item then inserted(self.item,false) end
end

function update(dt)

end

function swapItem(slot)
  local swapItem = player.swapSlotItem()
  player.setSwapSlotItem(self.item)
  widget.setItemSlotItem(slot,swapItem)
  self.newItem = swapItem
  world.sendEntityMessage(self.ID,"saveItem",swapItem)
  checkItem()
end

function checkItem()
  if not self.newItem and not self.item then
    validItem()
  elseif self.newItem and (not self.item or (self.item and (self.newItem.count ~= self.item.count or self.newItem.name  ~= self.item.name))) then
    inserted(self.newItem)
  elseif self.newItem and self.newItem.name == self.item.name then
    if self.item.name:sub(-9) == "macrochip" then
      if self.circuitName ~= "" and not self.newItem.parameters.savedData then
        self.circuitName = ""
        inserted(self.newItem)
      elseif self.newItem.parameters and self.newItem.parameters.savedData and self.circuitName ~= self.newItem.parameters.savedData.circuitName then
        inserted(self.newItem)
      end
    end    
  elseif not self.newItem and self.item then
    widget.setText("helpText","Please insert macrochip")
    widget.setButtonEnabled("btnCurrentCircuit",false)
    widget.setChecked("btnCurrentCircuit",false)
    self.item = nil
    validItem()
  end
end

function enableButtons()
  local listItem = widget.getListSelected(self.circuitList)
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
  local stored = data ~= nil
  local storedCircuit = stored and self.storedCircuits[data.listPosition].data
  local programmed = self.item and self.item.parameters.savedData ~= nil
  --sb.logInfo(self.item and SUI.table.dump(self.item) or "")
  if self.renaming or self.awaitingConfirmation then
    listItem,data,stored,current,progammed,broadcast = false,false,false,false,false,false
  end
  widget.setButtonEnabled("btnBroadcast", storedCircuit)
  widget.setButtonEnabled("btnRename", storedCircuit)
  widget.setButtonEnabled("btnBinDelete", storedCircuit)
  widget.setButtonEnabled("btnUpload", stored and programmed)
  if not self.item or (self.item and self.item.name ~= "vcdatastick") then
    widget.setButtonEnabled("btnDownload", storedCircuit and self.validItem)
    widget.setButtonEnabled("btnErase", programmed)
  else
    widget.setButtonEnabled("btnDownload", false)
    widget.setButtonEnabled("btnErase", false)
  end
  local currentText = self.validItem and (programmed and self.circuitName or "^gray;<Empty>") or ""
  widget.setText("currentCircuitName", currentText)
  local currentBG = self.validItem and (programmed and "active" or "inactive") or "disabled"
  widget.setImage("currentCircuitBG","/objects/crafting/macrochipworkstation/gui/currentcircuit.png:"..currentBG)
end

function inserted(item,sfx)
  self.item = item
  if item.name:sub(-9) == "macrochip" then
    if item.count == 1 then
      widget.setText("helpText","Macrochip inserted")
    else
      widget.setText("helpText","Macrochips inserted")
    end
    if sfx then widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1) end
    validItem(true,item)
  elseif item.name == "vcdatastick" then
    if item.count == 1 then
      widget.setText("helpText","Datastick inserted")
      if sfx then widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1) end
      validItem(true,item)
    else
      validItem(false)
      widget.setText("helpText","Please insert a single datastick")
      if sfx then widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1) end
    end
  else
    if item.name == "autochip" then
      widget.setText("helpText","^red;ERROR 404^white; - Wrong chip type")
    elseif item.name == "banana" then
      widget.setText("helpText","^yellow;ERROR 404.04^white; - Invalid banana")
    elseif item.name == "fishnchips" then
      widget.setText("helpText","^yellow;ERROR 404.03^white; - Not those kind")
    else
      widget.setText("helpText","^red;ERROR 404^white; - Invalid item")
    end
    if sfx then widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1) end
    validItem(false)
  end
end

function validItem(valid,item)
  if self.circuitName == "" and self.autoRename then return end
  self.autoRename = nil
  if self.awaitingConfirmation == false then closeConfirmPanel() self.awaitingConfirmation = nil end
  widget.setImage("validItem","/objects/crafting/macrochipworkstation/gui/validItem.png:"..tostring(valid))
  local programmed
  if valid and item.parameters.savedData then
    programmed = true
    self.circuitName = item.parameters.savedData.circuitName
    if self.circuitName == "" then -- circuits are never left unnamed
      self.circuitName = randomCircuitName()
      self.item.parameters.savedData.circuitName = self.circuitName
      --sb.logInfo("Rename chip "..self.circuitName.."!")
      self.autoRename = true
      downloadToChip(true)
    end
  end
  self.validItem = valid or false
  enableButtons()
end

-- The circuit table's detail columns for one row: circuit type, update delta
-- and rest interval. savedData is nil for an empty slot, which leaves them blank.
CIRCUIT_TYPE_ICON = "/objects/crafting/macrochipworkstation/gui/circuittypes.png"
function setRowDetails(listItem, savedData)
  local row = string.format("%s.%s.", self.circuitList, listItem)
  local deltaText, restText, typeIcon = "", "", ""
  if savedData then
    deltaText, restText = timingValues(savedData.updateDelta, savedData.restInterval)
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
    elseif circuit.name == "^gray;<Empty>" then
      -- nothin'
    else
      table.insert(named,self.storedCircuits[i])
    end
    --if type(circuit.broadcast) == "nil" then circuit.broadcast = false end
  end
  table.sort(named, function (a,b)
  	return a.name < b.name
  end)
  self.storedCircuits = SUI.table.combine(named,unnamed)
  if #self.storedCircuits < 20 then
    self.storedCircuits[#self.storedCircuits+1] = {name = "^gray;<Empty>"}--, broadcast = false}
  end
  local i = 1
  for _,circuit in ipairs(self.storedCircuits) do
    local listItem = widget.addListItem(self.circuitList)
    widget.setText(string.format("%s.%s.circuitNumber", self.circuitList, listItem), i)
    widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), circuit.name)
    widget.setData(string.format("%s.%s", self.circuitList, listItem), {name = circuit.name, listPosition = i})
    setRowDetails(listItem, circuit.data)
    --widget.setImage(string.format("%s.%s.broadcastIcon", self.circuitList, listItem), "/objects/crafting/macrochipworkstation/gui/broadcasticon.png:"..(circuit.broadcast and "true" or "false"))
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
  enableButtons()
  widget.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  widget.setVisible("helpText",true)
  widget.setVisible("lblRename",false)
  widget.setVisible("renameTextbox",false)
  widget.blur("renameTextbox")
  local listItem = widget.getListSelected(self.circuitList)
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
  self.listItem = listItem
  self.listPosition = data.listPosition
end

function doRenameOption()
  if self.awaitingConfirmation then return end
  if self.renamed then self.renamed = nil return end
  widget.setVisible("helpText",false)
  widget.setVisible("lblRename",true)
  widget.setVisible("renameTextbox",true)
  widget.setText("renameTextbox","")
  widget.focus("renameTextbox")
  local listItem = widget.getListSelected(self.circuitList)
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
  self.oldName = data.name
  self.renaming = true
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
  local listItem = widget.getListSelected(self.circuitList)
  enteredText = enteredText:match("^%s*(.-)%s*$") -- remove any leading/trailing whitespace
  if enteredText == "" then enteredText = self.oldName end
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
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
  --if forced then widget.playSound("/sfx/interface/clickon_error.ogg", 0, 1) end
  widget.setText("renameTextbox","")
  widget.blur("renameTextbox")
  widget.setVisible("helpText",true)
  widget.setVisible("lblRename",false)
  widget.setVisible("renameTextbox",false)
  self.renaming = nil
end

function doBinDelete()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox() end
  askForConfirmation("binDelete")
end

function doUpload()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  local listItem = widget.getListSelected(self.circuitList)
  local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
  if data.name ~= "^gray;<Empty>" then
    askForConfirmation("uploadOverwrite")
    return
  end
  local currentChip = self.item.parameters
  local circuitName = currentChip.savedData.circuitName
  if circuitName == "" then circuitName = "<Unassigned>" end
  self.storedCircuits[data.listPosition] = { name = circuitName, data = currentChip.savedData }
  widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), circuitName)
  widget.setData(string.format("%s.%s", self.circuitList, listItem), { name = circuitName, listPosition = data.listPosition, savedData = currentChip.savedData })
  setRowDetails(listItem, currentChip.savedData)
  if data.listPosition < 20 then
    local addEmptyItem = widget.addListItem(self.circuitList)
    widget.setText(string.format("%s.%s.circuitNumber", self.circuitList, addEmptyItem), data.listPosition+1)
    widget.setText(string.format("%s.%s.circuitName", self.circuitList, addEmptyItem), "^gray;<Empty>")
    widget.setData(string.format("%s.%s", self.circuitList, addEmptyItem), { name = "^gray;<Empty>", listPosition = data.listPosition+1 })
    setRowDetails(addEmptyItem, nil)
    self.storedCircuits[data.listPosition+1] = { name = "^gray;<Empty>" }
  end
  if self.item.name == "vcdatastick" then
    -- consume?
  end
  enableButtons()
  widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
  saveData()
end

function doDownload()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  if self.item.parameters.savedData then
    askForConfirmation("downloadOverwrite")
    return
  end
  downloadToChip()
end

function downloadToChip(unnamed)
  local listItem, data, listPosition, circuitName, save, shortDesc
  local newChip = self.item
  if unnamed then
    save = self.item.parameters.savedData
    circuitName = save.circuitName
  else
    listItem = widget.getListSelected(self.circuitList)
    data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
    listPosition = data.listPosition
    save = self.storedCircuits[listPosition].data
    circuitName = save.circuitName
  end
  local chipKind
  if self.item.name == "macrochip" then
    shortDesc, chipKind = "Programmed Macrochip", "Macrochip"
  elseif self.item.name == "minimacrochip" then
    shortDesc, chipKind = "Prog. Minimacrochip", "Minimacrochip"
  elseif self.item.name == "remotemacrochip" then
    shortDesc, chipKind = "Prog. Remote Macrochip", "Remote Macrochip"
  elseif self.item.name == "megamacrochip" then
    shortDesc, chipKind = "Prog. Megamacrochip", "oversized Megamacrochip"
  end
  -- the same text a programmed chip item gets when it is picked up
  local desc = "A ^darkcyan;programmed^white; "..(chipKind or "Macrochip").."."
    ..circuitDetails(circuitName, nil, save.updateDelta, save.restInterval)
  newChip.parameters = {
    shortdescription = shortDesc, description = desc,
    savedData = save
  }
  widget.setItemSlotItem("itemSlot_chip",newChip)
  widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
  self.item = newChip
  validItem(true,self.item)
end

function doErase()
  if self.awaitingConfirmation then return end
  if self.renaming then closeRenameTextBox(true) end
  askForConfirmation("erase")
end

-- CONFIRMATION PANEL FUNCTIONS
function askForConfirmation(about)
  local text = "Are you sure you wish to\n"
  if about == "binDelete" then
    text = text.."delete the current data\nin that workstation slot?"
  elseif about == "erase" then
    text = text.."erase the current circuit\n data on "..(self.item.count == 1 and "this macrochip?" or "these macrochips?")
  elseif about == "downloadOverwrite" then
    text = text.."overwrite the circuit data\nof "..(self.item.count == 1 and "this macrochip?" or "these macrochips?")
  elseif about == "uploadOverwrite" then
    text = text.."overwrite the circuit data\nin that workstation slot?"
  end
  openConfirmPanel(text)
  self.awaitingConfirmation = about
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
  self.awaitingConfirmation = false
end

function doConfirmYes()
  confirmedYes(self.awaitingConfirmation)
  closeConfirmPanel()
end

function doConfirmNo()
  closeConfirmPanel()
end

function confirmedYes(about)
  if about == "binDelete" then
    local listItem = widget.getListSelected(self.circuitList)
    local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
    table.remove(self.storedCircuits, data.listPosition)
    widget.playSound("/sfx/interface/nav_computer_off.ogg", 0, 1)
    widget.removeListItem(self.circuitList, data.listPosition)
    self.listItem = nil
    sortCircuitList()
  elseif about == "uploadOverwrite" then
    local listItem = widget.getListSelected(self.circuitList)
    local data = widget.getData(string.format("%s.%s", self.circuitList, listItem))
    local currentChip = self.item.parameters
    local circuitName = currentChip.savedData.circuitName
    if circuitName == "" then circuitName = "<Unassigned>" end
    self.storedCircuits[data.listPosition].name = circuitName
    self.storedCircuits[data.listPosition] = {name = circuitName, data = currentChip.savedData}
    widget.setText(string.format("%s.%s.circuitName", self.circuitList, listItem), circuitName)
    widget.setData(string.format("%s.%s", self.circuitList, listItem), {name = circuitName, listPosition = data.listPosition, savedData = currentChip.savedData})
    setRowDetails(listItem, currentChip.savedData)
    widget.playSound("/sfx/interface/nav_computer_on.ogg", 0, 1)
    saveData()
  elseif about == "downloadOverwrite" then
    downloadToChip()
  elseif about == "erase" then
    widget.playSound("/sfx/interface/nav_computer_off.ogg", 0, 1)
    local count = self.item.count
    self.item = root.createItem(self.item.name)
    self.item.count = count
    widget.setItemSlotItem("itemSlot_chip",self.item)
    validItem(true,self.item)
  end
end
