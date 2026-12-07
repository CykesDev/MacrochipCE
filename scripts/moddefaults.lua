local oldInit = init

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
