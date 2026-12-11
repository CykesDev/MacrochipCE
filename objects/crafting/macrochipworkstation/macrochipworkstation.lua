require "/scripts/util.lua"
require "/scripts/Storm_UI/table.lua"

function init()
  if not storage.savedData then storage.savedData = {} end
  -- data management
  message.setHandler("setData",setData)
  message.setHandler("saveItem",saveItem)
end

function setData(_,_,data)
  for k, v in pairs(data) do
    storage.savedData[k] = v
  end
  object.setConfigParameter("savedData",storage.savedData)
end

-- slot is "item" (Insert Chip) or "stick" (Mount Data)
function saveItem(_,_,item,slot)
  object.setConfigParameter(slot == "stick" and "stick" or "item",item)
end