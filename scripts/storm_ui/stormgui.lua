require "/scripts/vec2.lua"
require "/scripts/rect.lua"
require "/scripts/Storm_UI/hobo.lua"
require "/scripts/Storm_UI/table.lua"
require "/scripts/Storm_UI/mouse.lua"
require "/scripts/Storm_UI/keyboard.lua"
require "/scripts/Storm_UI/util.lua"

SUI = {
  table = SUI and SUI.table or {},
  screen = {},
  focus = ""
}

self = {canvas = "initialising"}

function SUI.addElement(name,data)
  if not SUI.screen[self.screen] then
    SUI.screen[self.screen] = { element = {},parts = {} }
  elseif not SUI.screen[self.screen].element then
    SUI.screen[self.screen].element = {}
    SUI.screen[self.screen].parts = {}
  end

  local screen = SUI.screen[self.screen]

  -- element information
  screen.element[name] = {
    parent = data.parent,
    visible = data.visible or (type(data.visible) == "nil" and true),
    zLevel = data.zLevel or 1,
    pos = data.pos or {0,0},
    offset = data.offset or {0,0},
    scale = data.scale or 1,
    centered = data.centered or false,
    totalpages = data.totalpages,
      page = data.page,
      notpage = data.notpage,
      currentpage = data.currentpage,
    mouseOver = data.mouseOver,
    inactive = data.inactive,
    selected = data.selected,
      selectPeers = data.selectPeers,
    selectedFrame = data.selectedFrame,
    alternate = data.alternate,
    window = data.window,
    selection = data.selection,
    sounds = data.sounds,
    entry = data.entry,
    maxLength = data.maxLength,  -- for textfields
    draggable = data.draggable
  }

  if data.parent then
    local parent = screen.element[data.parent]
    if not parent.children then parent.children = {} end
    table.insert(parent.children,name)
  end

  -- element images
  if data.images then
    for i in pairs(data.images) do
      table.insert(screen.parts,1,data.images[i])
      screen.parts[1].elementName = name
      if not data.images[i].pos then screen.parts[1].pos = {0,0} end
      if not data.images[i].offset then screen.parts[1].offset = {0,0} end
    end
  end
  -- element texts
  if data.texts then
    for t in pairs(data.texts) do
      table.insert(screen.parts,1,data.texts[t])
      screen.parts[1].elementName = name
      if not data.texts[t].pos then screen.parts[1].pos = {0,0} end
      if not data.texts[t].offset then screen.parts[1].offset = {0,0} end
    end
  end
  -- other
  if not data.texts and not data.images then
    table.insert(screen.parts,1,data)
    screen.parts[1].elementName = name
  end
end

function SUI.setScreen(screenName)
  local screen = SUI.screen[screenName]
  table.sort(SUI.screen[screenName].parts,function(a,b)
    if screen.element[a.elementName].zLevel < screen.element[b.elementName].zLevel then
      return screen.element[a.elementName].zLevel < screen.element[b.elementName].zLevel
    elseif screen.element[a.elementName].zLevel == screen.element[b.elementName].zLevel then
      return a.zLevel < b.zLevel
    end
  end)
end

function SUI.drawScreen(screenName)
  local screen = SUI.screen[screenName]

  for en in pairs(screen.element) do
    local element = screen.element[en]

    --[[ element visible only if its parent is
    if element.parent then
      local parent = screen.element[element.parent]
      if not parent.visible then element.visible = false end
    end

    -- if tied to another selectable element
    if element.selection then
      local tied = screen.element[element.selection]
      if tied and not tied.selected then element.visible = false end
    end
    --]]
    -- make element non-visible if it is not on its parents current page
    if element.page then
      local parent = screen.element[element.parent]
      --sb.logInfo("checking parent of "..en.." = '"..element.parent.."'")
      if type(element.page) == "number" then
        element.visible = parent.currentpage == element.page and parent.visible or false
      else -- its a table of pages this element should appear on
        for page in ipairs(element.page) do
          if parent.currentpage == element.page[page] then
            element.visible = parent.visible
            break
          else
            element.visible = false
          end
        end
      end
    elseif element.notpage then
      local parent = screen.element[element.parent]
      if type(element.notpage) == "number" then
        element.visible = parent.currentpage ~= element.notpage and parent.visible or false
      else -- its a table of pages this element should not appear on
        for page in ipairs(element.notpage) do
          if parent.currentpage ~= element.notpage[page] then
            element.visible = parent.visible
            break
          else
            element.visible = false
          end
        end
      end
    end
  end

  for i in ipairs(screen.parts) do
    if screen.element[screen.parts[i].elementName].visible then
      if not screen.parts[i].text then
        SUI.drawImage(screen.parts[i])
      else
        SUI.drawText(screen.parts[i])
      end
    end
  end
  SUI.getFocus(screenName)
