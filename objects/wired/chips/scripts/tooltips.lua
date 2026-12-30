tooltipData = {
  ["maininput"] = {
      name = "Main Input", type = "Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "maininput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Main Input corresponds to one of the Input nodes of the Macrochip object itself, as designated.\n^green;Right-click^white; once placed to pick its node or name it."
    },
  ["and"] = {
      name = "AND", type = "Logic Gate", iec = true, printed = true,
      image = "and.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "An AND logic gates ^#cc6464;Q^white; Output is true if both the ^#6868c9;A^white; and ^#6868c9;B^white; Inputs are true."
    },
  ["not"] = {
      name = "NOT", type = "Logic Gate", iec = true, printed = true,
      image = "not.png",
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A NOT logic gate inverts its Input, so the ^#cc6464;Q^white; Output is the opposite of ^#6868c9;A^white;."
    },
  ["buffer"] = {
      name = "BUFFER", type = "Logic Gate", iec = true, printed = true,
      image = "buffer.png",
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "Not a NOT. A buffers ^#cc6464;Q^white; Output is the same as its ^#6868c9;A^white; Input."
    },
  ["or"] = {
      name = "OR", type = "Logic Gate", iec = true, printed = true,
      image = "or.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "An OR logic gate ^#cc6464;Q^white; Output is true if either of the ^#6868c9;A^white; or ^#6868c9;B^white; Inputs are true."
    },
  ["nand"] = {
      name = "NAND", type = "Logic Gate", iec = true, printed = true,
      image = "nand.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "A NAND (Not AND) logic gate ^#cc6464;Q^white; Output is true if the ^#6868c9;A^white; and ^#6868c9;B^white; Inputs are not both true."
    },
  ["nor"] = {
      name = "NOR", type = "Logic Gate", iec = true, printed = true,
      image = "nor.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "A NOR (Not OR) logic gate ^#cc6464;Q^white; Output is true if the ^#6868c9;A^white; and ^#6868c9;B^white; Inputs are both false."
    },
  ["xor"] = {
      name = "XOR", type = "Logic Gate", iec = true, printed = true,
      image = "xor.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "A XOR (Exclusive OR) logic gate ^#cc6464;Q^white; Output is true if the ^#6868c9;A^white; and ^#6868c9;B^white; Inputs differ."
    },
  ["xnor"] = {
      name = "XNOR", type = "Logic Gate", iec = true, printed = true,
      image = "xnor.png",
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "Q"} },
      desc = "An XNOR (Exclusive Not OR) logic gate ^#cc6464;Q^white; Output is true if the ^#6868c9;A^white; and ^#6868c9;B^white; Inputs have the same value."
    },
  ["mainoutput"] = {
      name = "Main Output", type = "Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "mainoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Main Output corresponds to one of the Output nodes of the Macrochip object itself, as designated.\n^green;Right-click^white; once placed to pick its node or name it."
    },
  ["timer"] = {
      name = "Timer", type = "Advanced Component",
      image = "timer.png", imageOffset = 8,
      nodes = { inputs = {left = "R\nE\n\n", top ="P"}, outputs = {right = "Q"} }, nodeOffset = 8,
      desc = "A Timer alternates its output level at the chosen interval. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 11
    },
  ["toggleflipflop"] = {
      name = "T Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      desc = "Edge-triggered: flips ^#cc6464;Q^white; on each rising ^#6868c9;C^white; edge while ^#6868c9;T^white; is high; ^#cc6464;Q'^white; is always its inverse. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 13
    },
  ["dataflipflop"] = {
      name = "Data Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      desc = "Edge-triggered: copies ^#6868c9;D^white; to ^#cc6464;Q^white; on each rising ^#6868c9;C^white; edge; ^#cc6464;Q'^white; is always its inverse. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 14
    },
  ["jkflipflop"] = {
      name = "JK Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      desc = "Edge-triggered: on each rising ^#6868c9;C^white; edge, ^#6868c9;J^white; sets ^#cc6464;Q^white;, ^#6868c9;K^white; clears it, and both together toggle it. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 15
    },
  ["srlatch"] = {
      name = "Basic SR Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "The simplest memory: ^#6868c9;S^white; sets ^#cc6464;Q^white;, ^#6868c9;R^white; clears it, and it remembers which came last. Both on drives ^#cc6464;Q^white; and ^#cc6464;Q'^white; low. See the Macrochip Manual for more information.",
      manualPage = 16
    },
  ["gatedsrlatch"] = {
      name = "SR Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "Level-sensitive: while ^#5fc95f;E^white; is on, ^#6868c9;S^white; sets ^#cc6464;Q^white; and ^#6868c9;R^white; clears it; while ^#5fc95f;E^white; is off, ^#cc6464;Q^white; holds. See the Macrochip Manual for more information.",
      manualPage = 17
    },
  ["datalatch"] = {
      name = "Data Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "Level-sensitive: ^#cc6464;Q^white; follows ^#6868c9;D^white; while ^#5fc95f;E^white; is on, and holds while it is off. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 18
    },
  ["jklatch"] = {
      name = "JK Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "Level-sensitive: while ^#5fc95f;E^white; is on, ^#6868c9;J^white; sets ^#cc6464;Q^white;, ^#6868c9;K^white; clears it, and both together make it oscillate; while ^#5fc95f;E^white; is off, it holds. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 19
    },
  ["togglelatch"] = {
      name = "T Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "Level-sensitive: ^#cc6464;Q^white; oscillates while ^#6868c9;T^white; and ^#5fc95f;E^white; are both on, and holds otherwise. Set ^#6868c9;S^white; and Reset ^#6868c9;R^white; override everything else. See the Macrochip Manual for more information.",
      manualPage = 20
    },
  ["earlelatch"] = {
      name = "Earle Latch", type = "Advanced Component", iec = true, printed = true,
      desc = "A hazard-free Data Latch with two Enables, the only part with two: ^#cc6464;Q^white; follows ^#6868c9;D^white; while ^#5fc95f;E^white; is on and ^#5fc95f;E'^white; is off, and holds while ^#5fc95f;E^white; is off and ^#5fc95f;E'^white; is on. Drive them as opposites; with one unwired it acts as the other's inverse, and with both unwired it holds. See the Macrochip Manual for more information.",
      manualPage = 21
    },
  ["srflipflop"] = {
      name = "SR Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      desc = "Edge-triggered: on each rising ^#6868c9;C^white; edge, ^#6868c9;S^white; sets ^#cc6464;Q^white; and ^#6868c9;R^white; clears it; with neither, it holds. Both together make it race to a random state. See the Macrochip Manual for more information.",
      manualPage = 22
    },
  ["earleflipflop"] = {
      name = "Earle Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      desc = "Edge-triggered on two opposite clocks: copies ^#6868c9;D^white; to ^#cc6464;Q^white; when ^#6868c9;C^white; rises as ^#6868c9;C'^white; falls on the same tick, and holds otherwise. See the Macrochip Manual for more information.",
      manualPage = 23
    },
  ["hexdisplay"] = {
      name = "Hexadecimal Display", type = "Advanced Component",
      image = "hexdisplay.png", imageOffset = 6,
      nodes = { inputs = {bottom = "8 4 2 1 E"} }, nodeOffset = 6,
      desc = "Takes incoming Inputs as binary values and displays the hexadecimal equivalent.",
      descOffset = 15
    },
  ["mux"] = {
      name = "2-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "A 2:1 Multiplexer passes to the ^#cc6464;Z^white; Output either its ^#6868c9;A^white; or ^#6868c9;B^white; Input level, depending on the level of the ^#6868c9;S^white; Input. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["mux4to1"] = {
      name = "4-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "A 4:1 Multiplexer. See the manual for more information. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false.",
      manualPage = 28
    },
  ["demux"] = {
      name = "1-to-2 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "A 1:2 Demultiplexer sends to either its ^#cc6464;O1^white; or ^#cc6464;O2^white; Output its ^#6868c9;I^white; Input level, which one determined by its ^#6868c9;S^white; Input. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["demux1to4"] = {
      name = "1-to-4 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "A 1:4 Demultiplexer. See the manual for more information. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false.",
      manualPage = 29
    },
  ["mux8to1"] = {
      name = "8-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "Passes one of its Data ^#6868c9;D1-8^white; Inputs to ^#cc6464;Z^white;, chosen by ^#6868c9;S3 S2 S1^white; as a binary number: all low picks ^#6868c9;D1^white;, all high picks ^#6868c9;D8^white;. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["demux1to8"] = {
      name = "1-to-8 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      desc = "Sends its ^#6868c9;I^white; Input to one of its ^#cc6464;O1-8^white; Outputs, chosen by ^#6868c9;S3 S2 S1^white; as a binary number: all low picks ^#cc6464;O1^white;, all high picks ^#cc6464;O8^white;; the rest stay false. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["delay"] = {
      name = "Delay", type = "Advanced Component",
      image = "delay.png",
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A delay sends on to its ^#cc6464;Q^white; Output any changes recieved to its ^#6868c9;A^white; Input after the chosen interval has elapsed.",
      manualPage = 12
    },
  ["edgedetector"] = {
      name = "Edge Detector", type = "Advanced Component", iec = true, printed = true,
      image = "edgedetector.png",
      nodes = { inputs = {left = "C"}, outputs = {right = "R\nF"} },
      desc = "When the ^#6868c9;C^white; input 'rises' to a high state or 'falls' to a low state, the edge detector outputs a high signal for exactly one evaluation on the matching ^#cc6464;R^white; or ^#cc6464;F^white; Output.\n^green;Right-click^white; while placing for the Edge Switch.",
      descOffset = -8
    },
  ["edgeswitch"] = { -- keeps its own picture (two modes on one sheet)
      sheet = false,
      name = "Edge Switch", type = "Advanced Component", iec = true, printed = true,
      image = "edgeswitch.png",
      nodes = { inputs = {left = "C\nE\nCLR"}, outputs = {right = "Q\n\nQ'"} },
      desc = "Flips its ^#cc6464;Q^white; and ^#cc6464;Q'^white; Outputs each time ^#6868c9;C^white; rises (R lit) or falls (F lit). If ^#5fc95f;E^white; is wired and false, it holds its state. ^#e0b040;CLR^white; clears ^#cc6464;Q^white;.\n^green;Right-click^white; while placing to choose rising or falling.",
      descOffset = -8
    },
  ["countdowntimer"] = {
      name = "Countdown Timer", type = "Advanced Component",
      image = "countdowntimer.png",
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a countdown timer is true whilst its ^#6868c9;A^white; Input is true and remains true for the set duration after ^#6868c9;A^white; changes to false.",
      descOffset = -10
    },
  ["halfadder"] = {
      name = "Half Adder", type = "Advanced Component", iec = true,
      desc = "A half adder adds the two single binary bits from its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs, sending the result to the ^#cc6464;Sum (S)^white; Output and utilizing the ^#cc6464;Carry (C)^white; Output on an overflow. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false.",
      manualPage = 24
    },
  ["halfsubtractor"] = {
      name = "Half Subtractor", type = "Advanced Component", iec = true,
      desc = "A half subtractor is used to perform subtraction of two bits. See the Macrochip Manual for more information. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false.",
      manualPage = 26
    },
  ["fulladder"] = {
      name = "Full Adder", type = "Advanced Component", iec = true,
      desc = "A full adder adds binary bits and accounts for values carried in as well as out. See the Macrochip Manual for more details.",
      manualPage = 25
    },
  ["fullsubtractor"] = {
      name = "Full Subtractor", type = "Advanced Component", iec = true,
      desc = "A full subtractor is used to perform subtraction of three bits. See the Macrochip Manual for more information.",
      manualPage = 27
    },
  ["3statebufferhigh"] = {
      name = "3-state Buffer (hi)", type = "Advanced Component",
      desc = "This buffer passes to its ^#cc6464;Q^white; Output its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is high."
    },
  ["3statebufferhighinverting"] = {
      name = "3-state Buffer (hi-inv)", type = "Advanced Component",
      desc = "This buffer passes to its ^#cc6464;Q^white; Output the inverse of its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is high."
    },
  ["3statebufferlow"] = {
      name = "3-state Buffer (low)", type = "Advanced Component",
      desc = "This buffer passes to its ^#cc6464;Q^white; Output its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is low."
    },
  ["3statebufferlowinverting"] = {
      name = "3-state Buffer (low-inv)", type = "Advanced Component",
      desc = "This buffer passes to its ^#cc6464;Q^white; Output the inverse of its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is low."
    },
  ["remoteinput"] = {
      name = "Remote Input", type = "Remote Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "remoteinput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Remote Input corresponds to a specified Remote Input object that has been placed in the world.\n^green;Right-click^white; once placed to choose from a list."
    },
  ["multiremoteinput"] = {
      name = "Multi-Remote Input", type = "Remote Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "multiremoteinput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Multi-Remote Input takes the input of all Remote Input objects of the selected name within range.\n^green;Right-click^white; once placed to choose from a list."
    },
  ["remoteoutput"] = {
      name = "Remote Output", type = "Remote Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "remoteoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Remote Output corresponds to a specified Remote Output object that has been placed in the world.\n^green;Right-click^white; once placed to choose from a list."
    },
  ["multiremoteoutput"] = {
      name = "Multi-Remote Output", type = "Remote Macrochip Node",
      -- Katherine's picture in each icon style, not a diagram of the board art
      sheet = false, iec = true, printed = true,
      image = "multiremoteoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Multi-Remote Output sets the output of all the Remote Output objects of the name specified within range.\n^green;Right-click^white; once placed to choose from a list."
    },
  ["randomizer"] = {
      name = "Randomizer", type = "Illogical Component",
      image = "randomizer.png", imageOffset = 4,
      nodes = { inputs = {left = "\n\nE"}, outputs = {right = "6\n:\n1"} }, nodeOffset = 4,
      desc = "A Randomizer outputs to one of its connected output nodes, chosen at random when its Input goes high.",
      descOffset = 4
    },
  ["switch"] = {
      name = "Switch", type = "Manual Component", imageOffset = 3,
      image = "switch.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "A switch's ^#cc6464;Q^white; Output is true whilst the switch is 'On' and the ^#5fc95f;E^white; (Enable) Input is unconnected or true. With E wired low, Q stays false.\n"
  },
  ["switch_hover"] = {
      name = "Switch", type = "Manual Component", imageOffset = 3,
      image = "switch.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "You can toggle this switch 'On' and 'Off' by clicking the ^green;Left Mouse Button^white; now!"
    },
  ["button"] = {
      name = "Button", type = "Manual Component", imageOffset = 3,
      image = "button.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a button is true for a second after it has been pressed if the ^#5fc95f;E^white; (Enable) Input is unconnected or true. With E wired low, Q stays false.\n"
  },
  ["button_hover"] = {
      name = "Button", type = "Manual Component", imageOffset = 3,
      image = "button.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "A virtual Big Red button. Is it labeled 'DO NOT PRESS'? No? Then activate by clicking the ^green;Left Mouse Button^white; now!"
  },
  ["buttonedge"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "buttonedge.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a pulse button is true for exactly one evaluation after it has been pressed if the ^#5fc95f;E^white; (Enable) Input is unconnected or true. With E wired low, Q stays false."
  },
  ["buttonedge_hover"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "buttonedge.png", nodeOffset = 3,
      nodes = { inputs = {left = "E"}, outputs = {right = "Q"} },
      desc = "One press, one pulse, one evaluation. Activate by clicking the ^green;Left Mouse Button^white;."
  },
  ["switchbank"] = {
      name = "Switch Bank", type = "Manual Component",
      image = "switchbank.png",
      desc = "Four switches in one. Click a switch to toggle its ^#cc6464;A^white;, ^#cc6464;B^white;, ^#cc6464;C^white; or ^#cc6464;D^white; Output on or off."
    },
  ["indicator"] = {
      name = "Indicator LED", type = "Light",
      image = "indicator.png",
      nodes = { inputs = {left = "A"} },
      desc = "A simple indicator LED light that may be useful in tests. On or off based on the state of its ^#6868c9;A^white; Input."
    },
  ["and3"] = {
      name = "3-Input AND", type = "Logic Gate", iec = true, printed = true,
      image = "and3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "An 3-Input AND logic gate ^#cc6464;Q^white; Output is true only if all three Inputs are true."
    },
  ["or3"] = {
      name = "3-Input OR", type = "Logic Gate", iec = true, printed = true,
      image = "or3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "A 3-Input OR gates ^#cc6464;Q^white; Output is true if any of the ^#6868c9;A^white;, ^#6868c9;B^white; or ^#6868c9;C^white; Inputs are true."
    },
  ["nand3"] = {
      name = "3-Input NAND", type = "Logic Gate", iec = true, printed = true,
      image = "nand3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "A 3-Input NAND (Not AND) ^#cc6464;Q^white; Output is true if at least one of the ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C^white; Inputs is false."
    },
  ["nor3"] = {
      name = "3-Input NOR", type = "Logic Gate", iec = true, printed = true,
      image = "nor3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "A 3-Input NOR (Not OR) gates ^#cc6464;Q^white; Output is true if the ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C^white; Inputs are all false."
    },
  ["xor3"] = {
      name = "3-Input XOR", type = "Logic Gate", iec = true, printed = true,
      image = "xor3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "A 3-Input XOR (Exclusive OR) gates ^#cc6464;Q^white; Output is true if just one of the ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C^white; Inputs is true or all three are true."
    },
  ["xnor3"] = {
      name = "3-Input XNOR", type = "Logic Gate", iec = true, printed = true,
      image = "xnor3.png",
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "Q"} },
      desc = "A 3-Input XNOR (Exclusive Not OR) gates ^#cc6464;Q^white; Output is true if two of the ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C^white; Inputs are true or all are false."
    },
  ["16x4memory"] = {
      name = "16x4 Memory Chip", type = "Advanced Component", iec = true,
      desc = "Stores sixteen 4-bit words. While Chip Select ^#6868c9;CS^white; is high, it writes its ^#6868c9;D1-D4^white; Inputs to address ^#6868c9;A1-A4^white; when ^#6868c9;RW^white; is high, or reads that address onto its ^#cc6464;D1-D4^white; Outputs when ^#6868c9;RW^white; is low. If ^#5fc95f;E^white; is wired and false, it holds and writes nothing. ^#e0b040;MR^white; wipes all 16 addresses."
    },
  ["4bitshiftreg"] = {
      name = "4-bit Shift Register", type = "Advanced Component", iec = true,
      desc = "A 4-bit Shift Register. If its Enable ^#5fc95f;E^white; Input is wired and false, it holds its Outputs and ignores the Clock (Clear still works). See the Manual for more info.",
      manualPage = 31
    },
  ["8bitshiftreg"] = {
      name = "8-bit Shift Register", type = "Advanced Component", iec = true,
      desc = "An 8-bit Shift Register. See the Manual for more info. If its Enable ^#5fc95f;E^white; Input is wired and false, it holds its Outputs and ignores the Clock (Clear still works).",
      manualPage = 31
    },
  ["2to4decoder"] = {
      name = "2-to-4 Decoder", type = "Advanced Component", iec = true,
      desc = "Reads its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs as a binary number and sets the matching one of its ^#cc6464;D1-4^white; Outputs true, the rest false. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["3to8decoder"] = {
      name = "3-to-8 Decoder", type = "Advanced Component", iec = true,
      desc = "Reads its ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C^white; Inputs as a binary number and sets the matching one of its ^#cc6464;D1-8^white; Outputs true, the rest false. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4to16decoder"] = {
      name = "4-to-16 Decoder", type = "Advanced Component", iec = true,
      desc = "Reads its ^#6868c9;A^white;, ^#6868c9;B^white;, ^#6868c9;C^white; and ^#6868c9;D^white; Inputs as a binary number and sets the matching one of its ^#cc6464;D1-16^white; Outputs true, the rest false. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4to2encoder"] = {
      name = "4-to-2 Encoder", type = "Advanced Component", iec = true,
      desc = "A 4-to-2 Priority Encoder. Sets its ^#cc6464;Q1-2^white; Outputs to the number of the highest Data ^#6868c9;D1-4^white; Input that is on, less one (^#6868c9;D1^white; gives 0), and its Valid ^#cc6464;V^white; Output on. With no Input on, or its Enable ^#5fc95f;E^white; Input wired and false, all Outputs are false."
    },
  ["8to3encoder"] = {
      name = "8-to-3 Encoder", type = "Advanced Component", iec = true,
      desc = "An 8-to-3 Priority Encoder. Sets its ^#cc6464;Q1-3^white; Outputs to the number of the highest Data ^#6868c9;D1-8^white; Input that is on, less one (^#6868c9;D1^white; gives 0), and its Valid ^#cc6464;V^white; Output on. With no Input on, or its Enable ^#5fc95f;E^white; Input wired and false, all Outputs are false."
    },
  ["16to4encoder"] = {
      name = "16-to-4 Encoder", type = "Advanced Component", iec = true,
      desc = "A 16-to-4 Priority Encoder. Sets its ^#cc6464;Q1-4^white; Outputs to the number of the highest Data ^#6868c9;D1-16^white; Input that is on, less one (^#6868c9;D1^white; gives 0), and its Valid ^#cc6464;V^white; Output on. With no Input on, or its Enable ^#5fc95f;E^white; Input wired and false, all Outputs are false."
    },
  ["4bitsynccounter"] = {
      name = "4-bit Sync. Counter", type = "Advanced Component", iec = true,
      desc = "A 4-bit Synchronous Counter. When its clock ^#6868c9;C^white; changes to high, adds or subtracts one to/from its outputs total binary value, subtracting if ^#6868c9;U/D^white; is high. Min/max and output initial state can also be set. If its Enable ^#5fc95f;E^white; Input is wired and false, the count is frozen; Master Reset ^#e0b040;MR^white; returns it to its minimum."
    },
  ["8bitsynccounter"] = {
      name = "8-bit Sync. Counter", type = "Advanced Component", iec = true,
      desc = "An 8-bit Synchronous Counter, counting 0 to 255. When its clock ^#6868c9;C^white; changes to high, adds or subtracts one, subtracting if ^#6868c9;U/D^white; is high, and pulses ^#cc6464;C-out^white; or ^#cc6464;B-out^white; when it wraps past its limits. ^#6868c9;Set^white;, ^#6868c9;Min^white; and ^#6868c9;Max^white; load the count or limits from ^#6868c9;S1-S8^white;. If its Enable ^#5fc95f;E^white; Input is wired and false, the count is frozen; Master Reset ^#e0b040;MR^white; returns it to its minimum."
    },
  ["4bitALU"] = {
      name = "4-bit ALU", type = "Advanced Component",
      image = "4bitalu.png", imageOffset = 28,
      nodes = { inputs = { bottom = "        M  S3-S0  Cn", boto = -2, left = "A3\nto\nA0\n\nB3\nto\nB0" },
                outputs = { top = "        A=B  G P  Cn+4", topo = 0, right = "F3\nto\nF0" } }, nodeOffset = 26,
      desc = "A 4-bit Arithmetic Logic Circuit. See the Manual for more info.",
      descOffset = 50,
      large = 3
  },
  ["4bitCLA"] = {
      name = "4-bit CLA", type = "Advanced Component", iec = true, printed = true,
      desc = "A Carry Look-Ahead unit for 4-bit ALUs. From each stage's Generate ^#6868c9;G0-G3^white; and Propagate ^#6868c9;P0-P3^white; and the carry in ^#6868c9;Cn^white;, it works out the carries ^#cc6464;Cn+X^white;, ^#cc6464;Cn+Y^white; and ^#cc6464;Cn+Z^white; into the next three stages at once, plus the group ^#cc6464;GG^white; and ^#cc6464;PG^white; for a second-level CLA. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4bitComparator"] = {
      name = "4-bit Comparator", type = "Advanced Component", iec = true,
      desc = "A 4-bit Magnitude Comparator. Compares the A and B nibble Inputs to determine which is higher or if they are equal. Can be cascaded to compare longer bit words. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["2to4splitter"] = {
      name = "2-to-4 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      desc = "Copies each Data ^#6868c9;D1-2^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4to8splitter"] = {
      name = "4-to-8 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      desc = "Copies each Data ^#6868c9;D1-4^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["6to12splitter"] = {
      name = "6-to-12 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      desc = "Copies each Data ^#6868c9;D1-6^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4to2combiner"] = {
      name = "4-to-2 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      desc = "ORs each pair of its ^#6868c9;A1-2^white; and ^#6868c9;B1-2^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["8to4combiner"] = {
      name = "8-to-4 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      desc = "ORs each pair of its ^#6868c9;A1-4^white; and ^#6868c9;B1-4^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["12to6combiner"] = {
      name = "12-to-6 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      desc = "ORs each pair of its ^#6868c9;A1-6^white; and ^#6868c9;B1-6^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4bitinterleaver"] = {
      name = "4-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Weaves its ^#6868c9;A1-2^white; and ^#6868c9;B1-2^white; Inputs together on ^#cc6464;Q1-4^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["8bitinterleaver"] = {
      name = "8-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Weaves its ^#6868c9;A1-4^white; and ^#6868c9;B1-4^white; Inputs together on ^#cc6464;Q1-8^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["12bitinterleaver"] = {
      name = "12-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Weaves its ^#6868c9;A1-6^white; and ^#6868c9;B1-6^white; Inputs together on ^#cc6464;Q1-12^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4bitreverser"] = {
      name = "4-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      desc = "Sends its Data ^#6868c9;D1-4^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D4^white;, ^#cc6464;Q4^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["8bitreverser"] = {
      name = "8-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      desc = "Sends its Data ^#6868c9;D1-8^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D8^white;, ^#cc6464;Q8^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["12bitreverser"] = {
      name = "12-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      desc = "Sends its Data ^#6868c9;D1-12^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D12^white;, ^#cc6464;Q12^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4bitunweaver"] = {
      name = "4-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Separates woven Data ^#6868c9;D1-4^white; Inputs back onto ^#cc6464;A1-2^white; and ^#cc6464;B1-2^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["8bitunweaver"] = {
      name = "8-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Separates woven Data ^#6868c9;D1-8^white; Inputs back onto ^#cc6464;A1-4^white; and ^#cc6464;B1-4^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["12bitunweaver"] = {
      name = "12-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      desc = "Separates woven Data ^#6868c9;D1-12^white; Inputs back onto ^#cc6464;A1-6^white; and ^#cc6464;B1-6^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["3bitparitygen"] = {
      name = "3-bit Parity Generator", type = "Advanced Component", iec = true, printed = true,
      desc = "Counts its ^#6868c9;A-C^white; Data Inputs. If an odd number are true, the Even Parity Bit ^#cc6464;EP^white; is true and the Odd Parity Bit ^#cc6464;OP^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["7bitparitygen"] = {
      name = "7-bit Parity Generator", type = "Advanced Component", iec = true, printed = true,
      desc = "Counts its ^#6868c9;A-G^white; Data Inputs. If an odd number are true, the Even Parity Bit ^#cc6464;EP^white; is true and the Odd Parity Bit ^#cc6464;OP^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["4bitparitycheck"] = {
      name = "4-bit Parity Checker", type = "Advanced Component", iec = true, printed = true,
      desc = "Checks ^#6868c9;A-C^white; Data Inputs against the Parity ^#6868c9;P^white; Input. If an odd number of all its Inputs are true, the Even Parity Error ^#cc6464;EPE^white; Output is true and Odd Parity Error ^#cc6464;OPE^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["8bitparitycheck"] = {
      name = "8-bit Parity Checker", type = "Advanced Component", iec = true, printed = true,
      desc = "Checks ^#6868c9;A-G^white; Data Inputs against the Parity ^#6868c9;P^white; Input. If an odd number of all its Inputs are true, the Even Parity Error ^#cc6464;EPE^white; Output is true and Odd Parity Error ^#cc6464;OPE^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#5fc95f;E^white; Input is wired and false, all Outputs are false."
    },
  ["placemode"] = { info = "C" },
  ["subcircuitmode"] = { info = "S" },
  ["wiringmode"] = { info = "W" },
  ["movemode"] = { info = "M" },
  ["labelmode"] = { info = "L" },
  ["inspectmode"] = { info = "N" },
  ["deletemode"] = { info = "Delete" },
  ["options"] = { info = "O" }
}

