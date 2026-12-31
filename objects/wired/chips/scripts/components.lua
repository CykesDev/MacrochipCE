component = {
    ["maininput"] = {
        data = {
                 inputLevel = {}, outputLevel = {false},
                 color = {}
               },
        inputPosition = {}, outputPosition = {{4,0}},
        inputName = {}, outputName = {"Q"},
        area = {-5,-2,9,4}, anchor = {-25,-10},
        -- the I/O nodes and the controls: drawn from sheets of square frames,
        -- each turn's art in its frame's top-left corner (frame = frame size)
        iec = true, printed = true, frame = 50, ori = {{0,-1},{-1,0},{0,0}}
      },
    ["mainoutput"] = {
        data = {
                 inputLevel = {false}, outputLevel = {},
                 color = {}
               },
        inputPosition = {{-4,0}}, outputPosition = {},
        inputName = {"A"}, outputName = {},
        area = {-4,-2,9,4}, anchor = {-20,-10},
        iec = true, printed = true, frame = 50, ori = {{0,1},{1,0},{0,0}}
      },
    ["remoteinput"] = {
        data = {
                 inputLevel = {}, outputLevel = {false}
               },
        inputPosition = {}, outputPosition = {{4,0}},
        inputName = {}, outputName = {"Q"},
        -- node texts are drawn over the board, so no rows are kept for them
        area = {-5,-2,9,4}, anchor = {-25,-10},
        iec = true, printed = true, frame = 50, modeFrames = true, ori = {{0,-1},{-1,0},{0,0}}
      },
    ["remoteoutput"] = {
        data = {
                 inputLevel = {false}, outputLevel = {}
               },
        inputPosition = {{-4,0}}, outputPosition = {},
        inputName = {"A"}, outputName = {},
        area = {-4,-2,9,4}, anchor = {-20,-10},
        iec = true, printed = true, frame = 50, modeFrames = true, ori = {{0,1},{1,0},{0,0}}
      },
    ["multiremoteinput"] = {
        data = {
                 inputLevel = {}, outputLevel = {false},
                 cat = "(All)"
               },
        inputPosition = {}, outputPosition = {{4,0}},
        inputName = {}, outputName = {"Q"},
        -- node texts are drawn over the board, so no rows are kept for them
        area = {-5,-2,9,4}, anchor = {-25,-10},
        iec = true, printed = true, frame = 50, modeFrames = true, ori = {{0,-1},{-1,0},{0,0}}
      },
    ["multiremoteoutput"] = {
        data = {
                 inputLevel = {false}, outputLevel = {},
                 cat = "(All)"
               },
        inputPosition = {{-4,0}}, outputPosition = {},
        inputName = {"A"}, outputName = {},
        area = {-4,-2,9,4}, anchor = {-20,-10},
        iec = true, printed = true, frame = 50, modeFrames = true, ori = {{0,1},{1,0},{0,0}}
      },
    ["not"] = {
        data = {
                 inputLevel = {false}, outputLevel = {true}
               },
        inputPosition = {{-3,0}}, outputPosition = {{3,0}},
        inputName = {"A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["buffer"] = {
        data = {
                 inputLevel = {false}, outputLevel = {false}
               },
        inputPosition = {{-3,0}}, outputPosition = {{3,0}},
        inputName = {"A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["and"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["nand"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["or"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["nor"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["xor"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["xnor"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-1},{-3,1}}, outputPosition = {{3,0}},
        inputName = {"B","A"}, outputName = {"Q"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["and3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["nand3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["or3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
    },
    ["nor3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
    },
    ["xor3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {true}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["xnor3"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-2},{-3,0},{-3,2}}, outputPosition = {{3,0}},
        inputName = {"C","B","A"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, ori = 0
      },
    ["3statebufferhigh"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,0},{0,-3}}, outputPosition = {{3,0}},
        inputName = {"A","Ctrl"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, ori = 0,
        iec = true, printed = true, mirror = true
      },
    ["3statebufferhighinverting"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,0},{0,-3}}, outputPosition = {{3,0}},
        inputName = {"A","Ctrl"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, ori = 0,
        iec = true, printed = true, mirror = true
      },
    ["3statebufferlow"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,0},{0,-3}}, outputPosition = {{3,0}},
        inputName = {"A","Ctrl"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, ori = 0,
        iec = true, printed = true, mirror = true
      },
    ["3statebufferlowinverting"] = {
        data = {
                 inputLevel = {false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,0},{0,-3}}, outputPosition = {{3,0}},
        inputName = {"A","Ctrl"}, outputName = {"Q"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, ori = 0,
        iec = true, printed = true, mirror = true
      },
    ["randomizer"] = {
        data = {
                 inputLevel = {false}, outputLevel = {false,false,false,false,false,false},
                 clk = false, roll = 0
               },
        inputPosition = {{-4,-3}}, outputPosition = {{3,-3},{3,-2},{3,-1},{3,0},{3,1},{3,2}},
        -- CLK: each rising edge rolls, like a clocked LFSR or PRNG
        inputName = {"CLK"}, outputName = {"1","2","3","4","5","6"},
        area = {-4,-4,7,7}, anchor = {-20,-20}, ori = {{0,-1},{-1,-1},{-1,0}},
        -- one sheet column per roll (0 is the "?"), one row per turn and flip
        iec = true, printed = true, mirror = true,
        special = true
      },
    ["switch"] = {
        data = {
                 inputLevel = {false}, outputLevel = {false},
                 on = false
               },
        inputPosition = {{-3,0}}, outputPosition = {{2,0}},
        inputName = {"E"}, outputName = {"Q"},
        area = {-3,-3,5,6}, anchor = {-15,-15},
        -- columns 1-4 of the sheet off, 5-8 on
        iec = true, printed = true, frame = 35, modeFrames = true, ori = {{0,-1},{-1,0},{0,0}}
      },
    ["button"] = {
        file = "button",   -- image file (columns 1-4 released, 5-8 pressed)
        data = {
                 inputLevel = {false}, outputLevel = {false},
                 on = false, clk = 0, interval = 1
               },
        inputPosition = {{-4,0}}, outputPosition = {{3,0}},
        inputName = {"E"}, outputName = {"Q"},
        area = {-4,-3,7,6}, anchor = {-20,-15},
        iec = true, printed = true, frame = 40, modeFrames = true, ori = {{0,-1},{-1,0},{0,0}}
      },
    -- Pulse Button: a press outputs for exactly one evaluation
    ["buttonedge"] = {
        file = "buttonpulse",   -- image file; saved circuits keep the code name
        data = {
                 inputLevel = {false}, outputLevel = {false},
                 on = false, held = false
               },
        inputPosition = {{-4,0}}, outputPosition = {{3,0}},
        inputName = {"E"}, outputName = {"Q"},
        area = {-4,-3,7,6}, anchor = {-20,-15},
        iec = true, printed = true, frame = 40, modeFrames = true, ori = {{0,-1},{-1,0},{0,0}},
        special = true
      },
    ["hexdisplay"] = {
        data = {
                 inputLevel = {false,false,false,false,false}, outputLevel = {},
                 color = 0
               },
        inputPosition = {{1,-4},{0,-4},{-1,-4},{-2,-4},{2,-4}}, outputPosition = {},
        inputName = {"1","2","4","8","E"}, outputName = {},
        area = {-2,-4,4,8}, anchor = {-10,-20},
        -- square frames (the digits turn with it; see hexdigitsturned.png)
        iec = true, printed = true, frame = 45, ori = 0, mirror = true,
        special = true
      },
    ["indicator"] = {
        data = {
                 inputLevel = {false}, outputLevel = {},
                 color = {}
               },
        inputPosition = {{-2,0}}, outputPosition = {},
        inputName = {"A"}, outputName = {},
        area = {-2,-1,3,2}, anchor = {-10,-5}, ori = {{0,-1},{-1,0},{0,0}},
        iec = true, printed = true
      },
    ["timer"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {true},
                 clk = false, timer = 1, interval = 0
               },
        inputPosition = {{-3,0},{-3,2},{0,3}}, outputPosition = {{3,0}},
        -- E on, or E' off, runs it; off (or neither wired) resets it with Q
        -- low, like the Earle Latch's enable pair. P pauses.
        inputName = {"E","E'","P"}, outputName = {"Q"},
        timed = true, -- has an interval; never faster than the update delta (see validInterval in circuitinfo.lua)
        area = {-3,-3,6,6}, anchor = {-15,-15},
        -- one sheet column per step of the dial, one row per turn and flip
        iec = true, printed = true, mirror = true, ori = 0,
        special = true
      },
    ["countdowntimer"] = {
        data = {
                 inputLevel = {false}, outputLevel = {true},
                 timer = 0, interval = 0
               },
        inputPosition = {{-3,0}}, outputPosition = {{3,0}},
        inputName = {"A"}, outputName = {"Q"},
        timed = true, -- has an interval; never faster than the update delta (see validInterval in circuitinfo.lua)
        area = {-3,-2,6,4}, anchor = {-15,-15}, ori = 0, iec = true, printed = true,
        special = true
      },
    ["delay"] = {
        data = {
                 inputLevel = {false}, outputLevel = {false},
                 interval = 0, index = 1
               },
        inputPosition = {{-3,0}}, outputPosition = {{3,0}},
        inputName = {"A"}, outputName = {"Q"},
        timed = true, -- has an interval; never faster than the update delta (see validInterval in circuitinfo.lua)
        area = {-3,-2,6,4}, anchor = {-15,-15}, ori = 0, iec = true, printed = true,
        special = true
      },
    ["mux"] = {
        file = "2to1mux",   -- image file; saved circuits keep the code name
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-1},{-3,1},{0,-3},{0,3}}, outputPosition = {{3,0}},
        inputName = {"B","A","S","E"}, outputName = {"Z"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, iec = true, printed = true, mirror = true, ori = 0
      },
    ["mux4to1"] = {
        file = "4to1mux",   -- image file; saved circuits keep the code name
        data = {
                 inputLevel = {false,false,false,false,false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-3},{-3,-1},{-3,1},{-3,3},{-1,-5},{1,-5},{0,5}}, outputPosition = {{3,0}},
        inputName = {"D","C","B","A","S2","S1","E"}, outputName = {"Z"},
        area = {-3,-5,6,10}, anchor = {-25,-25}, iec = true, printed = true, mirror = true, ori = 0
      },
    ["demux"] = {
        file = "1to2demux",   -- image file; saved circuits keep the code name
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,false}
               },
        inputPosition = {{-3,0},{0,-3},{0,3}}, outputPosition = {{3,-1},{3,1}},
        inputName = {"I","S","E"}, outputName = {"O2","O1"},
        area = {-3,-3,6,6}, anchor = {-15,-15}, iec = true, printed = true, mirror = true, ori = 0
      },
    ["demux1to4"] = {
        file = "1to4demux",   -- image file; saved circuits keep the code name
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,0},{-1,-5},{1,-5},{0,5}}, outputPosition = {{3,-3},{3,-1},{3,1},{3,3}},
        inputName = {"I","S2","S1","E"}, outputName = {"O4","O3","O2","O1"},
        area = {-3,-5,6,10}, anchor = {-25,-25}, iec = true, printed = true, mirror = true, ori = 0
      },
    -- 8-way pair: data and outputs run bottom to top like the 4-way ones (D8/O8
    -- at the bottom, D1/O1 at the top); S3 S2 S1 left to right; E on top.
    ["mux8to1"] = {
        file = "8to1mux",
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false}, outputLevel = {false}
               },
        inputPosition = {{-3,-7},{-3,-5},{-3,-3},{-3,-1},{-3,1},{-3,3},{-3,5},{-3,7},{-1,-9},{0,-9},{1,-9},{0,9}},
        outputPosition = {{3,0}},
        inputName = {"D8","D7","D6","D5","D4","D3","D2","D1","S3","S2","S1","E"}, outputName = {"Z"},
        area = {-3,-9,6,18}, anchor = {-45,-45}, iec = true, printed = true, mirror = true, ori = 0
      },
    ["demux1to8"] = {
        file = "1to8demux",
        data = {
                 inputLevel = {false,false,false,false,false}, outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,0},{-1,-9},{0,-9},{1,-9},{0,9}},
        outputPosition = {{3,-7},{3,-5},{3,-3},{3,-1},{3,1},{3,3},{3,5},{3,7}},
        inputName = {"I","S3","S2","S1","E"}, outputName = {"O8","O7","O6","O5","O4","O3","O2","O1"},
        area = {-3,-9,6,18}, anchor = {-45,-45}, iec = true, printed = true, mirror = true, ori = 0
      },
    ["dataflipflop"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,true},
                 clk = false, rev = 1
               },
        inputPosition = {{-4,2},{-4,-1},{0,3},{0,-2}}, outputPosition = {{4,2},{4,-1}},
        inputName = {"D","CLK","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-2,8,5}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,1},{1,0}}
      },
    ["toggleflipflop"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,true},
                 clk = false
               },
        inputPosition = {{-4,1},{-4,-1},{0,2},{0,-2}}, outputPosition = {{4,1},{4,-1}},
        inputName = {"T","CLK","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-2,8,4}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["jkflipflop"] = {
        data = {
                 inputLevel = {false,false,false,false,false}, outputLevel = {false,true},
                 clk = false, rev = 2
               },
        inputPosition = {{-4,2},{-4,-2},{-4,0},{0,3},{0,-3}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"J","K","CLK","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["srlatch"] = {
        file = "basicsrlatch",
        data = {
                 inputLevel = {false,false}, outputLevel = {false,true}, rev = 1
               },
        inputPosition = {{-4,1},{-4,-1}}, outputPosition = {{4,1},{4,-1}},
        inputName = {"S","R"}, outputName = {"Q","Q'"},
        area = {-4,-2,8,4}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    -- Latches (level-sensitive) and the newer flip-flops (edge-triggered)
    ["gatedsrlatch"] = {
        file = "srlatch",   -- image file (the Basic SR Latch's is basicsrlatch)
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,true}
               },
        inputPosition = {{-4,2},{-4,-2},{-4,0}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"S","R","E"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["datalatch"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,true}
               },
        inputPosition = {{-4,2},{-4,-1},{0,3},{0,-2}}, outputPosition = {{4,2},{4,-1}},
        inputName = {"D","E","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-2,8,5}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,1},{1,0}}
      },
    ["jklatch"] = {
        data = {
                 inputLevel = {false,false,false,false,false}, outputLevel = {false,true}
               },
        inputPosition = {{-4,2},{-4,-2},{-4,0},{0,3},{0,-3}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"J","K","E","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["togglelatch"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,true}
               },
        inputPosition = {{-4,1},{-4,-1},{0,2},{0,-2}}, outputPosition = {{4,1},{4,-1}},
        inputName = {"T","E","S","R"}, outputName = {"Q","Q'"},
        area = {-4,-2,8,4}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["earlelatch"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,true}
               },
        inputPosition = {{-4,2},{-4,0},{-4,-2}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"D","E","E'"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["srflipflop"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,true},
                 clk = false
               },
        inputPosition = {{-4,2},{-4,0},{-4,-2}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"S","CLK","R"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["earleflipflop"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,true},
                 clk = false, clk2 = true
               },
        inputPosition = {{-4,2},{-4,0},{-4,-2}}, outputPosition = {{4,2},{4,-2}},
        inputName = {"D","CLK","CLK'"}, outputName = {"Q","Q'"},
        area = {-4,-3,8,6}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["fulladder"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,false}
               },
        inputPosition = {{-3,2},{-3,0},{-3,-2},{0,-3}}, outputPosition = {{3,-2},{3,2}},
        inputName = {"A","B","C-in","E"}, outputName = {"S","C-out"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["fullsubtractor"] = {
        data = {
                 inputLevel = {false,false,false,false}, outputLevel = {false,false}
               },
        inputPosition = {{-3,2},{-3,0},{-3,-2},{0,-3}}, outputPosition = {{3,-2},{3,2}},
        inputName = {"X","Y","B-in","E"}, outputName = {"D","B-out"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["halfadder"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,false}
               } ,
        inputPosition = {{-3,1},{-3,-1},{0,-2}}, outputPosition = {{3,1},{3,-1}},
        inputName = {"A","B","E"}, outputName = {"S","C"},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["halfsubtractor"] = {
        data = {
                 inputLevel = {false,false,false}, outputLevel = {false,false}
               } ,
        inputPosition = {{-3,1},{-3,-1},{0,-2}}, outputPosition = {{3,1},{3,-1}},
        inputName = {"X","Y","E"}, outputName = {"D","B "},
        area = {-3,-2,6,4}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["4bitshiftreg"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,-4},{-3,-2},{-3,-1},{-3,0},{-3,1},{-3,2},{-3,3},{-1,-5},{1,-5},{0,4},{2,4}},
        outputPosition = {{3,-1},{3,0},{3,1},{3,2}},
        inputName = {"CLK","SLI","P1","P2","P3","P4","SRI","S1","S2","CLR","E"},
        outputName = {"Q1","Q2","Q3","Q4"},
        area = {-3,-5,6,9}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["8bitshiftreg"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,-6},{-3,-4},{-3,-3},{-3,-2},{-3,-1},{-3,0},{-3,1},{-3,2},{-3,3},{-3,4},{-3,5},{-1,-7},{1,-7},{0,6},{2,6}},
        outputPosition = {{3,-3},{3,-2},{3,-1},{3,0},{3,1},{3,2},{3,3},{3,4}},
        inputName = {"CLK","SLI","P1","P2","P3","P4","P5","P6","P7","P8","SRI","S1","S2","CLR","E"},
        outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8"},
        area = {-3,-7,6,13}, anchor = {-30,-35},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["4to2encoder"] = {
        data = {
                 inputLevel = {false,false,false,false,false}, outputLevel = {false,false,false}, rev = 3
               },
        inputPosition = {{-3,-3},{-3,-1},{-3,1},{-3,3},{0,4}},
        outputPosition = {{3,-1},{3,1},{3,-3}},
        inputName = {"D1","D2","D3","D4","E"}, outputName = {"Q1","Q2","V"},
        area = {-3,-4,6,8}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["8to3encoder"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}, rev = 3
               },
        inputPosition = {{-3,-3},{-3,-2},{-3,-1},{-3,0},{-3,1},{-3,2},{-3,3},{-3,4},{0,5}},
        outputPosition = {{3,-1},{3,1},{3,3},{3,-3}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","E"},
        outputName = {"Q1","Q2","Q3","V"},
        area = {-3,-4,6,9}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,1},{1,0}}
      },
    ["16to4encoder"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false}, rev = 3
               },
        inputPosition = {{-3,-8},{-3,-7},{-3,-6},{-3,-5},{-3,-4},{-3,-3},{-3,-2},{-3,-1},{-3,0},{-3,1},{-3,2},{-3,3},{-3,4},{-3,5},{-3,6},{-3,7},{0,8}},
        outputPosition = {{3,-3},{3,-1},{3,1},{3,3},{3,-5}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","D9","D10","D11","D12","D13","D14","D15","D16","E"},
        outputName = {"Q1","Q2","Q3","Q4","V"},
        area = {-3,-9,6,17}, anchor = {-40,-45},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["2to4decoder"] = {
        data = {
                 inputLevel = {false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,-1},{-3,1},{-3,-3}}, outputPosition = {{3,-3},{3,-1},{3,1},{3,3}},
        inputName = {"A","B","E"},
        outputName = {"D1","D2","D3","D4"},
        area = {-3,-4,6,8}, anchor = {-20,-20},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["3to8decoder"] = {
        data = {
                 inputLevel = {false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,-1},{-3,1},{-3,3},{-3,-3}},
        outputPosition = {{3,-3},{3,-2},{3,-1},{3,0},{3,1},{3,2},{3,3},{3,4}},
        inputName = {"A","B","C","E"},
        outputName = {"D1","D2","D3","D4","D5","D6","D7","D8"},
        area = {-3,-4,6,9}, anchor = {-25,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,1},{1,0}}
      },
    ["4to16decoder"] = {
        data = {
                 inputLevel = {false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,-3},{-3,-1},{-3,1},{-3,3},{-3,-8}},
        outputPosition = {{3,-8},{3,-7},{3,-6},{3,-5},{3,-4},{3,-3},{3,-2},{3,-1},{3,0},{3,1},{3,2},{3,3},{3,4},{3,5},{3,6},{3,7}},
        inputName = {"A","B","C","D","E"},
        outputName = {"D1","D2","D3","D4","D5","D6","D7","D8","D9","D10","D11","D12","D13","D14","D15","D16"},
        area = {-3,-9,6,17}, anchor = {-40,-45},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["edgedetector"] = {
        data = {
                 inputLevel = {false}, outputLevel = {false,false},
                 clk = false, pulse = 0.1
               },
        inputPosition = {{-2,0}}, outputPosition = {{2,-1},{2,1}},
        inputName = {"A"}, outputName = {"F","R"},
        area = {-2,-2,4,4}, anchor = {-10,-10},
        iec = true, printed = true, ori = 0,
        special = true
      },
    ["edgeswitch"] = {
        -- Toggles Q on one chosen edge of C: rising, or falling when the
        -- part's "falling" flag is set (chosen while placing). clk = last C
        -- level (nil: none seen yet, so no edge on the first look).
        data = {
                 inputLevel = {false}, outputLevel = {false,true},
                 falling = false
               },
        inputPosition = {{-2,0}}, outputPosition = {{2,1},{2,-1}},
        inputName = {"A"}, outputName = {"Q","Q'"},
        area = {-2,-2,4,4}, anchor = {-10,-10},
        -- modeFrames: columns 5-8 of the sheet are the Falling mode, not a
        -- mirror; a mirrored part flips its pins and reuses the same art
        iec = true, printed = true, mirror = true, modeFrames = true, ori = 0
      },
    ["16x4memory"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}
                 -- memory = {{false,false,false,false} x 16}}
               },
        inputPosition = {{-5,-3},{-5,-1},{-5,1},{-5,3},{-3,-5},{-1,-5},{0,-5},{1,-5},{2,-5},{4,-5},{-1,4},{2,4}},
        outputPosition = {{6,-3},{6,-1},{6,1},{6,3}},
        inputName = {"D1","D2","D3","D4","CS","A4","A3","A2","A1","RW","E","CLR"}, outputName = {"D1","D2","D3","D4"},
        area = {-5,-5,11,9}, anchor = {-25,-30},
        iec = true, printed = true, mirror = true, ori = {{0,1},{1,-1},{-1,0}},
        special = true
      },
    ["4bitsynccounter"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false},
                 value = 0, clk = false,
                 min = 0, max = 15
               },
        inputPosition = {{3,3},{3,1},{-2,-5},{-1,-5},{0,-5},{1,-5},{2,-5},{3,-3},{3,-2},{-3,-3},{-3,-1}},
        outputPosition = {{2,5},{1,5},{0,5},{-1,5},{-3,3},{-3,1}},
        inputName = {"CLK","U/D","Set","S4","S3","S2","S1","Min","Max","E","CLR"}, outputName = {"Q1","Q2","Q3","Q4","C-out","B-out"},
        area = {-3,-5,6,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0,
        special = true, info = { min = 0, max = 15 }
      },
    ["8bitsynccounter"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false},
                 value = 0, clk = false,
                 min = 0, max = 255
               },
        inputPosition = {{5,3},{5,1},{-4,-5},{-3,-5},{-2,-5},{-1,-5},{0,-5},{1,-5},{2,-5},{3,-5},{4,-5},{5,-3},{5,-2},{-5,-3},{-5,-1}},
        outputPosition = {{4,5},{3,5},{2,5},{1,5},{0,5},{-1,5},{-2,5},{-3,5},{-5,3},{-5,1}},
        inputName = {"CLK","U/D","Set","S8","S7","S6","S5","S4","S3","S2","S1","Min","Max","E","CLR"},
        outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8","C-out","B-out"},
        area = {-5,-5,10,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0,
        special = true, info = { min = 0, max = 255 }
      },
    ["4bitALU"] = {
        --[[
         ALU Input Nodes      ALU Output Nodes
          1-4  : A0-A3         1-4: F0-F3
          5-8  : B0-B3         5  : A = B
          9    : M             6  : Generate
          10-13: S3-S0         7  : Propagate
          14   : Cn            8  : Cn+4
        --]]
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false},
                 func = "0.0"
               },
        inputPosition = {{-6,3},{-6,4},{-6,5},{-6,6},{-6,-5},{-6,-4},{-6,-3},{-6,-2},{-2,-6},{0,-6},{1,-6},{2,-6},{3,-6},{5,-6}},
        outputPosition = {{7,-1},{7,0},{7,1},{7,2},{0,7},{2,7},{3,7},{5,7}},
        inputName = {"A0","A1","A2","A3","B0","B1","B2","B3","M","S3","S2","S1","S0","Cn"},
        outputName = {"F0","F1","F2","F3","A=B","G","P","Cn+4"},
        area = {-6,-6,13,13}, anchor = {-30,-30}, file = "4bitalu",
        ori = {{0,1},{1,1},{1,0}}, iec = true, printed = true, mirror = true,
        special = true
      },
    ["4bitCLA"] = {
        --[[
         Input Nodes    Output Nodes
          1  : Cn       1: PG
          2-5: P0-P3    2: GG
          6-9: G0-G3    3: Cn+X
          10 : E
                        4: Cn+Y
                        5: Cn+Z
        --]]
        data = {
                 inputLevel = {false, false,false,false,false, false,false,false,false,false},
                 outputLevel = {false,false,false,false,false}
               },
        inputPosition = {{0,-6}, {-3,-5},{-3,-2},{-3,1},{-3,4}, {-3,-4},{-3,-1},{-3,2},{-3,5},{-2,-6}},
        outputPosition = {{-1,6},{1,6},{-3,-3},{-3,0},{-3,3}},
        inputName = {"Cn","P0","P1","P2","P3","G0","G1","G2","G3","E"},
        outputName = {"PG","GG","Cn+X","Cn+Y","Cn+Z"},
        area = {-3,-6,6,12}, anchor = {-30,-30},
        iec = true, printed = true, mirror = true, ori = 0, file = "4bitcla",
        special = true
      },
    ["4bitComparator"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false}
               },
        inputPosition = {{-3,1},{-3,2},{-3,3},{-3,4},{-3,-4},{-3,-3},{-3,-2},{-3,-1},{-1,-5},{0,-5},{1,-5},{0,5}},
        outputPosition = {{3,2},{3,0},{3,-2}},
        inputName = {"A0","A1","A2","A3","B0","B1","B2","B3","A>B","A=B","A<B","E"},
        outputName = {"A>B","A=B","A<B"},
        iec = true, printed = true, mirror = true, ori = 0, file = "4bitcomparator",
        area = {-3,-5,6,10}, anchor = {-25,-25}
      },
    ["bcddisplay"] = {
        data = {
                 inputLevel = {false,false,false,false,
                               false,false,false,false,
                               false,false,false,false,
                               false,false,false,false,
                               false,false,false,false,
                               false,false,false,false,
                               false},
                 outputLevel = {false,false,false,false,
                                false,false,false,false,
                                false,false,false,false,
                                false,false,false,false,
                                false,false,false,false,
                                false,false,false,false,
                                false,false,false,false},
                 decimal = "      0", color = 0
               },
        inputPosition = {{ 17,-4},{ 16,-4},{ 15,-4},{ 14,-4},
                         { 12,-4},{ 11,-4},{ 10,-4},{  9,-4},
                         {  7,-4},{  6,-4},{  5,-4},{  4,-4},
                         {  2,-4},{  1,-4},{  0,-4},{ -1,-4},
                         { -3,-4},{ -4,-4},{- 5,-4},{ -6,-4},
                         { -8,-4},{ -9,-4},{-10,-4},{-11,-4},
                         {-17,-4}},
                         
        outputPosition = {{ 17,5},{ 16,5},{ 15,5},{ 14,5},
                          { 12,5},{ 11,5},{ 10,5},{  9,5},
                          {  7,5},{  6,5},{  5,5},{  4,5},
                          {  2,5},{  1,5},{  0,5},{ -1,5},
                          { -3,5},{ -4,5},{ -5,5},{ -6,5},
                          { -8,5},{ -9,5},{-10,5},{-11,5},
                          {-13,5},{-14,5},{-15,5},{-16,5}},
        inputName = {"B1","B2","B3","B4",
                     "B5","B6","B7","B8",
                     "B9","B10","B11","B12",
                     "B13","B14","B15","B16",
                     "B17","B18","B19","B20",
                     "B21","B22","B23","B24",
                     "tc"},
        outputName = {"1D1","1D2","1D4","1D8",
                      "2D1","2D2","2D4","2D8",
                      "3D1","3D2","3D4","3D8",
                      "4D1","4D2","4D4","4D8",
                      "5D1","5D2","5D4","5D8",
                      "6D1","6D2","6D4","6D8",
                      "7D1","7D2","7D4","7D8"},
        special = true,
        area = {-17,-4,34,9}, anchor = {-85,-20},
        -- square frames, the art in each frame's top-left (the digits turn
        -- with it; a mirrored display keeps them reading the right way)
        iec = true, printed = true, frame = 175, mirror = true, ori = {{0,0},{0,1},{1,0}}
    },
    ["switchbank"] = {
        data = {
                 inputLevel = {},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {},
        outputPosition = {{-2,3},{0,3},{2,3},{4,3}},
        inputName = {},
        outputName = {"A","B","C","D"},
        area = {-4,-3,9,6}, anchor = {-20,-15},
        -- one sheet row per style, turn and flip (rows 5-8 of a style are
        -- the mirrored turns); one column per setting of the four switches
        iec = true, printed = true, frame = 50, mirror = true, ori = {{0,1},{1,0},{0,0}},
        special = true
    },
    -- Signal bus parts (data in top to bottom; M = mode, unwired counts as high)
    ["2to4splitter"] = {
        data = {
                 inputLevel = {false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,1},{-3,-1},{0,-3}},
        outputPosition = {{3,2},{3,1},{3,-1},{3,-2}},
        inputName = {"D1","D2","E"}, outputName = {"A1","A2","B1","B2"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["4to8splitter"] = {
        data = {
                 inputLevel = {false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,3},{-3,1},{-3,-1},{-3,-3},{0,-5}},
        outputPosition = {{3,4},{3,3},{3,2},{3,1},{3,-1},{3,-2},{3,-3},{3,-4}},
        inputName = {"D1","D2","D3","D4","E"}, outputName = {"A1","A2","A3","A4","B1","B2","B3","B4"},
        area = {-3,-5,6,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["6to12splitter"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,5},{-3,3},{-3,1},{-3,-1},{-3,-3},{-3,-5},{0,-8}},
        outputPosition = {{3,6},{3,5},{3,4},{3,3},{3,2},{3,1},{3,-1},{3,-2},{3,-3},{3,-4},{3,-5},{3,-6}},
        inputName = {"D1","D2","D3","D4","D5","D6","E"}, outputName = {"A1","A2","A3","A4","A5","A6","B1","B2","B3","B4","B5","B6"},
        area = {-3,-8,6,16}, anchor = {-40,-40},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["4to2combiner"] = {
        data = {
                 inputLevel = {false,false,false,false,false},
                 outputLevel = {false,false}
               },
        inputPosition = {{-3,2},{-3,1},{-3,-1},{-3,-2},{0,-3}},
        outputPosition = {{3,1},{3,-1}},
        inputName = {"A1","A2","B1","B2","E"}, outputName = {"Q1","Q2"},
        area = {-3,-3,6,6}, anchor = {-15,-15},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["8to4combiner"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,4},{-3,3},{-3,2},{-3,1},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{0,-5}},
        outputPosition = {{3,3},{3,1},{3,-1},{3,-3}},
        inputName = {"A1","A2","A3","A4","B1","B2","B3","B4","E"}, outputName = {"Q1","Q2","Q3","Q4"},
        area = {-3,-5,6,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["12to6combiner"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false}
               },
        inputPosition = {{-3,6},{-3,5},{-3,4},{-3,3},{-3,2},{-3,1},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{-3,-5},{-3,-6},{0,-8}},
        outputPosition = {{3,5},{3,3},{3,1},{3,-1},{3,-3},{3,-5}},
        inputName = {"A1","A2","A3","A4","A5","A6","B1","B2","B3","B4","B5","B6","E"}, outputName = {"Q1","Q2","Q3","Q4","Q5","Q6"},
        area = {-3,-8,6,16}, anchor = {-40,-40},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["4bitinterleaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,1},{-3,0},{-3,-1},{-3,-2},{0,2},{0,-3}},
        outputPosition = {{3,1},{3,0},{3,-1},{3,-2}},
        inputName = {"A1","A2","B1","B2","M","E"}, outputName = {"Q1","Q2","Q3","Q4"},
        area = {-3,-3,6,5}, anchor = {-15,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["8bitinterleaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{0,4},{0,-5}},
        outputPosition = {{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4}},
        inputName = {"A1","A2","A3","A4","B1","B2","B3","B4","M","E"}, outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8"},
        area = {-3,-5,6,9}, anchor = {-20,-25},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["12bitinterleaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,5},{-3,4},{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{-3,-5},{-3,-6},{0,6},{0,-7}},
        outputPosition = {{3,5},{3,4},{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4},{3,-5},{3,-6}},
        inputName = {"A1","A2","A3","A4","A5","A6","B1","B2","B3","B4","B5","B6","M","E"}, outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8","Q9","Q10","Q11","Q12"},
        area = {-3,-7,6,13}, anchor = {-30,-35},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["4bitreverser"] = {
        data = {
                 inputLevel = {false,false,false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,1},{-3,0},{-3,-1},{-3,-2},{0,-3}},
        outputPosition = {{3,1},{3,0},{3,-1},{3,-2}},
        inputName = {"D1","D2","D3","D4","E"}, outputName = {"Q1","Q2","Q3","Q4"},
        area = {-3,-3,6,5}, anchor = {-15,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["8bitreverser"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{0,-5}},
        outputPosition = {{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","E"}, outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8"},
        area = {-3,-5,6,9}, anchor = {-20,-25},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["12bitreverser"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,5},{-3,4},{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{-3,-5},{-3,-6},{0,-7}},
        outputPosition = {{3,5},{3,4},{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4},{3,-5},{3,-6}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","D9","D10","D11","D12","E"}, outputName = {"Q1","Q2","Q3","Q4","Q5","Q6","Q7","Q8","Q9","Q10","Q11","Q12"},
        area = {-3,-7,6,13}, anchor = {-30,-35},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["4bitunweaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false},
                 outputLevel = {false,false,false,false}
               },
        inputPosition = {{-3,1},{-3,0},{-3,-1},{-3,-2},{0,2},{0,-3}},
        outputPosition = {{3,1},{3,0},{3,-1},{3,-2}},
        inputName = {"D1","D2","D3","D4","M","E"}, outputName = {"A1","A2","B1","B2"},
        area = {-3,-3,6,5}, anchor = {-15,-20},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["8bitunweaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{0,4},{0,-5}},
        outputPosition = {{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","M","E"}, outputName = {"A1","A2","A3","A4","B1","B2","B3","B4"},
        area = {-3,-5,6,9}, anchor = {-20,-25},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["12bitunweaver"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false,false,false,false,false,false,false,false,false,false,false}
               },
        inputPosition = {{-3,5},{-3,4},{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4},{-3,-5},{-3,-6},{0,6},{0,-7}},
        outputPosition = {{3,5},{3,4},{3,3},{3,2},{3,1},{3,0},{3,-1},{3,-2},{3,-3},{3,-4},{3,-5},{3,-6}},
        inputName = {"D1","D2","D3","D4","D5","D6","D7","D8","D9","D10","D11","D12","M","E"}, outputName = {"A1","A2","A3","A4","A5","A6","B1","B2","B3","B4","B5","B6"},
        area = {-3,-7,6,13}, anchor = {-30,-35},
        iec = true, printed = true, mirror = true, ori = {{0,0},{0,-1},{-1,0}}
      },
    ["3bitparitygen"] = {
        data = {
                 inputLevel = {false,false,false,false},
                 outputLevel = {false,false}
               },
        inputPosition = {{-1,-6},{0,-6},{1,-6},{2,-6}},
        outputPosition = {{-1,5},{2,5}},
        inputName = {"A","B","C","E"}, outputName = {"EP","OP"},
        area = {-2,-6,5,11}, anchor = {-25,-30},
        iec = true, printed = true, mirror = true, ori = {{0,1},{1,-1},{-1,0}}
      },
    ["7bitparitygen"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false},
                 outputLevel = {false,false}
               },
        inputPosition = {{-3,4},{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-4}},
        outputPosition = {{3,2},{3,-2}},
        inputName = {"A","B","C","D","E","F","G","E"}, outputName = {"EP","OP"},
        area = {-3,-5,6,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0
      },
    ["4bitparitycheck"] = {
        data = {
                 inputLevel = {false,false,false,false,false},
                 outputLevel = {false,false}
               },
        inputPosition = {{-1,-6},{0,-6},{1,-6},{2,-6},{-2,-5}},
        outputPosition = {{-1,5},{2,5}},
        inputName = {"A","B","C","P","E"}, outputName = {"EPE","OPE"},
        area = {-2,-6,5,11}, anchor = {-25,-30},
        iec = true, printed = true, mirror = true, ori = {{0,1},{1,-1},{-1,0}}
      },
    ["8bitparitycheck"] = {
        data = {
                 inputLevel = {false,false,false,false,false,false,false,false,false},
                 outputLevel = {false,false}
               },
        inputPosition = {{-3,4},{-3,3},{-3,2},{-3,1},{-3,0},{-3,-1},{-3,-2},{-3,-3},{-3,-4}},
        outputPosition = {{3,2},{3,-2}},
        inputName = {"A","B","C","D","E","F","G","P","E"}, outputName = {"EPE","OPE"},
        area = {-3,-5,6,10}, anchor = {-25,-25},
        iec = true, printed = true, mirror = true, ori = 0
      }
}

local getV = {}

for k,_ in pairs(component) do
  setmetatable(component[k].area,getV)
  setmetatable(component[k].inputPosition,getV)
  setmetatable(component[k].outputPosition,getV)
  setmetatable(component[k].anchor,getV)
end

getV.__call = function(t)
  if type(t) == "table" then return table.unpack(t) else return t end
end

function getXY(pos)
  x,y = pos:match("([^,]+),([^,]+)")
  return tonumber(x),tonumber(y)
end

function getXYnode(pos)
  x,y,node = pos:match("([^,]+),([^,]+):([^,]+)")
  return tonumber(x),tonumber(y),tonumber(node)
end

function addPos(pos1,pos2)
  if type(pos1) == "string" then x1,y1 = getXY(pos1) end
  if type(pos2) == "string" then x2,y2 = getXY(pos2) end
  if type(pos1) == "table" then x1,y1 = table.unpack(pos1) end
  if type(pos2) == "table" then x2,y2 = table.unpack(pos2) end
  return table.concat({(x1+x2),",",(y1+y2)})
end
