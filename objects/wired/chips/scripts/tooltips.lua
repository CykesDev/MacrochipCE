tooltipData = {
  ["maininput"] = {
      name = "Main Input", type = "Macrochip Node",
      image = "maininput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Main Input corresponds to one of the Input nodes of the Macrochip object itself, as designated."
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
      image = "mainoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Main Output corresponds to one of the Output nodes of the Macrochip object itself, as designated."
    },
  ["timer"] = {
      name = "Timer", type = "Advanced Component",
      image = "timer.png", imageOffset = 8,
      nodes = { inputs = {left = "R\nE\n\n", top ="P"}, outputs = {right = "Q"} }, nodeOffset = 8,
      desc = "A Timer alternates its output level at the chosen interval. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 10
    },
  ["dataflipflop"] = {
      name = "Data flip-flop", type = "Advanced Component", iec = true,
      image = "dataflipflop.png", imageOffset = 4,
      nodes = { inputs = {left = "D\nC", top ="\n\nS", bottom = "R\n\n\n"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "A Data flip-flop. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 12
    },
  ["toggleflipflop"] = {
      name = "Toggle flip-flop", type = "Advanced Component", iec = true,
      image = "toggleflipflop.png", imageOffset = 4,
      nodes = { inputs = {left = "T\nC"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "A Toggle flip-flop. See the Macrochip Manual for moreinformation.",
      descOffset = 4,
      manualPage = 13
    },
  ["jkflipflop"] = {
      name = "JK flip-flop", type = "Advanced Component", iec = true,
      image = "jkflipflop.png", imageOffset = 12,
      nodes = { inputs = {left = "J\nC\nK", top ="\n\nS'", bottom = "R'\n\n\n"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 12,
      desc = "A Master-slave JK flip-flop. (Macrochip Manual info to be added.)",
      descOffset = 18,
      manualPage = 13
    },
  ["srlatch"] = {
      name = "SR Latch", type = "Advanced Component", iec = true,
      image = "srlatch.png", imageOffset = 4,
      nodes = { inputs = {left = "S\nR"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "A Set-Reset Latch. The ^#cc6464;Q^white; Output is set to true when it receives a high signal on its ^#6868c9;S^white; Input, remaining on until reset by the ^#6868c9;R^white; Input.",
      descOffset = -4
    },
  ["hexdisplay"] = {
      name = "Hexidecimal Display", type = "Advanced Component",
      image = "hexdisplay.png", imageOffset = 6,
      nodes = { inputs = {bottom = "8 4 2 1 E"} }, nodeOffset = 6,
      desc = "Takes incoming Inputs as binary values and displays the hexidecimal equivalent.",
      descOffset = 15
    },
  ["mux"] = {
      name = "2-to-1 Mulitplexer", type = "Advanced Component",
      image = "mux.png",
      nodes = { inputs = {left = "A\nB", bottom = "S"}, outputs = {right = "Z"} },
      desc = "A 2:1 Multiplexer passes to the ^#cc6464;Z^white; Output either its ^#6868c9;A^white; or ^#6868c9;B^white; Input level, depending on the level of the ^#6868c9;S^white; Input.",
      descOffset = 4
    },
  ["mux4to1"] = {
      name = "4-to-1 Mulitplexer", type = "Advanced Component",
      image = "mux4to1.png", imageOffset = 10,
      nodes = { inputs = {left = "A\nB\nC\nD", bottom = "S2 S1"}, outputs = {right = "Z"} }, nodeOffset = 8,
      desc = "A 4:1 Multiplexer. See the manual for more information.",
      descOffset = 25,
      manualPage = 18
    },
  ["demux"] = {
      name = "1-to-2 Demultiplexer", type = "Advanced Component",
      image = "demux.png",
      nodes = { inputs = {left = "I", bottom = "S"}, outputs = {right = "O1\nO2"} },
      desc = "A 1:2 Demultiplexer sends to either its ^#cc6464;O1^white; or ^#cc6464;O2^white; Output its ^#6868c9;I^white; Input level, which one determined by its ^#6868c9;S^white; Input.",
      descOffset = 4
    },
  ["demux1to4"] = {
      name = "1-to-4 Demultiplexer", type = "Advanced Component",
      image = "demux1to4.png", imageOffset = 10,
      nodes = { inputs = {left = "I", bottom = "S2 S1"}, outputs = {right = "O1\nO2\nO3\nO4"} }, nodeOffset = 8,
      desc = "A 1:4 Demultiplexer. See the manual for more information.",
      descOffset = 25,
      manualPage = 19
    },
  ["delay"] = {
      name = "Delay", type = "Advanced Component",
      image = "delay.png",
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A delay sends on to its ^#cc6464;Q^white; Output any changes recieved to its ^#6868c9;A^white; Input after the chosen interval has elapsed.",
      manualPage = 11
    },
  ["edgedetector"] = {
      name = "Edge Detector", type = "Advanced Component", iec = true,
      image = "edgedetector.png",
      nodes = { inputs = {left = "C"}, outputs = {right = "R\nF"} },
      desc = "When the ^#6868c9;C^white; input 'rises' to a high state or 'falls' to a low state, the edge detector will output a high signal for exactly one evaluation on the relevant ^#cc6464;R^white; or ^#cc6464;F^white; Output.",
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
      image = "halfadder.png", imageOffset = -6,
      nodes = { inputs = {left = "A\nB"}, outputs = {right = "S\nC"} }, nodeOffset = -6,
      desc = "A half adder adds the two single binary bits from its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs, sending the result to the ^#cc6464;Sum (S)^white; Output and utilizing the ^#cc6464;Carry (C)^white; Output on an overflow.",
      descOffset = -15,
      manualPage = 14
    },
  ["halfsubtractor"] = {
      name = "Half Subtractor", type = "Advanced Component", iec = true,
      image = "halfsubtractor.png", imageOffset = 4,
      nodes = { inputs = {left = "X\nY"}, outputs = {right = "D\nB"} }, nodeOffset = 4,
      desc = "A half subtractor is used to perform subtraction of two bits. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 16
    },
  ["fulladder"] = {
      name = "Full Adder", type = "Advanced Component", iec = true,
      image = "fulladder.png",
      nodes = { inputs = {left = "A\nB\nC-in"}, outputs = {right = "C-out\n\nS"} },
      desc = "A full adder adds binary bits and accounts for values carried in as well as out. See the Macrochip Manual for more details.",
      descOffset = -5,
      manualPage = 15
    },
  ["fullsubtractor"] = {
      name = "Full Subtractor", type = "Advanced Component", iec = true,
      image = "fullsubtractor.png", imageOffset = 4,
      nodes = { inputs = {left = "X\nY\nB-in"}, outputs = {right = "D\n\nB-out"} }, nodeOffset = 4,
      desc = "A full subtractor is used to perform subtraction of three bits. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 17
    },
  ["3statebufferhigh"] = {
      name = "3-state Buffer (hi)", type = "Advanced Component",
      image = "3statebufferhigh.png",
      nodes = { inputs = {left = "A", bottom = "C"}, outputs = {right = "A"} },
      desc = "This buffer passes to its ^#cc6464;A^white; Output its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is high.",
      descOffset = 4
    },
  ["3statebufferhighinverting"] = {
      name = "3-state Buffer (hi-inv)", type = "Advanced Component",
      image = "3statebufferhighinverting.png",
      nodes = { inputs = {left = "A", bottom = "C"}, outputs = {right = "A'"} },
      desc = "This buffer passes to its ^#cc6464;A'^white; Output the inverse of its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is high.",
      descOffset = 4
    },
  ["3statebufferlow"] = {
      name = "3-state Buffer (low)", type = "Advanced Component",
      image = "3statebufferlow.png",
      nodes = { inputs = {left = "A", bottom = "C"}, outputs = {right = "A"} },
      desc = "This buffer passes to its ^#cc6464;A^white; Output its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is low.",
      descOffset = 4
    },
  ["3statebufferlowinverting"] = {
      name = "3-state Buffer (low-inv)", type = "Advanced Component",
      image = "3statebufferlowinverting.png",
      nodes = { inputs = {left = "A", bottom = "C"}, outputs = {right = "A'"} },
      desc = "This buffer passes to its ^#cc6464;A'^white; Output the inverse of its ^#6868c9;A^white; Input level as long as the ^#6868c9;Control (C)^white; Input is low.",
      descOffset = 4
    },
  ["remoteinput"] = {
      name = "Remote Input", type = "Remote Macrochip Node",
      image = "remoteinput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Remote Input corresponds to a specified Remote Input object that has been placed in the world."
    },
  ["multiremoteinput"] = {
      name = "Multi-Remote Input", type = "Remote Macrochip Node",
      image = "multiremoteinput.png",
      nodes = { outputs = {right = "Q"} },
      desc = "A Multi-Remote Input takes the input of all Remote Input objects of the selected name within range."
    },
  ["remoteoutput"] = {
      name = "Remote Output", type = "Remote Macrochip Node",
      image = "remoteoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Remote Output corresponds to a specified Remote Output object that has been placed in the world."
    },
  ["multiremoteoutput"] = {
      name = "Multi-Remote Output", type = "Remote Macrochip Node",
      image = "multiremoteoutput.png",
      nodes = { inputs = {left = "A"} },
      desc = "A Multi-Remote Output sets the output of all the Remote Output objects of the name specified within range."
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
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A switches ^#cc6464;Q^white; Ouput is true whilst the switch is 'On' and the ^#6868c9;A^white; Input is unconnected or true.\n"
  },
  ["switch_hover"] = {
      name = "Switch", type = "Manual Component", imageOffset = 3,
      image = "switch.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "You can toggle this switch 'On' and 'Off' by clicking the ^green;Left Mouse Button^white; now!"
    },
  ["button"] = {
      name = "Button", type = "Manual Component", imageOffset = 3,
      image = "button.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a button is true for a second after it has been pressed if the ^#6868c9;A^white; Input is unconnected/true.\n"
  },
  ["button_hover"] = {
      name = "Button", type = "Manual Component", imageOffset = 3,
      image = "button.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A virtual Big Red button. Is it labeled 'DO NOT PRESS'? No? Then activate by clicking the ^green;Left Mouse Button^white; now!"
  },
  ["buttonedge"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "buttonedge.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a pulse button is true for exactly one evaluation after it has been pressed if the ^#6868c9;A^white; Input is unconnected/true. Switch between the Button and the Pulse Button with ^green;[Page Up]^white; and ^green;[Page Down]^white;."
  },
  ["buttonedge_hover"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "buttonedge.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "One press, one pulse, one evaluation. Activate by clicking the ^green;Left Mouse Button^white;."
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
      image = "16x4memory.png", imageOffset = 5,
      nodes = { inputs = {left = "D4\nD3\nD2\nD1", bottom = "CS A4-A1 RW", boto = 23}, outputs = {right = "D4\nD3\nD2\nD1"} }, nodeOffset = 5,
      desc = "A 16x4 Memory Chip. When its Chip Select ^#6868c9;CS^white; Input is high, it will either write to its ^#6868c9;A1-A4^white; Address the values of its ^#6868c9;D1-4^white; Data-in Inputs or read that address and send those stored values to its ^#cc6464;D1-4^white; Data-out Outputs for high and low states on its Read/Write ^#6868c9;RW^white; Input repectively.",
      descOffset = 15,
      large = 5
    },
  ["4bitshiftreg"] = {
      name = "4-bit Shift Register", type = "Advanced Component", iec = true,
      image = "4bitshiftreg.png", imageOffset = 23,
      nodes = { inputs = {right = "CLR", top = "      P1-P4\nCLK SLI ¦ SRI ", topo = 10, left = "S1\nS2"},
                outputs = {bottom = "   Q1-Q4", boto = 18} }, nodeOffset = 23,
      desc = "A 4-bit Shift Register. See the Manual for more info.",
      descOffset = 26,
      manualPage = 20
    },
  ["8bitshiftreg"] = {
      name = "8-bit Shift Register", type = "Advanced Component", iec = true,
      image = "8bitshiftreg.png", imageOffset = 23,
      nodes = { inputs = {right = "CLR", top = "     P1-P8\nCLK  SLI  ¦  SRI   ", topo = 10, left = "S1\nS2"},
                outputs = {bottom = "   Q1-Q8", boto = 18} }, nodeOffset = 23,
      desc = "An 8-bit Shift Register. See the Manual for more info.",
      descOffset = 26,
      manualPage = 20
    },
  ["2to4decoder"] = {
      name = "2-to-4 Decoder", type = "Advanced Component", iec = true,
      image = "2to4decoder.png", imageOffset = 8,
      nodes = { inputs = {top = "E A B   ", topo = 18}, outputs = {bottom = "D1 D2 D3 D4", boto = 15} }, nodeOffset = 6,
      desc = "A 2-to-4 Decoder. Takes the binary value of its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs to determine which of its Data ^#cc6464;D1-4^white; Outputs should be set true.",
      descOffset = 12,
      large = 2
    },
  ["3to8decoder"] = {
      name = "3-to-8 Decoder", type = "Advanced Component", iec = true,
      image = "3to8decoder.png", imageOffset = 8,
      nodes = { inputs = {top = "E A B C ", topo = 18}, outputs = {bottom = "D1 to D8", boto = 15} }, nodeOffset = 6,
      desc = "A 3-to-8 Decoder. Takes the binary value of its ^#6868c9;A B^white; and ^#6868c9;C^white; Inputs to determine which of its Data ^#cc6464;D1-8^white; Outputs should be set true.",
      descOffset = 12,
      large = 2
    },
  ["4to16decoder"] = {
      name = "4-to-16 Decoder", type = "Advanced Component", iec = true,
      image = "4to16decoder.png", imageOffset = 8,
      nodes = { inputs = {top = "E      A B C D      ", topo = 18}, outputs = {bottom = "D1 to D16", boto = 15} }, nodeOffset = 6,
      desc = "A 4-to-16 Decoder. Takes the binary value of its ^#6868c9;A B^white; ^#6868c9;C^white; and ^#6868c9;D^white; Inputs to determine which of its Data ^#cc6464;D1-16^white; Outputs should be set true.",
      descOffset = 12,
      large = 2
    },
  ["4to2encoder"] = {
      name = "4-to-2 Encoder", type = "Advanced Component", iec = true,
      image = "4to2encoder.png", imageOffset = 8,
      nodes = { inputs = {top = "D1 to D4", topo = 18}, outputs = {bottom = "Q1 Q2", boto = 15} }, nodeOffset = 6,
      desc = "A 4-to-2 Priority Encoder. Takes the highest set Data ^#6868c9;D1-4^white; Input to determine the total binary value of its ^#cc6464;Q1-2^white; Outputs. If no Inputs are true, the Outputs remain unchanged.",
      descOffset = 12,
      large = 3
    },
  ["8to3encoder"] = {
      name = "8-to-3 Encoder", type = "Advanced Component", iec = true,
      image = "8to3encoder.png", imageOffset = 8,
      nodes = { inputs = {top = "D1 to D8", topo = 18}, outputs = {bottom = "  Q1 Q2 Q3", boto = 15} }, nodeOffset = 6,
      desc = "A 8-to-3 Priority Encoder. Takes the highest set Data ^#6868c9;D1-8^white; Input to determine the total binary value of its ^#cc6464;Q1-3^white; Outputs. If no Inputs are true, the Outputs remain unchanged.",
      descOffset = 12,
      large = 3
    },
  ["16to4encoder"] = {
      name = "16-to-4 Encoder", type = "Advanced Component", iec = true,
      image = "16to4encoder.png", imageOffset = 8,
      nodes = { inputs = {top = "D1 to D16", topo = 18}, outputs = {bottom = "  Q1 to Q4", boto = 15} }, nodeOffset = 6,
      desc = "A 16-to-4 Priority Encoder. Takes the highest set Data ^#6868c9;D1-16^white; Input to determine the total binary value of its ^#cc6464;Q1-4^white; Outputs. If no Inputs are true, the Outputs remain unchanged.",
      descOffset = 12,
      large = 3
    },
  ["4bitsynccounter"] = {
      name = "4-bit Sync. Counter", type = "Advanced Component", iec = true,
      image = "4bitsynccounter.png", imageOffset = 8,
      nodes = { inputs = { bottom = "Min/Max  D/Clk", boto = 15, left = "Set\nS4\nto\nS1" },
                outputs = { top = "      B-out/C-out", topo = 18, right = "Q4\nto\nQ1" } }, nodeOffset = 6,
      desc = "A 4-bit Synchronous Counter. When ^#6868c9;Clk^white; changes to high, adds or subtracts one to/from its outputs total binary value, subtracting if ^#6868c9;D^white; is high. Min/max and output initial state can also be set.",
      descOffset = 12,
      large = 3
    },
  ["4bitALU"] = {
      name = "4-bit ALU", type = "Advanced Component",
      image = "4bitALU.png", imageOffset = 28,
      nodes = { inputs = { bottom = "        M  S3-S0  Cn", boto = -2, left = "A3\nto\nA0\n\nB3\nto\nB0" },
                outputs = { top = "        A=B  G P  Cn+4", topo = 0, right = "F3\nto\nF0" } }, nodeOffset = 26,
      desc = "A 4-bit Arithmetic Logic Circuit. See the Manual for more info.",
      descOffset = 50,
      large = 3
  },
  ["4bitComparator"] = {
      name = "4-bit Comparator", type = "Advanced Component", iec = true,
      image = "4bitComparator.png", imageOffset = 8,
      nodes = { inputs = { top = "B0-B3  A0-A3", topo = 17, left = "A>B\nA=B\nA<B" },
                outputs = { bottom = "A<B A=B A>B", boto = 19 } }, nodeOffset = 8,
      desc = "A 4-bit Magnitude Comparator. Compares the A and B nibble Inputs to determine which is higher or if they are equal. Can be cascaded to compare longer bit words.",
      descOffset = 15,
      large = 3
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
  
function componentTooltip()
  local component = tooltipData[self.tooltip]
  local tooltip = root.assetJson("/objects/wired/chips/console/tooltips/components.tooltip")
  -- Tooltip Size
  if component.large then
    tooltip.background.fileBody = "/objects/wired/chips/console/tooltips/body"..component.large..".png"
    local tHeight = -20+(component.large*20)
    for key in pairs(tooltip) do
      if tooltip[key].position then
        tooltip[key].position[2] = tooltip[key].position[2]+tHeight
      end
    end
  end

  -- Title / Subtitle
  tooltip.title.value = "^shadow;"..component.name
  tooltip.subtitle.value = "^shadow;"..component.type

  -- Component Image
  local image = "/objects/wired/chips/console/tooltips/"..component.image
  local size = root.imageSize(image)
  local imageOffset, nodeOffset = component.imageOffset or 0, component.nodeOffset or 0
  tooltip.componentImage.size = size
  if component.iec or component.printed then
    -- A sheet of style rows: default, iec, printed (top to bottom). Show the
    -- row for the current icon style (0 = ANSI/IEEE, 1 = IEC 60617,
    -- 2 = IC blocks), or the default row when the component has no art in
    -- that style, or its sheet has no row for it yet.
    local frame = root.imageSize(image..":default")
    local rows = math.floor(size[2] / frame[2] + 0.5)
    local style = self.defaults and self.defaults.iconstyle or 0
    local variant = "default"
    if style == 2 and component.printed and rows >= 3 then
      variant = "printed"
    elseif style == 1 and component.iec and rows >= 2 then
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
  if component.nodes then
    -- Input Nodes
    if component.nodes.inputs then
      if component.nodes.inputs.top then
        local topo = component.nodes.inputs.topo or 0
        tooltip.nodesTop.value = component.nodes.inputs.top
        tooltip.nodesTop.position = vec2.add(tooltip.nodesTop.position,{0,((size[2]*0.5)-nodeOffset-topo)})
      end
      if component.nodes.inputs.left then
        tooltip.nodesLeft.value = component.nodes.inputs.left
        tooltip.nodesLeft.position = vec2.add(tooltip.nodesLeft.position,{-size[1]*0.5,-nodeOffset})
      end     
      if component.nodes.inputs.right then
        tooltip.nodesRight.value = component.nodes.inputs.right
        tooltip.nodesRight.position = vec2.add(tooltip.nodesRight.position,{size[1]*0.5,-nodeOffset})
      end
      if component.nodes.inputs.bottom then
        local boto = component.nodes.inputs.boto or 0
        tooltip.nodesBottom.value = component.nodes.inputs.bottom
        tooltip.nodesBottom.position = vec2.add(tooltip.nodesBottom.position,{0,((-size[2]*0.5)-nodeOffset+boto)})
      end
    end
    -- Output Nodes
    if component.nodes.outputs then
      if component.nodes.outputs.top then
        local topo = component.nodes.outputs.topo or 0
        tooltip.nodesTop.value = component.nodes.outputs.top
        tooltip.nodesTop.position = vec2.add(tooltip.nodesTop.position,{0,((size[2]*0.5)-nodeOffset-topo)})
        tooltip.nodesTop.color = "#cc6464"
      end
      if component.nodes.outputs.left then
        tooltip.nodesLeft.value = component.nodes.outputs.left
        tooltip.nodesLeft.position = vec2.add(tooltip.nodesLeft.position,{-size[1]*0.5,-nodeOffset})
        tooltip.nodesLeft.color = "#cc6464"
      end     
      if component.nodes.outputs.right then
        tooltip.nodesRight.value = component.nodes.outputs.right
        tooltip.nodesRight.position = vec2.add(tooltip.nodesRight.position,{size[1]*0.5,-nodeOffset})
        tooltip.nodesRight.color = "#cc6464"
      end
      if component.nodes.outputs.bottom then
        local boto = component.nodes.outputs.boto or 0
        tooltip.nodesBottom.value = component.nodes.outputs.bottom
        tooltip.nodesBottom.position = vec2.add(tooltip.nodesBottom.position,{0,((-size[2]*0.5)-nodeOffset+boto)})
        tooltip.nodesBottom.color = "#cc6464"
      end
    end
  end

  -- Description  
  local descOffset = component.descOffset or 0
  tooltip.description.value = component.desc
  tooltip.description.position = vec2.add(tooltip.description.position,{0,-descOffset})

  return tooltip
end

