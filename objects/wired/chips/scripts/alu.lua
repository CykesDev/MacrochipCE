--[[
  assign CNX = ~((PB[0]&GB[0]) | 
                 (~CN&GB[0]));
  assign CNY = ~((PB[1]&GB[1]) | 
                 (PB[0]&GB[0]&GB[1]) | 
                 (~CN&GB[0]&GB[1]));
  assign CNZ = ~((PB[2]&GB[2]) | 
                 (PB[1]&GB[1]&GB[2]) | 
                 (PB[0]&GB[0]&GB[1]&GB[2]) | 
                 (~CN&GB[0]&GB[1]&GB[2]));
--]]

--[[
  for x = 0,31 do
    print(x.." "..(x%32 > 15 and 1 or 0)..(x%16 > 7 and 1 or 0)..(x%8 > 3 and 1 or 0)..(x%4 > 1 and 1 or 0)..(x%2))
  end
--]]

cnX = not ((p0 and g0) or (not cn and g0))
cnY = not ((p1 and g1) or (p0 and g0 and g1) or (not cn and g0 and g1)
cnZ = not ((p2 and g2) or (p1 and g1 and g2) or (p0 and g0 and g1 and g2) or (not cn and g0 and g1 and g2))


--[[
 ALU Input Nodes      ALU Output Nodes
  1-4  : A0-A3         1-4 : F0-F3
  5-8  : B0-B3         5   : A = B
  9    : M             6   : Generate
  10-13: S3-S0         7   : Propagate
  14   : Carry in      8   : Carry out
--]]

-- NEW ALU...
_GATE = {
  ["4bitALU"] = function(pos,levels)
    local a0,a1,a2,a3 = levels[1],levels[2],levels[3],levels[4]
    local b0,b1,b2,b3 = levels[5],levels[6],levels[7],levels[8]
    local mp = not levels[9]
    local s0,s1,s2,s3 = levels[10],levels[11],levels[12],levels[13]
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
    local cn4 = not(gp and not(cp and bp0 and bp1 and bp2 and bp3))
    
    return {fp0,fp1,fp2,fp3,aeqb,pp,gp,cn4},S.."."..(levels[9] and 0 or (cp and 1 or 2)
  end
}

--[[ Based from this...


  assign Y = ~(Pb[3]|(Pb[2]&Gb[3])|(Pb[1]&Gb[2]&Gb[3])|(Pb[0]&Gb[1]&Gb[2]&Gb[3]));
  assign CN4b = ~(Y&~(&Gb&CNb));


UINT8 cp =  c->inputs[TTL74181_INPUT_C]; 
UINT8 mp = !c->inputs[TTL74181_INPUT_M]; 

UINT8 ap0 = !(a0 | (b0 & s0) | (s1 & !b0));
UINT8 bp0 = !(((!b0) & s2 & a0) | (a0 & b0 & s3));
UINT8 ap1 = !(a1 | (b1 & s0) | (s1 & !b1));
UINT8 bp1 = !(((!b1) & s2 & a1) | (a1 & b1 & s3));
UINT8 ap2 = !(a2 | (b2 & s0) | (s1 & !b2));
UINT8 bp2 = !(((!b2) & s2 & a2) | (a2 & b2 & s3));
UINT8 ap3 = !(a3 | (b3 & s0) | (s1 & !b3));
UINT8 bp3 = !(((!b3) & s2 & a3) | (a3 & b3 & s3));

UINT8 fp0 = !(cp & mp) ^ ((!ap0) & bp0);
UINT8 fp1 = (!((mp & ap0) | (mp & bp0 & cp))) ^ ((!ap1) & bp1);
UINT8 fp2 = (!((mp & ap1) | (mp & ap0 & bp1) | (mp & cp & bp0 & bp1))) ^ ((!ap2) & bp2);
UINT8 fp3 = (!((mp & ap2) | (mp & ap1 & bp2) | (mp & ap0 & bp1 & bp2) | (mp & cp & bp0 & bp1 & bp2))) ^ ((!ap3) & bp3);

UINT8 aeqb = fp0 & fp1 & fp2 & fp3;
UINT8 pp = !(bp0 & bp1 & bp2 & bp3);
UINT8 gp = !((ap0 & bp1 & bp2 & bp3) | (ap1 & bp2 & bp3) | (ap2 & bp3) | ap3);
UINT8 cn4 = (!(cp & bp0 & bp1 & bp2 & bp3)) | gp;

c->outputs[TTL74181_OUTPUT_F0]   = fp0;
c->outputs[TTL74181_OUTPUT_F1]   = fp1;
c->outputs[TTL74181_OUTPUT_F2]   = fp2;
c->outputs[TTL74181_OUTPUT_F3]   = fp3;
c->outputs[TTL74181_OUTPUT_AEQB] = aeqb;
c->outputs[TTL74181_OUTPUT_P]    = pp;
c->outputs[TTL74181_OUTPUT_G]    = gp;
c->outputs[TTL74181_OUTPUT_CN4]  = cn4;

--]]








-- OLD ALU...
ALU = {
  numberToBits = function(number,twos)
    -- least significant bit first
    local width = width or 4
    local negative, number = number < 0, math.abs(number)

    local bits = {}
    local number,rem = number
    for i=1,width do
      number,rem = math.modf(number/2)
      bits[i] = rem>=0.5
    end

    -- zero preset
    bits[width+1] = false

    -- negative?
    bits[width+2] = negative
    if negative and twos then -- for two's complement
      for i=1,width do bits[i]=not bits[i] end
    end

    -- carry/borrow
    local _,c_out = math.modf(number/2)
    bits[width+3] = c_out >= 0.5

    return bits
  end,

  bitsToNumber = function(bits,width)
    local width = width or #bits
    local number, bit = 0, 1
    for i=1,#bits do
      if bits[i] then number = number + bit end
      bit=bit*2
    end
    return number
  end,

  NOT = function(bits)
    for i=1,#bits do
      bits[i] = not bits[i]
    end
    return bits
  end,

  AND = function(Abits,Bbits)
    local AND = {}
    for i=1,#Abits do
      AND[i] = Abits[i] and Bbits[i]
    end
    return AND
  end,

  NAND = function(Abits,Bbits)
    local NAND = {}
    for i=1,#Abits do
      NAND[i] = not (Abits[i] and Bbits[i])
    end
    return NAND
  end,

  OR = function(Abits,Bbits)
    local OR = {}
    for i=1,#Abits do
      OR[i] = Abits[i] or Bbits[i]
    end
    return OR
  end,

  NOR = function(Abits,Bbits)
    local NOR = {}
    for i=1,#Abits do
      NOR[i] = not (Abits[i] or Bbits[i])
    end
    return NOR
  end,

  XOR = function(Abits,Bbits)
    local XOR = {}
    for i=1,#Abits do
      XOR[i] = Abits[i] ~= Bbits[i]
    end
    return XOR
  end,

  XNOR = function(Abits,Bbits)
    local XNOR = {}
    for i=1,#Abits do
      XNOR[i] = Abits[i] == Bbits[i]
    end
    return XNOR
  end,

  select = {
    -- [0-15] S [0-2] C-in/M
    [0] = {
      [0] = function(A,B,Abits,Bbits) -- F = A
              return Abits
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A'
              return ALU.NOT(Abits)
            end
    },
    [1] = {
      [0] = function(A,B,Abits,Bbits) -- F = A or B
              return ALU.OR(Abits,Bbits)
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A nor B
              return ALU.NOR(Abits,Bbits)
            end
    },
    [2] = {
      [0] = function(A,B,Abits,Bbits) -- F = A or B'
              return ALU.OR(Abits,ALU.NOT(Bbits))
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A • B'
              return ALU.AND(Abits,ALU.NOT(Bbits))
            end
      },
    [3] = {
      [0] = function(A,B,Abits,Bbits) -- F = Minus 1
              return {true,true,true,false,false,true,false}
            end,
      [1] = function(A,B,Abits,Bbits) -- F = 0
              return {false,false,false,false,true,false,false}
            end
      },
    [4] = {
      [0] = function(A,B,Abits,Bbits) -- F = A plus (A • B')
              return A+ALU.bitsToNumber(ALU.AND(Abits,ALU.NOT(Bbits)))
           end,
      [1] = function(A,B,Abits,Bbits) -- F = not (A • B)
              return ALU.NOT(ALU.AND(Abits,Bbits))
           end
      },
    [5] = {
      [0] = function(A,B,Abits,Bbits) -- F = (A or B) plus (A or B')
              return ALU.bitsToNumber(ALU.OR(Abits,Bbits))+(ALU.bitsToNumber(ALU.OR(Abits,ALU.NOT(Bbits))))
            end,
      [1] = function(A,B,Abits,Bbits) -- F = B'
              return ALU.NOT(Bbits)
            end
      },
    [6] = {
      [0] = function(A,B,Abits,Bbits) -- F = A minus B minus 1
              return A-B-1
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A xor B
              return ALU.XOR(Abits,Bbits)
            end
      },
    [7] = {
      [0] = function(A,B,Abits,Bbits) -- F = (A • B') minus 1
              return ALU.bitsToNumber(ALU.AND(Abits,ALU.NOT(Bbits)))-1
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A • B'
              return ALU.AND(Abits,ALU.NOT(Bbits))
            end
      },
    [8] = {
      [0] = function(A,B,Abits,Bbits) -- F = A or (A or B)
              return ALU.OR(Abits,ALU.OR(Abits,Bbits))
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A' or B
              return ALU.OR(ALU.NOT(Abits),Bbits)
            end
      },
    [9] = {
      [0] = function(A,B,Abits,Bbits) -- F = A + B
              return A+B
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A xnor B
              return ALU.XNOR(Abits,Bbits)
            end
      },
    [10] = {
      [0] = function(A,B,Abits,Bbits) -- F = (A or B') plus (A • B)
              return ALU.bitsToNumber(ALU.OR(Abits,ALU.NOT(Bbits)))+ALU.bitsToNumber(ALU.AND(Abits,Bbits))
            end,
      [1] = function(A,B,Abits,Bbits) -- F = B
              return Bbits
            end
      },
    [11] = {
      [0] = function(A,B,Abits,Bbits) -- F = A • B minus 1
              return ALU.bitsToNumber(ALU.AND(Abits,Bbits))-1
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A • B
              return ALU.AND(Abits,Bbits)
            end,
      },
    [12] = {
      [0] = function(A,B,Abits,Bbits) -- F = A + A
              return ALU.numberToBits(A+A)
            end,
      [1] = function(A,B,Abits,Bbits) -- F = 1
              return {true,false,false,false,true,false,false}
            end
      },
    [13] = {
      [0] = function(A,B,Abits,Bbits) -- F = (A or B') plus A
              return ALU.bitsToNumber(ALU.OR(Abits,ALU.NOT(Bbits)))+A
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A or B'
              return ALU.OR(Abits,ALU.NOT(Bbits))
            end
      },
    [14] = {
      [0] = function(A,B,Abits,Bbits) -- F = (A or B) plus A
              return ALU.bitsToNumber(ALU.OR(Abits,Bbits))+A
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A • B
              return ALU.OR(Abits,Bbits)
            end
      },
    [15] = {
      [0] = function(A,B,Abits,Bbits) -- F = A minus 1
              return A-1
            end,
      [1] = function(A,B,Abits,Bbits) -- F = A
              return ALU.AND(Abits,Bbits)
            end
      }
  }
}

_GATE = {
  ["4bitALU"] = function(pos,levels)
    local Abits = {levels[1],levels[2],levels[3],levels[4]}
    local A = (levels[1] and 1 or 0)+(levels[2] and 2 or 0)+(levels[3] and 4 or 0)+(levels[4] and 8 or 0)
    local Bbits = {levels[5],levels[6],levels[7],levels[8]}
    local B = (levels[5] and 1 or 0)+(levels[6] and 2 or 0)+(levels[7] and 4 or 0)+(levels[8] and 8 or 0)
    local M = levels[9]
    local S = (levels[13] and 1 or 0)+(levels[12] and 2 or 0)+(levels[11] and 4 or 0)+(levels[10] and 8 or 0)
    local Cin = levels[14] and 1 or 0
    local result = ALU.select[S][M and 1 or Cin](A,B,Abits,Bbits)
    if type(result) ~= "table" then
      if Cin == 1 and S == 3 then
        result = {false,false,false,false,true,false,false}
      else
        result = ALU.numberToBits(result+Cin)
      end
    end
  
    if #result == 4 then result[5],result[6],result[7] = false,false,false end
    if not(result[1] or result[2] or result[3] or result[4] or result[6] or result[7]) then result[5] = true end
    return result,S.."."..(M and 0 or Cin+1)
  end
}