function initMenu()
  if SUI.screen["menu"] ~= nil then return end
  self.screen = "menu"
  for i = 1, 4 do
    local name, selected = "Node "..(i-1), false
    local x,y = (i*42)-35, 220
    if i == 1 then selected = true else selected = false end
    SUI.addElement("node"..(i-1).."tab",{
      pos = {x,y},
      texts = {
        { text = "Node "..(i-1), pos = {7,9}, hAnchor = "left", vAnchor = "top", size = 8, color = "white", shadow = "black", zLevel = 2 }
      },
      images = {
                 { hover = self.dir.."menu/tabhover.png",
                   selected = self.dir.."menu/tabselected.png",
                   pos = {0,0}, scale = 1, zLevel = 1 }
               },
      mouseOver = {0,0,41,12}, zLevel = 1,
      selected = selected, selectPeers = { "node0tab", "node1tab", "node2tab", "node3tab" },
      sounds = { hover = "/sfx/interface/hoverover_bumb.ogg", select = "/sfx/interface/clickon_success.ogg" }
    })
  end
  local vlength, x, y = 163, 176, 37
  SUI.addElement("vscrollbar",{
    pos = {x,y},
    images = {
               { base = "/interface/scrollarea/vbg-bottom.png",
                 pos = {1,-2}, scale = 1, zLevel = 1 },
               { base = "/interface/scrollarea/vbg-mid.png",
                 source = {0,0,9,3}, dest = {1,2,10,vlength+2}, color = {255,255,255}, zLevel = 1 },
               { base = "/interface/scrollarea/vbg-top.png",
                 pos = {1,vlength+2}, scale = 1, zLevel = 1 }
             },
    mouseOver = {0,0,11,vlength+4}, zLevel = 1
  })
  SUI.addElement("vscrollbarthumb",{
    parent = "vscrollbar", pos = {0,50},
    images = {
               { base = "/interface/scrollarea/vthumb-begin.png", hover = "/interface/scrollarea/vthumb-beginhover.png",
                 pos = {1,0}, scale = 1, zLevel = 2 },
               { base = "/interface/scrollarea/vthumb-inner.png", hover = "/interface/scrollarea/vthumb-innerhover.png",
                 source = {0,0,9,3}, dest = {1,3,10,30}, color = {255,255,255}, zLevel = 2 },
               { base = "/interface/scrollarea/vthumb-end.png", hover = "/interface/scrollarea/vthumb-endhover.png",
                 pos = {1,30}, scale = 1, zLevel = 2 }
             },
    mouseOver = {0,0,11,32}, zLevel = 2
  })
  SUI.addElement("vscrollbarup",{
    parent = "vscrollbar", pos = {0,vlength+5},
    images = {
               { base = "/interface/scrollarea/varrow-forward.png",
                 hover = "/interface/scrollarea/varrow-forwardhover.png",
                 pos = {1,0}, scale = 1, zLevel = 2 }
             },
    mouseOver = {0,0,11,8}, zLevel = 2,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" }
  })
  SUI.addElement("vscrollbardown",{
    parent = "vscrollbar", pos = {0,-9},
    images = {
               { base = "/interface/scrollarea/varrow-backward.png",
                 hover = "/interface/scrollarea/varrow-backwardhover.png",
                 pos = {1,2}, scale = 1, zLevel = 2 }
             },
    mouseOver = {0,0,11,8}, zLevel = 2,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" }
  })

  -- vscrollbar2
  local vlength, x, y = 163, 377, 39

  SUI.setScreen("menu")
end

function keyboardEvent.menu(key, shift, caps)
  if string.lower(key) == "b" then
    SUI.focus = ""
    self.screen = "board"
    action("none")
  end
end

function mouseClickEvent.menu(position,button,buttonDown)
  if SUI.focus == "" then return end
  -- left mouse button
  if button == 1 and buttonDown then
    local element = SUI.screen[self.screen].element[SUI.focus]
    if element.selected == false then SUI.selectElement(SUI.focus) end
  end
  -- right mouse button
end

function menuActions()
end

function drawMenu()
  --sb.logInfo(table.dump(SUI.screen["menu"].element))
  for n = 1, 4 do
    if SUI.screen["menu"].element["node"..(n-1).."tab"].selected == true then
    --[[
      for i = 1,#self.inputNodeData[n] do
        local object = self.inputNodeData[n][i]
        objectInfo(object,i,8,n)
      end
    --]]
    end
  end
  self.canvas:drawImage(self.dir.."menu/inputmenu.png", {0, 0}, 1)
  SUI.drawScreen("menu")
  hobo.drawText("Available Inputs",50,234,"left","bottom",10,"white")
  hobo.drawText("Selected Inputs",250,230,"left","bottom",10,"white")
  hobo.drawText( "Focus: "..SUI.focus, 225,7,"left","top",8,"red",{outline = "black"})
end

function objectInfo(object,i,x,n)
  local name = root.itemConfig(object.name)
  --sb.logInfo("root: "..table.dump(root.itemConfig(object.name)))
  local outputNodes = name.config.outputNodes
  local desc = name.config.shortdescription
  local directory, rarity, icon = name.directory, string.lower(name.config.rarity) or "common", name.config.inventoryIcon or "?"
  local macrochipPos = world.entityPosition(pane.sourceEntity())
  local distance = world.distance(object.position,macrochipPos)
  if n <= 2 then distance[1] = distance[1] + 1 end
  if n == 2 or n == 4 then distance[2] = distance[2] - 1 end
  distance[1] = distance[1] + outputNodes[object.node+1][1]
  distance[2] = distance[2] + outputNodes[object.node+1][2]
  local distanceString = (distance[1] > 0 and "+" or "")..math.floor(distance[1]).."/"..(distance[2] > 0 and "+" or "")..math.floor(distance[2])
  local level = object.level
  local mouseOver = mouse.over({x,212-(i*22),166,20})
  self.canvas:drawImage(self.dir.."menu/menuobject.png", {x, 212-(i*22)}, 1)
  self.canvas:drawImage((mouseOver and self.dir.."menu/menuobject_green.png" or self.dir.."menu/menuobject.png"), {x, 212-(i*22)}, 1)
  hobo.drawText(desc,x+22,231-(i*22),"left","top",x,"white")
  hobo.drawText("Position: "..distanceString,x+22,221-(i*22),"left","top",x,"lightgray")
  self.canvas:drawImage(self.dir.."components/outputnode.png", {x+124, 214-(i*22)}, 1)
  self.canvas:drawImage((level and self.dir.."components/high.png" or self.dir.."components/low.png"), {x+114, 215-(i*22)}, 1)
  hobo.drawText("Node "..object.node,x+133,221-(i*22),"left","top",8,"lightgray")
  self.canvas:drawImage(self.dir.."menu/"..rarity..".png",{x+11,222-(i*22)},1,"white",true)
  if icon ~= "?" then
    self.canvas:drawImage(directory..icon,{x+11,222-(i*22)},1,"white",true)
  else
    self.canvas:drawImage("/interface/inventory/x.png",{x+11,222-(i*22)},1,"white",true)
  end
end
