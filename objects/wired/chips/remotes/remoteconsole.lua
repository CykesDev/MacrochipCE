-- GUI scripts
require "/scripts/Storm_UI/stormGUI.lua"
require "/objects/wired/chips/scripts/protection.lua"

function init()
  -- Force field protection (see protection.lua): a protected node's window
  -- opens view-only (Cancel closes it, nothing else does anything), or not
  -- at all (with a message, unless "hidden"), as macrochipce.config says.
  local access = windowAccess(pane.sourceEntity())
  if access == "refuse" or access == "hidden" then
    -- ("hidden": the same, without the message)
    self.refused = true
    if access == "refuse" then player.interact("ShowPopup", {message = PROTECTED_MESSAGE.remote}) end
    pane.dismiss()
    return
  end
  self.readOnly = access == "view"
  initMain()
end

function initMain()
  self.canvas = widget.bindCanvas("remoteCanvas")
  self.screen = "main"
  SUI.addElement("accept",{
    zLevel = 1,pos = {6,5},
    images = {
               { png = "/objects/wired/chips/console/options/button.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},pressedOffset = {1,-1},zLevel = 1 }
             },
    texts = {
               { text = "ACCEPT",pos = {24,3},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},pressedOffset = {1,-1},zLevel = 2 },
            },
    mouseOver = {0,0,47,14},
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("lit",{
    zLevel = 1,pos = {87,23},
    images = {
               { png = "/objects/wired/chips/console/options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    mouseOver = {0,0,9,9},
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" }
  })
  SUI.addElement("hide",{
    zLevel = 1,pos = {87,13},
    images = {
               { png = "/objects/wired/chips/console/options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    selectPeers = { "camo" },
    mouseOver = {0,0,9,9},
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" }
  })
  SUI.addElement("camo",{
    zLevel = 1,pos = {87,3},
    images = {
               { png = "/objects/wired/chips/console/options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    selectPeers = { "hide" },
    mouseOver = {0,0,9,9},
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" }
  })
  SUI.addElement("cancel",{
    zLevel = 1,pos = {106,5},
    images = {
               { png = "/objects/wired/chips/console/options/button.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},pressedOffset = {1,-1},zLevel = 1 }
             },
    texts = {
               { text = "CANCEL",pos = {24,3},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},pressedOffset = {1,-1},zLevel = 2 },
            },
    mouseOver = {0,0,47,14},
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("rename",{
    zLevel = 1,pos = {10,74},entry = "",
    texts = {
               { text = "",hint = "ENTER NAME",pos = {0,0},hAnchor = "left",vAnchor = "bottom",
                 size = 8,color = {255,255,255},hovercolor = {204,204,255},
                 hintcolor = {112,112,112},hinthovercolor = {90,90,141},
                 zLevel = 2 }
            },
    mouseOver = {0,0,139,8}
  })
  SUI.addElement("category",{
    zLevel = 1,pos = {10,46},entry = "",
    texts = {
               { text = "",hint = "ENTER CATEGORY",pos = {0,0},hAnchor = "left",vAnchor = "bottom",
                 size = 8,color = {255,255,255},hovercolor = {204,204,255},
                 hintcolor = {112,112,112},hinthovercolor = {90,90,141},
                 zLevel = 2 }
            },
    mouseOver = {0,0,139,8}
  })
  SUI.setScreen("main")
end

function update(dt)
  if self.refused then return end
  if not initialUpload() then return end
  self.canvas:clear()
  mouse.position()
  SUI.drawScreen("main")
  hobo.drawText(self.name,30,110,"left","top",10,"white" )
  hobo.drawText(self.cat ~= "" and self.cat or "(No Category defined)",30,117,"left","top",6,self.nodeType == "input" and {104,104,201} or {204,100,100} )
  if self.readOnly then
    hobo.drawText("^shadow;VIEW ONLY: force field protection",80,96,"mid","top",6,{255,170,80})
  end
  keyboard.repeatKey(dt)
end

function initialUpload()
  if self.uploadingInitialData == nil then
    getInitialData = world.sendEntityMessage(pane.sourceEntity(),"uploadData")
    self.uploadingInitialData = getInitialData:succeeded()
    return false
  elseif not self.uploadingInitialData then
    self.uploadingInitialData = getInitialData:succeeded()
    return false
  elseif self.uploadingInitialData and self.dataLoaded == nil then
    loadData(getInitialData:result())
    self.oldName = self.name
    self.oldCategory = self.cat or ""
    self.dataLoaded = true
    return true
  else
    return true
  end
end

function loadData(data)
  for key in pairs(data) do
    self[key] = data[key]
  end
  SUI.screen["main"].element["lit"].selected = self.lit
  SUI.screen["main"].element["hide"].selected = self.hiddenState == "hidden" and true or false
  SUI.screen["main"].element["camo"].selected = self.hiddenState == "camoflague" and true or false
end

function canvasKeyEvent(key,isKeyDown)
  -- view-only: no typing
  if self.readOnly or self.refused then return end
  keyboard.keyEvent(key,isKeyDown)
end

function canvasClickEvent(pos,button,buttonDown)
  if self.refused then return end
  -- view-only: only Cancel does anything, and it just closes (nothing is sent)
  if self.readOnly then
    if button == 0 and buttonDown == false and SUI.focus == "cancel" then
      pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
      pane.dismiss()
    end
    return
  end
  -- left mouse button pressed
  if button == 0 and buttonDown == true then
    if SUI.focus ~= "" then
      if not SUI.screen["main"].element[SUI.focus].entry then pane.playSound("/sfx/interface/clickon_success.ogg",0,1) end
      SUI.pressed = SUI.focus
    end

  -- left mouse button released
  elseif button == 0 and buttonDown == false and SUI.focus == SUI.pressed then
    -- textfield
    if SUI.screen["main"].element[SUI.focus].entry then
      local entry = SUI.screen["main"].element[SUI.focus].entry
      SUI.editTextfield = { field = SUI.focus,cursorPos = entry:len() }
    end

    -- buttons
    if SUI.focus == "accept" then
      local nameEntry = SUI.screen["main"].element["rename"].entry
      if nameEntry ~= "" and string.gsub(nameEntry," ","") ~= "" then
        self.name = nameEntry
      end
      local categoryEntry = SUI.screen["main"].element["category"].entry
      if categoryEntry ~= "" and string.gsub(categoryEntry," ","") ~= "" then
        self.cat = categoryEntry
      end
      if self.name ~= self.oldName or self.cat ~= self.oldCat then changeName(self.name,self.cat) end 
      pane.dismiss()

    elseif SUI.focus == "cancel" then
      changeName(self.oldName,self.oldCategory)
      pane.dismiss()
      
    elseif SUI.focus == "lit" then
      local hidden = (SUI.isSelected("hide") and "hidden") or (SUI.isSelected("camo") and "camoflague") or "visible"
      local lit = SUI.toggleElement("lit") and true or false
      world.sendEntityMessage(pane.sourceEntity(),"appearance",hidden,lit)

    elseif SUI.focus == "hide" then
      local hidden = SUI.toggleElement("hide") and "hidden" or "visible"
      local lit = SUI.isSelected("lit")
      world.sendEntityMessage(pane.sourceEntity(),"appearance",hidden,lit)
    
    elseif SUI.focus == "camo" then
      local hidden = SUI.toggleElement("camo") and "camoflague" or "visible"
      local lit = SUI.isSelected("lit")
      world.sendEntityMessage(pane.sourceEntity(),"appearance",hidden,lit)
    end

    if SUI.editTextfield and SUI.focus ~= SUI.editTextfield.field then SUI.editTextfield = nil end
    SUI.pressed = nil
  end
end

function keyboardEvent.main(key,shift,caps)
  if SUI.editTextfield and (key == "left" or key == "right") then
    local entry = SUI.screen[self.screen].element[SUI.editTextfield.field].entry
    SUI.editTextfield.cursorPos = math.clamp(SUI.editTextfield.cursorPos + (key == "right" and 1 or -1),0,entry:len())
  end
  if SUI.editTextfield then
    local field = SUI.editTextfield.field
    local accepts = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789"
    if field == "category" then accepts = accepts.."/" end
    local entered = SUI.typeTextfield(self.screen,key,shift,caps,accepts)
    
    -- remove unwanted characters
    if SUI.editTextfield then
      -- remove double spaces
      local entry = SUI.screen[self.screen].element[SUI.editTextfield.field].entry
      local fixEntry = entry
      if entry == " " or entry == "/" then fixEntry = "" end -- remove invalid leading space or /
      fixEntry = fixEntry:gsub("  "," ")
      -- also remove spacing around /'s and ensure no double //'s from category entry
      if SUI.editTextfield and field == "category" then
        fixEntry = fixEntry:gsub(" /","/"); fixEntry = fixEntry:gsub("//","/"); fixEntry = fixEntry:gsub("/ ","/")
      end
      if fixEntry ~= entry then
        SUI.editTextfield.cursorPos = SUI.editTextfield.cursorPos - (entry:len()-fixEntry:len())
        SUI.screen[self.screen].element[SUI.editTextfield.field].entry = fixEntry
      end
    end
    --
    
    if type(entered) == "string" then
      pane.playSound("/sfx/interface/clickon_success.ogg",0,2)
      if entered == "" then
      
      else
        if field == "rename" then changeName(entered,self.cat) else changeName(self.name,entered) end
      end
    end
  end
end

function changeName(name,cat)
  -- remove unwanted trailing spaces or /'s
  if name:sub(name:len()) == " " then name = name:sub(1,-2) end
  if cat:sub(cat:len()) == " " then cat = cat:sub(1,-2) end
  if cat:sub(cat:len()) == "/" then cat = cat:sub(1,-2) end
  --
  self.name,self.cat = name,cat
  world.sendEntityMessage(pane.sourceEntity(),"changeName",name,cat)
end

function dismiss()
end
