function init(args)
  if not storage.color then
    storage.color = 1
  end
  object.setInteractive(not object.isInputNodeConnected(0) and not object.isInputNodeConnected(1) and
      not object.isInputNodeConnected(2) and not object.isInputNodeConnected(3) and not object.isInputNodeConnected(4))
  self.currentDisplay = table.concat({i(3),i(2),i(1),i(0)})
  setDisplay()
end

function onInteraction()
  storage.color = storage.color + 1
  if storage.color == 6 then storage.color = 1 end
  setColor(storage.color)
  onInputNodeChange()
end

function setColor(color)
  local colors = {
    "", -- blue
    "?replace;012f65=4a0000;002964=470000;003379=600000;add2f9=ff0000;3f8cfd=a40000", -- red
    "?replace;012f65=003300;002964=004700;003379=004c00;add2f9=00ff00;3f8cfd=00b500", -- green
    "?replace;012f65=393900;002964=474700;003379=504f00;add2f9=ffff00;3f8cfd=b8b800", -- yellow
    "?replace;012f65=200037;002964=210039;003379=22003b;add2f9=a01dff;3f8cfd=6a00b6"  -- purple
  }
  animator.setGlobalTag("col",colors[color])
end

function onNodeConnectionChange(args)
  object.setInteractive(not object.isInputNodeConnected(0) and not object.isInputNodeConnected(1) and
      not object.isInputNodeConnected(2) and not object.isInputNodeConnected(3) and not object.isInputNodeConnected(4))
  self.currentDisplay = table.concat({i(3),i(2),i(1),i(0)})
  setDisplay()
end

function onInputNodeChange(args)
  self.currentDisplay = table.concat({i(3),i(2),i(1),i(0)})
  setDisplay()
end

function setDisplay()
  if self.currentDisplay == "0000" and object.getInputNodeLevel(4) then
    animator.setAnimationState("displayState","off")
  else
    animator.setAnimationState("displayState",self.currentDisplay)
  end
end

function i(node)
  return object.getInputNodeLevel(node) and 1 or 0
end