function createTooltip(mousePosition)
  if not tooltipData[self.tooltip] or (not self.tooltips and not self.tooltipFocus) then
    return
  elseif not tooltipData[self.tooltip].info then
    return componentTooltip()
  elseif not self.tooltips then
    return
  end
  local tooltip = {
    background = {
      type = "background",
      fileHeader = "",
      fileBody = "/objects/wired/chips/console/tooltips/shortcuts.png",
      fileFooter = ""
    },
    infoLabel = {
      type = "label",
      fontSize = 6,
      position = {35,2.5}, hAnchor = "mid", value = "Shortcut '"..tooltipData[self.tooltip].info.."'"
    }
  }
  return tooltip
end
  
-- ---------------------------------------------------------------------------
-- Part diagrams: a part's own board art with its pin names around it, built
-- from the component data, so tooltips and Manual pages always match the
-- board. Used for parts drawn on an 8-column sheet (four turns, then the
-- four mirrored turns); other parts keep their hand-made tooltip pictures.
-- ---------------------------------------------------------------------------

local COMPONENT_DIR = "/objects/wired/chips/console/components/"
-- pin name colours: inputs, outputs, Enable (E) and Master Reset / Clear
INPUT_COLOR, OUTPUT_COLOR = "#6868c9", "#cc6464"
ENABLE_COLOR, RESET_COLOR = "#5fc95f", "#e0b040"

