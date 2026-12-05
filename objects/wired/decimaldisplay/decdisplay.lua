function init(args)
  storage.color = storage.color or 1
  setColor(storage.color)
  object.setInteractive(true) -- colour can always be cycled by hand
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
  self.currentDisplay = table.concat({i(3),i(2),i(1),i(0)})
  setDisplay()
end

function onInputNodeChange(args)
  self.currentDisplay = table.concat({i(3),i(2),i(1),i(0)})
  setDisplay()
end

-- The fifth input is Enable: when it is wired and low, the display is off.
-- When it is not wired, the display is always on.
function setDisplay()
  local enabled = not object.isInputNodeConnected(4) or object.getInputNodeLevel(4)
  animator.setAnimationState("displayState", enabled and self.currentDisplay or "off")
end

function i(node)
  return object.getInputNodeLevel(node) and 1 or 0
end