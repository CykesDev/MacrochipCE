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
      manualPage = 11
    },
  ["toggleflipflop"] = {
      name = "T Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      image = "toggleflipflop.png", imageOffset = 4,
      nodes = { inputs = {left = "T\nC", top = "S", bottom = "R"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "Edge-triggered: flips ^#cc6464;Q^white; on each rising ^#6868c9;C^white; edge while ^#6868c9;T^white; is high. See the Macrochip Manual for more information.",
      descOffset = 0,
      manualPage = 13
    },
  ["dataflipflop"] = {
      name = "Data Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      image = "dataflipflop.png", imageOffset = 4,
      nodes = { inputs = {left = "D\nC", top = "S", bottom = "R"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "Edge-triggered: copies ^#6868c9;D^white; to ^#cc6464;Q^white; on each rising ^#6868c9;C^white; edge. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 14
    },
  ["jkflipflop"] = {
      name = "JK Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      image = "jkflipflop.png", imageOffset = 8,
      nodes = { inputs = {left = "J\nC\nK", top = "S", bottom = "R"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "Edge-triggered: on each rising ^#6868c9;C^white; edge, ^#6868c9;J^white; sets, ^#6868c9;K^white; clears and both toggle. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 15
    },
  ["srlatch"] = {
      name = "Basic SR Latch", type = "Advanced Component", iec = true, printed = true,
      image = "basicsrlatch.png", imageOffset = 4,
      nodes = { inputs = {left = "S\nR"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "The simplest memory: ^#6868c9;S^white; sets ^#cc6464;Q^white;, ^#6868c9;R^white; clears it, and it remembers which came last. See the Macrochip Manual for more information.",
      descOffset = 0,
      manualPage = 16
    },
  ["gatedsrlatch"] = {
      name = "SR Latch", type = "Advanced Component", iec = true, printed = true,
      image = "srlatch.png", imageOffset = 8,
      nodes = { inputs = {left = "S\nE\nR"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "Level-sensitive: ^#6868c9;S^white; sets and ^#6868c9;R^white; clears ^#cc6464;Q^white; while ^#6868c9;E^white; is on. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 17
    },
  ["datalatch"] = {
      name = "Data Latch", type = "Advanced Component", iec = true, printed = true,
      image = "datalatch.png", imageOffset = 4,
      nodes = { inputs = {left = "D\nE", top = "S", bottom = "R"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "Level-sensitive: ^#cc6464;Q^white; follows ^#6868c9;D^white; while ^#6868c9;E^white; is on, and holds while it is off. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 18
    },
  ["jklatch"] = {
      name = "JK Latch", type = "Advanced Component", iec = true, printed = true,
      image = "jklatch.png", imageOffset = 8,
      nodes = { inputs = {left = "J\nE\nK", top = "S", bottom = "R"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "Level-sensitive: while ^#6868c9;E^white; is on, ^#6868c9;J^white; sets, ^#6868c9;K^white; clears, and both make ^#cc6464;Q^white; oscillate. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 19
    },
  ["togglelatch"] = {
      name = "T Latch", type = "Advanced Component", iec = true, printed = true,
      image = "togglelatch.png", imageOffset = 4,
      nodes = { inputs = {left = "T\nE", top = "S", bottom = "R"}, outputs = {right = "Q\nQ'"} }, nodeOffset = 4,
      desc = "Level-sensitive: ^#cc6464;Q^white; oscillates while ^#6868c9;T^white; and ^#6868c9;E^white; are both on. See the Macrochip Manual for more information.",
      descOffset = 0,
      manualPage = 20
    },
  ["earlelatch"] = {
      name = "Earle Latch", type = "Advanced Component", iec = true, printed = true,
      image = "earlelatch.png", imageOffset = 8,
      nodes = { inputs = {left = "D\nE\nE'"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "A hazard-free Data Latch driven by complementary enables ^#6868c9;E^white; and ^#6868c9;E'^white;. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 21
    },
  ["srflipflop"] = {
      name = "SR Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      image = "srflipflop.png", imageOffset = 8,
      nodes = { inputs = {left = "S\nC\nR"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "Edge-triggered: on each rising ^#6868c9;C^white; edge, ^#6868c9;S^white; sets ^#cc6464;Q^white; and ^#6868c9;R^white; clears it. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 22
    },
  ["earleflipflop"] = {
      name = "Earle Flip-Flop", type = "Advanced Component", iec = true, printed = true,
      image = "earleflipflop.png", imageOffset = 8,
      nodes = { inputs = {left = "D\nC\nC'"}, outputs = {right = "Q\n\nQ'"} }, nodeOffset = 8,
      desc = "Edge-triggered on complementary clocks: copies ^#6868c9;D^white; to ^#cc6464;Q^white; when ^#6868c9;C^white; rises as ^#6868c9;C'^white; falls. See the Macrochip Manual for more information.",
      descOffset = 12,
      manualPage = 23
    },
  ["hexdisplay"] = {
      name = "Hexidecimal Display", type = "Advanced Component",
      image = "hexdisplay.png", imageOffset = 6,
      nodes = { inputs = {bottom = "8 4 2 1 E"} }, nodeOffset = 6,
      desc = "Takes incoming Inputs as binary values and displays the hexidecimal equivalent.",
      descOffset = 15
    },
  ["mux"] = {
      name = "2-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "2to1mux.png",
      nodes = { inputs = {left = "A\nB", bottom = "S", top = "E"}, outputs = {right = "Z"} },
      desc = "A 2:1 Multiplexer passes to the ^#cc6464;Z^white; Output either its ^#6868c9;A^white; or ^#6868c9;B^white; Input level, depending on the level of the ^#6868c9;S^white; Input. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 4
    },
  ["mux4to1"] = {
      name = "4-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "4to1mux.png", imageOffset = 10,
      nodes = { inputs = {left = "A\nB\nC\nD", bottom = "S2 S1", top = "E"}, outputs = {right = "Z"} }, nodeOffset = 8,
      desc = "A 4:1 Multiplexer. See the manual for more information. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 25,
      manualPage = 28
    },
  ["demux"] = {
      name = "1-to-2 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "1to2demux.png",
      nodes = { inputs = {left = "I", bottom = "S", top = "E"}, outputs = {right = "O1\nO2"} },
      desc = "A 1:2 Demultiplexer sends to either its ^#cc6464;O1^white; or ^#cc6464;O2^white; Output its ^#6868c9;I^white; Input level, which one determined by its ^#6868c9;S^white; Input. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 4
    },
  ["demux1to4"] = {
      name = "1-to-4 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "1to4demux.png", imageOffset = 10,
      nodes = { inputs = {left = "I", bottom = "S2 S1", top = "E"}, outputs = {right = "O1\nO2\nO3\nO4"} }, nodeOffset = 8,
      desc = "A 1:4 Demultiplexer. See the manual for more information. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 25,
      manualPage = 29
    },
  ["mux8to1"] = {
      name = "8-to-1 Multiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "8to1mux.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D8", boto = 15, left = "E", right = "S1\nS2\nS3"}, outputs = {top = "Z", topo = 18} }, nodeOffset = 6,
      desc = "Passes one of its Data ^#6868c9;D1-8^white; Inputs to ^#cc6464;Z^white;, chosen by ^#6868c9;S3 S2 S1^white; as a binary number: all low picks ^#6868c9;D1^white;, all high picks ^#6868c9;D8^white;. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["demux1to8"] = {
      name = "1-to-8 Demultiplexer", type = "Advanced Component", iec = true, printed = true,
      image = "1to8demux.png", imageOffset = 8,
      nodes = { inputs = {bottom = "I", boto = 15, left = "E", right = "S1\nS2\nS3"}, outputs = {top = "O1 to O8", topo = 18} }, nodeOffset = 6,
      desc = "Sends its ^#6868c9;I^white; Input to one of its ^#cc6464;O1-8^white; Outputs, chosen by ^#6868c9;S3 S2 S1^white; as a binary number: all low picks ^#cc6464;O1^white;, all high picks ^#cc6464;O8^white;; the rest stay false. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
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
      desc = "When the ^#6868c9;C^white; input 'rises' to a high state or 'falls' to a low state, the edge detector will output a high signal for exactly one evaluation on the relevant ^#cc6464;R^white; or ^#cc6464;F^white; Output. ^green;Right click^white; while placing for the Edge Switch.",
      descOffset = -8
    },
  ["edgeswitch"] = {
      name = "Edge Switch", type = "Advanced Component", iec = true, printed = true,
      image = "edgeswitch.png",
      nodes = { inputs = {left = "C\nE\nCLR"}, outputs = {right = "Q\n\nQ'"} },
      desc = "Flips its ^#cc6464;Q^white; and ^#cc6464;Q'^white; Outputs each time ^#6868c9;C^white; rises (R lit) or falls (F lit); ^green;right click^white; while placing to choose. If ^#6868c9;E^white; is wired and false, it holds its state. ^#6868c9;CLR^white; clears ^#cc6464;Q^white;.",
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
      desc = "A half adder adds the two single binary bits from its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs, sending the result to the ^#cc6464;Sum (S)^white; Output and utilizing the ^#cc6464;Carry (C)^white; Output on an overflow. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = -15,
      manualPage = 24
    },
  ["halfsubtractor"] = {
      name = "Half Subtractor", type = "Advanced Component", iec = true,
      image = "halfsubtractor.png", imageOffset = 4,
      nodes = { inputs = {left = "X\nY"}, outputs = {right = "D\nB"} }, nodeOffset = 4,
      desc = "A half subtractor is used to perform subtraction of two bits. See the Macrochip Manual for more information. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 4,
      manualPage = 26
    },
  ["fulladder"] = {
      name = "Full Adder", type = "Advanced Component", iec = true,
      image = "fulladder.png",
      nodes = { inputs = {left = "A\nB\nC-in"}, outputs = {right = "C-out\n\nS"} },
      desc = "A full adder adds binary bits and accounts for values carried in as well as out. See the Macrochip Manual for more details.",
      descOffset = -5,
      manualPage = 25
    },
  ["fullsubtractor"] = {
      name = "Full Subtractor", type = "Advanced Component", iec = true,
      image = "fullsubtractor.png", imageOffset = 4,
      nodes = { inputs = {left = "X\nY\nB-in"}, outputs = {right = "D\n\nB-out"} }, nodeOffset = 4,
      desc = "A full subtractor is used to perform subtraction of three bits. See the Macrochip Manual for more information.",
      descOffset = 4,
      manualPage = 27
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
      image = "_button_off.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a button is true for a second after it has been pressed if the ^#6868c9;A^white; Input is unconnected/true.\n"
  },
  ["button_hover"] = {
      name = "Button", type = "Manual Component", imageOffset = 3,
      image = "_button_off.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "A virtual Big Red button. Is it labeled 'DO NOT PRESS'? No? Then activate by clicking the ^green;Left Mouse Button^white; now!"
  },
  ["buttonedge"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "_buttonedge_off.png", nodeOffset = 3,
      nodes = { inputs = {left = "A"}, outputs = {right = "Q"} },
      desc = "The ^#cc6464;Q^white; Output of a pulse button is true for exactly one evaluation after it has been pressed if the ^#6868c9;A^white; Input is unconnected/true. Switch between the Button and the Pulse Button with ^green;[Page Up]^white; and ^green;[Page Down]^white;."
  },
  ["buttonedge_hover"] = {
      name = "Pulse Button", type = "Manual Component", imageOffset = 3,
      image = "_buttonedge_off.png", nodeOffset = 3,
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
      desc = "A 16x4 Memory Chip. When its Chip Select ^#6868c9;CS^white; Input is high, it will either write to its ^#6868c9;A1-A4^white; Address the values of its ^#6868c9;D1-4^white; Data-in Inputs or read that address and send those stored values to its ^#cc6464;D1-4^white; Data-out Outputs for high and low states on its Read/Write ^#6868c9;RW^white; Input respectively. If its Enable ^#6868c9;E^white; Input is wired and false, it holds its Outputs and writes nothing; Master Reset ^#6868c9;MR^white; wipes all 16 addresses.",
      descOffset = 15,
      large = 5
    },
  ["4bitshiftreg"] = {
      name = "4-bit Shift Register", type = "Advanced Component", iec = true,
      image = "4bitshiftreg.png", imageOffset = 23,
      nodes = { inputs = {right = "CLR", top = "      P1-P4\nCLK SLI ¦ SRI ", topo = 10, left = "S1\nS2"},
                outputs = {bottom = "   Q1-Q4", boto = 18} }, nodeOffset = 23,
      desc = "A 4-bit Shift Register. If its Enable ^#6868c9;E^white; Input is wired and false, it holds its Outputs and ignores the Clock (Clear still works). See the Manual for more info.",
      descOffset = 26,
      manualPage = 31
    },
  ["8bitshiftreg"] = {
      name = "8-bit Shift Register", type = "Advanced Component", iec = true,
      image = "8bitshiftreg.png", imageOffset = 23,
      nodes = { inputs = {right = "CLR", top = "     P1-P8\nCLK  SLI  ¦  SRI   ", topo = 10, left = "S1\nS2"},
                outputs = {bottom = "   Q1-Q8", boto = 18} }, nodeOffset = 23,
      desc = "An 8-bit Shift Register. See the Manual for more info. If its Enable ^#6868c9;E^white; Input is wired and false, it holds its Outputs and ignores the Clock (Clear still works).",
      descOffset = 26,
      manualPage = 31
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
      desc = "A 4-to-2 Priority Encoder. Takes the highest set Data ^#6868c9;D1-4^white; Input to determine the total binary value of its ^#cc6464;Q1-2^white; Outputs. If no Inputs are true, the Outputs remain unchanged. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8to3encoder"] = {
      name = "8-to-3 Encoder", type = "Advanced Component", iec = true,
      image = "8to3encoder.png", imageOffset = 8,
      nodes = { inputs = {top = "D1 to D8", topo = 18}, outputs = {bottom = "  Q1 Q2 Q3", boto = 15} }, nodeOffset = 6,
      desc = "A 8-to-3 Priority Encoder. Takes the highest set Data ^#6868c9;D1-8^white; Input to determine the total binary value of its ^#cc6464;Q1-3^white; Outputs. If no Inputs are true, the Outputs remain unchanged. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["16to4encoder"] = {
      name = "16-to-4 Encoder", type = "Advanced Component", iec = true,
      image = "16to4encoder.png", imageOffset = 8,
      nodes = { inputs = {top = "D1 to D16", topo = 18}, outputs = {bottom = "  Q1 to Q4", boto = 15} }, nodeOffset = 6,
      desc = "A 16-to-4 Priority Encoder. Takes the highest set Data ^#6868c9;D1-16^white; Input to determine the total binary value of its ^#cc6464;Q1-4^white; Outputs. If no Inputs are true, the Outputs remain unchanged. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4bitsynccounter"] = {
      name = "4-bit Sync. Counter", type = "Advanced Component", iec = true,
      image = "4bitsynccounter.png", imageOffset = 8,
      nodes = { inputs = { bottom = "Min/Max  D/Clk", boto = 15, left = "Set\nS4\nto\nS1" },
                outputs = { top = "      B-out/C-out", topo = 18, right = "Q4\nto\nQ1" } }, nodeOffset = 6,
      desc = "A 4-bit Synchronous Counter. When ^#6868c9;Clk^white; changes to high, adds or subtracts one to/from its outputs total binary value, subtracting if ^#6868c9;D^white; is high. Min/max and output initial state can also be set. If its Enable ^#6868c9;E^white; Input is wired and false, the count is frozen; Master Reset ^#6868c9;MR^white; returns it to its minimum.",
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
      desc = "A 4-bit Magnitude Comparator. Compares the A and B nibble Inputs to determine which is higher or if they are equal. Can be cascaded to compare longer bit words. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 15,
      large = 3
  },
  ["2to4splitter"] = {
      name = "2-to-4 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      image = "2to4splitter.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D2", boto = 10}, outputs = {top = "A1-A2  B1-B2", topo = 13} }, nodeOffset = 6,
      desc = "Copies each Data ^#6868c9;D1-2^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4to8splitter"] = {
      name = "4-to-8 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      image = "4to8splitter.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D4", boto = 10}, outputs = {top = "A1-A4  B1-B4", topo = 13} }, nodeOffset = 6,
      desc = "Copies each Data ^#6868c9;D1-4^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["6to12splitter"] = {
      name = "6-to-12 Signal Bus Splitter", type = "Advanced Component", iec = true, printed = true,
      image = "6to12splitter.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D6", boto = 10}, outputs = {top = "A1-A6  B1-B6", topo = 13} }, nodeOffset = 6,
      desc = "Copies each Data ^#6868c9;D1-6^white; Input to two Outputs: ^#6868c9;D1^white; drives ^#cc6464;A1^white; and ^#cc6464;B1^white;, ^#6868c9;D2^white; drives ^#cc6464;A2^white; and ^#cc6464;B2^white;, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4to2combiner"] = {
      name = "4-to-2 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      image = "4to2combiner.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A2  B1-B2", boto = 10}, outputs = {top = "Q1 to Q2", topo = 13} }, nodeOffset = 6,
      desc = "ORs each pair of its ^#6868c9;A1-2^white; and ^#6868c9;B1-2^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8to4combiner"] = {
      name = "8-to-4 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      image = "8to4combiner.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A4  B1-B4", boto = 10}, outputs = {top = "Q1 to Q4", topo = 13} }, nodeOffset = 6,
      desc = "ORs each pair of its ^#6868c9;A1-4^white; and ^#6868c9;B1-4^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["12to6combiner"] = {
      name = "12-to-6 Signal Bus Combiner", type = "Advanced Component", iec = true, printed = true,
      image = "12to6combiner.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A6  B1-B6", boto = 10}, outputs = {top = "Q1 to Q6", topo = 13} }, nodeOffset = 6,
      desc = "ORs each pair of its ^#6868c9;A1-6^white; and ^#6868c9;B1-6^white; Inputs: ^#cc6464;Q1^white; is true if ^#6868c9;A1^white; or ^#6868c9;B1^white; is true, ^#cc6464;Q2^white; if ^#6868c9;A2^white; or ^#6868c9;B2^white; is, and so on. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4bitinterleaver"] = {
      name = "4-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      image = "4bitinterleaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A2  B1-B2", boto = 10, left = "M"}, outputs = {top = "Q1 to Q4", topo = 13} }, nodeOffset = 6,
      desc = "Weaves its ^#6868c9;A1-2^white; and ^#6868c9;B1-2^white; Inputs together on ^#cc6464;Q1-4^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8bitinterleaver"] = {
      name = "8-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      image = "8bitinterleaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A4  B1-B4", boto = 10, left = "M"}, outputs = {top = "Q1 to Q8", topo = 13} }, nodeOffset = 6,
      desc = "Weaves its ^#6868c9;A1-4^white; and ^#6868c9;B1-4^white; Inputs together on ^#cc6464;Q1-8^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["12bitinterleaver"] = {
      name = "12-bit Signal Bus Interleaver", type = "Advanced Component", iec = true, printed = true,
      image = "12bitinterleaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A1-A6  B1-B6", boto = 10, left = "M"}, outputs = {top = "Q1 to Q12", topo = 13} }, nodeOffset = 6,
      desc = "Weaves its ^#6868c9;A1-6^white; and ^#6868c9;B1-6^white; Inputs together on ^#cc6464;Q1-12^white;. With Mode ^#6868c9;M^white; high or unwired the order is A1 B1 A2 B2..., with ^#6868c9;M^white; low it is B1 A1 B2 A2... An Unweaver set to the same Mode undoes it. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4bitreverser"] = {
      name = "4-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      image = "4bitreverser.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D4", boto = 10}, outputs = {top = "Q1 to Q4", topo = 13} }, nodeOffset = 6,
      desc = "Sends its Data ^#6868c9;D1-4^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D4^white;, ^#cc6464;Q4^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8bitreverser"] = {
      name = "8-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      image = "8bitreverser.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D8", boto = 10}, outputs = {top = "Q1 to Q8", topo = 13} }, nodeOffset = 6,
      desc = "Sends its Data ^#6868c9;D1-8^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D8^white;, ^#cc6464;Q8^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["12bitreverser"] = {
      name = "12-bit Signal Bus Reverser", type = "Advanced Component", iec = true, printed = true,
      image = "12bitreverser.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D12", boto = 10}, outputs = {top = "Q1 to Q12", topo = 13} }, nodeOffset = 6,
      desc = "Sends its Data ^#6868c9;D1-12^white; Inputs out in reverse order: ^#cc6464;Q1^white; is ^#6868c9;D12^white;, ^#cc6464;Q12^white; is ^#6868c9;D1^white;. A second Reverser puts them back. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4bitunweaver"] = {
      name = "4-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      image = "4bitunweaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D4", boto = 10, left = "M"}, outputs = {top = "A1-A2  B1-B2", topo = 13} }, nodeOffset = 6,
      desc = "Separates woven Data ^#6868c9;D1-4^white; Inputs back onto ^#cc6464;A1-2^white; and ^#cc6464;B1-2^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8bitunweaver"] = {
      name = "8-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      image = "8bitunweaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D8", boto = 10, left = "M"}, outputs = {top = "A1-A4  B1-B4", topo = 13} }, nodeOffset = 6,
      desc = "Separates woven Data ^#6868c9;D1-8^white; Inputs back onto ^#cc6464;A1-4^white; and ^#cc6464;B1-4^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["12bitunweaver"] = {
      name = "12-bit Signal Bus Unweaver", type = "Advanced Component", iec = true, printed = true,
      image = "12bitunweaver.png", imageOffset = 8,
      nodes = { inputs = {bottom = "D1 to D12", boto = 10, left = "M"}, outputs = {top = "A1-A6  B1-B6", topo = 13} }, nodeOffset = 6,
      desc = "Separates woven Data ^#6868c9;D1-12^white; Inputs back onto ^#cc6464;A1-6^white; and ^#cc6464;B1-6^white;. With Mode ^#6868c9;M^white; high or unwired it reads A1 B1 A2 B2..., with ^#6868c9;M^white; low it reads B1 A1 B2 A2... It undoes an Interleaver set to the same Mode. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["3bitparitygen"] = {
      name = "3-bit Parity Generator", type = "Advanced Component", iec = true, printed = true,
      image = "3bitparitygen.png", imageOffset = 8,
      nodes = { inputs = {left = "A\nB\nC"}, outputs = {right = "EP\n\nOP"} }, nodeOffset = 6,
      desc = "Counts its ^#6868c9;A-C^white; Data Inputs. If an odd number are true, the Even Parity Bit ^#cc6464;EP^white; is true and the Odd Parity Bit ^#cc6464;OP^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["7bitparitygen"] = {
      name = "7-bit Parity Generator", type = "Advanced Component", iec = true, printed = true,
      image = "7bitparitygen.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A to G", boto = 15}, outputs = {top = "EP      OP", topo = 18} }, nodeOffset = 6,
      desc = "Counts its ^#6868c9;A-G^white; Data Inputs. If an odd number are true, the Even Parity Bit ^#cc6464;EP^white; is true and the Odd Parity Bit ^#cc6464;OP^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["4bitparitycheck"] = {
      name = "4-bit Parity Checker", type = "Advanced Component", iec = true, printed = true,
      image = "4bitparitycheck.png", imageOffset = 8,
      nodes = { inputs = {left = "A\nB\nC\nP"}, outputs = {right = "EPE\n\nOPE"} }, nodeOffset = 6,
      desc = "Checks ^#6868c9;A-C^white; Data Inputs against the Parity ^#6868c9;P^white; Input. If an odd number of all its Inputs are true, the Even Parity Error ^#cc6464;EPE^white; Output is true and Odd Parity Error ^#cc6464;OPE^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
      large = 3
    },
  ["8bitparitycheck"] = {
      name = "8-bit Parity Checker", type = "Advanced Component", iec = true, printed = true,
      image = "8bitparitycheck.png", imageOffset = 8,
      nodes = { inputs = {bottom = "A to G  P", boto = 15}, outputs = {top = "EPE     OPE", topo = 18} }, nodeOffset = 6,
      desc = "Checks ^#6868c9;A-G^white; Data Inputs against the Parity ^#6868c9;P^white; Input. If an odd number of all its Inputs are true, the Even Parity Error ^#cc6464;EPE^white; Output is true and Odd Parity Error ^#cc6464;OPE^white; is false; if an even number (or none) are true, it is the other way round. If its Enable ^#6868c9;E^white; Input is wired and false, all Outputs are false.",
      descOffset = 12,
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

