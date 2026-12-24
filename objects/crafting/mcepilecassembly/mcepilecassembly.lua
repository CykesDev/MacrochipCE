-- MCE Pilec Assembly (Pin-Insertion and Laser-Etching Cell). The object only
-- keeps the mounted Datastick and its Reset snapshot (the stick as it was
-- when mounted), so both are still there when the window is reopened or
-- the station is picked up; the work is done in its window
-- (gui/mcepilecassemblygui.lua).

function init()
  message.setHandler("saveItem", saveItem)
  message.setHandler("saveSnapshot", saveSnapshot)
end

function saveItem(_, _, item)
  object.setConfigParameter("stick", item)
end

function saveSnapshot(_, _, snapshot)
  object.setConfigParameter("snapshot", snapshot)
end
