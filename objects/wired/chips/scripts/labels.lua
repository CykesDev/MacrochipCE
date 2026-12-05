function startLabel(x,y)
  self.label = true
  backing = self.tempLabel.backing
  color = self.tempLabel.color
  h = self.tempLabel.h
  self.tempLabel = { text = "", x = x, y = y, h = h, backing = backing, color = color }
end

function cycleLabelColor(change)
  local backing = {"white","red","yellow","green","blue","orange","cyan","magenta","black"}
  local color = {"black","white","black","black","white","black","black","white","white"}
  local currentNumber = SUI.table.getIndex(backing,self.tempLabel.backing)
  local newColor = math.wrap(currentNumber + change, 1, #backing)
  self.tempLabel.backing = backing[newColor]
  self.tempLabel.color = color[newColor]
end

function drawTempLabel(x,y)
  local x, y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-11)
  local text, h = self.tempLabel.text, self.tempLabel.h
  if self.label == true then text = text.."_" end
  local w = math.ceil(hobo.getLength(text,4+(h*4))*0.2)+1
  local board_x, board_y = math.floor((x+self.offset.x)*0.2), math.floor((y+self.offset.y)*0.2)
  self.tempLabel.x, self.tempLabel.y = board_x, board_y
  x1, y1 = (board_x*5)-self.offset.x, (board_y*5)-self.offset.y
  x2, y2 = x1+(w*5)+5, y1+5+(h*5)
  -- check area clear, if not add red border
  if boardOccupied(board_x,board_y,w,h,self.moveLabel and self.moveLabel.pos) then
    local glow = math.abs(math.sin(os.clock()*4))
    self.canvas:drawRect({x1-2,y1-2,x2+2,y2+2},{255-(122*glow),0,0,128})
  end
  self.canvas:drawRect({x1,y1,x2,y2},self.tempLabel.backing)
  hobo.drawText(text,x1+5,y1+1,"left","bottom",4+(4*h),self.tempLabel.color)
end

function typeLabel(key)
  local text = self.tempLabel.text
  if key == "backspace" then
    text = string.sub(text,1,string.len(text)-1)
  end
  if string.find("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()<>[]=*/#",key,1,true) and string.len(key) == 1 and string.len(text) < 30 then
    text = text..key
  end
  if key == "return" or key == "enter" then
    if text ~= "" then
      self.action = "placelabel"
      self.label = false
    else
      self.action = "placelabel"
      text = "Label"
      self.label = false
    end
  end
  self.tempLabel.text = text
end

function placeLabel(lx,ly)
  -- check area clear
  local text,x,y,h = self.tempLabel.text,self.tempLabel.x, self.tempLabel.y, self.tempLabel.h
  local w = math.ceil(hobo.getLength(text,4+(h*4))*0.2)+1
  if boardIsOccupied(x,y,w,h,self.moveLabel and self.moveLabel.pos) then
    pane.playSound("/sfx/interface/clickon_error.ogg", 0, 1)
    return
  end
  -- place label
  pane.playSound("/sfx/interface/clickon_success.ogg", 0, 1)
  if self.action == "movinglabel" then
    self.labelData[self.moveLabel.pos] = nil
    action("move")
  end
  self.labelData[x..","..y] = { text = self.tempLabel.text, x = x, y = y, backing = self.tempLabel.backing, color = self.tempLabel.color, w = w, h = h }
  --saveData({labelData = self.labelData})
end

function drawLabels()
  for pos in pairs(self.labelData) do
    local lx, ly = self.labelData[pos].x, self.labelData[pos].y
    local text, backing, color, h = self.labelData[pos].text, self.labelData[pos].backing, self.labelData[pos].color, self.labelData[pos].h
    local x, y = lx * 5  - self.offset.x, ly * 5 - self.offset.y
    local w = math.ceil(hobo.getLength(text,4+(h*4))*0.2)
    if self.moveLabel and self.moveLabel.pos == pos then
      local colors = {
        ["red"]={255,0,0},["orange"]={255,165,0},["yellow"]={255,255,0},["green"]={0,255,0},["blue"]={0,0,255},
        ["indigo"]={75,0,130},["violet"]={238,130,238},["black"]={0,0,0},["white"]={255,255,255},["magenta"]={255,0,255},
        ["darkmagenta"]={128,0,128},["cyan"]={0,255,255},["darkcyan"]={0,128,128},["cornflowerblue"]={100,149,237},["gray"]={160,160,160},
        ["lightgray"]={192,192,192},["darkgray"]={128,128,128},["darkgreen"]={0,128,0},["pink"]={255,192,203},["clear"]={0,0,0,0}
      }
      color, backing = colors[color], colors[backing]
      color[4], backing[4] = 122, 122
    end
    self.canvas:drawRect({x,y,x+(w*5)+10,y+5+(5*h)},backing)
    hobo.drawText(text,x+5,y+1,"left","bottom",4+(h*4),color)
  end
end