-- Rough advance widths of the UI font at size 8, for laying out labels and
-- sizing descriptions (the GUI cannot measure text). Measured in game: about
-- 33 characters of mixed text fill a 123-wide line at size 7, and lines are
-- about 1.375 times the font size apart.
local GLYPH_WIDTH = {
  [" "] = 3, ["i"] = 2, ["l"] = 2, ["!"] = 2, ["."] = 2, [","] = 2, [":"] = 2, [";"] = 2,
  ["'"] = 2, ["|"] = 2, ["j"] = 3, ["("] = 3, [")"] = 3, ["["] = 3, ["]"] = 3,
  ["I"] = 3, ["1"] = 4, ["t"] = 4, ["f"] = 4, ["r"] = 4, ["-"] = 4,
  ["m"] = 6, ["w"] = 6, ["M"] = 6, ["W"] = 6
}
function textWidth(text, size)
  local width = 0
  for ch in tostring(text):gsub("%^[^;]*;", ""):gmatch(".") do
    width = width + (GLYPH_WIDTH[ch] or (ch:match("[%u%d]") and 5 or 4.5))
  end
  return width * (size or 8) / 8
end
function lineHeight(size) return 1.375 * (size or 8) end

-- Lines a label of wrapWidth needs for text (word wrap, explicit newlines kept).
function textLines(text, wrapWidth, size)
  local lines = 0
  local space = textWidth(" ", size)
  for paragraph in (tostring(text).."\n"):gmatch("(.-)\n") do
    local used = nil
    lines = lines + 1
    for word in paragraph:gmatch("%S+") do
      local w = textWidth(word, size)
      if used and used + space + w > wrapWidth then
        lines, used = lines + 1, w
      else
        used = (used and used + space or 0) + w
      end
    end
  end
  return lines