end

function SUI.drawImage(image)
  local screen = SUI.screen[self.screen]
  local element = screen.element[image.elementName]
  local png,scale,pngEnd = image.png,element.scale * (image.scale or 1),""
  local pos = vec2.add(element.pos,element.offset)

  if not png then return end

  if element.parent then
    local parent = screen.element[element.parent]
    pos = vec2.add(pos,vec2.add(parent.pos,parent.offset))
  end

  if image.hover and SUI.focus == image.elementName then
    png = image.hover.png
    pos = vec2.add(pos,image.hover.offset)
  end

  if image.inactive and element.inactive == true then
    png = image.inactive.png
  end

  if image.frames and type(image.frames) == "table" then
    if image.frames.hover and SUI.focus == image.elementName then pngEnd = ":hover" end

    if image.frames["selected"] and element.selected then
      if not (SUI.pressed and element.selectPeers and SUI.table.contains(element.selectPeers,SUI.pressed)) then
        pngEnd = ":selected"
        if image.frames.selectedHover and SUI.focus == image.elementName then pngEnd = ":selectedHover" end
      end
    end

    if image.frames.inactive and element.inactive then pngEnd = ":inactive" end

    if SUI.pressed == image.elementName then
      if element.selected then
        if image.frames.hover then pngEnd = ":hover" end
      else
        if image.frames.selected then pngEnd = ":selected" end
        if image.frames.selectedHover then pngEnd = ":selectedHover" end
      end
    end
    if pngEnd == "" then pngEnd = ":default" end
    if element.alternate then pngEnd = table.concat({pngEnd,".",element.alternate}) end
  end

  if element.selectedFrame then pngEnd = table.concat({":",element.selectedFrame}) end

  pos = vec2.add(pos,vec2.add(image.pos,image.offset))

  if image.pressedOffset and SUI.pressed == image.elementName then pos = vec2.add(pos,image.pressedOffset) end

  if not image.anim then
    if not image.source then
      -- element.tint: a colour the element's images are drawn in (e.g. grey
      -- for a button that can't be used right now)
      self.canvas:drawImage(table.concat({png,pngEnd}),pos,scale,element.tint or "white",image.centered)
    else
      self.canvas:drawImageRect(table.concat({png,pngEnd}),image.source,rect.translate(image.dest,pos),element.tint or image.color)
    end
  else
    local frames,size,fps,scale  = image.frames,image.size,image.fps,element.scale
    if image.anim == "bounce" then frames = (frames*2)-2 end
    local frame = math.floor((os.clock()*fps)%frames)
    local frameRow = image.frameRow or 0
    if frame >= image.frames then frame = (image.frames-1) - (frame - (image.frames-1)) end -- for bounce adjusted frame number
    local source,dest = {size[1]*frame,(size[2]*frameRow),size[1]+(size[1]*frame),size[2]+(size[2]*frameRow)},{pos[1],pos[2],pos[1]+(size[1]*scale),pos[2]+(size[2]*scale)}
    if image.centered then dest = {dest[1]-(size[1]*0.5*scale),dest[2]-(size[2]*0.5*scale),dest[3]-(size[1]*0.5*scale),dest[4]-(size[2]*0.5*scale)} end
     self.canvas:drawImageRect(png,source,dest,{255,255,255,255})
  end
end

