require "/objects/wired/chips/scripts/protection.lua"

local oldInit = init
local oldUpdate = update

function init()
  oldInit()

  message.setHandler("getDefaults", function(_,_,modName,initialDefaults)
    local currentDefaults = status.statusProperty(modName.."Defaults")
    if currentDefaults == nil then
      --sb.logInfo("Setting initial defaults for mod "..modName.." to "..sb.printJson(initialDefaults))
      status.setStatusProperty(modName.."Defaults",initialDefaults)
      return initialDefaults
    end
    return currentDefaults
  end)

  message.setHandler("setDefaults", function(_,_,modName,newDefaults)
    --sb.logInfo("Setting defaults for mod "..modName.." to "..sb.printJson(newDefaults))
    status.setStatusProperty(modName.."Defaults",newDefaults)
  end)
end

-- Force field protection: keep the scans of nearby protected chips and
-- Remote nodes up to date (see protectionWatch in protection.lua).
function update(dt)
  if oldUpdate then oldUpdate(dt) end
  protectionWatch(dt)
end