end

-- The turn a part is shown at in the component menu (1 for the parts the
-- menu rotates to the right), which tooltips and the Manual match.
function menuTurn(name)
  for _, item in ipairs(self.compMenuItems or {}) do
    if item.name == name then return item.rtr and 1 or 0 end
  end
  return 0
end

-- The sheet frame the component menu shows for a part, when it names one
-- (the remote nodes show their signal frame).
function menuFrame(name)
  for _, item in ipairs(self.compMenuItems or {}) do
    if item.name == name then return item.menuFrame end
  end
end

-- The Main Input and Output's line is drawn by code on the board (it lights
-- up with the signal).
function mainWireDirective(name)
  -- retired: the menu and tooltips use the nodes' own pictures (tooltips/),
  -- which show the line; kept so older callers draw the art unchanged
  return ""
end

-- The style row (default, iec or printed) a part shows in the current icon style.
function styleVariant(comp)
  local style = self.defaults and (self.defaults.iconstyle or (self.defaults.iec and 1 or 0)) or 0
  if style == 2 and comp.printed then return "printed" end
  if style == 1 and comp.iec then return "iec" end
  return "default"
end

-- Whether a part's board art is an 8-column, 3-row sheet of turns: the only
-- sheets drawn 8 frames wide by 3 high, so their whole size says so (asking
-- for a frame that isn't there would log an error).
local sheetPart = {}
function usesPartSheet(name)
  if sheetPart[name] == nil then
    local comp = component[name]
    local is = false
    if comp and comp.frame then
      -- the controls and I/O nodes: sheets of square frames (see frameAnchor)
      is = true
    elseif comp and comp.inputName and comp.outputName then
      local size = root.imageSize(COMPONENT_DIR..(comp.file or name)..".png")
      is = size[1] * 3 == size[2] * 8
    end
    sheetPart[name] = is
  end
  return sheetPart[name]
end

-- A pin's cell at a turn, as setComponentPins places it (unmirrored).
local function turnPin(comp, turn, nx, ny)
  if turn == 1 then nx, ny = ny, -nx elseif turn == 2 then nx, ny = -nx, -ny elseif turn == 3 then nx, ny = -ny, nx end
  if turn ~= 0 and type(comp.ori) == "table" then
    nx, ny = nx + comp.ori[turn][1], ny + comp.ori[turn][2]
  end
  return nx, ny
end

-- The colour a pin's name is shown in: Enable (the last input named E, or
-- E') green, Master Reset and Clear gold, other inputs blue, outputs red.
local function pinColor(comp, index, isInput)
  if not isInput then return OUTPUT_COLOR end
  local text = comp.inputName[index]
  if text == "MR" or text == "CLR" then return RESET_COLOR end
  if text == "E" or text == "E'" then
    for i = index + 1, #comp.inputName do
      if comp.inputName[i] == text then return INPUT_COLOR end
    end
    return ENABLE_COLOR
  end
  return INPUT_COLOR
end

-- Pin names that count along a side (D1 D2 D3, Q8 Q7 Q6, A B C) share a
-- prefix and step by one.
local function runKey(text)
  local prefix, number = text:match("^(.-)(%d+)$")
  if number then return prefix, tonumber(number) end
  if text:match("^%u$") then return "", text:byte() end
end
local function runName(prefix, n)
  return prefix == "" and string.char(n) or prefix..n
end

-- Places one side's labels in order along the side without overlaps, each as
-- near its pin as it can be (labels pushed apart share the shift evenly).
-- Returns the extent the labels cover along the side.
local LABEL_GAP = 3
local function spread(list, span)
  local clusters = {}
  for _, p in ipairs(list) do
    local c = {items = {p}}
    clusters[#clusters + 1] = c
    -- place each cluster's items packed, centred on their pins' average
    local function settle(cluster)
      local offset, sum = 0, 0
      cluster.offsets = {}
      for k, item in ipairs(cluster.items) do
        if k > 1 then offset = offset + (span(cluster.items[k - 1]) + span(item)) / 2 + LABEL_GAP end
        cluster.offsets[k] = offset
        sum = sum + item.pin - offset
      end
      cluster.start = sum / #cluster.items
    end
    settle(c)
    while #clusters > 1 do
      local a, b = clusters[#clusters - 1], clusters[#clusters]
      local aLast, bFirst = a.items[#a.items], b.items[1]
      if a.start + a.offsets[#a.items] + (span(aLast) + span(bFirst)) / 2 + LABEL_GAP <= b.start then break end
      for _, item in ipairs(b.items) do a.items[#a.items + 1] = item end
      clusters[#clusters] = nil
      settle(a)
    end
  end
  local low, high = math.huge, -math.huge
  for _, c in ipairs(clusters) do
    for k, item in ipairs(c.items) do
      item.at = c.start + c.offsets[k]
      low = math.min(low, item.at - span(item) / 2)
      high = math.max(high, item.at + span(item) / 2)
    end
  end
  return high - low
end

-- Lays out one side. Names that fit where their pins are stay there. On a
-- crowded side, counting runs of four or more become one centred name
-- ("D1 - D16") and the rest are nudged apart along the side; if that still
-- doesn't fit, runs of three are shortened too, and failing that the names
-- alternate between two rows (columns on the left and right sides). pins are
-- sorted along the side, pin their coordinate along it; length is the side's
-- length.
local function layoutSide(pins, horizontal, size, length)
  local function span(p) return horizontal and p.w or size end
  -- names may run a little past the ends of the side
  local room = length + (horizontal and 12 or size)
  local crowded = false
  for k = 2, #pins do
    if pins[k].pin - pins[k - 1].pin < (span(pins[k - 1]) + span(pins[k])) / 2 + LABEL_GAP then crowded = true end
  end
  for _, p in ipairs(pins) do p.lane = 1 end
  if not crowded then
    for _, p in ipairs(pins) do p.at = p.pin end
    return pins
  end

  local function shorten(minRun)
    local shown = {}
    local i = 1
    while i <= #pins do
      local j = i
      local prefix = runKey(pins[i].text)
      if prefix then
        local step
        while j < #pins do
          local p2, n2 = runKey(pins[j + 1].text)
          if p2 ~= prefix or pins[j + 1].color ~= pins[i].color then break end
          local d = n2 - select(2, runKey(pins[j].text))
          if not step and (d == 1 or d == -1) then step = d end
          if d ~= step then break end
          j = j + 1
        end
      end
      if j - i + 1 >= minRun then
        local first, last = pins[i], pins[j]
        local a, b = select(2, runKey(first.text)), select(2, runKey(last.text))
        local text = runName(prefix, math.min(a, b)).." - "..runName(prefix, math.max(a, b))
        shown[#shown + 1] = {text = text, color = first.color, pin = (first.pin + last.pin) / 2,
          w = textWidth(text, size), x = (first.x + last.x) / 2, y = (first.y + last.y) / 2, lane = 1}
        i = j + 1
      else
        shown[#shown + 1] = pins[i]
        i = i + 1
      end
    end
    return shown
  end

  local shown = shorten(4)
  if spread(shown, span) <= room then return shown end
  shown = shorten(3)
  if spread(shown, span) <= room then return shown end

  local lanes = {{}, {}}
  for k, p in ipairs(shown) do
    p.lane = 2 - k % 2
    table.insert(lanes[p.lane], p)
  end
  spread(lanes[1], span)
  spread(lanes[2], span)
  return shown
end

-- Lays out a part's diagram at the turn the menu shows it, its art drawn at
-- scale. Coordinates are from the frame's bottom-left corner, y up. Returns
-- image (the frame), frame {w,h} (unscaled), labels {text,x,y,hAnchor,
-- vAnchor,color} and bounds {left,bottom,right,top} of the art and labels
-- together. size is the label font size. picture, if given, is a single
-- unturned image drawn like the part's board art (same size and anchor) to
-- use instead of its sheet.
local diagramCache = {}
function partDiagram(name, size, picture, scale)
  size, scale = size or 7, scale or 1
  local comp = component[name]
  local variant = styleVariant(comp)
  local key = table.concat({name, variant, size, scale, picture or "", self.compMenuItems and "m" or ""}, ":")
  if diagramCache[key] then return diagramCache[key] end

  local turn = picture and 0 or menuTurn(name)
  local shown = picture and turn or (menuFrame(name) or turn)
  local image = picture or table.concat({COMPONENT_DIR, comp.file or name, ".png:", variant, ".", shown, mainWireDirective(name)})
  local frame = root.imageSize(image)
  local ax, ay, aw, ah = table.unpack(comp.area)
  local cx, cy = table.unpack(comp.anchor)
  if turn % 2 == 1 then ax, ay, aw, ah, cx, cy = ay, ax, ah, aw, cy, cx end
  if comp.frame and not picture then
    -- a frame sheet: the art sits on the part's body (the remote nodes'
    -- label rows are not art), its frame placed as on the board
    ax, ay, aw, ah = partBody(name, turn)
    cx, cy = frameAnchor(name, turn)
  end
  local cell = 5 * scale
  local ox, oy = -cx * scale, -cy * scale
  local box = {ax * cell + ox, ay * cell + oy, (ax + aw + 1) * cell + ox, (ay + ah + 1) * cell + oy}

  local sides = {left = {}, right = {}, top = {}, bottom = {}}
  local function collect(positions, names, isInput)
    for i, pos in ipairs(positions) do
      local nx, ny = turnPin(comp, turn, pos[1], pos[2])
      local side = (nx == ax and "left") or (nx == ax + aw and "right")
        or (ny == ay + ah and "top") or (ny == ay and "bottom")
      local text = names[i]
      if side and text and text ~= "" then
        local x, y = nx * cell + ox + cell / 2, ny * cell + oy + cell / 2
        local list = sides[side]
        list[#list + 1] = {text = text, color = pinColor(comp, i, isInput), x = x, y = y,
          w = textWidth(text, size), pin = (side == "top" or side == "bottom") and x or -y}
      end
    end
  end
  collect(comp.inputPosition, comp.inputName, true)
  collect(comp.outputPosition, comp.outputName, false)

  local labels = {}
  local bounds = {box[1], box[2], box[3], box[4]}
  local pitch = size + 1
  for side, pins in pairs(sides) do
    table.sort(pins, function(a, b) return a.pin < b.pin end)
    local horizontal = side == "top" or side == "bottom"
    local length = horizontal and box[3] - box[1] or box[4] - box[2]
    local shown = layoutSide(pins, horizontal, size, length)
    local laneWidth = {}
    for _, p in ipairs(shown) do laneWidth[p.lane] = math.max(laneWidth[p.lane] or 0, p.w) end
    for _, p in ipairs(shown) do
      local label = {text = p.text, color = p.color}
      if horizontal then
        local rise = 1 + (p.lane - 1) * pitch
        label.x, label.hAnchor = p.at, "mid"
        if side == "top" then
          label.y, label.vAnchor = box[4] + rise, "bottom"
          bounds[4] = math.max(bounds[4], box[4] + rise + size)
        else
          label.y, label.vAnchor = box[2] - rise, "top"
          bounds[2] = math.min(bounds[2], box[2] - rise - size)
        end
        bounds[1] = math.min(bounds[1], p.at - p.w / 2)
        bounds[3] = math.max(bounds[3], p.at + p.w / 2)
      else
        local out = 2
        for k = 1, p.lane - 1 do out = out + laneWidth[k] + 3 end
        label.y, label.vAnchor = -p.at, "mid"
        if side == "left" then
          label.x, label.hAnchor = box[1] - out, "right"
          bounds[1] = math.min(bounds[1], box[1] - out - p.w)
        else
          label.x, label.hAnchor = box[3] + out, "left"
          bounds[3] = math.max(bounds[3], box[3] + out + p.w)
        end
        bounds[2] = math.min(bounds[2], -p.at - size / 2)
        bounds[4] = math.max(bounds[4], -p.at + size / 2)
      end
      labels[#labels + 1] = label
    end
  end

  -- a Multi-Remote's count on its circle, as the menu shows it
  if (name == "multiremoteinput" or name == "multiremoteoutput") and not picture then
    local px, py = partPoint(name, turn, false, name == "multiremoteinput" and -12.5 or 17.5, 2.5)
    labels[#labels + 1] = {text = "x2", color = "white", x = (px + 1) * scale + ox, y = (py - 0.5) * scale + oy,
      hAnchor = "mid", vAnchor = "mid"}
  end

  local diagram = {image = image, frame = frame, scale = scale, labels = labels, bounds = bounds}
  diagramCache[key] = diagram
  return diagram
end

-- Manual page images and texts for part diagrams. list is {{name, region},
-- ...}, each region {left, bottom, right, top} on the page: the diagram is
-- centred in it, at twice size when that still fits. Labels keep their size.
function manualDiagrams(list, size)
  size = size or 8
  local images, texts = {}, {}
  for _, entry in ipairs(list) do
    local name, r = entry[1], entry[2]
    local d = partDiagram(name, size, nil, 2)
    local b = d.bounds
    if b[3] - b[1] > r[3] - r[1] or b[4] - b[2] > r[4] - r[2] then
      d = partDiagram(name, size, nil, 1)
      b = d.bounds
    end
    local ox = math.floor((r[1] + r[3]) / 2 - (b[1] + b[3]) / 2 + 0.5)
    local oy = math.floor((r[2] + r[4]) / 2 - (b[2] + b[4]) / 2 + 0.5)
    images[#images + 1] = {png = d.image, pos = {ox + d.frame[1] * d.scale / 2, oy + d.frame[2] * d.scale / 2},
      centered = true, scale = d.scale, zLevel = 2}
    for _, l in ipairs(d.labels) do
      texts[#texts + 1] = {text = "^shadow;"..l.text, pos = {ox + l.x, oy + l.y}, hAnchor = l.hAnchor,
        vAnchor = l.vAnchor, size = size, color = l.color, zLevel = 2}
    end
  end
  return images, texts
end

-- A page's own texts followed by a diagram's labels.
function withTexts(labels, texts)
  for _, v in ipairs(labels) do texts[#texts + 1] = v end
  return texts
end

-- Tooltip layout. The tooltip is 147 high at its smallest (header 25, body 99,
-- footer 23); each larger body (body2 to body5) adds 20, moving everything up.
local TIP_CONTENT_TOP, TIP_CENTER_X, TIP_BODY_BOTTOM = 122, 72.5, 27

-- Where a description starting at top ends (its last line's bottom).
function descriptionBottom(text, top, wrapWidth, fontSize)
  return top - (textLines(text, wrapWidth, fontSize) - 1) * lineHeight(fontSize) - fontSize
end

-- The body (nil for the smallest, else 2 to 5) that keeps a bottom at y
-- clear of the footer.
function bodyFor(bottom)
  local need = TIP_BODY_BOTTOM - bottom
  if need <= 0 then return nil end
  return math.min(5, math.ceil(need / 20) + 1)
end

-- Adds a part diagram to a tooltip and returns the y its description starts at.
local function tooltipDiagram(tooltip, name, picture)
  local d = partDiagram(name, 7, picture)
  local b = d.bounds
  local ox = math.floor(TIP_CENTER_X - (b[1] + b[3]) / 2 + 0.5)
  local oy = math.floor(TIP_CONTENT_TOP - b[4])
  tooltip.componentImage.file = d.image
  tooltip.componentImage.size = d.frame
  -- the whole frame, transparent part included: a trimmed frame would be
  -- centred on its art alone and land lower than the labels expect
  tooltip.componentImage.trim = false
  tooltip.componentImage.position = {ox + d.frame[1] / 2, oy + d.frame[2] / 2}
  for i, l in ipairs(d.labels) do
    tooltip["pinLabel"..i] = {type = "label", value = l.text, position = {ox + l.x, oy + l.y},
      hAnchor = l.hAnchor, vAnchor = l.vAnchor, fontSize = 7, color = l.color}
  end
  return oy + b[2] - 4
end

function componentTooltip()
  local tip = tooltipData[self.tooltip]
  local tooltip = root.assetJson("/objects/wired/chips/console/tooltips/components.tooltip")
  local partName = self.tooltip:gsub("_hover$", "")
  -- parts on an 8-column sheet, and parts whose entry asks for it (pins =
  -- true, drawn from the entry's own image), get a generated diagram
  local diagram = tip.sheet ~= false and (tip.pins or usesPartSheet(partName))

  -- Title / Subtitle
  tooltip.title.value = "^shadow;"..tip.name
  tooltip.subtitle.value = "^shadow;"..tip.type

  local large = tip.large
  if diagram then
    -- the part's board art, its pins named from the component data, and a
    -- body tall enough for the description below it
    local descTop = tooltipDiagram(tooltip, partName,
      tip.pins and "/objects/wired/chips/console/tooltips/"..tip.image or nil)
    local wrap = tooltip.description.wrapWidth
    local size = 8
    if descriptionBottom(tip.desc, descTop, wrap, 8) < TIP_BODY_BOTTOM - 80 then size = 7 end
    large = bodyFor(descriptionBottom(tip.desc, descTop, wrap, size))
    tooltip.description.fontSize = size
    tooltip.description.position = {tooltip.description.position[1], descTop}
  else
    -- Component Image
    local image = "/objects/wired/chips/console/tooltips/"..tip.image
    local size = root.imageSize(image)
    local imageOffset, nodeOffset = tip.imageOffset or 0, tip.nodeOffset or 0
    tooltip.componentImage.size = size
    if tip.iec or tip.printed then
      -- A sheet of style rows: default, iec, printed (top to bottom). Show the
      -- row for the current icon style (0 = ANSI/IEEE, 1 = IEC 60617,
      -- 2 = IC blocks), or the default row when the component has no art in
      -- that style, or its sheet has no row for it yet.
      local frame = root.imageSize(image..":default")
      local rows = math.floor(size[2] / frame[2] + 0.5)
      local style = self.defaults and self.defaults.iconstyle or 0
      local variant = "default"
      if style == 2 and tip.printed and rows >= 3 then
        variant = "printed"
      elseif style == 1 and tip.iec and rows >= 2 then
        variant = "iec"
      end
      image = image..":"..variant
      tooltip.componentImage.size = frame
      -- Node labels were laid out against the original two-row sheet; keep
      -- that height so their offsets still line up, however many rows there are.
      size = {frame[1], frame[2] * 2}
    end
    tooltip.componentImage.file = image
    tooltip.componentImage.position = vec2.add(tooltip.componentImage.position,{0,-imageOffset})

    -- Component Nodes
    local function place(nodes, color)
      if not nodes then return end
      if nodes.top then
        tooltip.nodesTop.value = nodes.top
        tooltip.nodesTop.position = vec2.add(tooltip.nodesTop.position,{0,((size[2]*0.5)-nodeOffset-(nodes.topo or 0))})
        tooltip.nodesTop.color = color
      end
      if nodes.left then
        tooltip.nodesLeft.value = nodes.left
        tooltip.nodesLeft.position = vec2.add(tooltip.nodesLeft.position,{-size[1]*0.5,-nodeOffset})
        tooltip.nodesLeft.color = color
      end
      if nodes.right then
        tooltip.nodesRight.value = nodes.right
        tooltip.nodesRight.position = vec2.add(tooltip.nodesRight.position,{size[1]*0.5,-nodeOffset})
        tooltip.nodesRight.color = color
      end
      if nodes.bottom then
        tooltip.nodesBottom.value = nodes.bottom
        tooltip.nodesBottom.position = vec2.add(tooltip.nodesBottom.position,{0,((-size[2]*0.5)-nodeOffset+(nodes.boto or 0))})
        tooltip.nodesBottom.color = color
      end
    end
    if tip.nodes then
      place(tip.nodes.inputs, INPUT_COLOR)
      place(tip.nodes.outputs, OUTPUT_COLOR)
    end

    -- Description, and a body tall enough for it
    tooltip.description.position = vec2.add(tooltip.description.position,{0,-(tip.descOffset or 0)})
    local fits = bodyFor(descriptionBottom(tip.desc, tooltip.description.position[2], tooltip.description.wrapWidth, 8))
    if fits and fits > (large or 1) then large = fits end
  end
  tooltip.description.value = tip.desc

  -- Tooltip Size: a taller body moves everything up
  if large then
    tooltip.background.fileBody = "/objects/wired/chips/console/tooltips/body"..large..".png"
    local tHeight = -20+(large*20)
    for key in pairs(tooltip) do
      if tooltip[key].position then
        tooltip[key].position[2] = tooltip[key].position[2]+tHeight
      end
    end
  end

  return tooltip
end