function SUI.drawText(text)
  local element = SUI.screen[self.screen].element[text.elementName]
  local pos,Text,color = vec2.add(element.pos,element.offset),text.text or "",text.color

  -- Text offset?
  pos = vec2.add(pos,vec2.add(text.pos,text.offset))

  if text.pressedOffset and SUI.pressed == text.elementName then pos = vec2.add(pos,text.pressedOffset) end

  if element.parent then
    local parent = SUI.screen[self.screen].element[element.parent]
    pos = vec2.add(pos,vec2.add(parent.pos,parent.offset))
  end
  -- Text hover color?
  if text.hovercolor and SUI.focus == text.elementName then color = text.hovercolor end

  -- Any text additional args?
  args = { shadow = text.shadow,shadowOffset = text.shadowOffset,outline = text.outline,glow = text.glow }

  if element.entry and text.hint then
    if element.entry == "" then
      color,Text = text.hintcolor,text.hint
      if SUI.focus == text.elementName then color = text.hinthovercolor end
    else
      Text = element.entry
    end
  end

  if element.text then Text = element.text end

  hobo.drawText(Text,pos[1],pos[2],text.hAnchor,text.vAnchor,text.size,color,args)

  -- textfield cursor
  if SUI.editTextfield and SUI.editTextfield.field == text.elementName then
    if element.entry ~= "" then Text = element.entry:sub(0,SUI.editTextfield.cursorPos) end
    local cursorflash = math.abs(math.sin(os.clock()*2))
    local gray = string.format("%X",math.ceil(255*cursorflash))
    if string.len(gray) == 1 then gray = table.concat({"0",gray}) end
    local cursorcolor = string.rep(gray,4)
    hobo.drawText(table.concat({"^#00000000;",Text,"^#",cursorcolor,";¦"}),pos[1],pos[2],text.hAnchor,text.vAnchor,text.size,"white",args)
  end
end

function SUI.getFocus(screenName)
  local newFocus = ""
  local screen = SUI.screen[screenName]

  for i in ipairs(screen.parts) do
    local element = screen.element[screen.parts[i].elementName]
    if element.mouseOver and element.visible and not element.inactive then
      local bounds = SUI.table.copy(element.mouseOver)
      local scale,offset,centered = element.scale,vec2.add(element.pos,element.offset),element.centered
      if element.parent then
        local parent = screen.element[element.parent]
        offset = vec2.add(offset,vec2.add(parent.pos,parent.offset))
        scale = scale * parent.scale
        centered = parent.centered or centered
      end
      bounds[3],bounds[4] = bounds[3]*scale,bounds[4]*scale
      if centered then bounds = rect.translate(bounds,{-bounds[3]/2,-bounds[4]/2}) end
      bounds = rect.translate(bounds,offset)
      --[[
      self.canvas:drawRect({bounds[1],bounds[2],bounds[3],bounds[4]},{255,0,0,80})
      --]]
      if mouse.over(bounds) then
        --self.canvas:drawRect({bounds[1],bounds[2],bounds[3],bounds[4]},{255,0,0,80})
        newFocus = screen.parts[i].elementName
        if not element.children then break end
      end
    end
  end

  if newFocus ~= "" and newFocus ~= SUI.focus then
    local element = screen.element[newFocus]
    if element.sounds and element.sounds.hover then pane.playSound(element.sounds.hover,0,1) end
  end

  SUI.focus = newFocus

  if SUI.pressed and SUI.pressed ~= SUI.focus then SUI.pressed = nil end
end

function SUI.elementExists(name)
  if SUI.screen[self.screen].element[name] then return true end
end

function SUI.isSelected(name)
  element = SUI.screen[self.screen].element[name]
  return element.selected
end

function SUI.selectElement(name)
  -- use for radio select
  --sb.logInfo("Selecting "..name)
  element = SUI.screen[self.screen].element[name]
  element.selected = true
  if element.window then SUI.showElement(element.window) end

  if element.selectPeers then -- selectPeers means only one of these elements can be selected at any time,so deselect the others
    for en in pairs(element.selectPeers) do
      local peerElement = SUI.screen[self.screen].element[element.selectPeers[en]]
      if peerElement then
        if peerElement.window then SUI.hideElement(peerElement.window) end
        peerElement.selected = false
      end
    end
  end

  if element.sounds and element.sounds.select then pane.playSound(element.sounds.select,0,1) end
