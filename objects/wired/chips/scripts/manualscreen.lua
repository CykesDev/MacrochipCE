function initManual(page,previous)
  self.previous = previous
  if SUI.screen["manual"] ~= nil then
    SUI.screen["manual"].element.manual.currentpage = page or 1
    return
  end
  local di = self.iec and ":iec" or ":default"
  local w,h = (self.pane.width-400)/2, (self.pane.height-250)/2
  self.screen = "manual"
  SUI.addElement("manual",{
    totalpages = 36, currentpage = 1, zLevel = 1, pos = {0,0},
    texts = {
      { text = "^shadow;MACROCHIP USERS MANUAL", pos = {200+w,230+h}, hAnchor = "mid", vAnchor = "top", size = 12, color = "white", zLevel = 1 }
    }
  })
  -- CONTENTS
  SUI.addElement("Title",{
    parent = "manual", page = 1, zLevel = 1,
    texts = {
      { text = "^shadow;CONTENTS\n"..
               "Introduction\n"..
               "Macrochip Nodes\n"..
               "Components\n"..
               "Advanced Components\n"..
               "Wiring\n"..
               "Labels\n"..
               "Deleting",
               pos = {133+w,184+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 1 },
      { text = "^shadow;\n1.\n2.\n3.\n4.\n5.\n6.\n7.",
               pos = {113+w,184+h}, hAnchor = "right", vAnchor = "top", size = 9, color = "white", zLevel = 1 },
    }
  })
  SUI.addElement(">Introduction", {
    parent = "manual", page = 1, zLevel = 2, pos = {93+w,163+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Macrochip Nodes",{
    parent = "manual", page = 1, zLevel = 2, pos = {93+w,151.5+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Components", {
    parent = "manual", page = 1, zLevel = 2, pos = {93+w,140+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Advanced Components",{
    parent = "manual", page = 1, zLevel = 2, pos = {92.5+w,128.5+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Wiring",{
    parent = "manual", page = 1, zLevel = 2, pos = {93+w,116.5+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Labels",{
    parent = "manual", page = 1, zLevel = 2, pos = {93+w,105+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Deleting", {
    parent = "manual", page = 1,  zLevel = 2, pos = {93+w,93+h},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {20,-2}}}},
    mouseOver = {0,0,220,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  SUI.addElement(">Exit", {
    parent = "manual", page = 1, zLevel = 2, pos = {100+w,14+h},
    texts = {{ text = "^shadow;[X] Exit Manual",
               offset = {100,0}, hAnchor = "mid", vAnchor = "bottom", size = 9, color = {160,0,0}, hovercolor = "red", zLevel = 2 }},
    mouseOver = {0,0,200,11},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  -- RETURN TO CONTENTS
  SUI.addElement(">Return to Contents",{
    parent = "manual", notpage = 1, zLevel = 2, pos = {100+w,14+h},
    texts = {{ text = "^shadow;Return to Contents",
               offset = {100,0}, hAnchor = "mid", vAnchor = "bottom", size = 9, color = "darkcyan", hovercolor = "cyan", zLevel = 2 }},
    mouseOver = {0,0,200,15},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  -- PREVIOUS PAGE
  SUI.addElement(">Previous Page",{
    parent = "manual", notpage = 1, zLevel = 2, pos = {18+w,13+h},
    texts = {{ text = "^shadow;Previous Page",
               offset = {20,3}, hAnchor = "left", vAnchor = "bottom", size = 8, color = "darkcyan", hovercolor = "cyan", zLevel = 2 }},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_left.png", offset = {78,0}}}},
    mouseOver = {0,0,100,15},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  -- NEXT PAGE
  SUI.addElement(">Next Page",{
    parent = "manual", notpage = 36, zLevel = 2, pos = {283+w,13+h},
    texts = {{ text = "^shadow;Next Page",
               offset = {65,3}, hAnchor = "right", vAnchor = "bottom", size = 8, color = "darkcyan", hovercolor = "cyan", zLevel = 2 }},
    images = {{ png = self.dir.."manual/blank.png", scale = 1, zLevel = 3, hover = { png = self.dir.."board/arrow_right.png", offset = {7,0}}}},
    mouseOver = {0,0,100,15},
    sounds = { click = "/sfx/interface/keypad_press.ogg" }
  })
  -- 1. INTRODUCTION
  SUI.addElement("Introduction",{
    parent = "manual", page = 2, zLevel = 1,
    images = {{ png = self.dir.."manual/macrochip.png", pos = {200+w,175+h}, centered = true, scale = 2, zLevel = 2 }},
    texts = {
      { text = "^shadow;1. Introduction",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Welcome! This is a guide to the Macrochip and some of its features.\n\n"..
               "The Macrochip allows virtual circuits to be designed within the its console which take\n"..
               "incoming signals from outside wireless devices that have been connected to its ^#6868c9;Input^white;\n"..
               "nodes and then evalutates its circuit, transmitting the results from its own ^#cc6464;Output^white;\n"..
               "nodes to other devices that have been connected to it.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- 2. MACROCHIP NODES
  SUI.addElement("Macrochip Nodes",{
    parent = "manual", page = 3, zLevel = 1,
    images = {
               { png = self.dir.."manual/macrochipnodes.png", pos = {200+w,175+h}, centered = true, scale = 2, zLevel = 2 },
               { png = self.dir.."tooltips/maininput.png", pos = {130+w,175+h}, centered = true, zLevel = 2 },
               { png = self.dir.."tooltips/mainoutput.png", pos = {270+w,175+h}, centered = true, zLevel = 2 }
             },
    texts = {
      { text = "^shadow;2. Macrochip Nodes",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A number of components are available for building the virtual circuit with the Macrochip,\n"..
               "from basic Logic Gates such NOT, OR and AND, to other more advanced components such as\n"..
               "Timers, Flip-Flops, Multiplexers and more.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  SUI.addElement("p.4",{
    parent = "manual", page = 4, zLevel = 1,
    images = {
               { png = self.dir.."manual/macrochipnodes.png", pos = {200+w,175+h}, centered = true, scale = 2, zLevel = 2 },
               { png = self.dir.."tooltips/maininput.png", pos = {130+w,175+h}, centered = true, zLevel = 2 },
               { png = self.dir.."tooltips/mainoutput.png", pos = {270+w,175+h}, centered = true, zLevel = 2 }
             },
    texts = {
      { text = "^shadow;Main Input/Outputs",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The two most vital components for properly utilizing a Macrochip however are the\n"..
               "^#6868c9;Main Input^white; and ^#cc6464;Main Output^white;, which are assigned to the Macrochips external nodes and\n"..
               "allow it to receive and send signals from and to other devices.\n\n"..
               "Remote Macrochips however have only a single input node so are, as their name implies,\n"..
               "heavily reliant on ^#6868c9;Remote Inputs^white; and ^#cc6464;Remote Outputs^white; components for their own\n"..
               "connectivity to other devices.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  SUI.addElement("p.5",{
    parent = "manual", page = 5, zLevel = 1,
    images = {{ png = self.dir.."manual/macrochipnodesnumbers.png", pos = {200+w,185+h}, scale = 0.5, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;When placing either a ^#6868c9;Main Input^white; or ^#cc6464;Main Output^white; on the virtual circuit, it corresponds\n"..
               "to one of the Macrochips external nodes, as shown on the diagram above. You can cycle\n"..
               "through available nodes using the ^green;[+]^white; and ^green;[-]^white; keys or with ^green;(Shift+) Right Mouse Button^white;.\n\nYou can also change the designated node on either of those components after they\n"..
               "have been placed in the same way whilst in Inspect mode ^green;[N]^white;.\n\n"..
               "Additionally, you can change the wire color with ^green;[,]^white; and ^green;[.]^white; keys.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  SUI.addElement("p.6",{
    parent = "manual", page = 6, zLevel = 1,
    images = {
               { png = self.dir.."tooltips/remoteinput.png", pos = {150+w,175+h}, centered = true, zLevel = 2 },
               { png = self.dir.."tooltips/remoteoutput.png", pos = {250+w,175+h}, centered = true, zLevel = 2 }
             },
    texts = {
      { text = "^shadow;Remote Input/Outputs",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Connections using ^#6868c9;Remote Input^white; and ^#cc6464;Remote Output^white; components can be established to\n"..
               "specialized Remote Input and Output objects.  You can cycle thru detected Remote\n"..
               "names using either the ^green;[+]^white; and ^green;[-]^white; keys or via the ^green;(Shift+) Right Mouse Button^white;, and in\n"..
               "a similar fashion once placed whilst over them in Inspect mode ^green;[N]^white;.\n\n"..
               "Hold down ^green;Alt^white; to be able to cycle thru detected Category names.\n\n"..
               "Remote Input and Output objects have a randomly generated name, which you can change\n"..
               "by interacting with them. Likewise you can give them a Category name which can include\n"..
               "dividing ^cyan;/^white;'s for subcategories.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  SUI.addElement("p.7",{
    parent = "manual", page = 7, zLevel = 1,
    images = {
               { png = self.dir.."tooltips/multiremoteinput.png", pos = {150+w,175+h}, centered = true, zLevel = 2 },
               { png = self.dir.."tooltips/multiremoteoutput.png", pos = {250+w,175+h}, centered = true, zLevel = 2 }
             },
    texts = {
      { text = "^shadow;Multiremote Input/Outputs",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Connections to multiple Remote Input and Outputs can be made with these components.\n"..
               "They receive or send from any detected Remote node Object which matches the given\n"..
               "Name and Category, including subcategories. These can be cycled through in the same\n"..
               "way as with Remote Node components.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- 3. COMPONENTS
  SUI.addElement("3. Components",{
    parent = "manual", page = 8, zLevel = 1,
    images = {{ png = self.dir.."board/componenticon.png:selected", pos = {200+w,180+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;3. Components",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Pressing the ^green;[C]^white; key or clicking on the Component menu icon both activate Component\n"..
               "mode and open (or close) the Components meun, from which you can select the various\n"..
               "components that are available for placing on the Macrochip circuit.\n\n"..
               "The majority of components can also be rotated with the ^green;PageUp^white; and ^green;PageDown^white; keys.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  SUI.addElement("p.9",{
    parent = "manual", page = 9, zLevel = 1,
    images = {{ png = self.dir.."manual/logicgates.png", pos = {200+w,175+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Logic Gates",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Logic gates form the majority of the basic components available for the Macrochip virtual\n"..
               "virtual circuit: AND, OR, NOT, NAND, NOR, XOR, XNOR and BUFFER.\n\n"..
               "Once you have placed a logic gate, you can cycle it through alternate types whilst in\n"..
               "Inspect mode ^green;[N]^white; whilst hovering over the component by using either the ^green;[+]^white; and ^green;[-]^white;\n"..
               "keys or with ^green;(Shift+) Right Mouse Button^white;.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- 4. ADVANCED COMPONENTS
  SUI.addElement("p.10",{
    parent = "manual", page = 10, zLevel = 1,
    images = {{ png = self.dir.."manual/advancedcomponents.png", pos = {200+w,150+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;4. Advanced Components",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A number of more advanced components are also available for use on the virtual circuit.\n"..
               "Some of these are too complicated to detail fully on their tooltips, so they are\n"..
               "explained more clearly within this chapter.\n",
               pos = {38+w,100+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Timer
  SUI.addElement("p.11",{
    parent = "manual", page = 11, zLevel = 1,
    images = {{ png = self.dir.."tooltips/timer.png", pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Timer",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The Timer alternates a high and low signal from its ^#cc6464;Q^white; Output whilst it has a high signal\n"..
               "to its ^#6868c9;Enable (E)^white; Input (which defaults to high if there are no connections.)\n\n"..
               "A high signal to the ^#6868c9;Pause (P)^white; Input pauses the Timer as long as the high input is\n"..
               "maintained.\n\n"..
               "A high signal to the ^#6868c9;Reset (R)^white; Input causes the Timer to be reset completely.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;^#6868c9;P\nR                   \nE                 ^#cc6464;Q\n^#6868c9;\n\n",
               pos = {200+w,168+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "white", zLevel = 2 }
    }
  })
  -- Delay
  SUI.addElement("p.12",{
    parent = "manual", page = 12, zLevel = 1,
    images = {{ png = self.dir.."tooltips/delay.png", pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Delay",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white",  zLevel = 2 },
      { text = "^shadow;The Delay receives changes on its ^#6868c9;A^white; Input, sendings them through to its ^#cc6464;Q^white; Output after\n"..
               "the specified interval has elapsed.\n\n"..
               "Both the Timer and Delay components can have varying intervals, which can be set before\n"..
               "placement by the ^green;(Shift+) Right Mouse Button^white; and the ^green;[+]^white; and ^green;[-]^white; keys.\n\n"..
               "You can similary change the interval of a placed Timer or Delay whilst hovering over them\n"..
               "whilst in Inspect mode ^green;[N]^white;.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white",  zLevel = 2 },
      { text = "^shadow;^#6868c9;A                 ^#cc6464;Q",
               pos = {200+w,168+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "white",  zLevel = 2 }
    }
  })
  -- T Flip-Flop
  SUI.addElement("p.13",{
    parent = "manual", page = 13, zLevel = 1,
    images = {{ png = self.dir.."tooltips/toggleflipflop.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;T Flip-Flop",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The T Flip-Flop is edge-triggered. Each time the ^#6868c9;Clock (C)^white; Input rises from low to high while\n"..
               "the ^#6868c9;Toggle (T)^white; Input is high, ^#cc6464;Q^white; switches to its opposite state, with ^#cc6464;Q'^white; always its inverse. If ^#6868c9;T^white; is\n"..
               "low at the edge, ^#cc6464;Q/Q'^white; keep their state.\n"..
               "\n"..
               "For a flip-flop that toggles while ^#6868c9;T^white; is low instead, add a NOT gate in front of ^#6868c9;T^white;.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high. Older chips have S and R unwired, which\n"..
               "changes nothing.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Data Flip-Flop
  SUI.addElement("p.14",{
    parent = "manual", page = 14, zLevel = 1,
    images = {{ png = self.dir.."tooltips/dataflipflop.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Data Flip-Flop",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The Data Flip-Flop is edge-triggered. Each time the ^#6868c9;Clock (C)^white; Input rises from low to high, the ^#6868c9;Data\n"..
               "(D)^white; Input level is copied to ^#cc6464;Q^white;, with ^#cc6464;Q'^white; its inverse. Between edges, ^#cc6464;Q/Q'^white; hold, whatever ^#6868c9;D^white; does.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- JK Flip-Flop
  SUI.addElement("p.15",{
    parent = "manual", page = 15, zLevel = 1,
    images = {{ png = self.dir.."tooltips/jkflipflop.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;JK Flip-Flop",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The JK Flip-Flop is edge-triggered. Each time the ^#6868c9;Clock (C)^white; Input rises from low to high, ^#6868c9;J^white; and ^#6868c9;K^white;\n"..
               "decide ^#cc6464;Q^white;: ^#6868c9;J^white; alone sets it high, ^#6868c9;K^white; alone sets it low, both together switch it to its opposite state,\n"..
               "and neither keeps it as it is. ^#cc6464;Q'^white; is always the inverse of ^#cc6464;Q^white;.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Basic SR Latch
  SUI.addElement("p.16",{
    parent = "manual", page = 16, zLevel = 1,
    images = {{ png = self.dir.."tooltips/basicsrlatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Basic SR Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;On the Basic SR Latch, a high ^#6868c9;Set (S)^white; Input sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, whilst a high ^#6868c9;Reset (R)^white; Input\n"..
               "sets ^#cc6464;Q^white; low and ^#cc6464;Q'^white; high. When both are low, ^#cc6464;Q/Q'^white; keep their state, so the latch remembers which of\n"..
               "the two was last high. It has no clock or enable.\n"..
               "\n"..
               "If both ^#6868c9;S^white; and ^#6868c9;R^white; are high, then ^#cc6464;Q/Q'^white; are both set low.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- SR Latch
  SUI.addElement("p.17",{
    parent = "manual", page = 17, zLevel = 1,
    images = {{ png = self.dir.."tooltips/srlatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;SR Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The SR Latch is a Basic SR Latch with an ^#6868c9;Enable (E)^white; Input. While ^#6868c9;E^white; is on (or unwired), a high ^#6868c9;S^white; sets\n"..
               "^#cc6464;Q^white; high and a high ^#6868c9;R^white; sets it low; while ^#6868c9;E^white; is off, both are ignored and ^#cc6464;Q/Q'^white; hold. This masks the Set\n"..
               "and Reset sensors outside a time window without extra gates.\n"..
               "\n"..
               "With ^#6868c9;S^white; and ^#6868c9;R^white; both high while ^#6868c9;E^white; is on, ^#cc6464;Q/Q'^white; are both low.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together, or ^#6868c9;E^white; turns off while both are high, they race, as on a real chip:\n"..
               "^#cc6464;Q^white; settles high or low at random, and now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Data Latch
  SUI.addElement("p.18",{
    parent = "manual", page = 18, zLevel = 1,
    images = {{ png = self.dir.."tooltips/datalatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Data Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The Data Latch is level-sensitive. While its ^#6868c9;Enable (E)^white; Input is on (or unwired), it is transparent:\n"..
               "^#cc6464;Q^white; follows ^#6868c9;Data (D)^white; at once, with ^#cc6464;Q'^white; its inverse. When ^#6868c9;E^white; turns off, ^#cc6464;Q^white; holds the last level of ^#6868c9;D^white; until\n"..
               "^#6868c9;E^white; turns on again. Use it where waiting for a clock edge would add delay.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- JK Latch
  SUI.addElement("p.19",{
    parent = "manual", page = 19, zLevel = 1,
    images = {{ png = self.dir.."tooltips/jklatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;JK Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The JK Latch is level-sensitive. While its ^#6868c9;Enable (E)^white; Input is on (or unwired), ^#6868c9;J^white; alone sets ^#cc6464;Q^white; high,\n"..
               "^#6868c9;K^white; alone sets it low, and neither holds it. With ^#6868c9;J^white; and ^#6868c9;K^white; both high, ^#cc6464;Q^white; flips on every evaluation of\n"..
               "the chip: an oscillator whose speed follows the chip's Update Delta, which stops and holds as soon\n"..
               "as ^#6868c9;E^white;, ^#6868c9;J^white; or ^#6868c9;K^white; goes low.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- T Latch
  SUI.addElement("p.20",{
    parent = "manual", page = 20, zLevel = 1,
    images = {{ png = self.dir.."tooltips/togglelatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;T Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The T Latch is level-sensitive. While its ^#6868c9;Toggle (T)^white; and ^#6868c9;Enable (E)^white; Inputs are both on (^#6868c9;E^white;\n"..
               "counts as on when unwired), ^#cc6464;Q^white; flips on every evaluation of the chip: a one-part blinker whose speed\n"..
               "follows the chip's Update Delta. When either turns off, ^#cc6464;Q^white; freezes at its last state.\n"..
               "\n"..
               "^#6868c9;Set (S)^white; and ^#6868c9;Reset (R)^white; are active high and override everything else: ^#6868c9;S^white; sets ^#cc6464;Q^white; high and ^#cc6464;Q'^white; low, ^#6868c9;R^white; sets\n"..
               "^#cc6464;Q^white; low and ^#cc6464;Q'^white; high, and both together set ^#cc6464;Q/Q'^white; both high.\n"..
               "\n"..
               "If ^#6868c9;S^white; and ^#6868c9;R^white; are released together they race, as on a real chip: ^#cc6464;Q^white; settles high or low at random, and\n"..
               "now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Earle Latch
  SUI.addElement("p.21",{
    parent = "manual", page = 21, zLevel = 1,
    images = {{ png = self.dir.."tooltips/earlelatch.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Earle Latch",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The Earle Latch is a Data Latch built from the hazard-free Earle circuit, driven by two enables that\n"..
               "should be opposites, ^#6868c9;E^white; and ^#6868c9;E'^white;. With ^#6868c9;E^white; high and ^#6868c9;E'^white; low it is transparent (^#cc6464;Q^white; follows ^#6868c9;D^white;); with ^#6868c9;E^white; low\n"..
               "and ^#6868c9;E'^white; high it holds.\n"..
               "\n"..
               "Its circuit is ^#cc6464;Q^white; = (^#6868c9;E^white; and ^#6868c9;D^white;) or (^#6868c9;E'^white; and ^#cc6464;Q^white;) or (^#6868c9;D^white; and ^#cc6464;Q^white;). When ^#6868c9;E^white; and ^#6868c9;E'^white; disagree, it misbehaves as\n"..
               "the real circuit does: both high, ^#6868c9;D^white; can set ^#cc6464;Q^white; but not clear it; both low, ^#6868c9;D^white; can clear ^#cc6464;Q^white; but not set\n"..
               "it.\n"..
               "\n"..
               "With only one of ^#6868c9;E^white; or ^#6868c9;E'^white; wired, the other counts as its inverse. With neither wired, the latch stays\n"..
               "closed and holds its value.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- SR Flip-Flop
  SUI.addElement("p.22",{
    parent = "manual", page = 22, zLevel = 1,
    images = {{ png = self.dir.."tooltips/srflipflop.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;SR Flip-Flop",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The SR Flip-Flop is edge-triggered. Each time the ^#6868c9;Clock (C)^white; Input rises from low to high, a high ^#6868c9;S^white;\n"..
               "sets ^#cc6464;Q^white; high, a high ^#6868c9;R^white; sets it low, and neither keeps it as it is. Between edges, ^#6868c9;S^white; and ^#6868c9;R^white; are\n"..
               "ignored, so the state only changes on the clock tick.\n"..
               "\n"..
               "^#6868c9;S^white; and ^#6868c9;R^white; both high at an edge is undefined on a real chip. Here they race: ^#cc6464;Q^white; settles high or low at\n"..
               "random, and now and then rings (^#cc6464;Q^white; and ^#cc6464;Q'^white; swap each tick) before it settles. Every later edge with\n"..
               "both high races again.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Earle Flip-Flop
  SUI.addElement("p.23",{
    parent = "manual", page = 23, zLevel = 1,
    images = {{ png = self.dir.."tooltips/earleflipflop.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Earle Flip-Flop",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The Earle Flip-Flop is edge-triggered on two complementary clocks, ^#6868c9;C^white; and ^#6868c9;C'^white;. It copies ^#6868c9;Data (D)^white; to ^#cc6464;Q^white;\n"..
               "only when ^#6868c9;C^white; rises and ^#6868c9;C'^white; falls on the same tick, so a skewed or glitching clock pair cannot trigger\n"..
               "it. If ^#6868c9;C^white; rises while ^#6868c9;C'^white; stays high, or ^#6868c9;C'^white; falls while ^#6868c9;C^white; stays low, nothing happens.\n"..
               "\n"..
               "With only one of ^#6868c9;C^white; or ^#6868c9;C'^white; wired, the other counts as its inverse. With neither wired, it never\n"..
               "triggers and ^#cc6464;Q^white; holds.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- Half Adder
  SUI.addElement("p.24",{
    parent = "manual", page = 24, zLevel = 1,
    images = {{ png = self.dir.."tooltips/halfadder.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Half Adder",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The half adder adds together the two binary bits from its ^#6868c9;A^white; and ^#6868c9;B^white; Inputs. It has two\n"..
               "Outputs, ^#cc6464;S (Sum)^white; and ^#cc6464;Carry (C)^white;.  The carry signal represents an overflow into the next\n"..
               "digit of a multi-digit addition.\n",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;^#6868c9;A                 ^#cc6464;S\n^#6868c9;B                 ^#cc6464;C",
               pos = {200+w,168+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "white", zLevel = 2 }
    }
  })
  -- Full Adder
  SUI.addElement("p.25",{
    parent = "manual", page = 25, zLevel = 1,
    images = {{ png = self.dir.."tooltips/fulladder.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Full Adder",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A full adder adds binary bits and accounts for values carried in as well as out.\n\n"..
               "This component adds together the incoming bits from its Inputs ^#6868c9;A^white;, ^#6868c9;B^white; and ^#6868c9;C-in^white;.\n\n"..
               "^#6868c9;A^white; and ^#6868c9;B^white; are the Adders operands, and ^#6868c9;C-in^white; is a bit carried in from the previous less\n"..
               "significant stage.\n\n"..
               "The full adder produces a two-bit output, ^#cc6464;C-out (Carry out)^white; and ^#cc6464;S (Sum)^white;.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;^#6868c9;        A               ^#cc6464;C-out\n^#6868c9;B                 \nC-in               ^#cc6464;S    ",
               pos = {200+w,168+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "white", zLevel = 2 }
    }
  })
  -- Half Subtractor
  SUI.addElement("p.26",{
    parent = "manual", page = 26, zLevel = 1,
    images = {{ png = self.dir.."tooltips/halfsubtractor.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Half Subtractor",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The half subtractor is used to perform subtraction of two bits.  It has two Inputs, the\n"..
               "minuend ^#6868c9;X^white; and the subtrahend ^#6868c9;Y^white;, and two Outputs, which are ^#cc6464;D (Difference)^white; and\n"..
               "^#cc6464;Borrow (B)^white;.  The borrow signal is set when the subtractor needs to borrow from\n"..
               "the next digit in a multi-digit subtraction.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;X\nY",
               pos = {175+w,168+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;D\nB",
               pos = {225+w,168+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 }
    }
  })
  -- Full Subtractor
  SUI.addElement("p.27",{
    parent = "manual", page = 27, zLevel = 1,
    images = {{ png = self.dir.."tooltips/fullsubtractor.png"..di, pos = {200+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Full Subtractor",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The full subtractor is used to perform subtraction of three Input bits. These are for the\n"..
               "minuend ^#6868c9;X^white;, subtrahend ^#6868c9;Y^white; and borrow in ^#6868c9;B-in^white;, whilst the Subtracters two Outputs are\n"..
               "^#cc6464;D (Difference)^white; and ^#cc6464;Borrow out (B-out)^white;.  Like the half subtractor, the borrow out signal\n"..
               "is set when the subtractor has to borrow from the next digit in a multi-digit subtraction.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;X\nY\nB-in",
               pos = {175+w,168+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;D\n\nB-out",
               pos = {225+w,168+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 }
    }
  })
  -- 4-to-1 Mux
  SUI.addElement("p.28",{
    parent = "manual", page = 28, zLevel = 1,
    images = {{ png = self.dir.."tooltips/4to1mux.png:default", pos = {200+w,163+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;4-to-1 Multiplexer",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A 4-to-1 Multiplexer sends to its ^#cc6464;Z^white; Output the level of one of its four left side Inputs.\n"..
               "The ^#6868c9;S2^white; and ^#6868c9;S1^white; Inputs are used to determine which of those four is read:\n"..
               "            ^#6868c9;S2/S1^white; = False/False: Read from the ^#6868c9;A^white; Input.\n"..
               "            ^#6868c9;S2/S1^white; = False/True: Read from the ^#6868c9;B^white; Input.\n"..
               "            ^#6868c9;S2/S1^white; = True/False: Read from the ^#6868c9;C^white; Input.\n"..
               "            ^#6868c9;S2/S1^white; = True/True: Read from the ^#6868c9;D^white; Input.",
               pos = {38+w,110+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;A\nB\nC\nD",
               pos = {170+w,165+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;S2 S1",
               pos = {200+w,123+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;Z",
               pos = {230+w,165+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 }
    }
  })
  -- 1-to-4 Demux
  SUI.addElement("p.29",{
    parent = "manual", page = 29, zLevel = 1,
    images = {{ png = self.dir.."tooltips/1to4demux.png:default", pos = {200+w,163+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;1-to-4 Demultiplexer",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A 1-to-4 Demultiplexer sends its ^#6868c9;I^white; Input level to one of its four rightside Outputs, using\n"..
               "the ^#6868c9;S2^white; and ^#6868c9;S1^white; Inputs to determine which of those is used:\n"..
               "            ^#6868c9;S2/S1^white; = False/False: Send to the ^#cc6464;O1^white; Output.\n"..
               "            ^#6868c9;S2/S1^white; = False/True: Send to the ^#cc6464;O2^white; Output.\n"..
               "            ^#6868c9;S2/S1^white; = True/False: Send to the ^#cc6464;O3^white; Output.\n"..
               "            ^#6868c9;S2/S1^white; = True/True: Send to the ^#cc6464;O4^white; Output.",
               pos = {38+w,110+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;I",
               pos = {170+w,165+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;S2 S1",
               pos = {200+w,123+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;O1\nO2\nO3\nO4",
               pos = {225+w,165+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 }
    }
  })
  -- Sync. Counter
  SUI.addElement("p.30",{
    parent = "manual", page = 30, zLevel = 1,
    images = {{ png = self.dir.."tooltips/4bitsynccounter.png"..di, pos = {250+w,183+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;4-bit Synchronous Counter",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;A 4-bit Synchronous Counter can be used to count up or down on a 4-bit binary number\n"..
               "(or nibble.)  Whenever it receives a high signal on its ^#6868c9;Clock (Clk)^white; Input, its adds one to its \n"..
               "^#cc6464;Q1-Q4^white; Outputs or subtracts one if its ^#6868c9;Down (D)^white; Input is high.  If this causes the count to\n"..
               "'wrap' from its minimum to its maximum or vice versa (initially set to 0 and 15) then it will\n"..
               "output to either its ^#cc6464;Carry Out (C-out)^white; Output or ^#cc6464;Borrow Out (B-out)^white; Output as appropriate.\n\n"..
               "It can also have its current output value set via the ^#6868c9;Set (S)^white; Input and its ^#6868c9;S1-S4^white; Inputs,\n"..
               "limited by its current minimum and maximum settings.  Likewise its Minimum and Maximum\n"..
               "wrap values can be set via its ^#6868c9;Minimum (Min)^white; and ^#6868c9;Maximum (Max)^white; Inputs alongside the ^#6868c9;S1-S4^white;\n"..
               "Inputs.  These are limited in range by the current opposing value, for example trying to\n"..
               "set Minimum to 12 when the Maximum is at 8 will result in the Minimum being set at 7 instead,\n"..
               "one less than the current Maximum.",
               pos = {38+w,140+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;B-out/C-out",
               pos = {260+w,208+h}, hAnchor = "mid", vAnchor = "mid", size = 8, color = "#cc6464", zLevel = 2 },
      { text = "^shadow;Set\nS4\nto\nS1",
               pos = {218+w,183+h}, hAnchor = "right", vAnchor = "mid", size = 8, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;Min/Max   D/Clk",
               pos = {250+w,157+h}, hAnchor = "mid", vAnchor = "mid", size = 8, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;Q4\nto\nQ1",
               pos = {283+w,183+h}, hAnchor = "left", vAnchor = "mid", size = 8, color = "#cc6464", zLevel = 2 }
    }
  })
  -- Shift Registers
  SUI.addElement("p.31",{
    parent = "manual", page = 31, zLevel = 1,
    images = {{ png = self.dir.."tooltips/4bitshiftreg.png"..di, pos = {147+w,168+h}, centered = true, zLevel = 2 },
              { png = self.dir.."tooltips/8bitshiftreg.png"..di, pos = {277+w,168+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;Shift Registers",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Two Universal Shift Registers are available: a 4-bit and an 8-bit.\n"..
               "Whenever the ^#6868c9;Clock (CLK)^white; Input of a Shift Register changes to true, it may shift the outputs\n"..
               "'left' or 'right' depending on its ^#6868c9;S1^white; and ^#6868c9;S2^white; Input states:\n"..
               "            ^#6868c9;S1/S2^white; = True/False: Shift left.\n"..
               "            ^#6868c9;S1/S2^white; = False/True: Shift right.\n"..
               "            ^#6868c9;S1/S2^white; = False/False: No change.\n"..
               "            ^#6868c9;S1/S2^white; = True/True: Load Parallel ^#cc6464;P1-P4/P8^white; Inputs.\n"..
               "If the ^#6868c9;Clear (CLR)^white; Input is true, then the outputs are reset to False. This is done before\n"..
               "the Clock signal is checked or ^#6868c9;P1-P4/P8^white; states are loaded.",
               pos = {38+w,130+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;S1\nS2",
               pos = {118+w,167+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;      P1-P4\nClk SLI ¦ SRI",
               pos = {150+w,201+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;Q1-Q4",
               pos = {155+w,140+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 },
      { text = "^shadow;CLR",
               pos = {175+w,167+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;S1\nS2",
               pos = {239+w,167+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;     P1-P8\nCLK  SLI  ¦  SRI   ",
               pos = {280+w,201+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;Q1-Q8",
               pos = {285+w,140+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 },
      { text = "^shadow;CLR",
               pos = {316+w,167+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 }
    }
  })
  -- ALU
  SUI.addElement("p.32",{
    parent = "manual", page = 32, zLevel = 1,
    images = {
      { png = self.dir.."tooltips/4bitALU.png", pos = {277+w,168+h}, centered = true, zLevel = 2 },
      { png = self.dir.."manual/ALUdatasheet.png", pos = {38+w,50+h}, scale = 0.5, zLevel = 2 }
    },
    texts = {
      { text = "^shadow;Arithmetic Logic Unit",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;The 4-bit ALU performs operations on\n"..
               "its two 4-bit Inputs, ^#6868c9;A^white; and ^#6868c9;B^white;.\n"..
               "The operation is chosen by its\n"..
               "^#6868c9;Select (S3 to S0)^white; Inputs, top to bottom,\n"..
               "and its ^#6868c9;Carry-in (Cn)^white; Input.\n"..
               "See the table on the left. In its\n"..
               "notation, an overscore means 'Not',\n"..
               "+ means 'Or', letters side by side\n"..
               "(AB) mean 'And', and a circled +\n"..
               "means 'Exclusive Or'.",
               pos = {217+w,112+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 },
      { text = "^shadow;A3\nto\nA0\n\nB3\nto\nB0",
               pos = {239+w,167+h}, hAnchor = "right", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;        A=B  G P  Cn+4",
               pos = {280+w,209+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;   M  S3-S0  Cn",
               pos = {285+w,125+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "#6868c9", zLevel = 2 },
      { text = "^shadow;F3\nto\nF0",
               pos = {316+w,167+h}, hAnchor = "left", vAnchor = "mid", size = 10, color = "#cc6464", zLevel = 2 }             
    }
  })
  -- 5. WIRING
  SUI.addElement("5. Wiring",{
    parent = "manual", page = 33, zLevel = 1,
    images = {{ png = self.dir.."board/wiringicon.png:selected.0", pos = {200+w,180+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;5. Wiring",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Of course, all the previous components would be useless without a means to connect.\n"..
                "your circuit all together.\n\n"..
               "By clicking on the Wire Mode menu icon or by pressing the ^green;[W]^white; key you enter wiring mode,\n"..
               "and can connect nodes on placed components in a fashion similar to wirable objects in\n"..
               "the world with the wiring tool function of the Matter Manipulator.\n\n"..
               "In addition you can place extra 'route' grey nodes as you place the wire by clicking on\n"..
               "an empty space on the virtual circuit board, and change the current wire color with the\n"..
               "^green;[-][+]^white; and ^green;[,][.]^white; keys.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- 6. LABELS
  SUI.addElement("^shadow;6. Labels",{
    parent = "manual", page = 34, zLevel = 1,
    images = {{ png = self.dir.."board/labelicon.png:selected", pos = {200+w,180+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;6. Labels",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;You can add labels to the virtual circuit board by first left clicking on the Label Mode menu\n"..
               "icon or by pressing the ^green;[L]^white; key.\n\n"..
               "The ^green;[-][+]^white; and ^green;[,][.]^white; keys allow you to change the labels size whilst you can cycle through\n"..
               "available colors with the ^green;(Shift+) Right Mouse Button^white;.\n\n"..
               "A left click will lets you type the label.  After hitting ^green;[Enter]^white; a final left click will place the\n"..
               "label onto the board at your chosen position.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- 7. DELETING
  SUI.addElement("7. Deleting",{
    parent = "manual", page = 35, zLevel = 1,
    images = {{ png = self.dir.."board/deleteicon.png:selected", pos = {200+w,180+h}, centered = true, zLevel = 2 }},
    texts = {
      { text = "^shadow;7. Deleting",
                pos = {38+w,210+h}, hAnchor = "left", vAnchor = "top", size = 9, color = "white", zLevel = 2 },
      { text = "^shadow;Clicking on the Delete menu icon or pressing the ^green;[Delete]^white; key will place you in Delete mode.\n\n"..
               "Left-clicking on a previously placed component will remove it from the virtual board,\n"..
               "unless you clicked on one of its nodes.\n\n"..
               "Left-clicking on a components node will delete all wires connected to that node, or if on\n"..
               "an intermediary grey node of a wire will delete that grey node.",
               pos = {38+w,150+h}, hAnchor = "left", vAnchor = "top", size = 7, color = "white", zLevel = 2 }
    }
  })
  -- CONTRIBUTORS
  SUI.addElement("Contributors",{
    parent = "manual", page = 36, zLevel = 2,
    texts = {{ text = "^shadow;With many thanks to the following...\n\n^orange;°^white; Chucklefish\nWinterbraid\nZoomah\nLoneSlider\nFevix",
                pos = {200+w,140+h}, hAnchor = "mid", vAnchor = "mid", size = 10, color = "white", zLevel = 4 }}
  })
  local UFOrow = 1
  SUI.addElement("UFO",{
    parent = "manual", page = 36, zLevel = 2, pos = {205+w,135+h}, offset = {0,0}, scale = 2, centered = true,
    images = {{ png = self.dir.."manual/ufo.png", offset = {0,0}, centered = true, scale = 2, zLevel = 4,
                anim = "loop", size = {27,20}, frames = 12, frameRow = UFOrow, fps = 24 }},
    mouseOver = {0,0,27,20},
    sounds = { click = "/sfx/gun/plasma_mp2.ogg" }
  })
  SUI.setScreen("manual")

--[[ -- part order info
  for i = 1, #SUI.screen["manual"].parts do
    sb.logInfo(i..": "..(SUI.screen["manual"].parts[i].elementName))
  end
--]]
end

function keyboardEvent.manual(key, shift, caps)
  if string.lower(key) == "x" or key == "F1" then
    SUI.focus = ""
    self.screen = "board"
    if self.action == "drag" then
      self.dragging = nil
      action(self.endDrag)
    end
    action(self.previous)
  end
  local currentpage, totalpages = SUI.screen["manual"].element.manual.currentpage, SUI.screen["manual"].element.manual.totalpages
  if key == "1" then currentpage = 2
    elseif key == "2" then currentpage = 3
    elseif key == "3" then currentpage = 5
    elseif key == "4" then currentpage = 10
    elseif key == "5" then currentpage = 33
    elseif key == "6" then currentpage = 34
    elseif key == "7" then currentpage = 35
  end
  if key == "pageup" or key == "pagedown" then
    currentpage = math.clamp(currentpage+(key == "pagedown" and 1 or -1),1,totalpages)
    if key == "pagedown" and currentpage == totalpages then self.ufoScore = 0 end
  end
  if SUI.screen["manual"].element.manual.currentpage ~= currentpage then
    pane.playSound("/sfx/interface/keypad_press.ogg", 0, 1)
    SUI.screen["manual"].element.manual.currentpage = currentpage
  end
end

function mouse.clickEvent.manual(position,button,buttonDown)
  -- left mouse button
  local currentpage, totalpages = SUI.screen["manual"].element.manual.currentpage, SUI.screen["manual"].element.manual.totalpages
  if button == 0 and buttonDown == true  and SUI.focus ~= "" then
    if SUI.focus == ">Exit" then
      self.screen = "board"
      action(self.previous)
    elseif SUI.focus == ">Return to Contents" then currentpage = 1
    elseif SUI.focus == ">Introduction" then currentpage = 2
    elseif SUI.focus == ">Macrochip Nodes" then currentpage = 3
    elseif SUI.focus == ">Components" then currentpage = 5
    elseif SUI.focus == ">Advanced Components" then currentpage = 10
    elseif SUI.focus == ">Wiring" then currentpage = 33
    elseif SUI.focus == ">Labels" then currentpage = 34
    elseif SUI.focus == ">Deleting" then currentpage = 35
    elseif SUI.focus == ">Previous Page" or SUI.focus == ">Next Page" then
      currentpage = math.clamp(currentpage+((SUI.focus == ">Next Page" and 1) or -1),1,totalpages)
      if SUI.focus == ">Next Page" and currentpage == totalpages then self.ufoScore = 0 end
    end
    if next(SUI.screen["manual"].element[SUI.focus].sounds) then
      local clickSound = SUI.screen["manual"].element[SUI.focus].sounds.click
      if clickSound then pane.playSound(clickSound, 0, 1) end
    end
    if SUI.focus == "UFO" then
      self.ufoScore = self.ufoScore + 10
      if self.ufoScore == 100000 then
        world.spawnItem("money",self.position,2500) self.ufoScore = 0
      elseif self.ufoScore%1000 == 0 then
        world.spawnItem("money",self.position,25)
      elseif self.ufoScore%250 == 0 then
        world.spawnItem("money",self.position,5)
      end
    end
  end
  SUI.screen["manual"].element.manual.currentpage = currentpage

  -- right mouse button
end

function drawManual()
  self.canvas:drawImage(self.dir.."manual/manual.png", {(self.pane.width-400)/2,(self.pane.height-250)/2}, 1)
  if SUI.screen["manual"].element.manual.currentpage == 35 then ufo() end
  SUI.drawScreen("manual")
  local currentpage = SUI.screen["manual"].element.manual.currentpage
  hobo.drawText("P. "..currentpage,(self.pane.width-400)/2+200,(self.pane.height-250)/2+4,"mid","bottom",8,"cyan")
  --hobo.drawText("Focus: "..SUI.focus, 228,7,"left","top",8,"red",{outline = "black",glow=4})
end

function ufo()
  local ufo = SUI.screen["manual"].element["UFO"]
  ufo.offset[1] = (math.sin(os.clock()*1.5)*125)-(math.cos(os.clock()*2)*25)
  ufo.offset[2] = (math.sin(os.clock()*2.5)*50)-(math.cos(os.clock()*3.5)*25)
  ufo.scale = 2 + math.sin(os.clock())
  local n = #SUI.screen["manual"].parts
  if (SUI.screen["manual"].parts[n].elementName == "UFO" and ufo.scale <= 1.4) or
     (SUI.screen["manual"].parts[n-1].elementName == "UFO" and ufo.scale > 1.4) then
    SUI.screen["manual"].parts[n-1], SUI.screen["manual"].parts[n] = SUI.screen["manual"].parts[n], SUI.screen["manual"].parts[n-1]
  end
  local w,h = (self.pane.width-400)/2, (self.pane.height-250)/2
  --{283+w,13+h}
  hobo.drawText(string.format("^shadow;Score: %05d",self.ufoScore),300+w,16+h,"left","bottom",8,"red")
end
