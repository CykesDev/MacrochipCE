local _GATES = {
  ["and"] = function(pos,levels)
    return {levels[1] and levels[2]}
  end,
  ["or"] = function(pos,levels)
    return {levels[1] or levels[2]}
  end,
  ["not"] = function(pos,levels)
    return {not levels[1]}
  end,
  ["nand"] = function(pos,levels)
    return {not (levels[1] and levels[2])}
  end,
  ["nor"] = function(pos,levels)
    return {not (levels[1] or levels[2])}
  end,
  ["xor"] = function(pos,levels)
    return {levels[1] ~= levels[2]}
  end,
  ["xnor"] = function(pos,levels)
    return {levels[1] == levels[2]}
  end,
  ["buffer"] = function(pos,levels)
    return {levels[1]}
  end,

  ["maininput"] = function(pos)
    local node = self.netlist[pos].node
    if node > #self.mainInputs then return {false} end
    return {self.mainInputs[node]}
  end,
  ["mainoutput"] = function(pos,levels)
    local node = self.netlist[pos].node
    if node > #self.mainOutputs then self.netlist[pos].node = 1 return end
    self.mainOutputs[node] = levels[1] or self.mainOutputs[node]
  end,
  ["remoteinput"] = function(pos)
    local remotePos = self.netlist[pos].remotePos
    if not remotePos then return {false} end
    if self.remoteInputs[remotePos] then
      return {remoteLevel(remotePos)}
    else
      self.netlist[pos].remotePos = nil
      return {false}
    end
  end,
  ["remoteoutput"] = function(pos,levels)
    local remotePos = self.netlist[pos].remotePos
    if not remotePos then return end
    if not self.remoteOutputs[remotePos] then
      self.netlist[pos].remotePos = nil
      self.ROutsUsed[remotePos] = nil
      return
    end
    self.ROutsUsed[remotePos] = remotePos
    self.remoteOutputs[remotePos].newState = self.remoteOutputs[remotePos].newState or levels[1]
  end,
  ["multiremoteinput"] = function(pos,levels)
    local remoteName = self.netlist[pos].remoteName
    if not remoteName then return {false} end
    local cat = self.netlist[pos].cat
    local state = false
    if not self.netlist[pos].matches or self.remotesChanged then
      self.netlist[pos].matches = {}
      for remotePos in pairs(self.remoteInputs) do
        local remoteIn = self.remoteInputs[remotePos]
        if remoteIn.name == remoteName and matchCategory(remoteIn.cat,cat) then
          table.insert(self.netlist[pos].matches,remoteIn.pos)
          state = remoteLevel(remotePos) or state
        end
      end
    else
      for i in pairs(self.netlist[pos].matches) do
        local remotePos = self.netlist[pos].matches[i]
        state = remoteLevel(remotePos) or state
      end
    end
    return {state}
  end,
  ["multiremoteoutput"] = function(pos,levels)
    local remoteName = self.netlist[pos].remoteName
    if not remoteName then return {false} end
    local cat = self.netlist[pos].cat
    if not self.netlist[pos].matches or self.remotesChanged then
      self.netlist[pos].matches = {}
      for remotePos in pairs(self.remoteOutputs) do
        local remoteOut = self.remoteOutputs[remotePos]
        if remoteOut.name == remoteName and matchCategory(remoteOut.cat,cat) then
          self.ROutsUsed[remotePos] = true
          remoteOut.newState = remoteOut.newState or levels[1]
          table.insert(self.netlist[pos].matches,remoteOut.pos)
        end
      end
    else
      for o in pairs(self.netlist[pos].matches) do
        local remotePos = self.netlist[pos].matches[o]
        local remoteOut = self.remoteOutputs[remotePos]
        -- a node removed since the matches were worked out is skipped
        if remoteOut then
          self.ROutsUsed[remotePos] = true
          remoteOut.newState = remoteOut.newState or levels[1]
        end
      end
    end
  end,

  -- Latches and flip-flops follow real chips (CMOS 4000-series style):
  -- Set and Reset are active high, and beat the clock or enable. Both on at
  -- once drives Q and Q' to the same level (both high on the D, T and JK
  -- parts, both low on the NOR-style SR latches). Both released on the same
  -- evaluation is a race (see latchRelease). Latches are level-sensitive
  -- (they follow their inputs while E is on; unwired E counts as on);
  -- flip-flops act only on the rising edge of C.
  -- Each returns its outputs, then clk, both (overrides both on) and meta
  -- (metastability phase), stored by netlistCalculation. No nil may come
  -- before a later value: the results are packed into a table, which would
  -- drop everything after a gap.
  ["dataflipflop"] = function(pos,levels)
    -- levels = { D,C,S,R }
    local part = self.netlist[pos]
    local edge = levels[2] and not part.clk
    local out,both,meta = latchCore(part, levels[3], levels[4], true, function(Q)
      if edge then return levels[1], true end
      return Q, false
    end)
    return out, levels[2], both, meta
  end,
  ["toggleflipflop"] = function(pos,levels)
    -- levels = { T,C,S,R } (S and R were added in MacrochipCE; old chips
    -- have them unwired, which changes nothing)
    local part = self.netlist[pos]
    local edge = levels[2] and not part.clk
    local out,both,meta = latchCore(part, levels[3], levels[4], true, function(Q)
      if edge and levels[1] then return not Q, true end
      return Q, false
    end)
    return out, levels[2], both, meta
  end,
  ["jkflipflop"] = function(pos,levels)
    -- levels = { J,K,C,S,R }
    local part = self.netlist[pos]
    local edge = levels[3] and not part.clk
    local out,both,meta = latchCore(part, levels[4], levels[5], true, function(Q)
      return jkNext(Q, edge, levels[1], levels[2])
    end)
    return out, levels[3], both, meta
  end,
  ["srflipflop"] = function(pos,levels)
    -- levels = { S,C,R }: on the rising edge of C, S sets Q, R clears it,
    -- neither holds it, and both together (undefined on a real chip) race
    local part = self.netlist[pos]
    local S,R = levels[1],levels[3]
    local edge = levels[2] and not part.clk
    if edge and S and R then
      local tamed = self.tameLatches and TAMED_LATCHES and TAMED_LATCHES.srflipflop
      if tamed then return {tamed[1], tamed[2]}, levels[2], true end
      local q,meta = raceRoll()
      return {q,not q}, levels[2], false, meta
    end
    local out,both,meta = latchCore(part, false, false, true, function(Q)
      if edge and (S or R) then return S, true end
      return Q, false
    end)
    return out, levels[2], both, meta
  end,
  ["earleflipflop"] = function(pos,levels)
    -- levels = { D,C,C' }: takes D only when C rises and C' falls on the
    -- same evaluation. With only one of them wired, the other counts as its
    -- inverse; with neither wired, nothing ever triggers it.
    local part = self.netlist[pos]
    local Q = part.outputLevel[1] or false
    local C,Cn = complementaryPair(pos, levels, 2, 3)
    if C == nil then return {Q,not Q}, false, true end
    if C and not part.clk and not Cn and part.clk2 then Q = levels[1] end
    return {Q,not Q}, C, Cn
  end,
  ["srlatch"] = function(pos,levels)
    -- Basic SR Latch. levels = { S,R }
    local out,both,meta = latchCore(self.netlist[pos], levels[1], levels[2], false, holdLevel)
    return out, false, both, meta
  end,
  ["gatedsrlatch"] = function(pos,levels)
    -- levels = { S,R,E }: S and R only reach the latch while E is on, so E
    -- falling while both are high releases them together, and they race
    local E = isEnabled(pos,levels,3)
    local out,both,meta = latchCore(self.netlist[pos], levels[1] and E, levels[2] and E, false, holdLevel)
    return out, false, both, meta
  end,
  ["datalatch"] = function(pos,levels)
    -- levels = { D,E,S,R }: transparent while E is on, holds while it is off
    local E = isEnabled(pos,levels,2)
    local out,both,meta = latchCore(self.netlist[pos], levels[3], levels[4], true, function(Q)
      if E then return levels[1], true end
      return Q, false
    end)
    return out, false, both, meta
  end,
  ["jklatch"] = function(pos,levels)
    -- levels = { J,K,E,S,R }: while E is on, J sets, K clears, and both
    -- toggle Q on every evaluation (an oscillator paced by the chip's Update
    -- Delta)
    local E = isEnabled(pos,levels,3)
    local out,both,meta = latchCore(self.netlist[pos], levels[4], levels[5], true, function(Q)
      return jkNext(Q, E, levels[1], levels[2])
    end)
    return out, false, both, meta
  end,
  ["togglelatch"] = function(pos,levels)
    -- levels = { T,E,S,R }: while T and E are both on, Q toggles on every
    -- evaluation (an oscillator paced by the chip's Update Delta)
    local E = isEnabled(pos,levels,2)
    local out,both,meta = latchCore(self.netlist[pos], levels[3], levels[4], true, function(Q)
      if E and levels[1] then return not Q, true end
      return Q, false
    end)
    return out, false, both, meta
  end,
  ["earlelatch"] = function(pos,levels)
    -- levels = { D,E,E' }: the Earle latch's own circuit,
    --   Q = (E and D) or (E' and Q) or (D and Q)
    -- With E and E' complementary it is a clean D latch. When they disagree
    -- it misbehaves as the real circuit does: both high can set Q but not
    -- clear it, both low can clear Q but not set it. With only one of them
    -- wired, the other counts as its inverse; with neither wired it stays
    -- closed and holds.
    local Q = self.netlist[pos].outputLevel[1] or false
    local E,En = complementaryPair(pos, levels, 2, 3)
    if E == nil then return {Q,not Q} end
    local D = levels[1]
    Q = (E and D) or (En and Q) or (D and Q) or false
    return {Q,not Q}
  end,

  -- Multiplexers and demultiplexers: data runs bottom to top (input 1 is the
  -- lowest), selects all low pick the top one. E, the last input, forces every
  -- output low when wired and off.
  ["mux"] = function(pos,levels)
    if not isEnabled(pos,levels,4) then return {false} end
    return {levels[(levels[3] and 1 or 2)] or false}
  end,
  ["mux4to1"] = function(pos,levels)
    if not isEnabled(pos,levels,7) then return {false} end
    return {levels[4-(levels[5] and 2 or 0)-(levels[6] and 1 or 0)] or false}
  end,
  ["mux8to1"] = function(pos,levels)
    if not isEnabled(pos,levels,12) then return {false} end
    return {levels[8-(levels[9] and 4 or 0)-(levels[10] and 2 or 0)-(levels[11] and 1 or 0)] or false}
  end,
  ["demux"] = function(pos,levels)
    local Q = {false,false}
    if not isEnabled(pos,levels,3) then return Q end
    Q[(levels[2] and 1 or 2)] = levels[1] or false
    return {Q[1],Q[2]}
  end,
  ["demux1to4"] = function(pos,levels)
    local Q = {false,false,false,false}
    if not isEnabled(pos,levels,4) then return Q end
    Q[4-(levels[2] and 2 or 0)-(levels[3] and 1 or 0)] = levels[1] or false
    return Q
  end,
  ["demux1to8"] = function(pos,levels)
    local Q = {false,false,false,false,false,false,false,false}
    if not isEnabled(pos,levels,5) then return Q end
    Q[8-(levels[2] and 4 or 0)-(levels[3] and 2 or 0)-(levels[4] and 1 or 0)] = levels[1] or false
    return Q
  end,

  ["halfadder"] = function(pos,levels)
    if not isEnabled(pos,levels,3) then return {false,false} end
    return {levels[1] ~= levels[2],levels[1] and levels[2]}
  end,
  ["halfsubtractor"] = function(pos,levels)
    if not isEnabled(pos,levels,3) then return {false,false} end
    return {levels[1] ~= levels[2],not levels[1] and levels[2]}
  end,
  ["fulladder"] = function(pos,levels)
    if not isEnabled(pos,levels,4) then return {false,false} end
    return {(levels[1] ~= levels[2]) ~= levels[3],
             levels[1] and levels[2] or levels[2] and levels[3] or levels[1] and levels[3]}
  end,
  ["fullsubtractor"] = function(pos,levels)
    if not isEnabled(pos,levels,4) then return {false,false} end
    local D,B
    if levels[2]~=levels[3] then D = not levels[1] else D = levels[1] end
    if levels[1]==levels[2] and levels[3]==levels[1] then B = levels[1] else B = not levels[1] end
    return {D,B}
  end,

  ["3statebufferhigh"] = function(pos,levels)
    return {levels[2] and levels[1]}
  end,
  ["3statebufferhighinverting"] = function(pos,levels)
    return {levels[2] and not levels[1]}
  end,
  ["3statebufferlow"] = function(pos,levels)
    return {not levels[2] and levels[1]}
  end,
  ["3statebufferlowinverting"] = function(pos,levels)
    return {not levels[2] and not levels[1]}
  end,

  ["randomizer"] = function(pos,levels,dt)
    local connected,inputConnected,outputsConnected = isConnected(pos)
    local roll,clk = self.netlist[pos].roll,self.netlist[pos].clk
    if type(clk) == "string" then self.netlist[pos].clk = false self.netlist[pos].interval = nil clk = false end
    local outputs  = self.netlist[pos].outputLevel
    if not outputsConnected or not inputConnected then
      return {false,false,false,false,false,false},false,0
    end
    if levels[1] and not clk then
      local r = {}
      outputs = {false,false,false,false,false,false}
      for n = 1,6 do
        if isOutputConnected(pos,n) then table.insert(r,n) end
      end
      roll = r[math.random(#r)]
      outputs[roll] = true
      clk = true
    elseif not levels[1] and clk then
      clk = false
    end
    return outputs,clk,roll
  end,

  ["switch"] = function(pos,levels)
    if type(self.netlist[pos].on)=="nil" then self.netlist[pos].on = false end
    local enable,on = isInputConnected(pos,1),self.netlist[pos].on
    return {not enable and on or (levels[1] and on)}
  end,
  -- A press stays on for its interval (1 s) or one evaluation, whichever is
  -- longer, so slow chips still see it. It is released on the evaluation
  -- after the last one that output it, so it looks pressed while it is on.
  ["button"] = function(pos,levels,dt)
    local enable,clk,interval,on = isInputConnected(pos,1),self.netlist[pos].clk,self.netlist[pos].interval,self.netlist[pos].on
    if on and clk >= interval - TIMING_EPSILON then on,clk = false,0 end
    if on then clk = clk + dt end
    return {not enable and on or (levels[1] and on)},clk,on
  end,
  -- A Pulse Button outputs for exactly one evaluation per press. on is a press
  -- not yet seen; held marks the evaluation that outputs it, so the button
  -- still looks pressed then and releases on the next evaluation.
  ["buttonedge"] = function(pos,levels)
    local enable,pulse = isInputConnected(pos,1),self.netlist[pos].on == true
    return {pulse and (not enable or levels[1] == true)},false,pulse
  end,

  ["and3"] = function(pos,levels)
    return {levels[1] and levels[2] and levels[3]}
  end,
  ["or3"] = function(pos,levels)
    return {levels[1] or levels[2] or levels[3]}
  end,
  ["nand3"] = function(pos,levels)
    return {not (levels[1] and levels[2] and levels[3])}
  end,
  ["nor3"] = function(pos,levels)
    return {not (levels[1] or levels[2] or levels[3])}
  end,
  ["xor3"] = function(pos,levels)
    return {(levels[1] and not levels[2] and not levels[3]) or
            (not levels[1] and levels[2] and not levels[3]) or
            (not levels[1] and not levels[2] and levels[3]) or
            (levels[1] and levels[2] and levels[3])}
  end,
  ["xnor3"] = function(pos,levels)
    return {(levels[1] and levels[2] and not levels[3]) or
            (levels[1] and not levels[2] and levels[3]) or
            (not levels[1] and levels[2] and levels[3]) or
            (not (levels[1] and levels[2] and levels[3]))}
  end,

  ["4bitshiftreg"] = function(pos,levels,dt)
    -- levels[1] = Clock, levels[2] = Shift Left, levels[3]-[6] = P1-4,levels[7] = Shift Right,
    -- levels[8]-[9] = S0/S1, levels[10] = Clear, levels[11] = Enable
    local clk,risingEdge = self.netlist[pos].clk
    local srOut = self.netlist[pos].outputLevel
    local outputs = {srOut[1],srOut[2],srOut[3],srOut[4]}
    if levels[10] then -- reset
      outputs = {false,false,false,false}
    end
    if levels[1] and not clk then
      risingEdge,clk = true,true
    elseif not levels[1] and clk then
      clk = false
    end
    -- Enable off freezes the register: the clock is still tracked, so no
    -- false edge fires when it comes back on, but nothing shifts or loads.
    -- Clear still works, like Master Reset on other parts.
    if not isEnabled(pos,levels,11) then risingEdge = false end
    if levels[8] and levels[9] and risingEdge then -- parallel mode
      outputs = {levels[3],levels[4],levels[5],levels[6]}
    elseif not levels[8] and levels[9] and risingEdge then
      outputs = {outputs[2],outputs[3],outputs[4],levels[7]}
    elseif levels[8] and not levels[9] and risingEdge then
      outputs = {levels[2],outputs[1],outputs[2],outputs[3]}
    end
    return outputs,clk
  end,
  ["8bitshiftreg"] = function(pos,levels,dt)
    -- levels[1] = Clock, levels[2] = Shift Left, levels[3]-[10] = P1-8, levels[11] = Shift Right,
    -- levels[12]-[13] = S0/S1, levels[14] = Clear
    local clk,risingEdge = self.netlist[pos].clk
    local srOut = self.netlist[pos].outputLevel
    local outputs = {srOut[1],srOut[2],srOut[3],srOut[4],srOut[5],srOut[6],srOut[7],srOut[8]}
    if levels[14] then -- clear
      outputs = {false,false,false,false,false,false,false,false}
    end
    if levels[1] and not clk and not (levels[12] and levels[13]) then
      risingEdge,clk = true,true
    elseif not levels[1] and clk and not (levels[12] and levels[13])then
      clk = false
    end
    -- Enable off freezes the register (Clear still works), as on the 4-bit
    local enabled = isEnabled(pos,levels,15)
    if not enabled then risingEdge = false end
    if levels[12] and levels[13] and enabled then -- parallel mode
      outputs = {levels[3],levels[4],levels[5],levels[6],levels[7],levels[8],levels[9],levels[10]}
    elseif not levels[12] and levels[13] and risingEdge then
      outputs = {outputs[2],outputs[3],outputs[4],outputs[5],outputs[6],outputs[7],outputs[8],levels[11]}
    elseif levels[12] and not levels[13] and risingEdge then
      outputs = {levels[2],outputs[1],outputs[2],outputs[3],outputs[4],outputs[5],outputs[6],outputs[7]}
    end
    return outputs,clk
  end,

  ["4to2encoder"] = function(pos,levels)
    return encoder(pos,levels,4,2)
  end,
  ["8to3encoder"] = function(pos,levels)
    return encoder(pos,levels,8,3)
  end,
  ["16to4encoder"] = function(pos,levels)
    return encoder(pos,levels,16,4)
  end,
  ["2to4decoder"] = function(pos,levels)
    return decoder(levels,4,pos)
  end,
  ["3to8decoder"] = function(pos,levels)
    return decoder(levels,8,pos)
  end,
  ["4to16decoder"] = function(pos,levels)
    return decoder(levels,16,pos)
  end,

  ["timer"] = function(pos,levels,dt)
    if not isOutputConnected(pos,1) then return {true},false,0 end
    -- levels[1],[2],[3] = E, E', Pause. It runs while E is on and E' off
    -- (an unwired one counts as the other's inverse, as on the Earle Latch).
    -- Off (E off and E' on), or with neither wired, it is held reset with Q
    -- low. When E and E' disagree (both on or both off) the clock is gated:
    -- the count and Q freeze, and it carries on once they agree again.
    local clk,timer,interval,Q = self.netlist[pos].clk,self.netlist[pos].timer,self.netlist[pos].interval,self.netlist[pos].outputLevel[1]
    local state = timerState(pos,levels)
    if state == "gated" then return {Q},clk,timer end
    if state == "run" then
      if not levels[3] then
        timer = timer + dt
        if clk then Q,clk = true,false end
      end
    else
      Q,clk,timer = false,true,0
    end
    if timer >= interval - TIMING_EPSILON then
      Q,timer = not self.netlist[pos].outputLevel[1],math.max(timer - interval,0)
    end
    return {Q},clk,timer
  end,
  -- After the input falls, the output stays high for the interval on top of
  -- the evaluation a plain gate takes (a 1-tick countdown holds 1 tick longer
  -- than a buffer). timer is the time left; the output is on while it was
  -- above 0 at the start of the evaluation.
  ["countdowntimer"] = function(pos,levels,dt)
    local timer,interval = self.netlist[pos].timer,self.netlist[pos].interval
    if levels[1] then
      return {true},interval
    end
    local on = timer > 0
    if on then timer = countdownStep(timer,dt) end
    return {on},timer
  end,
  -- The delay outputs its input from exactly queueSize ticks earlier (at an
  -- update delta above 1, on the first evaluation at or after that tick).
  -- It keeps only the changes still travelling through it: pending is a list
  -- of {left = ticks until it reaches the output, level = the new level},
  -- oldest first, and last is the most recent input level it saw.
  ["delay"] = function(pos,levels)
    local part = self.netlist[pos]
    local size = part.queueSize or 2
    local out = part.outputLevel[1] or false
    local pending, last = part.pending or {}, part.last or false
    if part.queue then
      -- a string queue from an older save, or one the editor just reset
      pending, last = delayFromQueue(part.queue, part.index or 1, out)
    end

    -- ticks per evaluation, so a delay keeps its real time at any update delta
    -- (one tick while a latch rings, as the chip then evaluates every tick)
    local step = (self.ringing and 1) or self.stepTicks or 1
    local nextPending = pending
    if #pending > 0 then
      nextPending = {}
      for i, entry in ipairs(pending) do
        nextPending[i] = {left = entry.left - step, level = entry.level}
      end
      while nextPending[1] and nextPending[1].left <= 0 do
        out = nextPending[1].level
        table.remove(nextPending, 1)
      end
    end

    local input = levels[1] or false
    if input ~= last then
      if nextPending == pending then nextPending = {} end
      nextPending[#nextPending + 1] = {left = size, level = input}
      last = input
    end
    return {out}, nextPending, last
  end,
  -- The pulse lasts exactly one evaluation, the shortest time a circuit can
  -- see. One evaluation reads one input level, so it fires Rise or Fall,
  -- never both. pulse is 0 during the pulse and 0.05 once it has ended.
  ["edgedetector"] = function(pos,levels)
    local clk = self.netlist[pos].clk
    if levels[1] ~= clk then
      return {not levels[1],levels[1]},levels[1],0
    end
    return {false,false},clk,0.05
  end,

  ["edgeswitch"] = function(pos,levels)
    -- levels[1] = C
    local part = self.netlist[pos]
    local last, c = part.clk, levels[1]
    local q = part.outputLevel[1] == true
    if last ~= nil then
      local edge
      if part.falling then edge = last and not c else edge = c and not last end
      if edge then q = not q end
    end
    return {q, not q}, c
  end,

  ["16x4memory"] = function(pos,levels)
    -- levels[1],[2],[3],[4] = D4-D1 Input
    -- levels[5] = Chip Select,levels[6-9] = Address A4-A1,levels[10] = Read/Write
    -- levels[11] = Enable, levels[12] = Master Reset
    if levels[12] then return {false,false,false,false},nil,nil,true end -- wipe all 16 words
    if not levels[5] then return {false,false,false,false} end
    -- Enable off freezes the chip: the outputs hold, nothing is written
    if not isEnabled(pos,levels,11) then return self.netlist[pos].outputLevel end
    local address = (levels[6] and 8 or 0) + (levels[7] and 4 or 0) + (levels[8] and 2 or 0) + (levels[9] and 1 or 0) + 1
    if not levels[10] then
      return self.netlist[pos].memory[address]
    else
      return {false,false,false,false},address,{levels[1],levels[2],levels[3],levels[4]}
    end
  end,

  ["hexdisplay"] = function(pos,levels)
    local frame = "blank"
    if not (isInputConnected(pos,5) and not levels[5]) then
      frame = (levels[1] and 1 or 0)+(levels[2] and 2 or 0)+(levels[3] and 4 or 0)+(levels[4] and 8 or 0)
    end
    self.netlist[pos].clk = nil
    return {},frame
  end,

  ["4bitsynccounter"] = function(pos,levels)
    return syncCounter(pos,levels,4)
  end,
  ["8bitsynccounter"] = function(pos,levels)
    return syncCounter(pos,levels,8)
  end,

  ["4bitALU"] = function(pos,levels) -- '74181' chip
    --[[
     ALU Input Nodes      ALU Output Nodes
      1-4  : A0-A3         1-4 : F0-F3
      5-8  : B0-B3         5   : A = B
      9    : M             6   : Generate
      10-13: S3-S0         7   : Propagate
      14   : Cn            8   : Cn+4
    --]]
    local a0,a1,a2,a3 = levels[1],levels[2],levels[3],levels[4]
    local b0,b1,b2,b3 = levels[5],levels[6],levels[7],levels[8]
    local mp = not levels[9]
    local s0,s1,s2,s3 = levels[13],levels[12],levels[11],levels[10] -- pin 10 = S3 (MSB), pin 13 = S0 (LSB)
    local cp = not levels[14]

    local ap0 = not(a0 or (b0 and s0) or (s1 and not b0))
    local bp0 = not(((not b0) and s2 and a0) or (a0 and b0 and s3))
    local ap1 = not(a1 or (b1 and s0) or (s1 and not b1))
    local bp1 = not(((not b1) and s2 and a1) or (a1 and b1 and s3))
    local ap2 = not(a2 or (b2 and s0) or (s1 and not b2))
    local bp2 = not(((not b2) and s2 and a2) or (a2 and b2 and s3))
    local ap3 = not(a3 or (b3 and s0) or (s1 and not b3))
    local bp3 = not(((not b3) and s2 and a3) or (a3 and b3 and s3))

    local fp0 = not(cp and mp) ~= ((not ap0) and bp0)
    local fp1 = (not((mp and ap0) or (mp and bp0 and cp))) ~= ((not ap1) and bp1)
    local fp2 = (not((mp and ap1) or (mp and ap0 and bp1) or (mp and cp and bp0 and bp1))) ~= ((not ap2) and bp2)
    local fp3 = (not((mp and ap2) or (mp and ap1 and bp2) or (mp and ap0 and bp1 and bp2) or (mp and cp and bp0 and bp1 and bp2))) ~= ((not ap3) and bp3)

    local aeqb = fp0 and fp1 and fp2 and fp3
    local pp = not(bp0 and bp1 and bp2 and bp3)
    local gp = not((ap0 and bp1 and bp2 and bp3) or (ap1 and bp2 and bp3) or (ap2 and bp3) or ap3)
    local cn4 = gp and not(cp and bp0 and bp1 and bp2 and bp3)

    local S = (levels[13] and 1 or 0)+(levels[12] and 2 or 0)+(levels[11] and 4 or 0)+(levels[10] and 8 or 0)

    return {fp0,fp1,fp2,fp3,aeqb,gp,pp,cn4},S.."."..(levels[9] and 0 or (cp and 1 or 2))
  end,

  ["4bitComparator"] = function(pos,levels)
    if not isEnabled(pos,levels,12) then return {false,false,false} end
    for c = 4,1,-1 do
      if levels[c] ~= levels[c+4] then
        return {levels[c],false,not levels[c]}
      end
    end
    if not(levels[9] or levels[10] or levels[11]) then return {false,true,false} end
    return {levels[9],levels[10],levels[11]}
  end,

  ["bcddisplay"] = function(pos,levels)
    -- levels[1] - [17] = 1 > 65536, levels[18] = two's complement
    -- Neg  65536 32768/16384/8192/4096  2048/1024/512/256  128/64/32/16  8/4/2/1
    local decimal = 0
    if not levels[25] then
      for i = 1,24 do
        decimal = decimal + (levels[i] and 2^(i-1) or 0)
      end
      if decimal > 9999999 then decimal = "  Error" else decimal = string.format("%7d",decimal) end
    else
      local connected = false
      for i = 24,1,-1 do
        connected, neg = connected or (isInputConnected(pos,i) and i or false),false
        if connected and i ~= connected then
          if levels[connected] then -- negative
            decimal = decimal - (not levels[i] and (2^(i-1)) or 0)
          else
            decimal = decimal + (levels[i] and (2^(i-1)) or 0)
          end
        end
      end
      if connected and connected > 1 and levels[connected] then decimal = decimal - 1 end
      if decimal < -999999 or not connected or connected == 1 then decimal = " -Error" else decimal = string.format("%7d",decimal) end
    end
    local _,_,outs = isConnected(pos)
    local outputLevels = {false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false}
    if outs then
      for n = 6,0,-1 do
        local digit = decimal:sub(n+1,n+1)
        if tonumber(digit) or digit == " " then
          digit = tonumber(digit) or 10
        elseif digit == "-" then
          digit = 11
        elseif digit == "E" then
          digit = 12
        elseif digit == "r" then
          digit = 13
        elseif digit == "o" then
          digit = 14
        end
        -- outputs 1 to 28
        outputLevels[25-(n*4)] = digit%2 == 1
        outputLevels[26-(n*4)] = digit%4 > 1
        outputLevels[27-(n*4)] = digit%8 > 3
        outputLevels[28-(n*4)] = digit%16 > 7
      end
    end
    return outputLevels,decimal
  end,

  ["4bitCLA"] = function(pos,levels)  -- '74182' chip
    -- Pairs with the 4-bit ALU, whose Generate (G) is high when its sum
    -- carries out given a carry in, and Propagate (P) when it carries out
    -- even without one; a group carries out when G and (P or carry in).
    if not isEnabled(pos,levels,10) then return {false,false,false,false,false} end
    local Cn = levels[1]
    local P0,P1,P2,P3 = levels[2],levels[3],levels[4],levels[5]
    local G0,G1,G2,G3 = levels[6],levels[7],levels[8],levels[9]
    local function chain(c)
      local c1 = G0 and (P0 or c)
      local c2 = G1 and (P1 or c1)
      local c3 = G2 and (P2 or c2)
      return c1,c2,c3,G3 and (P3 or c3)
    end
    local CnX,CnY,CnZ = chain(Cn)
    -- group outputs, the same kind of signal for a second-level CLA:
    -- GG as the ALU's G (carry out with a carry in), PG as its P (without)
    local _,_,_,GG = chain(true)
    local _,_,_,PG = chain(false)
    return {PG,GG,CnX,CnY,CnZ}
  end
}

-- Signal bus and parity chips. Data pins are numbered top to bottom in the
-- component's default turn (see components.lua). E (always the last input)
-- forces every output low when wired and off. M, the interleaver/unweaver
-- mode, counts as high when unwired, like E: high pairs A before B
-- (A1 B1 A2 B2 ...), low pairs B before A (B1 A1 B2 A2 ...).
local function busPart(kind, n)
  local outs = ({split = 2*n, combine = n, interleave = n, unweave = n, reverse = n,
                 paritygen = 2, paritycheck = 2})[kind]
  local ins = ({split = n, combine = 2*n, interleave = n, unweave = n, reverse = n,
                paritygen = n, paritycheck = n})[kind]
  local hasMode = kind == "interleave" or kind == "unweave"
  local enable = ins + (hasMode and 2 or 1)
  local half = math.floor(n/2)
  return function(pos,levels)
    local Q = {}
    if not isEnabled(pos,levels,enable) then
      for i = 1,outs do Q[i] = false end
      return Q
    end
    local D = {}
    for i = 1,ins do D[i] = levels[i] == true end
    if kind == "split" then
      for i = 1,n do Q[i] = D[i]; Q[n+i] = D[i] end
    elseif kind == "combine" then
      for i = 1,n do Q[i] = D[i] or D[n+i] end
    elseif kind == "reverse" then
      for i = 1,n do Q[i] = D[n+1-i] end
    elseif kind == "interleave" then
      local aFirst = isEnabled(pos,levels,ins+1)
      for i = 1,half do
        local A,B = D[i],D[half+i]
        if aFirst then Q[2*i-1],Q[2*i] = A,B else Q[2*i-1],Q[2*i] = B,A end
      end
    elseif kind == "unweave" then
      local aFirst = isEnabled(pos,levels,ins+1)
      for i = 1,half do
        local first,second = D[2*i-1],D[2*i]
        if aFirst then Q[i],Q[half+i] = first,second else Q[i],Q[half+i] = second,first end
      end
    else -- parity: odd count of high inputs
      local odd = false
      for i = 1,ins do if D[i] then odd = not odd end end
      Q[1],Q[2] = odd,not odd
    end
    return Q
  end
end

for key, spec in pairs({
    ["2to4splitter"] = {"split",2}, ["4to8splitter"] = {"split",4}, ["6to12splitter"] = {"split",6},
    ["4to2combiner"] = {"combine",2}, ["8to4combiner"] = {"combine",4}, ["12to6combiner"] = {"combine",6},
    ["4bitinterleaver"] = {"interleave",4}, ["8bitinterleaver"] = {"interleave",8}, ["12bitinterleaver"] = {"interleave",12},
    ["4bitunweaver"] = {"unweave",4}, ["8bitunweaver"] = {"unweave",8}, ["12bitunweaver"] = {"unweave",12},
    ["4bitreverser"] = {"reverse",4}, ["8bitreverser"] = {"reverse",8}, ["12bitreverser"] = {"reverse",12},
    ["3bitparitygen"] = {"paritygen",3}, ["7bitparitygen"] = {"paritygen",7},
    ["4bitparitycheck"] = {"paritycheck",4}, ["8bitparitycheck"] = {"paritycheck",8}}) do
  _GATES[key] = busPart(spec[1], spec[2])
end

-- Converts a delay's old string queue (one character per tick, read at
-- index) into pending changes, so a signal already in flight survives.
-- Reading forward from index gives the outputs of the next #queue ticks.
function delayFromQueue(queue, index, out)
  local size = #queue
  local pending, prev = {}, out
  local level = false
  for j = 0, size - 1 do
    if index > size then
      -- the old delay outputs low once, then restarts at position 1
      level = j > 0 and queue:sub(j + 1, j + 1) == "1"
    else
      local at = (index - 1 + j) % size + 1
      level = queue:sub(at, at) == "1"
    end
    if level ~= prev then
      pending[#pending + 1] = {left = j + 1, level = level}
      prev = level
    end
  end
  -- the newest input written is the one that comes out last
  return pending, level
end

-- Release race. On a real latch, Set and Reset released at the same instant
-- race each other: one side of the latch switches first and wins (about
-- equally often either way), or the latch is caught balanced on the edge
-- (metastable) and rings before thermal noise settles it. Here, when both
-- overrides were on in the last evaluation and both are off now, the part
-- rolls:
--   45%  Q=1, Q'=0
--   45%  Q=0, Q'=1
--   10%  metastable: Q=1/Q'=0, then Q=0/Q'=1 on the next evaluation, then
--        it rolls again
-- Each roll can ring again, so a long ring is rare but has no fixed limit.
-- While any part rings its chip evaluates every tick, as though its Update
-- Delta and Rest Interval were both instant, and the whole circuit runs at
-- that pace until the ring settles (see calcNetlist, and previewStep in
-- console.lua). A badly wired latch costs the circuit its timing. The
-- chip's settings are not changed.
-- An override switched back on during the ring ends it at once; a clock
-- edge that drives the part (D, or J or K high) ends it too, and the clocked
-- value wins, as an active input overpowers the balanced loop.
LATCH_SET_ODDS, LATCH_RESET_ODDS = 0.45, 0.45

-- One roll of the race: the settled Q, and 1 when it rings instead.
function raceRoll()
  local r = chaosRandom()
  if r < LATCH_SET_ODDS then return true, nil end
  if r < LATCH_SET_ODDS + LATCH_RESET_ODDS then return false, nil end
  return true, 1
end

-- Returns the settled Q and the new metastability phase, or nil when no
-- race is running (the part goes on as normal).
function latchRelease(part)
  if part.meta == 1 then return false, 2 end
  if part.meta == 2 or part.both then return raceRoll() end
  return nil
end

-- The shared core of every latch and flip-flop. S and R are the overrides
-- (active high); bothLevel is what Q and Q' both show while both are on.
-- drive(Q) gives the part's own next Q from its current one, and whether
-- an input actively drove it (which ends a ring at once, as a driven input
-- overpowers the balanced loop). Returns the outputs, both and meta.
function latchCore(part, S, R, bothLevel, drive)
  -- inside a sub-circuit (while its tables are built) races are tamed: both
  -- overrides on gives the family's fixed state (TAMED_LATCHES in
  -- subcircuit.lua), kept until a clean input changes it
  local tamed = self.tameLatches and TAMED_LATCHES and TAMED_LATCHES[part.name]
  if S and R then
    if tamed then return {tamed[1], tamed[2]}, true end
    return {bothLevel,bothLevel}, true
  end
  if S or R then return {S,not S}, false end
  local Q = part.outputLevel[1] or false
  local nextQ, driven = drive(Q)
  if tamed then
    if part.both and not driven then
      return {part.outputLevel[1] == true, part.outputLevel[2] == true}, true
    end
    return {nextQ,not nextQ}, false
  end
  if not (driven and part.meta) then
    local q,meta = latchRelease(part)
    if q ~= nil then return {q,not q}, false, meta end
  end
  return {nextQ,not nextQ}, false
end

-- For parts with nothing to drive them but their overrides.
function holdLevel(Q) return Q, false end

-- J and K: with go on, J sets, K clears, both toggle, neither holds.
function jkNext(Q, go, J, K)
  if go and (J or K) then
    if J and K then return not Q, true end
    return J, true
  end
  return Q, false
end

-- A complementary pair of inputs (E and E', or C and C'): with only one
-- wired, the other counts as its inverse. Returns nil when neither is wired.
-- What a Timer's E / E' pair asks for (see the timer): "run", "off" (also
-- with neither wired) or "gated" (they disagree: frozen).
function timerState(pos, levels)
  local E, En = complementaryPair(pos, levels, 1, 2)
  if E == nil then return "off" end
  if E == En then return "gated" end
  return E and "run" or "off"
end
function timerRunning(pos, levels)
  return timerState(pos, levels) == "run"
end

function complementaryPair(pos, levels, a, b)
  local wa, wb = isInputConnected(pos,a), isInputConnected(pos,b)
  if not wa and not wb then return nil end
  local A, B = levels[a], levels[b]
  if not wa then A = not B end
  if not wb then B = not A end
  return A, B
end

-- Random numbers for chaos (the release race). With fixedChaosSeed
-- (macrochipce.config) each chip runs its own xorshift32 generator, seeded
-- from its circuit and kept in the chip's own state, so the same circuit at
-- the same place replays the same rolls after every load or cold start, and
-- nothing else in the world can disturb the sequence. Otherwise rolls come
-- from math.random, and every run differs.
function chaosRandom()
  local x = self.chaosState
  if not x then return math.random() end
  x = x ~ ((x << 13) & 0xFFFFFFFF)
  x = x ~ (x >> 17)
  x = x ~ ((x << 5) & 0xFFFFFFFF)
  self.chaosState = x
  return x / 4294967296
end

-- The generator state for a seed text, or nil (unseeded) without one.
function chaosSeedState(seedText)
  if not seedText then return nil end
  local x = chaosHash(seedText)
  if x == 0 then x = 1 end   -- xorshift never leaves 0
  return x
end

-- FNV-1a, 32 bits: a fast, stable hash of a string.
function chaosHash(text)
  local h = 2166136261
  for i = 1, #text do
    h = ((h ~ text:byte(i)) * 16777619) & 0xFFFFFFFF
  end
  return h
end

-- The text a fixed chaos seed is made from: the circuit's name, the chip's
-- place in the world, and every part in the circuit (by position, so the
-- order is always the same).
function chaosSeedText(circuitName, place, netlist)
  local keys = {}
  for pos in pairs(netlist or {}) do keys[#keys + 1] = tostring(pos) end
  table.sort(keys)
  local parts = {}
  for i, pos in ipairs(keys) do
    local part = netlist[pos]
    parts[i] = pos..":"..tostring(part.name)..":"..tostring(part.ori)..":"..tostring(part.mirror)
  end
  return tostring(circuitName).."|"..tostring(place).."|"..table.concat(parts, ";")
end

-- Parts that run the release race, and their override pins, as
-- {set, reset} (none on the SR flip-flop, which races only on a clock
-- edge). Used by the race and by behaviour checks.
LATCH_PARTS = {
  dataflipflop = {3, 4},
  toggleflipflop = {3, 4},
  jkflipflop = {4, 5},
  srflipflop = {},
  srlatch = {1, 2},
  gatedsrlatch = {1, 2},
  datalatch = {3, 4},
  jklatch = {4, 5},
  togglelatch = {3, 4}
}

-- Compare two values by content (scalars directly, tables key by key).
local function sameValue(a, b)
  if a == b then return true end
  if type(a) ~= "table" or type(b) ~= "table" then return false end
  for k, v in pairs(a) do
    if not sameValue(v, b[k]) then return false end
  end
  for k in pairs(b) do
    if a[k] == nil then return false end
  end
  return true
end

-- Evaluates every component once. All components read the pin levels left by
-- the previous tick, then all write their results, so the circuit updates
-- synchronously. Returns true if anything in the circuit changed this tick:
-- an output level, a pin level, or any state a component keeps between ticks.
-- A tick with no change means the circuit has settled (see calcNetlist).
-- If a changes table is passed (verification mode), every change is recorded
-- in it as {p = position, c = component, f = field, o = old, v = new}.
--
-- Returns two flags. changed: anything changed at all. real: something other
-- than a running clock changed. A running clock (a timer counting, a
-- countdown running down, an edge detector timing its pulse, a held button,
-- a change travelling through a delay) changes every tick without affecting
-- any output until its event, so a tick where only clocks changed is quiet.
local CLOCK_FIELDS = {
  timer = {timer = true},
  countdowntimer = {timer = true},
  edgedetector = {pulse = true},
  button = {clk = true},
  delay = {pending = true}
}

function netlistCalculation(dt, changes)
  local computed = {}
  local changed, real = false, false
  self.metastable = false   -- set when a latch is still ringing (latchRelease)

  for pos in pairs(self.netlist) do
    local name = self.netlist[pos].name
    local gate = _GATES[name] or (component[name] and component[name].sub and subCircuitGate)
    if gate then
      -- (packed with its count: a part may return nil before a later value,
      -- as the Memory's Master Reset does, and {...} would lose what follows)
      computed[pos] = table.pack(gate(pos,getInputLevels(pos),dt))
    end
  end

  for pos in pairs(computed) do
    local part = self.netlist[pos]
    local name = part.name
    local newOutputLevels,v1,v2,v3,v4 = table.unpack(computed[pos], 1, computed[pos].n)

    local clockFields = CLOCK_FIELDS[name]
    local function set(field, value)
      if not sameValue(part[field], value) then
        changed = true
        if not (clockFields and clockFields[field]) then real = true end
        if changes then changes[#changes + 1] = {p = pos, c = name, f = field, o = part[field], v = value} end
      end
      part[field] = value
    end

    set("outputLevel", newOutputLevels)

    -- a sub-circuit block whose inside changed (a stored bit, a wire on its
    -- way to the rest) is not settled yet, even if its outputs held still:
    -- the chip keeps evaluating until the block's state stops changing too
    if v1 == true and component[name].sub then
      changed, real = true, true
      if changes then changes[#changes + 1] = {p = pos, c = name, f = "inside", o = false, v = true} end
    end

    local outputPins = part.outputPins
    for pin in ipairs(outputPins) do
      local level = newOutputLevels and newOutputLevels[pin]
      if self.pins[outputPins[pin]].level ~= level then
        changed, real = true, true
        if changes then changes[#changes + 1] = {p = outputPins[pin], c = "pin", f = "level", o = self.pins[outputPins[pin]].level, v = level} end
      end
      self.pins[outputPins[pin]].level = level
    end

    if component[name].special then
      if name == "randomizer" then
        set("clk", v1); set("roll", v2)
      elseif name == "delay" then
        -- a change still travelling through the delay counts down every
        -- tick, so pending differs from tick to tick while one is in flight
        set("pending", v1); set("last", v2)
        if part.queue then
          -- just converted from a string queue (an old save or an editor
          -- reset): the delay's state was replaced, so this tick counts
          part.queue, part.index = nil, nil
          changed, real = true, true
          if changes then changes[#changes + 1] = {p = pos, c = name, f = "converted", v = true} end
        end
        if #v1 > 0 then
          -- a change is still travelling through the delay
          changed = true
          if changes then changes[#changes + 1] = {p = pos, c = name, f = "inFlight", v = #v1} end
        end
      elseif name == "timer" then
        set("clk", v1); set("timer", v2)
      elseif name == "countdowntimer" then
        set("timer", v1)
      elseif name == "edgedetector" then
        set("clk", v1); set("pulse", v2)
      elseif name == "16x4memory" then
        if v3 then
          for address = 1, 16 do
            local word = part.memory[address]
            if word[1] or word[2] or word[3] or word[4] then
              changed, real = true, true
              if changes then changes[#changes + 1] = {p = pos, c = name, f = "memory" .. address, o = word, v = {false, false, false, false}} end
              part.memory[address] = {false, false, false, false}
            end
          end
        end
        if v1 then
          local old = part.memory[v1]
          -- (a change is a different bit, not a different table)
          if not old or old[1] ~= v2[1] or old[2] ~= v2[2] or old[3] ~= v2[3] or old[4] ~= v2[4] then
            changed, real = true, true
            if changes then changes[#changes + 1] = {p = pos, c = name, f = "memory" .. v1, o = part.memory[v1], v = v2} end
          end
          part.memory[v1] = v2
        end
      elseif name == "hexdisplay" then
        set("frame", v1)
      elseif name == "bcddisplay" then
        set("decimal", v1); set("enabled", v2)
      elseif name == "4bitsynccounter" or name == "8bitsynccounter" then
        set("clk", v1); set("value", v2); set("min", v3); set("max", v4)
      elseif name == "4bitALU" then
        set("func", v1)
      elseif name == "buttonedge" then
        set("on", v1); set("held", v2)
      end
    elseif component[name].sub then
      -- a sub-circuit block: anything changing inside keeps the chip awake
      if v1 then
        changed, real = true, true
        if changes then changes[#changes + 1] = {p = pos, c = "subcircuit", f = "inside", v = true} end
      end
    elseif name == "earleflipflop" then
      set("clk", v1); set("clk2", v2)
    elseif LATCH_PARTS[name] then
      set("clk", v1); set("both", v2); set("meta", v3)
      if v3 then self.metastable = true end
    elseif type(v1) ~= "nil" then
      set("clk", v1)
      if type(v2) ~= "nil" then set("on", v2) end
    end
  end

  return changed, real
end

-- Running clocks, for timed sleep. Each check below repeats exactly what the
-- component's gate does, so a clock advanced here holds the same value the
-- gate would have produced, and fires on the same tick.

-- Lists every clock that will change next tick while the inputs stay as
-- they are. Called only after a quiet tick (no real change).
function findClocks()
  local clocks = {}
  for pos, part in pairs(self.netlist) do
    local name, L = part.name, part.inputLevel or {}
    if name == "timer" then
      if isOutputConnected(pos,1) and timerRunning(pos,L) and not L[3] then
        clocks[#clocks + 1] = {pos = pos, kind = "timer", v = part.timer, limit = part.interval, flag = part.clk}
      end
    elseif name == "countdowntimer" then
      -- counting down, or at 0 with the output still on (it turns off next)
      if not L[1] and ((part.timer or 0) > 0 or (part.outputLevel or {})[1]) then
        clocks[#clocks + 1] = {pos = pos, kind = "countdown", v = part.timer or 0}
      end
    elseif name == "edgedetector" then
      local out = part.outputLevel or {}
      if part.pulse ~= 0.05 or out[1] or out[2] then
        clocks[#clocks + 1] = {pos = pos, kind = "edge", v = part.pulse or 0}
      end
    elseif name == "button" then
      if part.on then
        clocks[#clocks + 1] = {pos = pos, kind = "button", v = part.clk, limit = part.interval}
      end
    elseif name == "delay" then
      if part.pending and #part.pending > 0 then
        local lefts = {}
        for i, entry in ipairs(part.pending) do lefts[i] = entry.left end
        clocks[#clocks + 1] = {pos = pos, kind = "delay", lefts = lefts}
      end
    end
  end
  return clocks
end

-- A countdown's next value: it counts down by dt and stops at 0. Values
-- within TIMING_EPSILON of 0 (seconds rounding drift) count as 0.
function countdownStep(v, dt)
  v = math.max(v - dt, 0)
  if v <= TIMING_EPSILON then v = 0 end
  return v
end

-- Would this clock's gate change something other than the clock this tick?
function clockFires(c, dt)
  local kind = c.kind
  if kind == "timer" then return c.flag or c.v + dt >= c.limit - TIMING_EPSILON end
  if kind == "countdown" then return not (c.v > 0) end -- the output turns off
  if kind == "edge" then return true end -- a pulse always ends next evaluation
  if kind == "button" then return c.v >= c.limit - TIMING_EPSILON end -- released
  if kind == "delay" then return c.lefts[1] - (self.stepTicks or 1) <= 0 end
  return true
end

-- Advances a clock by one tick, exactly as its gate would.
function clockAdvance(c, dt)
  local kind = c.kind
  if kind == "timer" or kind == "edge" or kind == "button" then
    c.v = c.v + dt
  elseif kind == "countdown" then
    c.v = countdownStep(c.v, dt)
  elseif kind == "delay" then
    for i = 1, #c.lefts do c.lefts[i] = c.lefts[i] - (self.stepTicks or 1) end
  end
end

-- Writes a clock's value back into its component.
function clockStore(c)
  local part = self.netlist[c.pos]
  if not part then return end
  local kind = c.kind
  if kind == "timer" or kind == "countdown" then
    part.timer = c.v
  elseif kind == "edge" then
    part.pulse = c.v
  elseif kind == "button" then
    part.clk = c.v
  elseif kind == "delay" then
    local pending = {}
    for i, entry in ipairs(part.pending) do pending[i] = {left = c.lefts[i], level = entry.level} end
    part.pending = pending
  end
end

-- The value a clock's component currently holds (verification mode).
function clockActual(c)
  local part = self.netlist[c.pos]
  if not part then return nil end
  local kind = c.kind
  if kind == "timer" or kind == "countdown" then return part.timer end
  if kind == "edge" then return part.pulse end
  if kind == "button" then return part.clk end
  if kind == "delay" then
    local lefts = {}
    for i, entry in ipairs(part.pending or {}) do lefts[i] = entry.left end
    return lefts
  end
end

function getInputLevels(pos)
  local inputPins,levels = self.netlist[pos].inputPins,{}
  for i in ipairs(inputPins) do
    -- self.pins[inputPins[i]] = {"node":"input","num":1,"level":false,"connections":{from={"1,10":1}},"OC":{"1,10":true},}
    local level = false
    local OC = self.pins[inputPins[i]].OC
    local live = false
    for connection in pairs(OC) do
      if not self.pins[connection] then
        OC[connection] = nil
      elseif self.pins[connection].level then
        live = true
        level = level or live
      end
    end
    self.pins[inputPins[i]].level = level
    self.netlist[pos].inputLevel[i] = level
    levels[i] = level
  end
  return levels
end

-- True if the input is wired. A part saved before it gained an input (the
-- Enable and Master Reset pins CE added) may have no pin for it yet; that
-- input counts as unwired instead of stopping the chip.
function isInputConnected(pos,node)
  local inputPin = self.netlist[pos].inputPins[node]
  local pin = inputPin and self.pins[inputPin]
  if not (pin and pin.connections and pin.connections.from) then return false end
  return next(pin.connections.from) ~= nil
end

-- An Enable input: unwired counts as enabled.
function isEnabled(pos,levels,node)
  return not (isInputConnected(pos,node) and not levels[node])
end

-- Is any of the first n levels high?
function anyHigh(levels,n)
  for i = 1,n do
    if levels[i] then return true end
  end
  return false
end

function isOutputConnected(pos,node)
  local outputPin = self.netlist[pos].outputPins[node]
  return next(self.pins[outputPin].connections.to)
end

function isConnected(pos)
  local inputs,outputs
  local inputPins = self.netlist[pos].inputPins
  for i in ipairs(inputPins) do
    if next(self.pins[inputPins[i]].connections.from) then inputs = true break end
  end
  local outputPins = self.netlist[pos].outputPins
  for o in ipairs(outputPins) do
    if next(self.pins[outputPins[o]].connections.to) then outputs = true break end
  end
  return (inputs or outputs),inputs,outputs
end

-- Synchronous counters ('74193'-style), n bits wide. Inputs: 1 clock C,
-- 2 U/D (high counts down), 3 Set, 4..3+n the Set/limit value S(n)..S1 (most
-- significant first), then Min, Max, E and MR. Outputs: Q1..Q(n) (least
-- significant first), then C-out and B-out.
function syncCounter(pos,levels,n)
  local part = self.netlist[pos]
  local top = 2^n - 1
  local value = part.value or 0
  local clk = part.clk
  local min, max = part.min or 0, part.max or top
  local outputs = part.outputLevel
  local cout,bout = outputs[n+1],outputs[n+2]
  local iMin, iMax, iE, iMR = 4+n, 5+n, 6+n, 7+n
  local function result(q)
    local r = {}
    for k = 1,n do r[k] = q[k] end
    r[n+1], r[n+2] = cout, bout
    return r,clk,value,min,max
  end
  local function setValue()
    local v = 0
    for k = 1,n do
      if levels[3+k] then v = v + 2^(n-k) end
    end
    return math.floor(v)
  end
  -- Master Reset: back to the minimum count, whatever else is set
  if levels[iMR] then
    value, clk, cout, bout = min, levels[1], false, false
    return result(bits(value+1,n))
  end
  -- Enable off freezes the count, the limits and Set; the clock is still
  -- tracked, so no false edge fires when it comes back on
  if not isEnabled(pos,levels,iE) then
    clk = levels[1]
    return result(outputs)
  end
  if levels[iMin] and not levels[iMax] then
    min = math.min(setValue(),max-1)
    cout,bout = false,false
    if value < min then value = min end
  elseif levels[iMax] and not levels[iMin] then
    max = math.max(min+1,setValue())
    cout,bout = false,false
    if value > max then value = max end
  end
  if levels[3] then
    value = math.max(min,math.min(max,setValue()))
    outputs = bits(value+1,n)
    cout,bout = false,false
  elseif levels[1] and not clk then
    value = value + (levels[2] and -1 or 1)
    if value < min then
      value,bout,cout = max,true,false
    elseif value > max then
      value,bout,cout = min,false,true
    else
      cout,bout = false,false
    end
    clk = true
    outputs = bits(value+1,n)
  elseif not levels[1] and clk then
    clk = false
    cout,bout = false,false
  end
  return result(outputs)
end

-- Priority encoders ('74148'-style, active high): Q is the number of the
-- highest input that is on, less one (D1 gives 0), and V (valid) is on when
-- any input is. With no input on, or E wired and off, every output is off.
-- Outputs: Q1..Q(no), then V.
function encoder(pos,levels,ni,no)
  local outputs
  if isEnabled(pos,levels,ni+1) and anyHigh(levels,ni) then
    outputs = bits(high(levels,ni),no)
    outputs[no+1] = true
  else
    outputs = {}
    for i = 1,no+1 do outputs[i] = false end
  end
  return outputs
end

function decoder(levels,no,pos)
  local outputs = {}
  for i = 1,no do outputs[i] = false end
  if isInputConnected(pos,#levels) and not levels[#levels] then return outputs end -- enable connected.false
  local r = 0
  for i = 1,#levels-1 do
    r = r | (levels[i] and 2^(i-1) or 0)
  end
  outputs[r+1] = true
  return outputs
end

function high(v,x)
  for i = x,1,-1 do
    if v[i] then return i end
  end
  return 0
end

function bits(v,n)
  local r = {}
  for i=1,n do
    r[i] = 0 < v-1 & (2^(i-1))
  end
  return r
end

function numberToBits(number,width)
  -- least significant bit first
  local width = width or 4
  local bits = {}
  local number,rem = number
  for i=1,width do
    number,rem = math.modf(number/2)
    bits[i] = rem>=0.5
  end
  return bits
end

function bitsToNumber(bits,width)
  local width = width or #bits
  local number, n = 0, 1
  for i=1,#bits do
    if bits[i] then number = number + n end
    n=n*2
  end
  return number
end

function reverseBits(bits)
  local r = {}
  for i=1,#bits do
    r[#bits-i+1] = bits[i]
  end
  return r
end

-- A remote input's level as the circuit sees it. On a chip, from the chip's
-- own record of the node's changes (see REMOTE INPUT LEVELS in
-- macrochip.lua); in the editor's preview, from the shared table it reads.
function remoteLevel(remotePos)
  if self.remoteNodes then return remoteNodeLevel(remotePos) end
  local shared = self.worldRemoteInputs and self.worldRemoteInputs[remotePos]
  return (shared and shared.state) or false
end

function matchCategory(check,wanted)
  if wanted == "(All)" or check == wanted then
    return true
  elseif check:sub(1,wanted:len()+1) == wanted.."/" then
    return true
  end
  return false
end

function possibleCode()
  local _0,_1 = false,true
  -- encoding table: 1   2   3   4 | 5   6   7   8 | 9  10  11  12  13  14  15  16
  local _enctbl = {{_0, _1, _0, _1, _0, _1, _0, _1, _0, _1, _0, _1, _0, _1, _0, _1}, -- 1
                   {_0, _0, _1, _1, _0, _0, _1, _1, _0, _0, _1, _1, _0, _0, _1, _1}, -- 2
                   {_0, _0, _0, _0, _1, _1, _1, _1, _0, _0, _0, _0, _1, _1, _1, _1}, -- 3
                   {_0, _0, _0, _0, _0, _0, _0, _0, _1, _1, _1, _1, _1, _1, _1, _1}} -- 4

  local encode = function (dec)
  for i = #dec,1,-1 do
    if dec[i] then
      local r = {}
      if #dec > 1 then r[1] = _enctbl[1][i] end
      if #dec > 2 then r[2] = _enctbl[2][i] end
      if #dec > 4 then r[3] = _enctbl[3][i] end
      if #dec > 8 then r[3] = _enctbl[3][i] end
      return r
    end
  end
  return ({ [4]  = {_0,_0},
            [8]  = {_0,_0,_0},
            [16] = {_0,_0,_0,_0}
         })[#dec]
  end

  local decode = function (enc)
  local l,n,r = math.floor(2^#enc),0,{}
  for i=1,#enc do n = n + (enc[i] and math.floor(2^(i-1)) or 0) end
    n = n+1
    for i=1,l do r[i] = i == n end
    return r
  end
end
-- Cold start (Power Off to Power On): all activity is wiped and every part
-- returns to its starting state. Layout and settings stay: positions,
-- orientations, intervals, remote names, colours, counter limits, and the
-- positions of switches and switch banks (a control's setting, not activity).
-- Memory chips are cleared. Every pin goes low.
local COLD_FIELDS = {"inputLevel", "outputLevel", "clk", "clk2", "roll", "pulse", "decimal"}
local COLD_KEEP = {switch = true, switchbank = true}

local function coldCopy(value)
  if type(value) ~= "table" then return value end
  local copy = {}
  for k, v in pairs(value) do copy[k] = coldCopy(v) end
  return copy
end

function coldStart(netlist, pins)
  for _, part in pairs(netlist or {}) do
    local info = component[part.name]
    if type(part.sub) == "table" and type(part.sub.net) == "table" then
      -- a sub-circuit block's network starts cold too
      subResetNet(part.sub.net)
    end
    if info and not COLD_KEEP[part.name] then
      local defaults = info.data or {}
      for _, field in ipairs(COLD_FIELDS) do
        if defaults[field] ~= nil then part[field] = coldCopy(defaults[field]) end
      end
      local name = part.name
      if name == "timer" then
        part.timer = part.interval or 0     -- as when placed
      elseif name == "countdowntimer" then
        part.timer = 0
      elseif name == "edgedetector" then
        part.pulse = 0.05                   -- no pulse running
      elseif name == "edgeswitch" then
        part.clk = nil                      -- no edge from the input already high at power-up
      elseif LATCH_PARTS[name] then
        part.both, part.meta = nil, nil     -- no race running
      elseif name == "button" then
        part.on, part.clk = false, 0
      elseif name == "buttonedge" then
        part.on, part.held = false, false
      elseif name == "delay" then
        part.pending, part.last, part.queue, part.index = {}, false, nil, nil
      elseif name == "4bitsynccounter" or name == "8bitsynccounter" then
        part.value = part.min or 0
      elseif name == "16x4memory" then
        part.memory = {}
        for address = 1, 16 do part.memory[address] = {false, false, false, false} end
      end
    end
  end
  for _, pin in pairs(pins or {}) do
    if type(pin) == "table" then pin.level = false end
  end
end

-- Live view (Power On): the chip reports its parts' runtime state to the
-- open editor, which draws it instead of simulating. Only what changed since
-- the last report is sent. sent is the record of what the editor has (nil
-- for a full report, after it opens or after an edit); returns the changes
-- and the updated record.
local LIVE_FIELDS = {"inputLevel", "outputLevel", "timer", "on", "held", "clk",
  "memory", "roll", "pulse", "value", "decimal", "enabled", "func", "frame"}

function liveDiff(netlist, pins, sent)
  sent = sent or {parts = {}, pins = {}}
  local parts, pinLevels = {}, {}
  for pos, part in pairs(netlist or {}) do
    local had = sent.parts[pos]
    if not had or had.name ~= part.name then had = {name = part.name} end
    local changes
    for _, field in ipairs(LIVE_FIELDS) do
      local value = part[field]
      if value ~= nil and not sameValue(had[field], value) then
        changes = changes or {name = part.name}
        changes[field] = coldCopy(value)
        had[field] = coldCopy(value)
      end
    end
    sent.parts[pos] = had
    if changes then parts[pos] = changes end
  end
  for id, pin in pairs(pins or {}) do
    if type(pin) == "table" then
      local level = pin.level or false
      if sent.pins[id] ~= level then
        pinLevels[id] = level
        sent.pins[id] = level
      end
    end
  end
  return {parts = parts, pins = pinLevels}, sent
end

-- Applies a live report to the editor's copy. Parts are matched by position
-- and name, so a part just moved or replaced in the editor keeps its own look
-- until the chip catches up.
function applyLive(netlist, pins, live)
  local unmatched = 0
  for pos, changes in pairs(live.parts or {}) do
    local part = netlist and netlist[pos]
    if part and part.name == changes.name then
      for field, value in pairs(changes) do
        if field ~= "name" then part[field] = value end
      end
    else
      unmatched = unmatched + 1
    end
  end
  for id, level in pairs(live.pins or {}) do
    local pin = pins and pins[id]
    if type(pin) == "table" then pin.level = level end
  end
  return unmatched
end

-- A click on an in-editor control: flips a switch or one switch of a switch
-- bank (index 1-4), or presses a button. Shared by the chip (press messages
-- in Power On) and the editor (its own copy while paused or off). Returns
-- whether anything changed; a button already pressed ignores the click.
function pressControl(netlist, pins, pos, index)
  local part = netlist and netlist[pos]
  if not part then return false end
  local name = part.name
  if name == "switch" then
    part.on = not part.on
  elseif name == "switchbank" then
    local levels = part.outputLevel or {}
    if type(index) ~= "number" or index < 1 or index > 4 then return false end
    levels[index] = not levels[index]
    local pin = pins and part.outputPins and pins[part.outputPins[index]]
    if type(pin) == "table" then pin.level = levels[index] end
  elseif name == "button" or name == "buttonedge" then
    if part.on or part.held then return false end
    part.on = true
  else
    return false
  end
  return true
end

-- A gate's function by component name (sub-circuit tables run gates directly).
function gateFunction(name)
  if _GATES[name] then return _GATES[name] end
  if component[name] and component[name].sub then return subCircuitGate end
end