end

function SUI.toggleElement(name)
  element = SUI.screen[self.screen].element[name]
  element.selected = not element.selected
  if element.sounds and element.sounds.select and element.visible then pane.playSound(element.sounds.select,0,1) end

  if element.window then
    if element.selected then SUI.showElement(element.window) else SUI.hideElement(element.window) end
  end

  if element.selected and element.selectPeers then -- only one of these elements can be selected at any time,so deselect the others
    -- note with toggleElement,all amongst these peers could be 'off'
    for en in pairs(element.selectPeers) do
      local peerElement = SUI.screen[self.screen].element[element.selectPeers[en]]
      if peerElement then
        if peerElement.window then SUI.hideElement(peerElement.window) end
        peerElement.selected = false
      end
    end
  end

  return element.selected
end

function SUI.showElement(name)
  --sb.logInfo("Showing "..name)
  if SUI.screen[self.screen].element[name].visible  then return end -- already visible

  for en in pairs(SUI.screen[self.screen].element) do
    local element = SUI.screen[self.screen].element[en]
    if en == name then
      element.visible = true
      if element.sounds and element.sounds.show then pane.playSound(element.sounds.show,0,1) end
    end
    if element.parent then
      if element.parent == name then element.visible = true end
    end
  end
end

function SUI.hideElement(name)
  --sb.logInfo("Hiding "..name)
  if not SUI.screen[self.screen].element[name].visible then return end -- already hidden

  for en in pairs(SUI.screen[self.screen].element) do
    local element = SUI.screen[self.screen].element[en]
    if en == name then
      element.visible = false
      if element.sounds and element.sounds.hide then pane.playSound(element.sounds.hide,0,1) end
    end
    if element.parent then
      if element.parent == name then element.visible = false end
    end
  end
end

function SUI.removeElement(name,screen)
  SUI.screen[self.screen].element[name] = nil
  for en in pairs(SUI.screen[self.screen].element) do
    local element = SUI.screen[self.screen].element[en]
    if element.parent == name then SUI.screen[self.screen].element[en] = nil end
  end
end

function SUI.typeTextfield(screen,key,shift,caps,accepts)
  local accepts = accepts or "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()"
  local field = SUI.editTextfield.field
  local entry = SUI.screen[screen].element[field].entry
  local maxLength = SUI.screen[screen].element[field].maxLength or 18

  if key == "backspace" and SUI.editTextfield.cursorPos > 0 then
    cursorPos = SUI.editTextfield.cursorPos
    entry = table.concat({entry:sub(0,cursorPos-1),entry:sub(cursorPos+1)})
    SUI.editTextfield.cursorPos = cursorPos-1
  end

  if key == "delete" then
    cursorPos = SUI.editTextfield.cursorPos
    entry = table.concat({entry:sub(0,cursorPos),entry:sub(cursorPos+2)})
  end

  if string.find(accepts,key,1,true) and string.len(key) == 1 and string.len(entry) < maxLength then
    if not shift and caps then
      key = string.upper(key)
    elseif shift and caps then
      key = string.lower(key)
    end
    local cursorPos = SUI.editTextfield.cursorPos
    entry = table.concat({entry:sub(0,cursorPos),key,entry:sub(cursorPos+1)})
    SUI.editTextfield.cursorPos = cursorPos+1
  end

  SUI.screen[screen].element[field].entry = entry
  if string.gsub(entry," ","") == "" and (key == "return" or key == "enter") then
    SUI.screen[screen].element[field].entry = ""
    SUI.editTextfield = nil
    return ""
  elseif entry ~= ""  and (key == "return" or key == "enter") then
    local entered = entry:match("^%s*(.-)%s*$")
    SUI.screen[screen].element[field].entry = ""
    SUI.editTextfield = nil
    return entered
  end
end

