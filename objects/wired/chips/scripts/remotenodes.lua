function getWorldRemoteInputs()
  self.remoteInputs = world.getProperty("RemoteInputs",{})
  self.remotesChanged = true 
  if self.remoteInputsList then sortRemoteInputs() end
end

function getWorldRemoteOutputs()
  self.remoteOutputs = world.getProperty("RemoteOutputs",{})
  self.remotesChanged = true
  if self.remoteOutputsList then sortRemoteOutputs() end
end

function setRemoteOutput(outputPos,state)
  local id = world.loadUniqueEntity(outputPos)
  if id ~= 0 then world.sendEntityMessage(outputPos,"outputLevel",state) end
end

function removeRemoteInput(inputPos)
  self.remoteInputs[inputPos] = nil
  for pos in pairs(self.netlist) do
    local check = self.netlist[pos]
    if check.name == "remoteinput" then
      if check.remotePos == inputPos then
        self.netlist[pos].remotePos = nil
      end
    elseif check.name == "multiremoteinput" then
      if check.matches and check.matches[inputPos] then
        self.netlist[pos].matches[inputPos] = nil
      end
    end
  end
  if self.remoteInputsList then sortRemoteInputs() end
end

function removeRemoteOutput(outputPos)
  self.remoteOutputs[outputPos] = nil
  for pos in pairs(self.netlist) do
    local check = self.netlist[pos]
    if check.name == "remoteoutput" then
      if check.remotePos == outputPos then
        self.netlist[pos].remotePos = nil
      end
    elseif check.name == "multiremoteoutput" then
      if check.matches and check.matches[outputPos] then
        self.netlist[pos].matches[outputPos] = nil
      end
    end
  end
  if self.remoteOutputsList then sortRemoteOutputs() end
end

