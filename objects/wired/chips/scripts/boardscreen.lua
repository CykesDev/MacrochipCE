function initBoard()
  self.screen = "board"
  self.key = "N/A"
  -- BOARD SCROLL ARROWS
  SUI.addElement("scroll_left",{
    zLevel = 1,pos = {2,(self.pane.height/2)-5},
    images = {{ png = self.dir.."board/arrow_left.png",offset = {-3,1},zLevel = 1 }},
    mouseOver = {0,0,8,13}
  })
  SUI.addElement("scroll_right",{
    zLevel = 1,pos = {self.pane.width-10,(self.pane.height/2)-5},
    images = {{ png = self.dir.."board/arrow_right.png",offset = {-4,1},zLevel = 1 }},
    mouseOver = {0,0,8,13}
  })
  SUI.addElement("scroll_down",{
    zLevel = 1,pos = {(self.pane.width/2)-8,1},
    images = {{ png = self.dir.."board/arrow_down.png",offset = {0,-3},zLevel = 1 }},
    mouseOver = {0,0,15,9}
  })
  SUI.addElement("scroll_up",{
    zLevel = 1,pos = {(self.pane.width/2)-8,self.pane.height-11},
    images = {{ png = self.dir.."board/arrow_up.png",offset = {0,-2},zLevel = 1 }},
    mouseOver = {0,0,15,12}
  })

  -- BOARD MODE ICONS
  SUI.addElement("placemode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/componenticon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","wiringmode","movemode","labelmode","inspectmode","deletemode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-45}
  })
  -- Sub-circuits: opens the list of Sub-Circuit Datasticks in the player's
  -- inventory (see drawSubCircuitMenu). Lit while the list is open.
  SUI.addElement("subcircuitmode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/subcircuiticon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "placemode","wiringmode","movemode","labelmode","inspectmode","deletemode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-83}
  })
  SUI.addElement("wiringmode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/wiringicon.png",
                 frames = { hover = true,selected = true,alts = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    alternate = 0,
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","placemode","movemode","labelmode","inspectmode","deletemode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-121}
  })
  SUI.addElement("movemode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/moveicon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","placemode","wiringmode","labelmode","inspectmode","deletemode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-159}
  })
  SUI.addElement("labelmode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/labelicon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","placemode","wiringmode","movemode","inspectmode","deletemode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-197}
  })
  SUI.addElement("inspectmode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/inspecticon.png",
                 frames = { hover = true,selected = true },
                 pos = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",pos = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","placemode","wiringmode","movemode","labelmode","deletemode","options" },
    selected = true,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-235}
  })
  SUI.addElement("deletemode",{
    zLevel = 1,pos = {0,0},
    images = {
               { png = self.dir.."board/deleteicon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadow.png",offset = {3,-3},zLevel = 1 }
             },
    mouseOver = {0,0,35,35},
    selectPeers = { "subcircuitmode","placemode","wiringmode","movemode","labelmode","inspectmode","options" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-46,self.pane.height-43},offset = {12,self.pane.height-273}
  })

  ---[[ OPTIONS ICON
  SUI.addElement("options",{
    zLevel = 1,pos = {0,0},window = "optionswindow",
    images = {
               { png = self.dir.."board/optionsicon.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},zLevel = 2 },
               { png = self.dir.."board/iconshadowsmall.png",offset = {2,-2},zLevel = 1 }
             },
    mouseOver = {0,0,18,18},
    selectPeers = { "subcircuitmode","placemode","wiringmode","movemode","labelmode","inspectmode","deletemode" },
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
    draggable = {7,10,self.pane.width-29,self.pane.height-27},offset = {self.pane.width-29,self.pane.height-27}
  })
  --]]
  -- POWER BUTTONS (below the Options gear): Power On, Pause, Power Off
  local powerButtons = {
    {name = "power_on", image = "poweronicon.png", state = "on", y = 49},
    {name = "power_pause", image = "pauseicon.png", state = "pause", y = 71},
    {name = "power_off", image = "powerofficon.png", state = "off", y = 93}
  }
  for _, button in ipairs(powerButtons) do
    local peers = {}
    for _, other in ipairs(powerButtons) do
      if other.name ~= button.name then peers[#peers + 1] = other.name end
    end
    SUI.addElement(button.name,{
      zLevel = 1,pos = {0,0},
      images = {
                 { png = self.dir.."board/"..button.image,
                   frames = { hover = true,selected = true },
                   offset = {0,0},zLevel = 2 },
                 { png = self.dir.."board/iconshadowsmall.png",offset = {2,-2},zLevel = 1 }
               },
      mouseOver = {0,0,18,18},
      selectPeers = peers,
      selected = (self.power or "on") == button.state,
      sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" },
      draggable = {7,10,self.pane.width-29,self.pane.height-button.y},offset = {self.pane.width-29,self.pane.height-button.y}
    })
  end
  -- EJECT BUTTONS (below the power buttons): Circuit Datastick (as E) and
  -- Sub-Circuit Datastick (as Shift+E). Shown pressed while held.
  local ejectButtons = {
    {name = "eject_vc", image = "ejectvcicon.png", y = 115},
    {name = "eject_sc", image = "ejectscicon.png", y = 137}
  }
  for _, button in ipairs(ejectButtons) do
    SUI.addElement(button.name,{
      zLevel = 1,pos = {0,0},
      images = {
                 { png = self.dir.."board/"..button.image,
                   frames = { hover = true,selected = true },
                   offset = {0,0},zLevel = 2 },
                 { png = self.dir.."board/iconshadowsmall.png",offset = {2,-2},zLevel = 1 }
               },
      mouseOver = {0,0,18,18},
      sounds = { hover = "/sfx/interface/hoverover_bumb.ogg" },
      draggable = {7,10,self.pane.width-29,self.pane.height-button.y},offset = {self.pane.width-29,self.pane.height-button.y}
    })
  end
  -- OPTIONS WINDOW
  SUI.addElement("optionswindow",{
    zLevel = 5,pos = {0,0},selection = "options",
    images = {
              { png = self.dir.."options/options.png",offset = {0,-10},zLevel = 3 },
              { png = self.dir.."components/and.png:default.0",offset = {18,87},scale = 0.5,zLevel = 4 },
              { png = self.dir.."components/and.png:iec.0",offset = {50,87},scale = 0.5,zLevel = 4 },
              { png = self.dir.."components/and.png:printed.0",offset = {82,87},scale = 0.5,zLevel = 4 },
             },
    texts = {
              { text = "OPTIONS",pos = {83,217},hAnchor = "mid",vAnchor = "mid",
                size = 16,color = "white",shadow = "black",zLevel = 4 },
              { text = "Enter new Circuit name here.",pos = {9,183},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Enable Wizard",pos = {19,128},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Grey Nodes",pos = {99,128},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Invisible",pos = {19,118},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Disguised",pos = {99,118},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Update Delta",pos = {41,157},hAnchor = "mid",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Rest Interval",pos = {121,157},hAnchor = "mid",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Component Icons",pos = {13,104},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Skin",pos = {131,104},hAnchor = "mid",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Editor Window Size",pos = {74,74},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Large",pos = {88,63},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Medium",pos = {88,53},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Small",pos = {88,43},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "Keys",pos = {124,63},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "US",pos = {138,53},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 },
              { text = "UK",pos = {138,43},hAnchor = "left",vAnchor = "bottom",
                size = 8,color = "gray",shadow = "black",shadowOffset = {0,-1},zLevel = 4 }
            },
    mouseOver = {0,0,162,242},visible = false,
    draggable = {7,15,self.pane.width-175,self.pane.height-235},
    offset = {(self.pane.width/2)-80,(self.pane.height/2)-112}
  })
  SUI.addElement("options_default",{
    selected = not (self and self.defaults and (self.defaults.iconstyle == 1 or self.defaults.iconstyle == 2)),
    parent = "optionswindow",zLevel = 6,pos = {8,91},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_iec", "options_printed" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_iec",{
    selected = (self and self.defaults and self.defaults.iconstyle == 1) or false,
    parent = "optionswindow",zLevel = 6,pos = {40,91},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_default", "options_printed" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_printed",{
    selected = (self and self.defaults and self.defaults.iconstyle == 2) or false,
    parent = "optionswindow",zLevel = 6,pos = {72,91},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_default", "options_iec" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_skin",{
    parent = "optionswindow",zLevel = 6,pos = {115,88},
    images = {{ png = self.dir.."options/skins.png",zLevel = 1 }},
    visible = false,
    selectedFrame = self.skin
  })
  SUI.addElement("options_skinleft",{
    parent = "optionswindow",zLevel = 6,pos = {105,89},
    images = {
               { png = self.dir.."options/arrowleft.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_skinright",{
    parent = "optionswindow",zLevel = 6,pos = {149,89},
    images = {
               { png     = self.dir.."options/arrowright.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  -- TIMING: update delta and rest interval, saved with the chip on ACCEPT
  SUI.addElement("options_delta",{
    parent = "optionswindow",zLevel = 6,pos = {15,145},
    images = {{ png = self.dir.."options/valuebox.png",zLevel = 1 }},
    texts = {
               { text = "",pos = {26,2},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},zLevel = 2 }
            },
    visible = false,
    text = ""
  })
  SUI.addElement("options_delta_left",{
    parent = "optionswindow",zLevel = 6,pos = {6,144},
    images = {
               { png = self.dir.."options/arrowleft.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_delta_right",{
    parent = "optionswindow",zLevel = 6,pos = {68,144},
    images = {
               { png = self.dir.."options/arrowright.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_rest",{
    parent = "optionswindow",zLevel = 6,pos = {95,145},
    images = {{ png = self.dir.."options/valuebox.png",zLevel = 1 }},
    texts = {
               { text = "",pos = {26,2},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},zLevel = 2 }
            },
    visible = false,
    text = ""
  })
  SUI.addElement("options_rest_left",{
    parent = "optionswindow",zLevel = 6,pos = {86,144},
    images = {
               { png = self.dir.."options/arrowleft.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_rest_right",{
    parent = "optionswindow",zLevel = 6,pos = {148,144},
    images = {
               { png = self.dir.."options/arrowright.png",
                 frames = { hover = true,selected = true },
                 zLevel = 1
               }
             },
    mouseOver = {0,0,8,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",click = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_circuitName",{
    parent = "optionswindow",zLevel = 6,pos = {82,196},
    texts = {
               { text = "<No circuit name assigned>",hAnchor = "mid",vAnchor = "bottom",
                 size = 10,color = "lightgray",shadow = "black",shadowOffset = {0,-1},zLevel = 1
               }
            },
    visible = false,
    text = "<No circuit name assigned>"
  })
  SUI.addElement("options_rename",{
    parent = "optionswindow",zLevel = 6,pos = {11,172},entry = "",maxLength = 24,
    texts = {
               { text = "",hint = "ENTER NEW NAME",pos = {0,0},hAnchor = "left",vAnchor = "bottom",
                 size = 8,color = {255,255,255},hovercolor = {204,204,255},
                 hintcolor = {112,112,112},hinthovercolor = {90,90,141},
                 zLevel = 2 }
            },
    visible = false,
    mouseOver = {0,0,139,8}
  })
  SUI.addElement("options_wizard",{
    selected = self.defaults.wizard,
    parent = "optionswindow",zLevel = 6,pos = {8,128},
    images = {
               { png = self.dir.."options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_greynodes",{
    selected = self.defaults.greynodes,
    parent = "optionswindow",zLevel = 6,pos = {88,128},
    images = {
               { png = self.dir.."options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_hide",{
    selected = self.hide,
    parent = "optionswindow",zLevel = 6,pos = {8,118},
    images = {
               { png = self.dir.."options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    selectPeers = { "options_camo" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_camo",{
    selected = self.camo,
    parent = "optionswindow",zLevel = 6,pos = {88,118},
    images = {
               { png = self.dir.."options/checkbox.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 pressedOffset = {1,-1},zLevel = 1 }
             },
    selectPeers = { "options_hide" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_winsize",{
    parent = "optionswindow",zLevel = 6,pos = {7,38},
    images = {{ png = self.dir.."options/winsize.png",zLevel = 1 }},
    selectedFrame = self.pane.width.."x"..self.pane.height,
    visible = false
  })
  SUI.addElement("options_winsize_large",{
    --selected = self.defaults.iec,
    parent = "optionswindow",zLevel = 6,pos = {74,63},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_winsize_small", "options_winsize_medium" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_winsize_medium",{
    --selected = self.defaults.iec,
    parent = "optionswindow",zLevel = 6,pos = {74,53},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_winsize_small", "options_winsize_large" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_winsize_small",{
    --selected = self.defaults.iec,
    parent = "optionswindow",zLevel = 6,pos = {74,43},
    images = {
               { png = self.dir.."options/radiobutton.png",
                 frames = { hover = true,selected = true,selectedHover = true },
                 zLevel = 1 }
             },
    selectPeers = { "options_winsize_medium", "options_winsize_large" },
    mouseOver = {0,0,9,9},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  -- keyboard layout for typing in the editor (see keyboard.layouts)
  for _, layout in ipairs({{"us", 53}, {"uk", 43}}) do
    SUI.addElement("options_keys_"..layout[1],{
      selected = (keyboard.layout or "us") == layout[1],
      parent = "optionswindow",zLevel = 6,pos = {124,layout[2]},
      images = {
                 { png = self.dir.."options/radiobutton.png",
                   frames = { hover = true,selected = true,selectedHover = true },
                   zLevel = 1 }
               },
      selectPeers = { layout[1] == "us" and "options_keys_uk" or "options_keys_us" },
      mouseOver = {0,0,9,9},visible = false,
      sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
    })
  end
  SUI.addElement("options_accept",{
    parent = "optionswindow",zLevel = 6,pos = {7,19},
    images = {
               { png = self.dir.."options/button.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},pressedOffset = {1,-1},zLevel = 1 }
             },
    texts = {
               { text = "ACCEPT",pos = {24,3},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},pressedOffset = {1,-1},zLevel = 2 }
            },
    mouseOver = {0,0,47,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  SUI.addElement("options_cancel",{
    parent = "optionswindow",zLevel = 6,pos = {107,19},
    images = {
               { png = self.dir.."options/button.png",
                 frames = { hover = true,selected = true },
                 offset = {0,0},pressedOffset = {1,-1},zLevel = 1 }
             },
    texts = {
               { text = "CANCEL",pos = {24,3},hAnchor = "mid",vAnchor = "bottom",
                 size = 8,color = "white",shadow = "black",shadowOffset = {0,-1},pressedOffset = {1,-1},zLevel = 2 },
            },
    mouseOver = {0,0,47,14},visible = false,
    sounds = { hover = "/sfx/interface/hoverover_bumb.ogg",select = "/sfx/interface/clickon_success.ogg" }
  })
  initComponentMenu()
  action("inspect")
  if self.readOnly then viewOnlyControls() end
  self.boardLoaded = true
  --sb.logInfo(SUI.table.dump(SUI.screen["board"].element))
end

-- Menu icon for component menu entry i, in the current icon style.
-- Only images with style variants (an iec or printed frame) take a frame
-- name; the others are single images, or already name their own frame.
function componentMenuImage(i)
  local item = self.compMenuItems[i]
  local comp = component[item.name]
  local style = self.defaults.iconstyle or (self.defaults.iec and 1 or 0)
  if item.tooltipArt then
    return "/objects/wired/chips/console/tooltips/"..item.image..":"
      ..(style == 2 and "printed" or style == 1 and "iec" or "default")
  end
  local image = "/objects/wired/chips/console/components/"..item.image
  local variant
  if style == 2 and comp.printed then
    variant = "printed"
  elseif style == 1 and comp.iec then
    variant = "iec"
  elseif comp.iec or comp.printed then
    variant = "default"
  end
  if variant then
    image = image..":"..variant.."."..(item.menuFrame or (item.rtr and "1" or "0"))
  end
  return image
end

-- Swap the menu icons to the current icon style without rebuilding the menu.
-- Options panel. Style settings (icon style, grey nodes, wizard, skin,
-- invisible and disguised) preview as they are clicked; the circuit name,
-- timing and window size only show in the panel. Nothing is saved until
-- Accept. Cancel, or closing the panel any other way, puts every setting back
-- as it was when the panel opened.
OPTION_DEFAULTS = {"iconstyle", "greynodes", "wizard", "keyboard"}

function copyDefaults(from)
  local copy = {}
  for key, value in pairs(self.defaults) do copy[key] = value end
  for _, key in ipairs(OPTION_DEFAULTS) do copy[key] = from[key] end
  return copy
end

function toggleOptions()
  if self.action == "options" then
    cancelOptions()
    return
  end
  SUI.toggleElement("options")
  SUI.toggleElement("optionswindow")
  self.oldAction = self.action
  self.oldName = self.circuitName
  self.optionsSnapshot = {skin = self.skin, hide = self.hide, camo = self.camo}
  for _, key in ipairs(OPTION_DEFAULTS) do self.optionsSnapshot[key] = self.defaults[key] end
  action("options")
end

function closeOptions()
  self.optionsSnapshot = nil
  SUI.screen.board.element["options_rename"].entry = ""
  SUI.editTextfield = nil
  SUI.toggleElement("options")
  SUI.toggleElement("optionswindow")
  if SUI.elementExists(self.oldAction.."mode") then SUI.selectElement(self.oldAction.."mode") end
  action(self.oldAction)
end

function acceptOptions()
  local snapshot = self.optionsSnapshot or {}
  local entry = SUI.screen.board.element["options_rename"].entry:match("^%s*(.-)%s*$")
  if entry ~= "" then self.newName = entry end
  if self.newName then
    self.circuitName = self.newName
    self.oldName = self.newName
    self.newName = nil
  end
  SUI.screen.board.element.options_circuitName.text = self.circuitName
  self.oldSize = self.newSize
  self.updateDelta, self.restInterval = self.newDelta, self.newRest
  self.previewRestUntil, self.previewCounter, self.previewAsleep = nil, 0, false
  -- only what changed: hide and camo also move the chip's disguise
  local data = {circuitName = self.circuitName, pane = self.newSize,
                updateDelta = self.updateDelta, restInterval = self.restInterval}
  if raiseFastComponents(self.updateDelta) then data.netlist = self.netlist end
  if self.skin ~= snapshot.skin then data.skin = self.skin end
  if self.hide ~= snapshot.hide then data.hide = self.hide end
  if self.camo ~= snapshot.camo then data.camo = self.camo end
  local defaultsChanged = false
  for _, key in ipairs(OPTION_DEFAULTS) do
    if self.defaults[key] ~= snapshot[key] then defaultsChanged = true end
  end
  closeOptions()
  if defaultsChanged then
    world.sendEntityMessage(player.id(),"setDefaults","macrochip",self.defaults)
  end
  saveData(data)
end

-- Timed components (marked timed = true in components.lua: Timer, Countdown
-- Timer, Delay) use the settings in TIMED_TICKS (circuitinfo.lua), and are
-- never faster than the update delta allows (see validInterval).
function clampInterval(name, interval, updateDelta)
  if not (component[name] and component[name].timed) then return interval end
  return validInterval(interval, updateDelta or self.updateDelta)
end

-- Starts a delay over after its interval changes (as its adjust arrows do).
function resetDelay(part)
  part.queueSize = delayQueueSize(part.interval)
  part.queue = string.rep("0", part.queueSize)
  part.index = 1
end

-- Moves every timed component onto a valid setting for this update delta
-- (raising any that are too fast). Returns whether any changed.
function raiseFastComponents(updateDelta)
  local raised = false
  for _, part in pairs(self.netlist) do
    if part.interval and component[part.name] and component[part.name].timed then
      local interval = validInterval(part.interval, updateDelta)
      if math.abs(interval - part.interval) > 1e-9 then
        part.interval = interval
        if part.name == "countdowntimer" then part.timer = math.min(part.timer or 0, interval) end
        if part.name == "timer" and (part.timer or 0) > interval then part.timer = 0 end
        if part.name == "delay" then resetDelay(part) end
        raised = true
      end
    end
  end
  -- the interval shown for the next component placed
  if self.interval then self.interval = validInterval(self.interval, updateDelta) end
  return raised
end

function cancelOptions()
  local snapshot = self.optionsSnapshot or {}
  local element = SUI.screen.board.element
  self.newName = nil
  self.circuitName = self.oldName
  element.options_circuitName.text = self.circuitName
  self.newSize = self.oldSize
  local size = self.oldSize or self.pane
  if size then
    local sizes = {[400] = "small", [500] = "medium", [600] = "large"}
    if sizes[size.width] then SUI.selectElement("options_winsize_"..sizes[size.width]) end
    element.options_winsize.selectedFrame = size.width.."x"..size.height
  end
  self.newDelta, self.newRest = self.updateDelta, self.restInterval
  showTiming()
  if snapshot.skin then
    self.skin = snapshot.skin
    element.options_skin.selectedFrame = self.skin
  end
  self.hide, self.camo = snapshot.hide, snapshot.camo
  element.options_hide.selected, element.options_camo.selected = self.hide or false, self.camo or false
  if self.defaults.iconstyle ~= snapshot.iconstyle then
    self.defaults.iconstyle = snapshot.iconstyle
    local radios = {[1] = "options_iec", [2] = "options_printed"}
    SUI.selectElement(radios[snapshot.iconstyle] or "options_default")
    refreshComponentMenu()
  end
  self.defaults.greynodes, self.defaults.wizard = snapshot.greynodes, snapshot.wizard
  self.defaults.keyboard = snapshot.keyboard
  keyboard.setLayout(self.defaults.keyboard)
  SUI.selectElement("options_keys_"..keyboard.layout)
  element.options_greynodes.selected = self.defaults.greynodes or false
  element.options_wizard.selected = self.defaults.wizard or false
  closeOptions()
end

function refreshComponentMenu()
  if not self.compMenuItems then return end
  local images = {}
  for i,item in ipairs(self.compMenuItems) do images[item.name] = componentMenuImage(i) end
  for _,part in ipairs(SUI.screen.board.parts) do
    local image = images[part.elementName]
    if image and part.png then
      part.png = image
      if part.hover then part.hover.png = image.."?border=2;00FF0088" end
      if part.inactive then part.inactive.png = image.."?multiply=77777780" end
    end
  end
end

function initComponentMenu()
  -- COMPONENT MENU
  SUI.addElement("componentmenu",{
    zLevel = 2,pos = {0,0},
    images = {{ png = self.dir.."components/compmenu.png",offset = {-1,-11},zLevel = 2 }},
    texts = {{ text = "COMPONENTS",offset = {157,219},hAnchor = "mid",vAnchor = "bottom",size = 10,color = "white",shadow = "black",zLevel = 3 }},
    mouseOver = {0,0,315,231},visible = false,
    draggable = {7,15,self.pane.width-326,self.pane.height-238},offset = {57,self.pane.height-249}
  })
  local compItems = {
    -- Positions come from the menu testbed (tools/compmenu_testbed.png, the
    -- menu at twice size, so the parts at full size): offset = frame left / 2 - 1,
    -- (484 - frame bottom) / 2 - 11, less any imageOffset.
    -- Inputs / Outputs
    -- (tooltipArt: the Main, Remote and Multi-Remote nodes show their tooltip
    -- pictures, one row per icon style, drawn with the line and signal as
    -- they appear in the menu)
    { name = "maininput",text = "Main Input",image = "maininput.png",offset = {5,199.5},tooltipArt = true },
    { name = "remoteinput",text = "Remote Input",image = "remoteinput.png",offset = {32.5,199.5},tooltipArt = true },
    { name = "multiremoteinput",text = "Multi-Remote Input",image = "multiremoteinput.png",offset = {60,199.5},tooltipArt = true },
    { name = "mainoutput",text = "Main Output",image = "mainoutput.png",offset = {5,182},tooltipArt = true },
    { name = "remoteoutput",text = "Remote Output",image = "remoteoutput.png",offset = {32.5,182},tooltipArt = true },
    { name = "multiremoteoutput",text = "Multi-Remote Output",image = "multiremoteoutput.png",offset = {60,182},tooltipArt = true },
    -- Buttons / Switches / Indicator
    { name = "button",text = "Button",image = "button.png",offset = {98,194.5},imageOffset = {0,-2.5} },
    { name = "buttonedge",text = "Edge Button",image = "buttonpulse.png",offset = {120.5,194.5},imageOffset = {0,-2.5} },
    { name = "switch",text = "Switch",image = "switch.png",offset = {142.5,194.5} },
    { name = "switchbank",text = "Switch Bank",image = "switchbank.png",offset = {160,194.5},imageOffset = {0,-7.5} },
    { name = "hexdisplay",text = "Hexadecimal Display",image = "hexdisplay.png",offset = {210,187} },
    { name = "indicator",text = "Indicator LED",image = "indicator.png",offset = {197.5,202} },
    -- (the Decimal Display's frame is 175 square with the art on top, so
    -- imageOffset drops the picture onto its button: 125 / 2 at half size)
    { name = "bcddisplay",text = "Decimal Display",image = "bcddisplay.png",offset = {225,187},imageOffset = {0,-62.5} },
    -- Logic Gates
    { name = "buffer",text = "BUFFER",image = "buffer.png",offset = {5,162},hoverOffset = {0,2.5} },
    { name = "and",text = "AND gate",image = "and.png",offset = {5,147},hoverOffset = {0,2.5} },
    { name = "or",text = "OR gate",image = "or.png",offset = {5,132},hoverOffset = {0,2.5} },
    { name = "xor",text = "XOR gate",image = "xor.png",offset = {5,117},hoverOffset = {0,2.5} },
    { name = "and3",text = "3-input AND gate",image = "and3.png",offset = {25,159.5} },
    { name = "or3",text = "3-input OR gate",image = "or3.png",offset = {25,139.5} },
    { name = "xor3",text = "3-input XOR gate",image = "xor3.png",offset = {25,119.5} },
    { name = "not",text = "NOT gate",image = "not.png",offset = {45,162},hoverOffset = {0,2.5} },
    { name = "nand",text = "NAND gate",image = "nand.png",offset = {45,147},hoverOffset = {0,2.5} },
    { name = "nor",text = "NOR gate",image = "nor.png",offset = {45,132},hoverOffset = {0,2.5} },
    { name = "xnor",text = "XNOR gate",image = "xnor.png",offset = {45,117},hoverOffset = {0,2.5} },
    { name = "nand3",text = "3-input NAND gate",image = "nand3.png",offset = {65,159.5} },
    { name = "nor3",text = "3-input NOR gate",image = "nor3.png",offset = {65,139.5} },
    { name = "xnor3",text = "3-input XNOR gate",image = "xnor3.png",offset = {65,119.5} },
    -- Tristate Buffers
    { name = "3statebufferhigh",text = "3-State Buffer (hi)",image = "3statebufferhigh.png",offset = {85,159.5} },
    { name = "3statebufferhighinverting",text = "3-State Buffer (hi-inv)",image = "3statebufferhighinverting.png",offset = {85,139.5} },
    { name = "3statebufferlow",text = "3-State Buffer (low)",image = "3statebufferlow.png",offset = {105,159.5} },
    { name = "3statebufferlowinverting",text = "3-State Buffer (low-inv)",image = "3statebufferlowinverting.png",offset = {105,139.5} },
    -- Randomizer / Timers / Edge parts
    { name = "randomizer",text = "Randomizer",image = "randomizer.png",menuFrame = "0.0",offset = {135,162} },
    { name = "timer",text = "Timer",image = "timer.png",menuFrame = "0.0",offset = {157.5,162} },
    { name = "delay",text = "Delay",image = "delay.png",offset = {137.5,144.5},hoverOffset = {0,2.5} },
    { name = "countdowntimer",text = "Countdown Timer",image = "countdowntimer.png",offset = {157.5,144.5},hoverOffset = {0,2.5} },
    { name = "edgedetector",text = "Edge Detector",image = "edgedetector.png",offset = {142.5,132} },
    { name = "edgeswitch",text = "Edge Switch",image = "edgeswitch.png",offset = {157.5,132} },
    -- Signal Bus parts
    { name = "4bitinterleaver",text = "4-bit Bus Interleaver",image = "4bitinterleaver.png",offset = {5,94.5},hoverOffset = {0,2.5} },
    { name = "4bitreverser",text = "4-bit Bus Reverser",image = "4bitreverser.png",offset = {5,74.5},hoverOffset = {0,2.5} },
    { name = "4bitunweaver",text = "4-bit Bus Unweaver",image = "4bitunweaver.png",offset = {5,54.5},hoverOffset = {0,2.5} },
    { name = "2to4splitter",text = "2-to-4 Bus Splitter",image = "2to4splitter.png",offset = {5,37},rtr = true },
    { name = "4to2combiner",text = "4-to-2 Bus Combiner",image = "4to2combiner.png",offset = {5,17},rtr = true },
    { name = "8bitinterleaver",text = "8-bit Bus Interleaver",image = "8bitinterleaver.png",offset = {27.5,94.5},hoverOffset = {0,2.5},rtr = true },
    { name = "8bitreverser",text = "8-bit Bus Reverser",image = "8bitreverser.png",offset = {27.5,74.5},hoverOffset = {0,2.5},rtr = true },
    { name = "8bitunweaver",text = "8-bit Bus Unweaver",image = "8bitunweaver.png",offset = {27.5,54.5},hoverOffset = {0,2.5},rtr = true },
    { name = "4to8splitter",text = "4-to-8 Bus Splitter",image = "4to8splitter.png",offset = {25,32},hoverOffset = {0,5},rtr = true },
    { name = "8to4combiner",text = "8-to-4 Bus Combiner",image = "8to4combiner.png",offset = {25,12},hoverOffset = {0,5},rtr = true },
    { name = "12bitinterleaver",text = "12-bit Bus Interleaver",image = "12bitinterleaver.png",offset = {57.5,89.5},hoverOffset = {0,7.5},rtr = true },
    { name = "12bitreverser",text = "12-bit Bus Reverser",image = "12bitreverser.png",offset = {57.5,69.5},hoverOffset = {0,7.5},rtr = true },
    { name = "12bitunweaver",text = "12-bit Bus Unweaver",image = "12bitunweaver.png",offset = {57.5,49.5},hoverOffset = {0,7.5},rtr = true },
    { name = "6to12splitter",text = "6-to-12 Bus Splitter",image = "6to12splitter.png",offset = {55,24.5},hoverOffset = {0,12.5},rtr = true },
    { name = "12to6combiner",text = "12-to-6 Bus Combiner",image = "12to6combiner.png",offset = {55,4.5},hoverOffset = {0,12.5},rtr = true },
    -- Latches / Flip-Flops
    { name = "srlatch",text = "Basic SR Latch",image = "basicsrlatch.png",offset = {117.5,104.5},hoverOffset = {0,5} },
    { name = "datalatch",text = "Data Latch",image = "datalatch.png",offset = {102.5,84.5},hoverOffset = {2.5,7.5} },
    { name = "dataflipflop",text = "Data Flip-Flop",image = "dataflipflop.png",offset = {130,87},hoverOffset = {0,5} },
    { name = "earlelatch",text = "Earle Latch",image = "earlelatch.png",offset = {105,69.5},hoverOffset = {0,2.5} },
    { name = "earleflipflop",text = "Earle Flip-Flop",image = "earleflipflop.png",offset = {130,69.5},hoverOffset = {0,2.5} },
    { name = "jklatch",text = "JK Latch",image = "jklatch.png",offset = {105,49.5},hoverOffset = {0,2.5} },
    { name = "jkflipflop",text = "JK Flip-Flop",image = "jkflipflop.png",offset = {130,49.5},hoverOffset = {0,2.5} },
    { name = "gatedsrlatch",text = "SR Latch",image = "srlatch.png",offset = {105,29.5},hoverOffset = {0,2.5} },
    { name = "srflipflop",text = "SR Flip-Flop",image = "srflipflop.png",offset = {130,29.5},hoverOffset = {0,2.5} },
    { name = "togglelatch",text = "T Latch",image = "togglelatch.png",offset = {105,12},hoverOffset = {0,5} },
    { name = "toggleflipflop",text = "T Flip-Flop",image = "toggleflipflop.png",offset = {130,12},hoverOffset = {0,5} },
    -- Encoders / Decoders
    { name = "4to2encoder",text = "4-to-2 Encoder",image = "4to2encoder.png",offset = {160,74.5},hoverOffset = {0,2.5},rtr = true },
    { name = "8to3encoder",text = "8-to-3 Encoder",image = "8to3encoder.png",offset = {185,74.5},hoverOffset = {0,2.5},rtr = true },
    { name = "16to4encoder",text = "16-to-4 Encoder",image = "16to4encoder.png",offset = {162.5,44.5},hoverOffset = {0,12.5},rtr = true },
    { name = "4to16decoder",text = "4-to-16 Decoder",image = "4to16decoder.png",offset = {162.5,24.5},hoverOffset = {0,12.5},rtr = true },
    { name = "2to4decoder",text = "2-to-4 Decoder",image = "2to4decoder.png",offset = {160,14.5},hoverOffset = {0,2.5},rtr = true },
    { name = "3to8decoder",text = "3-to-8 Decoder",image = "3to8decoder.png",offset = {185,12},hoverOffset = {0,5},rtr = true },
    -- Multiplexers / Demultiplexers
    { name = "mux4to1",text = "4-to-1 Multiplexer",image = "4to1mux.png",offset = {217.5,72},hoverOffset = {0,5},rtr = true },
    { name = "mux8to1",text = "8-to-1 Multiplexer",image = "8to1mux.png",offset = {217.5,42},hoverOffset = {0,15},rtr = true },
    { name = "mux",text = "2-to-1 Multiplexer",image = "2to1mux.png",offset = {247.5,77},rtr = true },
    { name = "demux1to8",text = "1-to-8 Demultiplexer",image = "1to8demux.png",offset = {217.5,22},hoverOffset = {0,15},rtr = true },
    { name = "demux1to4",text = "1-to-4 Demultiplexer",image = "1to4demux.png",offset = {217.5,12},hoverOffset = {0,5},rtr = true },
    { name = "demux",text = "1-to-2 Demultiplexer",image = "1to2demux.png",offset = {247.5,17},rtr = true },
    -- Memory / Registers / Counters
    { name = "16x4memory",text = "16x4 Memory Chip",image = "16x4memory.png",offset = {275,52},hoverOffset = {0,2.5} },
    { name = "4bitshiftreg",text = "4-bit Shift Register",image = "4bitshiftreg.png",offset = {200,149.5},hoverOffset = {0,5},rtr = true },
    { name = "8bitshiftreg",text = "8-bit Shift Register",image = "8bitshiftreg.png",offset = {190,127},hoverOffset = {0,7.5},rtr = true },
    { name = "4bitComparator",text = "4-bit Comparator",image = "4bitcomparator.png",offset = {227.5,154.5},hoverOffset = {0,5},rtr = true },
    { name = "4bitsynccounter",text = "4-bit Sync. Counter",image = "4bitsynccounter.png",offset = {227.5,134.5},hoverOffset = {0,5},rtr = true },
    { name = "8bitsynccounter",text = "8-bit Sync. Counter",image = "8bitsynccounter.png",offset = {227.5,109.5},hoverOffset = {0,0} },
    -- Arithmetic / Parity
    { name = "halfadder",text = "Half Adder",image = "halfadder.png",offset = {257.5,162},hoverOffset = {0,2.5} },
    { name = "halfsubtractor",text = "Half Subtractor",image = "halfsubtractor.png",offset = {257.5,147},hoverOffset = {0,2.5} },
    { name = "fulladder",text = "Full Adder",image = "fulladder.png",offset = {257.5,129.5} },
    { name = "fullsubtractor",text = "Full Subtractor",image = "fullsubtractor.png",offset = {257.5,109.5} },
    { name = "7bitparitygen",text = "7-bit Parity Generator",image = "7bitparitygen.png",offset = {277.5,157},hoverOffset = {0,5},rtr = true },
    { name = "8bitparitycheck",text = "8-bit Parity Checker",image = "8bitparitycheck.png",offset = {277.5,137},hoverOffset = {0,5},rtr = true },
    { name = "3bitparitygen",text = "3-bit Parity Generator",image = "3bitparitygen.png",offset = {277.5,117},hoverOffset = {0,7.5},rtr = true },
    { name = "4bitparitycheck",text = "4-bit Parity Checker",image = "4bitparitycheck.png",offset = {277.5,99.5},hoverOffset = {0,7.5},rtr = true },
    { name = "4bitCLA",text = "4-bit CLA",image = "4bitcla.png",offset = {192.5,107},hoverOffset = {0,7.5},rtr = true },
    { name = "4bitALU",text = "4-bit ALU Chip",image = "4bitalu.png",offset = {272.5,17} },
  }

  if world.entityName(pane.sourceEntity()) == "remotemacrochip" then
    for _, item in ipairs(compItems) do
      if item.name == "mainoutput" then item.inactive = true end
    end
  end

  self.compMenuItems = compItems
  for i in ipairs(compItems) do
    local image = componentMenuImage(i)

    local area = {component[compItems[i].name].area()}
    if compItems[i].rtr then -- 'rotate to right'
      area = {area[2],area[1],area[4],area[3]}
    end

    local hoverOffset = compItems[i].hoverOffset or {0,0}
    local io = compItems[i].imageOffset or {0,0}
    local texts = compItems[i].count and {{ text = "^shadow;x2",offset = compItems[i].count,hAnchor = "mid",vAnchor = "mid",
      size = 6,color = "white",zLevel = 5 }}
    SUI.addElement(compItems[i].name,{
      parent = "componentmenu",zLevel = 3,offset = compItems[i].offset,
      images = {
                 { png = image,offset = {io[1],io[2]},scale = 0.5,zLevel = 4,
                   hover = { png = image.."?border=2;00FF0088",offset = {-1,-1} },
                   inactive = { png = image.."?multiply=77777780" } }
               },
      texts = texts,
      mouseOver = {hoverOffset[1]+1,hoverOffset[2]-1,(area[3]+1)*2.5+hoverOffset[1]+1,(area[4]+1)*2.5+hoverOffset[2]+1},visible = false,
      inactive = compItems[i].inactive
    })
  end
  SUI.setScreen("board")
end

-- Draw circuit board

function drawBoard()
  self.screen = "board"

  if self.defaults.wizard and not self.hinted.Greetings then
    wizardHint("Greetings")
  end

  -- DRAG BOARD
  if self.action == "drag" then
    if self.dragging == "board" then
      self.offset.x = self.drag.x - (mouse.x - 198)
      self.offset.y = self.drag.y - (mouse.y - 124)
    elseif self.dragging then
      local draggingElement = SUI.screen["board"].element[self.dragging]
      draggingElement.offset[1] = math.clamp(((mouse.x-198) - self.drag.x),draggingElement.draggable[1],draggingElement.draggable[3])
      draggingElement.offset[2] = math.clamp(((mouse.y-124) - self.drag.y),draggingElement.draggable[2],draggingElement.draggable[4])
    end
  end

  -- Power Off: the grid turns a dark red (blue means running); the parts
  -- themselves keep their full brightness
  local off = self.power == "off"
  local grid = off and "?hueshift=145?brightness=-25" or ""
  local axis = off and {70,0,0,124} or {0,0,70,124}
  self.canvas:drawImage(table.concat({self.dir,"board/board.png",grid}),{-self.offset.x%5,-self.offset.y%5},1)
  self.canvas:drawLine({0,1-self.offset.y},{800,1-self.offset.y},axis,2)
  self.canvas:drawLine({-1-self.offset.x,0},{-1-self.offset.x,500},axis,2)

  drawComponents()
  drawWires()
  flushNodeTexts()
  drawLabels()

  local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
  local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
  local cx,cy = board_x*5-self.offset.x,board_y*5-self.offset.y

  if self.moveNode then
    drawMoveNode(self.moveNode.pos,board_x,board_y)
  end

  local occupied = boardOccupied(board_x,board_y)

  if SUI.focus == "" then
    if self.action == "component" or self.action == "moving" then        -- component cursor needed:
      local name,ori,mirror = self.selectedComponent,self.ori,self.mirror -- if placing new component
      if self.action == "moving" then                                    -- if moving old component
        name,ori,mirror = self.moveComponent.data.name,self.moveComponent.ori,self.moveComponent.mirror
      end
      -- the Edge Switch's mode picks its frame; every other part shows its
      -- resting frame (switches off, buttons up, remote nodes without signal)
      local mode = name == "edgeswitch" and ((self.action == "moving" and self.moveComponent.data.falling) or (self.action ~= "moving" and self.edgeFalling))
      local frame = partFrame(name,ori,mirror,mode)
      local x,y,w,h = partArea(name,ori or 0)
      local anchor = {component[name]:anchor()}
      if component[name].frame then
        anchor = {frameAnchor(name,ori or 0)}
      elseif ori == 1 or ori == 3 then
        anchor = {anchor[2],anchor[1]}
      end
      local imagePos = vec2.add({cx,cy},anchor)
      local image = table.concat({self.dir,"components/",component[name].file or name,".png"})
      -- same rule as the component menu: a frame name only for images that
      -- have style variants or orientations
      local style = self.defaults.iconstyle or (self.defaults.iec and 1 or 0)
      if style == 2 and component[name].printed then
        image = table.concat({image,":printed.",frame})
      elseif style == 1 and component[name].iec then
        image = table.concat({image,":iec.",frame})
      elseif component[name].ori or component[name].iec or component[name].printed then
        image = table.concat({image,":default.",frame})
      end
      if name == "randomizer" then image = partSheetStep(name,6,frame) end
      if name == "timer" then image = partSheetStep(name,0,frame) end
      if name == "switchbank" then image = partSheetImage(name,frame*16) end
      local occupied = boardOccupied(board_x+x,board_y+y,w,h,(self.action == "moving" and self.moveComponent.pos))
      if occupied then
        local glow = math.abs(math.sin(os.clock()*4))
        self.canvas:drawRect(rect.pad({cx+(x*5),cy+(y*5),cx+((x+w+1)*5),cy+((y+h+1)*5)},2),{255-(122*glow),0,0,122})
        --hobo.drawText(sb.printJson(occupied),cx,cy+50,"mid","mid",10,"white")
      end
      if component[name].sub then
        -- a sub-circuit block under the cursor, ghosted (its art knows its own pins)
        local label = self.action == "moving" and self.moveComponent.data.subName or (self.selectedSub and self.selectedSub.name)
        drawSubBlock(name,board_x,board_y,ori or 0,nil,label,"?multiply=FFFFFF99",mirror)
      elseif not (name == "hexdisplay" or name == "indicator" or name == "bcddisplay") then
        self.canvas:drawImage(image,imagePos,1)
      else
        local colors,color = {"470000","00471b","004747","474700","470047"}
        if self.action == "moving" then color = self.moveComponent.data.color else color = self.wireColor end
        self.canvas:drawImage(table.concat({image,"?replace;470000=",colors[color+1]}),imagePos,1)
      end
      -- a remote node with something to connect to shows its signal frame
      local function lit() self.canvas:drawImage(partSheetImage(name,partFrame(name,ori,mirror,true)),imagePos,1) end
      if name == "maininput" or name == "mainoutput" then
        -- the number it would take (or has, while moved), and that number's name
        local kind = name == "maininput" and "input" or "output"
        local node = self.action == "moving" and self.moveComponent.data.node or self.main
        local shown = kind == "output" and node + #self.mainInputs or node
        drawNodeWire(name,ori,cx,cy,true,self.wireColor)
        drawNodeTexts(name,ori,cx,cy,{circle = "^shadow;"..shown,below = nodeNameText(kind,node)})
      elseif name == "timer" or name == "delay" or name == "countdowntimer" then
        self.interval = validInterval(self.interval, self.updateDelta)
        local interval = self.action == "moving" and self.moveComponent.data.interval or self.interval
        hobo.drawText("^shadow;"..formatInterval(interval),cx+3,name == "timer" and cy-10.5 or cy-4.5,"mid","mid",8,{129,190,254})
      elseif name == "remoteinput" then
        local remoteCat, remotePos, remoteIn
        if self.action == "moving" then
          remotePos = self.moveComponent.data.remotePos
          remoteIn = remotePos and self.remoteInputs[remotePos]
          remoteCat = (remotePos and remoteIn) and remoteIn.cat
        else
          -- (the held node, or the next one this player may choose: see
          -- freeRemoteIndex; none: Invalid)
          local free = freeRemoteIndex(self.remoteInputsList or {},self.remoteIn)
          if free then self.remoteIn = free end
          remoteIn = free and self.remoteInputsList[free]
          remotePos = remoteIn and remoteIn.pos
          remoteCat = self.remoteInputCats[self.remInputCat]
        end
        if remoteIn then
          lit()
          local dist = world.distance({getXY(remotePos)},self.position)
          drawNodeTexts(name,ori,cx,cy,{dist = table.concat({"^shadow;",math.floor(dist[1]),",",math.floor(dist[2])}),
            above = "^shadow;"..(remoteCat or "(All)"),below = "^shadow;"..remoteIn.name})
        else
          drawNodeTexts(name,ori,cx,cy,{above = "^shadow;"..(remoteCat or "(All)"),below = "^shadow;Invalid",belowColor = "red"})
        end
      elseif name == "remoteoutput" then
        local remoteCat, remotePos, remoteOut
        if self.action == "moving" then
          remotePos = self.moveComponent.data.remotePos
          remoteOut = remotePos and self.remoteOutputs[remotePos]
          remoteCat = (remotePos and remoteOut) and remoteOut.cat or remoteCat
        else
          local free = freeRemoteIndex(self.remoteOutputsList or {},self.remoteOut)
          if free then self.remoteOut = free end
          remoteOut = free and self.remoteOutputsList[free]
          remotePos = remoteOut and remoteOut.pos
          remoteCat = self.remoteOutputCats[self.remOutputCat] or remoteCat
        end
        if remoteOut then
          lit()
          local dist = world.distance({getXY(remotePos)},self.position)
          drawNodeTexts(name,ori,cx,cy,{dist = table.concat({math.floor(dist[1]),",",math.floor(dist[2])}),
            above = "^shadow;"..(remoteCat or "(All)"),below = "^shadow;"..remoteOut.name})
        else
          drawNodeTexts(name,ori,cx,cy,{above = "^shadow;"..(remoteCat or "(All)"),below = "Invalid",belowColor = "red"})
        end
      elseif name == "multiremoteinput" or name == "multiremoteoutput" then
        local list,index,cats,cat
        if name == "multiremoteinput" then
          list,index,cats,cat = self.remoteInputsList,self.remoteIn,self.remoteInputCats,self.remInputCat
        else
          list,index,cats,cat = self.remoteOutputsList,self.remoteOut,self.remoteOutputCats,self.remOutputCat
        end
        local moving = self.action == "moving" and self.moveComponent.data
        -- (held: the node, or the next one this player may choose; none: Invalid)
        local free = not moving and freeRemoteIndex(list or {},(index or 0) > 0 and index or 1)
        if free then
          if name == "multiremoteinput" then self.remoteIn = free else self.remoteOut = free end
        end
        local movingCat = moving and ((moving.cat and moving.cat ~= "") and moving.cat or "(All)")
        local remoteCat  = "^shadow;= "..(movingCat or cats[cat] or "?")
        if not moving and not free then
          drawNodeTexts(name,ori,cx,cy,{circle = "^shadow;x?",above = remoteCat,below = "^shadow;Invalid",belowColor = "red"})
        else
          local remoteName = "^shadow;= "..(moving and (moving.remoteName or "?") or list[free].name)
          lit()
          drawNodeTexts(name,ori,cx,cy,{circle = "^shadow;x?",above = remoteCat,below = remoteName})
        end
      end
    end

    if self.action == "delete" then
      if not occupied then
        -- nothing to do here
      elseif component[occupied.byName] and not occupied.nodeType then
        local atX,atY = getXY(occupied.pos)
        local ax,ay = atX*5-self.offset.x,atY*5-self.offset.y
        local x,y,w,h = partArea(occupied.byName,occupied.ori or 0)
        local rectPos = vec2.add({ax,ay},{x*5,y*5})
        self.canvas:drawRect({rectPos[1],rectPos[2],rectPos[1]+(w*5)+5,rectPos[2]+(h*5)+5},{255,0,0,80})
      elseif occupied.byName == "label" then
        local atX,atY = getXY(occupied.pos)
        local ax,ay = atX*5-self.offset.x,atY*5-self.offset.y
        local w,h = self.labelData[occupied.pos].w,self.labelData[occupied.pos].h
        self.canvas:drawRect({ax,ay,ax+(w*5)+5,ay+(h*5)+5},{255,0,0,80})
      end
      self.canvas:drawImage(self.dir.."board/delete.png",{cx-10,cy-10},1)
    end

    if self.action == "move" then
      local movePng = "board/move.png"
      if not occupied then
        -- nothing to do here
      elseif component[occupied.byName] then
        local atX,atY = getXY(occupied.pos)
        local ax,ay = atX*5-self.offset.x,atY*5-self.offset.y
        local x,y,w,h = partArea(occupied.byName,occupied.ori or 0)
        local rectPos = vec2.add({ax,ay},{x*5,y*5})
        self.canvas:drawRect({rectPos[1],rectPos[2],rectPos[1]+(w*5)+5,rectPos[2]+(h*5)+5},{0,200,0,80})
        movePng = "board/move_sel.png"
      elseif occupied.byName == "node" then
        movePng = "board/movewirenode.png"
      elseif occupied.byName == "label" then
        movePng = "board/move_sel.png"
      end
      self.canvas:drawImage(self.dir..movePng,{cx-10,cy-10},1)
    end

    if self.dragging == "board" then
      self.canvas:drawImage(self.dir.."board/move_sel.png",{cx-10,cy-10},1)
    end

    if self.action == "wiring" then
      if occupied and (occupied.nodeType or occupied.byName == "node") then
        self.canvas:drawImage(self.dir.."components/node_sel.png",{cx+2.5,cy+2.5},1,"white",true)
      else
        self.canvas:drawImage(self.dir.."components/wirenode_err.png",{cx+2.5,cy+2.5},1,"white",true)
      end
    end

    if self.action == "laywire" then
      drawTempWire(board_x,board_y)

    elseif self.action:find("label") then
      if self.action == "label" then self.tempLabel.text = "Label" end
      drawTempLabel(cx,cy)
    end
  end

  -- draw border/scroll buttons
  self.canvas:drawImage(table.concat({self.dir,"consoleframe",self.paneSize,".png"}),{0,0},1)
  SUI.drawScreen("board")
  drawSubCircuitMenu()

  -- draw tooltip
  if self.action == "inspect" then
    if not occupied then
      self.tooltip = SUI.focus
      self.tooltipFocus = true
    else
      self.tooltip = occupied.byName
      self.tooltipFocus = false
      if self.tooltip == "switch" or self.tooltip == "button" or self.tooltip == "buttonedge" then
        self.tooltip = self.tooltip.."_hover"
      end
    end
  else
    self.tooltip = SUI.focus
    self.tooltipFocus = true
  end

  -- no tooltips under the node pop-up
  if self.nodePopup then self.tooltip = nil end

  -- node name (A,Q etc.)
  if self.action == "wiring" or self.action == "laywire" then
    if occupied and occupied.nodeName then
      local color,texth,textv,lx,ly = {255,100,100},"mid","bottom",1,10
      if occupied.nodeType == "input" then color = {150,150,255} end
      local ax,ay,aw,ah = partBody(occupied.byName,occupied.ori or 0)
      if occupied.nodeOffset[1] == ax and occupied.byName ~= "hexdisplay" then
        texth,textv,lx,ly = "right","mid",-7.5,0
      elseif occupied.nodeOffset[1] == ax+aw then
        texth,textv,lx,ly = "left","mid",7.5,0
      elseif occupied.nodeOffset[2] == ay then
        texth,textv,lx,ly = "mid","top",1,-10
      end
      hobo.drawText(occupied.nodeName,cx+2.5+lx,cy+2.5+ly,texth,textv,10,color,{outline="black",glow = 5})
    end
  end

  -- console text info
  hobo.drawText("^shadow;Circuit Name: "..(self.circuitName ~= "" and self.circuitName or "<Unassigned>"),7,8,"left","top",8,"white")
  hobo.drawText(table.concat({"^shadow;pos: ",board_x,",",board_y}),self.pane.width-10,7,"right","top",6,"white")

  -- Macrochip Wizard!
  -- (an important note, such as removed parts, shows even with the Wizard off)
  if (self.defaults.wizard or self.hint.always) and self.hint.text and self.hint.timer > 0.5 then
    if self.hint.timer > 0.5 and not self.hint.chat then
      pane.playSound("/sfx/interface/aichatter2.ogg",5,1)
      self.hint.chat = true
    end
    -- the backdrop grows upwards to fit the lines (it fits three)
    local x,y = 69,14
    local _,breaks = self.hint.text:gsub("\n","")
    local height = math.max(33,(breaks + 1) * 10 + 4)
    self.canvas:drawRect({x,y+2,x+275,y+2+height},{0,0,50,150})
    local frame = math.floor(math.abs(math.sin(os.clock()*10)*2))
    local image = table.concat({self.dir,"board/macrowiz.png:",frame})
    self.canvas:drawImage(image,{x,y},1)
    hobo.drawText("^shadow;"..self.hint.text,x+150,y+2+height/2,"mid","mid",8,"white")
  end

  -- view-only (force field protection): say so, under the top scroll arrow
  if self.readOnly then
    hobo.drawText("^shadow;VIEW ONLY: under force field protection"..((self.power or "on") == "on" and " (switches and buttons work)" or ""),self.pane.width/2,self.pane.height-22,"mid","mid",8,{255,170,80})
  end

  -- the node pop-up, over everything (see nodepopup.lua)
  drawNodePopup()
  drawSubProgress()
end

-- The progress overlay while a sub-circuit is worked out: the board dimmed,
-- a yellow-outlined bar filling from 0 to 100%, and what is being done.
function drawSubProgress()
  local p = self.subJob and self.subProgress
  if not p then return end
  local w, h = self.pane.width, self.pane.height
  self.canvas:drawRect({0, 0, w, h}, {0, 0, 0, 170})
  local barW, barH = 240, 12
  local x, y = math.floor((w - barW) / 2), math.floor(h / 2 - barH / 2)
  local yellow = {255, 214, 0, 255}
  -- outline
  self.canvas:drawRect({x - 2, y - 2, x + barW + 2, y}, yellow)
  self.canvas:drawRect({x - 2, y + barH, x + barW + 2, y + barH + 2}, yellow)
  self.canvas:drawRect({x - 2, y, x, y + barH}, yellow)
  self.canvas:drawRect({x + barW, y, x + barW + 2, y + barH}, yellow)
  -- fill
  local fill = math.floor(barW * p.fraction + 0.5)
  if fill > 0 then self.canvas:drawRect({x, y, x + fill, y + barH}, yellow) end
  hobo.drawText("^shadow;Building sub-circuit: "..math.floor(p.fraction * 100 + 0.5).."%", w / 2, y + barH + 16, "mid", "mid", 8, "white")
  hobo.drawText("^shadow;"..tostring(p.stage), w / 2, y - 12, "mid", "mid", 8, "white")
  hobo.drawText("^shadow;Backspace to cancel", w / 2, y - 30, "mid", "mid", 6, {200, 200, 200})
end

-- A part's art for one frame of its sheet, in the current icon style (the
-- default row for a part with no art in that style).
function partSheetImage(name,frame)
  local comp = component[name]
  local style = self.defaults.iconstyle or (self.defaults.iec and 1 or 0)
  local variant = (style == 2 and comp.printed and "printed") or (style == 1 and comp.iec and "iec") or "default"
  return table.concat({self.dir,"components/",comp.file or name,".png:",variant,".",frame})
end

-- The same for a part whose sheet has a column per state (the Randomizer's
-- roll, the Timer's dial) and a row per turn and flip: frames are named
-- variant.state.frame.
function partSheetStep(name,state,frame)
  local comp = component[name]
  local style = self.defaults.iconstyle or (self.defaults.iec and 1 or 0)
  local variant = (style == 2 and comp.printed and "printed") or (style == 1 and comp.iec and "iec") or "default"
  return table.concat({self.dir,"components/",comp.file or name,".png:",variant,".",state,".",frame})
end

-- Where a display's digits go on its frame at each turn: the top-left of
-- each digit (hexdigitsturned.png, 37 pixels square, the digit in its
-- top-left) in pixels from the frame's top-left. Like all text in the mod,
-- digits stand upright on a display lying flat and are turned a quarter
-- counterclockwise on one standing up (read bottom to top), never upside
-- down or turned clockwise; a mirrored display shows them the same way.
-- (per sheet frame: the four turns, then the mirrored turns, whose window
-- sits at the other end of the body)
HEX_DIGIT_SPOT = {{1,2},{6,1},{1,6},{2,1},{1,6},{6,1},{1,2},{2,1}}
function bcdDigitSpot(ori,n)
  if ori == 1 or ori == 3 then return 7, 151 - 25*n end
  return 1 + 25*n, 7
end
function drawDisplayDigit(frame,ori,imagePos,frameSize,sx,sy,color,directives)
  local dest = {imagePos[1] + sx, imagePos[2] + frameSize - sy - 37}
  local turned = (ori == 1 or ori == 3) and 1 or 0
  self.canvas:drawImage(table.concat({self.dir,"components/hexdigitsturned.png:",frame,".",turned,"?multiply=",color,directives}),dest,1)
end

-- NODE NAMES
-- A Main Input or Output's name belongs to its node number: one name per
-- number in each circuit (sub-circuits included), so every Main Input on
-- node 1 shows the same name. Kept in self.nodeNames, keyed "in<n>" and
-- "out<n>" (string keys, so the table saves as it is), and set in the
-- node pop-up (see NODE POP-UP).
NODE_NAME_MAX = 5
-- (every printable character but ^, which starts a colour code; the
-- editor's keyboard map types fewer)
NODE_NAME_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789.,-+:;!?()<>[]=*/#'\"`~_&%$\\|{}@"

function nodeNameKey(kind,node)
  return (kind == "input" and "in" or "out")..tostring(node)
end

-- A node number's name, or nil if it has none.
function nodeName(kind,node,names)
  names = names or self.nodeNames
  local name = names and names[nodeNameKey(kind,node)]
  if type(name) == "string" and name ~= "" then return name end
end

-- The text under a Main node: its number's name, or nothing.
function nodeNameText(kind,node)
  local name = nodeName(kind,node)
  return name and "^shadow;"..name or nil
end

-- Where an I/O node's texts go at a rotation (pixels from the part's cell).
-- The number or count rides on the art's circle and the distance on its
-- signal end, turning with the art; the remote name hangs under the art and
-- its category sits over it, whichever way the art is turned. All text stays
-- upright.
local NODE_CIRCLE = {maininput = -12.5, remoteinput = -12.5, multiremoteinput = -12.5,
  mainoutput = 17.5, remoteoutput = 17.5, multiremoteoutput = 17.5}
function nodeSpots(name,ori)
  ori = ori or 0
  local bx,by,bw,bh = partBody(name,ori)
  local left,bottom,right,top = 5*bx,5*by,5*(bx+bw+1),5*(by+bh+1)
  local midX = (left + right)/2
  local input = NODE_CIRCLE[name] < 0
  local px,py = partPoint(name,ori,false,NODE_CIRCLE[name],2.5)
  local dx,dy = partPoint(name,ori,false,input and 22 or -17,10)
  local align
  if ori == 1 or ori == 3 then
    dx,align = midX,"mid"
  elseif ori == 2 then
    align = input and "left" or "right"
  else
    align = input and "right" or "left"
  end
  return {circle = {px + 1,py - 0.5}, center = {midX,(bottom + top)/2 - 0.5},
          above = {midX,top}, below = {midX,bottom - 1}, dist = {dx,dy}, distAlign = align}
end

-- Draws a node's texts: t.circle (on its circle), t.center (across it),
-- t.above and t.below (category and name), t.dist (the remote's distance).
-- No rows are kept for the texts, so while the parts are being drawn they
-- wait in nodeTextQueue and go on after the parts and wires (see
-- flushNodeTexts): a neighbouring part never covers a name.
local nodeTextQueue
function drawNodeTexts(name,ori,cx,cy,t)
  if nodeTextQueue then
    nodeTextQueue[#nodeTextQueue + 1] = {name,ori,cx,cy,t}
    return
  end
  local s = nodeSpots(name,ori)
  if t.circle then hobo.drawText(t.circle,cx+s.circle[1],cy+s.circle[2],"mid","mid",12,t.circleColor or "white") end
  if t.center then hobo.drawText(t.center,cx+s.center[1],cy+s.center[2],"mid","mid",10,t.centerColor or "red") end
  if t.dist then hobo.drawText(t.dist,cx+s.dist[1],cy+s.dist[2],s.distAlign,"mid",5,"white") end
  if t.above then hobo.drawText(t.above,cx+s.above[1],cy+s.above[2],"mid","mid",t.aboveSize or 6,t.aboveColor or "white") end
  if t.below then hobo.drawText(t.below,cx+s.below[1],cy+s.below[2],"mid","mid",8,t.belowColor or "white") end
end

function flushNodeTexts()
  local queue = nodeTextQueue
  nodeTextQueue = nil
  for _,q in ipairs(queue or {}) do drawNodeTexts(q[1],q[2],q[3],q[4],q[5]) end
end

-- The glowing line across a Main Input or Output, turned with its art.
local IO_WIRE_X = {-12.5,-0.5,1,3.5,6.0,8.5,10.5,22.5}
local IO_WIRE_Y = {2.5,2.5,8.5,-3.5,8.5,-3.5,2.5,2.5}
function drawNodeWire(name,ori,cx,cy,level,color)
  local shift = name == "mainoutput" and -5 or 0
  local points = {}
  for p = 1,#IO_WIRE_X do
    local x,y = partPoint(name,ori or 0,false,IO_WIRE_X[p] + shift,IO_WIRE_Y[p])
    points[p] = {cx + x,cy + y}
  end
  drawIOWire(points,level,color)
end

-- The art of a part whose sheet has a second set of columns for its state
-- (on, pressed, or carrying a signal).
local function drawStateFrame(name,pos,on,directives,imagePos,ori)
  local part = self.netlist[pos]
  self.canvas:drawImage(partSheetImage(name,partFrame(name,ori,part.mirror,on == true))..directives,imagePos,1)
end

-- How many remote nodes a Multi-Remote reaches. The chip (or the editor's
-- preview) works this out as it runs; until it has, it is counted here, so
-- a node just placed or assigned is not shown as matching nothing.
local function multiRemoteCount(part,nodes)
  if part.matches then return #part.matches end
  local cat = (part.cat and part.cat ~= "") and part.cat or "(All)"
  local count = 0
  for _,node in pairs(nodes or {}) do
    if type(node) == "table" and node.name == part.remoteName and matchCategory(node.cat or "",cat) then
      count = count + 1
    end
  end
  return count
end

local _componentDraw = {
  ["maininput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    self.canvas:drawImage(image..directives,imagePos,1)
    drawNodeWire("maininput",ori,cx,cy,part.outputLevel[1],part.color)
    if part.node > #self.mainInputs then
      drawNodeTexts("maininput",ori,cx,cy,{center = "^shadow;INVALID"})
    else
      drawNodeTexts("maininput",ori,cx,cy,{circle = "^shadow;"..part.node,below = nodeNameText("input",part.node)})
    end
  end,

  ["mainoutput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    self.canvas:drawImage(image..directives,imagePos,1)
    drawNodeWire("mainoutput",ori,cx,cy,part.inputLevel[1],part.color)
    if part.node > #self.mainOutputs then
      drawNodeTexts("mainoutput",ori,cx,cy,{center = "^shadow;INVALID"})
    else
      drawNodeTexts("mainoutput",ori,cx,cy,{circle = "^shadow;"..(part.node + #self.mainInputs),
        below = nodeNameText("output",part.node)})
    end
  end,

  ["remoteinput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    local remoteIn = part.remotePos and self.remoteInputs[part.remotePos]
    if part.remotePos and not remoteIn then part.remotePos = nil end
    drawStateFrame("remoteinput",pos,remoteIn and remoteIn.state,directives,imagePos,ori)
    if remoteIn then
      local dist = world.distance({getXY(part.remotePos)},self.position)
      drawNodeTexts("remoteinput",ori,cx,cy,{dist = table.concat({"^shadow;",math.floor(dist[1]),",",math.floor(dist[2])}),
        above = remoteIn.cat ~= "" and table.concat({"^shadow;",remoteIn.cat}) or "^shadow;(All)",
        below = "^shadow;"..remoteIn.name})
    else
      drawNodeTexts("remoteinput",ori,cx,cy,{below = "^shadow;Invalid",belowColor = "red"})
    end
  end,

  ["remoteoutput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    local remoteOut = part.remotePos and self.remoteOutputs[part.remotePos]
    if part.remotePos and not remoteOut then part.remotePos = nil end
    drawStateFrame("remoteoutput",pos,remoteOut and part.inputLevel[1],directives,imagePos,ori)
    if remoteOut then
      local dist = world.distance({getXY(part.remotePos)},self.position)
      drawNodeTexts("remoteoutput",ori,cx,cy,{dist = table.concat({"^shadow;",math.floor(dist[1]),",",math.floor(dist[2])}),
        above = remoteOut.cat ~= "" and table.concat({"^shadow;",remoteOut.cat}) or "^shadow;(All)",
        below = "^shadow;"..remoteOut.name})
    else
      drawNodeTexts("remoteoutput",ori,cx,cy,{below = "^shadow;Invalid",belowColor = "red"})
    end
  end,

  ["multiremoteinput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    if not part.remoteName then
      drawStateFrame("multiremoteinput",pos,false,directives,imagePos,ori)
      drawNodeTexts("multiremoteinput",ori,cx,cy,{circle = "^shadow;x0",above = "^shadow;= (All)",aboveSize = 8,
        aboveColor = {104,104,201},below = "^shadow;Invalid",belowColor = "red"})
    else
      local xFound = multiRemoteCount(part,self.remoteInputs)
      local state = part.matches and part.outputLevel[1] or false
      drawStateFrame("multiremoteinput",pos,state,directives,imagePos,ori)
      drawNodeTexts("multiremoteinput",ori,cx,cy,{circle = "^shadow;x"..xFound,
        above = "^shadow;= "..(part.cat ~= "" and part.cat or "(All)"),
        below = "^shadow;= "..part.remoteName,belowColor = xFound > 0 and "white" or "red"})
    end
  end,

  ["multiremoteoutput"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    if not part.remoteName then
      drawStateFrame("multiremoteoutput",pos,false,directives,imagePos,ori)
      drawNodeTexts("multiremoteoutput",ori,cx,cy,{circle = "^shadow;x0",above = "^shadow;= (All)",
        below = "^shadow;Invalid",belowColor = "red"})
    else
      local xFound = multiRemoteCount(part,self.remoteOutputs)
      drawStateFrame("multiremoteoutput",pos,part.inputLevel[1],directives,imagePos,ori)
      drawNodeTexts("multiremoteoutput",ori,cx,cy,{circle = "^shadow;x"..xFound,
        above = "^shadow;= "..(part.cat ~= "" and part.cat or "(All)"),
        below = "^shadow;= "..part.remoteName,belowColor = xFound > 0 and "white" or "red"})
    end
  end,

  ["timer"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local timer,interval = self.netlist[pos].timer,self.netlist[pos].interval
    local step = math.floor(16/interval*(timer-math.floor(timer/(2*interval))*2*interval))
    step = math.max(0,math.min(16,step))
    self.canvas:drawImage(partSheetStep("timer",step,partFrame("timer",ori,self.netlist[pos].mirror))..directives,imagePos,1)
    hobo.drawText("^shadow;"..formatInterval(interval),cx+3,cy-10.5,"mid","mid",8,{129,190,254})
  end,

  ["countdowntimer"] = function(pos,image,directives,imagePos,cx,cy,ori)
    self.canvas:drawImage(image..directives,imagePos,1)
    local timer,interval = self.netlist[pos].timer,self.netlist[pos].interval
    if self.netlist[pos].inputLevel[1] == true then
      if ori == 0 or ori == 2 then
        self.canvas:drawRect({imagePos[1]+6,imagePos[2]+16,imagePos[1]+29,imagePos[2]+19},{141,255,31})
      else
        self.canvas:drawRect({imagePos[1]+16,imagePos[2]+6,imagePos[1]+19,imagePos[2]+29},{141,255,31})
      end
    elseif timer < interval and timer ~= 0 then
      local dur = math.ceil((timer/interval)* 23)
      local ori = self.netlist[pos].ori
      if ori == 0 then
        self.canvas:drawRect({imagePos[1]+29-dur,imagePos[2]+16,imagePos[1]+29,imagePos[2]+19},{131,234,21})
      elseif ori == 1 then
        self.canvas:drawRect({imagePos[1]+16,imagePos[2]+6,imagePos[1]+19,imagePos[2]+6+dur},{131,234,21})
      elseif ori == 2 then
        self.canvas:drawRect({imagePos[1]+6,imagePos[2]+16,imagePos[1]+6+dur,imagePos[2]+19},{131,234,21})
      elseif ori == 3 then
        self.canvas:drawRect({imagePos[1]+16,imagePos[2]+29-dur,imagePos[1]+19,imagePos[2]+29},{131,234,21})
      end
    end
    hobo.drawText("^shadow;"..formatInterval(interval),cx+3,cy-4.5,"mid","mid",8,{129,190,254})
  end,

  ["delay"] = function(pos,image,directives,imagePos,cx,cy)
     self.canvas:drawImage(image..directives,imagePos,1)
     hobo.drawText("^shadow;"..formatInterval(self.netlist[pos].interval),cx+3,cy-4.5,"mid","mid",8,{129,190,254})
  end,

  ["hexdisplay"] = function(pos,image,directives,imagePos)
    self.canvas:drawImage(image..directives,imagePos,1)
    local colors = {"FF0000","00FF64","00FFFF","FFFF00","FF00FF"}
    local color = colors[self.netlist[pos].color+1]
    local frame = self.netlist[pos].frame or "blank"
    local ori = self.netlist[pos].ori or 0
    local spot = HEX_DIGIT_SPOT[partFrame("hexdisplay",ori,self.netlist[pos].mirror)+1]
    drawDisplayDigit(frame,ori,imagePos,45,spot[1],spot[2],color,directives)
  end,

  ["bcddisplay"] = function(pos,image,directives,imagePos)
    self.canvas:drawImage(image..directives,imagePos,1)
    local colors = {"FF0000","00FF64","00FFFF","FFFF00","FF00FF"}
    local color = colors[self.netlist[pos].color+1]
    local decimal = self.netlist[pos].decimal
    local ori = self.netlist[pos].ori or 0
    for n = 0,6 do
      local frame = decimal:sub(n+1,n+1)
      if frame == " " then
        frame = "blank"
      elseif frame == "-" then
        frame = "minus"
      end
      local sx,sy = bcdDigitSpot(ori,n)
      drawDisplayDigit(frame,ori,imagePos,175,sx,sy,color,directives)
    end
  end,

  ["indicator"] = function(pos,image,directives,imagePos)
    local levels = getInputLevels(pos)
    local ori = self.netlist[pos].ori or 0
    if not levels[1] then
      local colors = {"470000","00471b","004747","474700","470047"}
      local color = colors[self.netlist[pos].color+1]
      self.canvas:drawImage(table.concat({image,"?replace;470000=",color,directives}),imagePos,1)
    else
      self.canvas:drawImage(image..directives,imagePos,1)
      local colors = {"FF0000","00FF64","00FFFF","FFFF00","FF00FF"}
      local color = colors[self.netlist[pos].color+1]
      self.canvas:drawImage(table.concat({self.dir,"components/indicatorlight.png:",ori,"?multiply=",color,directives}),imagePos,1)
    end
  end,

  ["randomizer"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    self.canvas:drawImage(partSheetStep("randomizer",part.roll or 0,partFrame("randomizer",ori,part.mirror))..directives,imagePos,1)
  end,

  ["switch"] = function(pos,image,directives,imagePos,cx,cy,ori)
    drawStateFrame("switch",pos,self.netlist[pos].on,directives,imagePos,ori)
  end,

  -- one sheet row per turn and flip; one column per setting of the four
  -- switches (A the highest bit)
  ["switchbank"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    local levels = part.outputLevel
    local on = (levels[4] and 1 or 0) + (levels[3] and 2 or 0) + (levels[2] and 4 or 0) + (levels[1] and 8 or 0)
    self.canvas:drawImage(partSheetImage("switchbank",partFrame("switchbank",ori,part.mirror)*16 + on)..directives,imagePos,1)
  end,

  ["button"] = function(pos,image,directives,imagePos,cx,cy,ori)
    drawStateFrame("button",pos,self.netlist[pos].on,directives,imagePos,ori)
  end,

  ["buttonedge"] = function(pos,image,directives,imagePos,cx,cy,ori)
    local part = self.netlist[pos]
    drawStateFrame("buttonedge",pos,part.on or part.held,directives,imagePos,ori)
  end,

  ["4bitALU"] = function(pos,image,directives,imagePos,cx,cy,ori)
    self.canvas:drawImage(image..directives,imagePos,1)
    local func = self.netlist[pos].func
    -- the function's picture on the chip's window, per sheet frame (turns,
    -- then the mirrored turns)
    local fpos = {{16,21},{14,37},{11,21},{14,18},{16,21},{14,17},{11,21},{14,36}}
    local funcPos = vec2.add(imagePos,fpos[partFrame("4bitALU",ori,self.netlist[pos].mirror)+1])
    self.canvas:drawImage(table.concat({self.dir,"components/4bitALUdatasheet.png:",func}),funcPos,0.5)
  end
}

function drawComponents()
  -- draw components (their node texts wait for flushNodeTexts)
  nodeTextQueue = {}
  local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
  local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
  local cx,cy = board_x*5-self.offset.x,board_y*5-self.offset.y
  local occupied = boardOccupied(board_x,board_y)

  for pos in pairs(self.netlist) do
    local name = self.netlist[pos].name
    local x,y = getXY(pos)
    local ori = component[name].ori and (self.netlist[pos].ori or 0)
    local frame = ori and partFrame(name,ori,self.netlist[pos].mirror,self.netlist[pos].falling)
    local ax,ay,aw,ah = partArea(name,ori or 0)

    if rect.overlap({x+ax,y+ay,aw,ah},{math.ceil(self.offset.x*0.2),math.ceil(self.offset.y*0.2),self.pane.width*0.2,self.pane.height*0.2}) then
      local cx,cy = x*5-self.offset.x,y*5-self.offset.y
      local image,anchor = table.concat({self.dir,"components/",component[name].file or name,".png"}),{component[name].anchor()}
      if (self.defaults.iconstyle == 2) then
        if component[name].printed then
          image = image..(":printed")
          if ori then
            image = table.concat({image,".",frame})
          end
        elseif ori then
          image = table.concat({image,":default.",frame})
        end
      elseif (self.defaults.iconstyle == 1) then
        if component[name].iec then
          image = image..(":iec")
          if ori then
            image = table.concat({image,".",frame})
          end
        elseif ori then
          image = table.concat({image,":default.",frame})
        end
      elseif ori then
        image = table.concat({image,":default."..frame})
      end
      if component[name].frame then
        anchor = {frameAnchor(name,ori or 0)}
      elseif ori == 1 or ori == 3 then
        anchor = {anchor[2],anchor[1]}
      end
      local imagePos = vec2.add({cx,cy},anchor)

      if component[name].sub then
        local part = self.netlist[pos]
        local directives = (self.action == "moving" and pos == self.moveComponent.pos) and "?multiply=FFFFFF88" or ""
        drawSubBlock(name,x,y,ori or 0,subBlockPins(part.inputPins,part.outputPins),part.subName,directives,part.mirror)
      elseif _componentDraw[name] then
        local directives = ""
        if self.action == "moving" and pos == self.moveComponent.pos then
          directives = "?multiply=FFFFFF88"
        end
        _componentDraw[name](pos,image,directives,imagePos,cx,cy,ori)
      else
        if self.action == "moving" and pos == self.moveComponent.pos then
          image = image.."?multiply=FFFFFF88"
        end
        self.canvas:drawImage(image,imagePos,1)
      end
    end
  end
end

-- UI interaction

function keyboardEvent.board(key,shift,caps,alt)
  if not self.boardLoaded then return end
  -- while a sub-circuit is worked out, the only key is Backspace (cancel)
  if self.subJob then
    if key == "backspace" then cancelSubJob() end
    return
  end
  -- the node pop-up takes every key while it is open
  if self.nodePopup then
    nodePopupKey(key)
    return
  end

  -- view-only (force field protection): scrolling and the Manual only
  if self.readOnly and not VIEW_ONLY_KEYS[key] then return end

  if SUI.editTextfield then
    if (key == "left" or key == "right") then
      local entry = SUI.screen.board.element[SUI.editTextfield.field].entry
      SUI.editTextfield.cursorPos = math.clamp(SUI.editTextfield.cursorPos + (key == "right" and 1 or -1),0,entry:len())
      return
    else
      local entered = SUI.typeTextfield(self.screen,key,shift,caps)
      if type(entered) == "string" then
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        if entered == "" then
          -- circuits are never left unnamed: clearing the name rolls a new one
          entered = randomCircuitName()
        end
        -- shown in the panel now, saved on Accept
        self.newName = entered
        SUI.screen.board.element.options_circuitName.text = entered
      end
      return
    end
  end

  local scroll = shift and 10 or 1
  if key == "up" or key == "down" or key == "left" or key == "right" then
    if key == "up" then self.offset.y = self.offset.y + (shift and 10 or 1)
    elseif key == "down" then self.offset.y = self.offset.y - (shift and 10 or 1)
    elseif key == "left" then self.offset.x = self.offset.x - (shift and 10 or 1)
    elseif key == "right" then self.offset.x = self.offset.x + (shift and 10 or 1)
    end
    if not shift and self.defaults.wizard then wizardHint("Movement") end
    return
  end

  if key == "home" then self.offset = {x = -self.pane.width/2,y = -self.pane.height/2} end

  if self.action == "typelabel"  and self.label and key ~= "%" then
    typeLabel(key)
    return
  end

  local key = string.lower(key)

  if key == "c" then
    SUI.selectElement("placemode")
    if SUI.screen["board"].element.componentmenu.visible then
      SUI.hideElement("componentmenu")
    else
      SUI.showElement("componentmenu")
    end
    if self.action ~= "component" then action("component") end
    return
  elseif key == "s" then
    -- like C: selects the Sub-circuits tool and shows or hides its list
    SUI.selectElement("subcircuitmode")
    if self.action == "subcircuit" then
      setSubCircuitMenu(not self.subMenuOpen)
    else
      action("subcircuit")
      setSubCircuitMenu(true)
    end
    return
  elseif key == "w" and self.action ~= "wiring" then
    SUI.selectElement("wiringmode")
    action("wiring")
    return
  elseif key == "m" and self.action ~= "move" and self.action ~= "moving" then
    wizardHint("Movemode")
    SUI.selectElement("movemode")
    action("move")
    return
  elseif key == "l" and self.action ~= "label" then
    SUI.selectElement("labelmode")
    action("label")
  elseif key == "n" and self.action ~= "inspect" then
    SUI.selectElement("inspectmode")
    action("inspect")
    return
  elseif key == "delete" then
    wizardHint("Delete")
    SUI.selectElement("deletemode")
    action("delete")
    return
  elseif key == "o" then
    toggleOptions()
    return
  elseif (key == "e" or key == "E") and next(self.netlist) then
    -- E: a Circuit Datastick; Shift+E: a Sub-Circuit Datastick
    vcdataEject(shift)
    return
  elseif key == "h" then
    -- a shortcut, saved at once even while the Options panel is open
    self.defaults.wizard = SUI.toggleElement("options_wizard")
    if self.optionsSnapshot then self.optionsSnapshot.wizard = self.defaults.wizard end
    local saved = self.optionsSnapshot and copyDefaults(self.optionsSnapshot) or self.defaults
    world.sendEntityMessage(player.id(),"setDefaults","macrochip",saved)
    return
  end

  -- mirror component: Shift + Page Up flips top to bottom, Shift + Page
  -- Down left to right (a top-to-bottom flip turned half way round)
  if shift and (key == "pageup" or key == "pagedown") and (self.action == "component" or self.action == "moving") then
    local placing = self.action == "component"
    local name = placing and self.selectedComponent or self.moveComponent.data.name
    if component[name].mirror then
      if placing then
        self.mirror = not self.mirror
        if key == "pagedown" then self.ori = (self.ori + 2) % 4 end
      else
        self.moveComponent.mirror = not self.moveComponent.mirror
        if key == "pagedown" then self.moveComponent.ori = (self.moveComponent.ori + 2) % 4 end
      end
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    else
      pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
    end
    return
  end

  -- rotate component (a mirrored part steps the other way, so Page Up still
  -- turns it the same way on screen)
  if (key == "pageup" or key == "pagedown") and self.action == "component" then
    local sel = self.selectedComponent
    if component[sel].ori then
      local step = key == "pageup" and -1 or 1
      if isMirrored(sel,self.mirror) then step = -step end
      self.ori = math.wrap(self.ori+step,0,3)
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    end
    return
  elseif (key == "pageup" or key == "pagedown") and self.action == "moving" then
    if self.moveComponent.ori then
      local step = key == "pageup" and -1 or 1
      if isMirrored(self.moveComponent.data.name,self.moveComponent.mirror) then step = -step end
      self.moveComponent.ori = math.wrap(self.moveComponent.ori+step,0,3)
    end
    return
  end

  if key == "<" or key == "," or key == "_" then key = "-" end
  if key == ">" or key == "." or key == "=" then key = "+" end

  -- change color of wire/label to be placed
  if key == "-" or key == "+" then
    if self.action == "laywire" or (self.selectedComponent == "hexdisplay" or self.selectedComponent == "indicator") or
     (alt and (self.action == "component" and (self.selectedComponent == "maininput" or self.selectedComponent == "mainoutput"))) then
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
      self.wireColor = math.wrap(self.wireColor+((key == "-") and -1 or 1),0,4)
      SUI.screen.board.element.wiringmode.alternate = self.wireColor
      return
    elseif self.action == "moving" and (self.moveComponent.data.name == "hexdisplay" or self.moveComponent.data.name == "indicator") then
      self.moveComponent.data.color = math.wrap(self.moveComponent.data.color+((key == "-") and -1 or 1),0,4)
      return
    elseif self.action == "moving" and alt and (self.moveComponent.data.name == "maininput" or self.moveComponent.data.name == "mainoutput") then
      self.moveComponent.data.color = math.wrap(self.moveComponent.data.color+((key == "-") and -1 or 1),0,4)
      return
    elseif self.action == "component" then
      selectedComponent(key == "-",alt)
      return
    elseif self.action == "movingnode" then
      self.moveNode.color = math.wrap(self.moveNode.color+((key == "-") and -1 or 1),1,5)
      for pos in pairs(self.moveNode.wire) do
        local pin = self.pins[pos]
        if pin.connections.from then
          for i in pairs(pin.connections.from) do
            if self.moveNode.wire[i] then
              self.pins[pos].connections.from[i] = self.moveNode.color
            end
          end
        end
      end
      SUI.screen.board.element.wiringmode.alternate = self.wireColor
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
      return
    elseif alt and (self.action == "label" or self.action == "placelabel" or self.action == "movinglabel") then
      cycleLabelColor(key == "-" and -1 or 1)
      return

  -- change size of Label to be placed
    elseif self.action == "label" or self.action == "placelabel" or self.action == "movinglabel" then
      self.tempLabel.h = self.tempLabel.h + (key == "-" and -1 or 1)
      if self.tempLabel.h ~= 0 and self.tempLabel.h ~= 6 then pane.playSound("/sfx/interface/actionbar_select.ogg",0,1) end
      self.tempLabel.h = math.clamp(self.tempLabel.h,1,5)
      return
    end
  end

  -- toggle tooltips in inspect mode
  if key == "t" and self.action == "inspect" then
    self.tooltips = not self.tooltips
    pane.playSound("/sfx/interface/clickon_success.ogg",0,0.75)
    return
  end

  mouse.position()
  local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
  local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
  local occupied,sel = boardOccupied(board_x,board_y)
  if occupied then sel = occupied.byName end

  if self.action == "inspect" and occupied then
    if key == "+" or key == "-" then
      local change = key == "," or key == "-"
      inspectComponent(occupied,change,alt)
      return
    elseif key == "i" then
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
      if tooltipData[sel] and tooltipData[sel].manualPage then
        SUI.focus = ""
        initManual(tooltipData[sel].manualPage,self.action)
        self.screen = "manual"
      end
    end
  end

  if key == "f1" then
    SUI.focus = ""
    initManual(1,self.action)
    self.screen = "manual"
  elseif key == "f4" then
    sb.logInfo("\n\nnetlist = "..sb.printJson(self.netlist)..
               "\n\npins = "..sb.printJson(self.pins)..
               "\n\nwiring = "..sb.printJson(self.wiring)..
               "\n\nlabelData = "..sb.printJson(self.labelData).."\n")
  elseif key == "f7" then
    sb.logInfo("\n\nRemote Inputs = "..sb.printJson(self.remoteInputs)..
               "\n\nRemote Outputs = "..sb.printJson(self.remoteOutputs).."\n")
  elseif key == "f8" then
    local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
    local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
    local occupied = boardOccupied(board_x,board_y)
    if occupied and component[occupied.byName] then
      sb.logInfo("\n\n["..occupied.pos.."] "..occupied.byName.."________\n%s",self.netlist[occupied.pos])
    end
    if self.pins[board_x..","..board_y] then
      local pos = board_x..","..board_y
      sb.logInfo("\n Pin ["..pos.."] = "..sb.printJson(self.pins[pos]))
      local root,branch = isPinRoot(pos),isPinBranch(pos)
      sb.logInfo(root and "  - is a root" or (branch and " - is a branch" or " - neither root or branch"))
    end
  elseif key == "f10" then
    wireLog()
  elseif key == "f11" then
    --boardInfo()
  end
end

-- VIEW-ONLY (force field protection, "view" in macrochipce.config; see
-- protection.lua). The editor opens in Inspect mode and stays there: the
-- board can be dragged and scrolled, tooltips and the Manual read, and
-- while the chip is powered on its switches and buttons pressed (a press
-- goes straight to the running chip, as in Power On). Nothing else:
-- saveData and the power buttons do nothing (console.lua), and closing the
-- editor saves nothing.
VIEW_ONLY_KEYS = {up = true, down = true, left = true, right = true, home = true, f1 = true, i = true}

-- View-only: every control but these is greyed out and can't be hovered or
-- clicked. The power buttons still show whether the chip is on, paused or
-- off; only its owner (or anyone where it isn't protected) can change that.
VIEW_ONLY_CONTROLS = {scroll_left = true, scroll_right = true, scroll_up = true,
  scroll_down = true, inspectmode = true}
VIEW_ONLY_TINT = {110, 110, 110}
function viewOnlyControls()
  for name, element in pairs(SUI.screen.board.element) do
    if not VIEW_ONLY_CONTROLS[name] then
      element.inactive = true
      element.tint = VIEW_ONLY_TINT
    end
  end
end

-- Whether a click may go on: the scroll arrows, a click on the board in
-- Inspect (a drag, or a press while powered on), and the release that ends
-- it.
function viewOnlyClick(button,buttonDown)
  if button ~= 0 then return false end
  if not buttonDown then return true end
  if SUI.focus:sub(1,7) == "scroll_" then return true end
  return SUI.focus == "" and self.action == "inspect"
end

function mouse.clickEvent.board(position,button,buttonDown)
  if not self.boardLoaded then return end
  local shift = keyboard.keyState[114] or keyboard.keyState[115]
  local alt = keyboard.keyState[118] or keyboard.keyState[119]
  --sb.logInfo("Alt = "..tostring(alt))

  -- the node pop-up takes every click while it is open
  if self.nodePopup then
    if button == 0 and buttonDown == true then nodePopupClick()
    elseif button == 0 then nodePopupRelease() end
    return
  end

  -- view-only (force field protection): only looking around
  if self.readOnly and not viewOnlyClick(button,buttonDown) then return end

  -- left mouse button
  if button == 0 and buttonDown == true then
    if subCircuitMenuClick() then return end
    if SUI.focus ~= "" then
      SUI.pressed = SUI.focus
      if SUI.focus == "subcircuitmode" then
        -- a tool like Components: selecting it opens the list; clicking it
        -- again while selected shows or hides the list
        local wasTool = self.action == "subcircuit"
        SUI.selectElement("subcircuitmode")
        if wasTool then
          setSubCircuitMenu(not self.subMenuOpen)
        else
          action("subcircuit")
          setSubCircuitMenu(true)
        end
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        return
      elseif SUI.focus == "componentmenu" then
        self.dragging,self.endDrag = "componentmenu","component"
        action("drag")
        return
      elseif SUI.focus == "optionswindow" then
        self.dragging,self.endDrag = "optionswindow",self.action
        action("drag")
        return
      elseif SUI.focus == "options_skinleft" or SUI.focus == "options_skinright" then
        local skins = {"default","foundry","service","cool","avian","avali","station"}
        currentSkin = SUI.table.contains(skins,self.skin)
        self.skin = skins[math.wrap(currentSkin+(SUI.focus == "options_skinleft" and -1 or 1),1,#skins)]
        SUI.screen.board.element.options_skin.selectedFrame = self.skin
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        return
      elseif SUI.focus == "options_delta_left" or SUI.focus == "options_delta_right" then
        self.newDelta = stepTiming(UPDATE_DELTAS,self.newDelta,SUI.focus == "options_delta_left" and -1 or 1)
        showTiming()
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        return
      elseif SUI.focus == "options_rest_left" or SUI.focus == "options_rest_right" then
        self.newRest = stepTiming(REST_INTERVALS,self.newRest,SUI.focus == "options_rest_left" and -1 or 1)
        showTiming()
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        return
      elseif SUI.focus:sub(1,16) == "options_winsize_" then
        local newSize, newWidth, newHeight = SUI.focus:sub(17)
        if SUI.isSelected("options_winsize_"..newSize) then return end
        SUI.selectElement("options_winsize_"..newSize)
        if newSize == "small" then newWidth, newHeight = 400,290 end
        if newSize == "medium" then newWidth, newHeight = 500,370 end
        if newSize == "large" then newWidth, newHeight = 600,450 end
        SUI.screen.board.element.options_winsize.selectedFrame = newWidth.."x"..newHeight
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        self.newSize = {width = newWidth, height = newHeight}
        return
      elseif SUI.focus == "options_accept" then
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        acceptOptions()
        return
      elseif SUI.focus == "options_cancel" then
        pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        cancelOptions()
        return
      elseif component[SUI.focus] and self.action == "component" then
        SUI.hideElement("componentmenu")
        self.selectedComponent = SUI.focus
        local sel = self.selectedComponent
        -- a part picked from the menu starts as its icon shows it (the long
        -- bus parts lie on their side there), unmirrored; its turn and
        -- mirror then carry on while placing more of it
        self.ori, self.mirror = 0, false
        if component[sel].ori then
          for _, item in ipairs(self.compMenuItems or {}) do
            if item.name == sel and item.rtr then self.ori = 1 end
          end
        end
        if component[SUI.focus].ori then wizardHint("Orientations") end
        if sel == "remoteinput" or sel == "multiremoteinput" then
          self.remInputCat = 1
          if next(self.remoteInputs) or (self.remoteIn == 0 or not self.remoteInputs[self.remoteIn]) then
            self.remoteIn = 1
          else
            self.remoteIn = 0
          end
        elseif sel == "remoteoutput" or sel == "multiremoteoutput" then
          self.remOutputCat = 1
          if next(self.remoteOutputs) or (self.remoteOut == 0 or not self.remoteOutputs[self.remoteOut]) then
            self.remoteOut = 1
          else
            self.remoteOut = 0
          end
        end
        if self.ori > 0 and not component[SUI.focus].ori then self.ori = 0 end
        if not component[SUI.focus].mirror then self.mirror = false end
        return
      elseif SUI.focus == "placemode" then
        if SUI.screen["board"].element.componentmenu.visible then
          SUI.hideElement("componentmenu")
        else
          SUI.showElement("componentmenu")
        end
        SUI.selectElement("placemode")
        action("component")
      elseif SUI.focus == "wiringmode" and self.action ~= "wiring" then
        SUI.selectElement("wiringmode")
        action("wiring")
      elseif SUI.focus == "movemode" and self.action ~= "move" then
        wizardHint("Movemode")
        SUI.selectElement("movemode")
        action("move")
      elseif SUI.focus == "labelmode" and self.action ~= "label" then
        SUI.selectElement("labelmode")
        action("label")
      elseif SUI.focus == "inspectmode" and self.action ~= "inspect" then
        SUI.selectElement("inspectmode")
        action("inspect")
      elseif SUI.focus == "deletemode" and self.action ~= "delete" then
        wizardHint("Delete")
        SUI.selectElement("deletemode")
        action("delete")
      elseif SUI.focus == "options" then
        toggleOptions()
      elseif SUI.focus == "eject_vc" or SUI.focus == "eject_sc" then
        SUI.screen["board"].element[SUI.focus].selected = true
        vcdataEject(SUI.focus == "eject_sc")
      elseif SUI.focus:sub(1,6) == "power_" then
        local power = ({power_on = "on", power_pause = "pause", power_off = "off"})[SUI.focus]
        if power and power ~= (self.power or "on") then
          SUI.selectElement(SUI.focus)
          setEditorPower(power)
          pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
        end
      end
      if SUI.screen["board"].element[SUI.focus].sounds and SUI.screen["board"].element[SUI.focus].sounds.click then
        pane.playSound(SUI.screen["board"].element[SUI.focus].sounds.click,0,1)
        return
      end
    elseif (self.action == "inspect" or self.action == "move") and SUI.focus == "" then
      local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
      local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
      local occupied = boardOccupied(board_x,board_y)
      local control = occupied and self.action ~= "move" and occupied.byName
      -- (view-only: presses only while powered on, straight to the chip)
      local canPress = not self.readOnly or (self.power or "on") == "on"
      if canPress and (control == "switch" or control == "switchbank" or control == "button" or control == "buttonedge") then
        local index
        if control == "switchbank" then
          -- the switch whose output pin is nearest along the bank, however
          -- it is turned or flipped (between two, the later one)
          local bank = self.netlist[occupied.pos]
          local across = (bank.ori or 0) % 2 == 1
          local bestD
          for i,pin in ipairs(bank.outputPins or {}) do
            local px,py = getXY(pin)
            local d = across and math.abs(board_y - py) or math.abs(board_x - px)
            if not bestD or d <= bestD then index,bestD = i,d end
          end
        end
        local part = self.netlist[occupied.pos]
        local isButton = control == "button" or control == "buttonedge"
        if not (isButton and (part.on or part.held)) then
          pane.playSound(isButton and "/sfx/objects/tinywallbutton.ogg" or "/sfx/interface/clickon_success.ogg",0,1)
          if (self.power or "on") == "on" then
            -- Power On: a small press message; the chip applies it and the
            -- live view shows the result
            world.sendEntityMessage(pane.sourceEntity(),"press",occupied.pos,index)
            editorLog("press", {pos = occupied.pos, part = control, index = index, mode = "message to chip"})
          else
            -- paused or off: the editor's own copy, saved to the chip
            pressControl(self.netlist,self.pins,occupied.pos,index)
            editorLog("press", {pos = occupied.pos, part = control, index = index, mode = "editor copy ("..tostring(self.power)..")"})
            saveData()
          end
        end
      elseif self.action == "subcircuit" then
        -- placing a selected sub-circuit arrives with the block art; until
        -- then a click on the board just hides the list
        if self.subMenuOpen then setSubCircuitMenu(false) end
      elseif self.action == "inspect" or (self.action == "move" and occupied == false) then
        self.dragging,self.endDrag = "board",self.action
        action("drag")
      else
        action("move")
        consoleActions()
      end
    else
      consoleActions()
    end

  -- left mouse button released

  elseif button == 0 and not buttonDown then
    -- the eject buttons spring back when released
    for _, name in ipairs({"eject_vc", "eject_sc"}) do
      local element = SUI.screen["board"].element[name]
      if element then element.selected = false end
    end
    if self.action == "drag" then
      self.dragging = nil
      action(self.endDrag)
    elseif SUI.focus == SUI.pressed then
      -- Options settings preview here and are saved on Accept (see acceptOptions)
      if SUI.focus == "options_hide" then
        self.hide = SUI.toggleElement("options_hide")
        if self.hide then self.camo = false end
      elseif SUI.focus == "options_camo" then
        self.camo = SUI.toggleElement("options_camo")
        if self.camo then self.hide = false end
      elseif SUI.focus == "options_default" then
        if SUI.isSelected(SUI.focus) then
          return
        end
        self.defaults.iconstyle = 0
        SUI.selectElement(SUI.focus)
        refreshComponentMenu()
      elseif SUI.focus == "options_iec" then
        if SUI.isSelected(SUI.focus) then
          return
        end
        self.defaults.iconstyle = 1
        SUI.selectElement(SUI.focus)
        refreshComponentMenu()
      elseif SUI.focus == "options_printed" then
        if SUI.isSelected(SUI.focus) then
          return
        end
        self.defaults.iconstyle = 2
        SUI.selectElement(SUI.focus)
        refreshComponentMenu()
      elseif SUI.focus == "options_greynodes" then
        self.defaults.greynodes = SUI.toggleElement("options_greynodes")
      elseif SUI.focus == "options_wizard" then
        self.defaults.wizard = SUI.toggleElement("options_wizard")
      elseif SUI.focus == "options_keys_us" or SUI.focus == "options_keys_uk" then
        self.defaults.keyboard = SUI.focus:sub(-2)
        keyboard.setLayout(self.defaults.keyboard)
        SUI.selectElement(SUI.focus)
      end
      -- textfield
      if SUI.screen.board.element[SUI.focus].entry then
        local entry = SUI.screen.board.element[SUI.focus].entry
        SUI.editTextfield = { field = SUI.focus,cursorPos = entry:len() }
      end
    end

    if SUI.editTextfield and SUI.focus ~= SUI.editTextfield.field then SUI.editTextfield = nil end
    SUI.pressed = nil

  -- right mouse button

  elseif button == 2 and buttonDown then
    if SUI.focus == "wiringmode" and self.action ~= "inspect" then
      self.wireColor = math.wrap(self.wireColor+(shift and 1 or -1),0,4)
      SUI.screen.board.element.wiringmode.alternate = self.wireColor
      pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
      return
    elseif self.action == "component" then
      selectedComponent(shift,alt)
      return
    elseif self.action == "inspect" and SUI.focus ~= "" then
      if SUI.screen["board"].element[SUI.focus].draggable then
        self.dragging = SUI.focus
        action("drag")
        return
      end
    elseif string.find(self.action,"label") ~= nil then
      pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
      cycleLabelColor(shift and 1 or -1)
      return
    elseif self.action == "laywire" then
      action("wiring")
      return
    elseif self.action == "wiring" then
      local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
      local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
      local occupied = boardOccupied(board_x,board_y)
      if occupied and occupied.nodeType then deleteComponent(board_x,board_y) end
      return
    elseif self.action == "moving" and NODE_POPUP_PARTS[self.moveComponent.data.name] then
      -- a node in hand cycles its number or remote node, as when placing
      inspectComponent({byName = self.moveComponent.data.name,pos = self.moveComponent.pos},shift,alt)
      return
    elseif self.action == "moving" or self.action == "movingnode" or self.action == "movinglabel" then
      action("move")
      return
    elseif self.action == "inspect" then
      local x,y = math.clamp(mouse.x,4,self.pane.width-7),math.clamp(mouse.y,6,self.pane.height-6)
      local board_x,board_y = math.floor((x+self.offset.x)*0.2),math.floor((y+self.offset.y)*0.2)
      local occupied = boardOccupied(board_x,board_y)
      if occupied and NODE_POPUP_PARTS[occupied.byName] then
        openNodePopup(occupied.pos)
      elseif occupied then
        inspectComponent(occupied,shift,alt)
      end
    end

  -- right mouse button released

  elseif button == 2 and not buttonDown then
    if self.action == "drag" and self.dragging ~= nil and self.dragging ~= "board" and self.dragging ~= "componentmenu" then
      action("inspect")
      self.dragging = nil
    end
  end

end

function boardActions()
  local shift = keyboard.keyState[114] or keyboard.keyState[115]
  local scroll = shift and 10 or 1
  if SUI.focus == "" or self.dragging then return end
  if SUI.focus == "scroll_left" then self.offset.x = self.offset.x-scroll end
  if SUI.focus == "scroll_right" then self.offset.x = self.offset.x+scroll end
  if SUI.focus == "scroll_up" then self.offset.y = self.offset.y+scroll end
  if SUI.focus == "scroll_down" then self.offset.y = self.offset.y-scroll end

  if (SUI.focus:sub(1,7) == "scroll_" and not shift) and self.defaults.wizard then
    wizardHint("Movement")
  end
end

function consoleActions()
  mouse.position()
  local board_x,board_y = math.floor((mouse.x + self.offset.x) * 0.2),math.floor((mouse.y + self.offset.y) *0.2)

  -- PLACE COMPONENT
  if self.action == "component" then
    placeComponent(board_x,board_y)

  -- START WIRE
  elseif self.action == "wiring" then
    startWire(board_x,board_y)

  -- MOVE COMPONENT/NODE
  elseif self.action == "move" then
    liftComponent(board_x,board_y)

  elseif self.action == "moving" then
    reinsertComponent(board_x,board_y)

  elseif self.action == "movingnode" then
    reinsertNode(board_x,board_y)

  -- CONTINUE/END WIRE
  elseif self.action == "laywire" then
    layWire(board_x,board_y)

  -- START/WRITE LABEL
  elseif self.action == "label" then
    if not self.label then
      startLabel(board_x,board_y)
    end
    action("typelabel")

  -- PLACE LABEL
  elseif self.action == "placelabel" or self.action == "movinglabel" then
    placeLabel(board_x,board_y)

  -- DELETE
  elseif self.action == "delete" then
    deleteComponent(board_x,board_y)
  end

end

function action(action)
  if action ~= "drag" and action ~= "subcircuit" and self.subMenuOpen then setSubCircuitMenu(false) end
  if self.action == "typelabel" and self.label then
    self.labelData[#self.labelData] = nil
    self.label = false
  end
  if action ~= "component" and SUI.screen["board"].element.componentmenu.visible and self.dragging ~= "componentmenu" then
    SUI.hideElement("componentmenu")
  end
  if action ~= "options" and SUI.elementExists("options") then
    if SUI.screen["board"].element.optionswindow.visible and self.dragging ~= "optionswindow" then
      SUI.hideElement("optionswindow")
    end
  end
  if action == "wiring" then self.selectedWire = {} end
  if action ~= "laywire" and self.tempWire then self.tempWire = nil end
  if action ~= "moving" and self.moveComponent then self.moveComponent = nil end
  if action ~= "movingnode" and self.moveNode then self.moveNode = nil end
  if action ~= "movinglabel" and self.moveLabel then self.moveLabel = nil end
  if action == "drag" then
    if self.dragging == "board" then
      self.drag = { x = self.offset.x+(mouse.x-198),y = self.offset.y+(mouse.y-124) }
    elseif self.dragging then
      local draggingElement = SUI.screen["board"].element[self.dragging]
      self.drag = { x = mouse.x-(198+draggingElement.offset[1]),y = mouse.y-(124+draggingElement.offset[2]) }
      --self.drag = { x = mouse.x-198,y = mouse.y-124 }
    end
  end
  self.action = action
end

-- Component stuff

-- PROTECTED REMOTE NODES (force field protection; see protection.lua).
-- Right-click cycling skips nodes this player may not choose, and a node
-- placed while one is held links to the next node it may choose (none: it
-- is placed unlinked). Links made before are left as they are.
local function remoteFree(entry)
  return entry ~= nil and remoteAccess(entry.pos) == "normal"
end

-- A remote part's list and the index field that points into it.
local function remoteListFor(name)
  if name == "remoteinput" or name == "multiremoteinput" then return self.remoteInputsList or {}, "remoteIn" end
  if name == "remoteoutput" or name == "multiremoteoutput" then return self.remoteOutputsList or {}, "remoteOut" end
end

-- The first index from i on (wrapping) whose node may be chosen, or nil.
function freeRemoteIndex(list, i)
  if #list == 0 then return nil end
  for n = 0, #list - 1 do
    local j = math.wrap((i or 1) + n, 1, #list)
    if remoteFree(list[j]) then return j end
  end
  return nil
end

-- Whether any node by this name may be chosen.
local function nameFree(list, name)
  for _, entry in ipairs(list) do
    if entry.name == name and remoteFree(entry) then return true end
  end
  return false
end

-- The held component's node, cycled with right-click: a step, then more
-- steps while it lands on a node this player may not choose (where every
-- node is protected, it stays where it was).
function selectedComponent(change,alt)
  local list, key = remoteListFor(self.selectedComponent)
  local was = key and self[key]
  selectedComponentStep(change,alt)
  if not key or #list == 0 then return end
  for _ = 1, #list do
    if remoteFree(list[self[key]]) then return end
    selectedComponentStep(change,false)
  end
  self[key] = was
end

function selectedComponentStep(change,alt)
 local sel = self.selectedComponent
 if sel == "edgeswitch" then
   -- right click toggles the Edge Switch between Rising and Falling (the
   -- Edge Detector has its own menu button and no right-click)
   self.edgeFalling = not self.edgeFalling
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
   return
 end
 local comp = {"and","or","nand","nor","xor","xnor"}
 if comp[sel] then
   local currentNumber = SUI.table.contains(comp,sel)
   self.selectedComponent = comp[math.wrap(currentNumber+(change and -1 or 1),1,6)]
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "maininput" and #self.mainInputs > 1 then
   -- change node of Main Input component to be placed
   self.main = math.wrap(self.main+(change and -1 or 1),1,#self.mainInputs)
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "mainoutput" and #self.mainOutputs > 1 then
   -- change node of Main Output component to be placed
   self.main = math.wrap(self.main+(change and -1 or 1),1,#self.mainOutputs)
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "remoteinput" and next(self.remoteInputsList) then
   if not alt then
     if self.remInputCat == 1 then
       self.remoteIn = math.wrap(self.remoteIn+(change and -1 or 1),1,#self.remoteInputsList)
     else
       self.remoteIn = cycleToInputCategory(self.remoteIn,change)
     end
     pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
   else
     self.remInputCat = math.wrap(self.remInputCat+(change and -1 or 1),1,#self.remoteInputCats)
     if not matchCategory(self.remoteInputsList[self.remoteIn].cat,self.remoteInputCats[self.remInputCat]) then
       self.remoteIn = cycleToInputCategory(self.remoteIn,change)
     end
     pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
   end
 elseif sel == "remoteoutput" and next(self.remoteOutputsList) then
   if not alt then
     if self.remOutputCat == 1 then
       self.remoteOut = math.wrap(self.remoteOut+(change and -1 or 1),1,#self.remoteOutputsList)
     else
       self.remoteOut = cycleToOutputCategory(self.remoteOut,change)
     end
     pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
   else
     self.remOutputCat = math.wrap(self.remOutputCat+(change and -1 or 1),1,#self.remoteOutputCats)
     if not matchCategory(self.remoteOutputsList[self.remoteOut].cat,self.remoteOutputCats[self.remOutputCat]) then
       self.remoteOut = cycleToOutputCategory(self.remoteOut,change)
     end
     pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
   end
 elseif sel == "multiremoteinput" and next(self.remoteInputsList) then
   if not alt then
     local start = self.remoteIn
     if self.remInputCat == 1 then
       repeat
         self.remoteIn = math.wrap(self.remoteIn+(change and -1 or 1),1,#self.remoteInputsList)
       until self.remoteInputsList[self.remoteIn].name ~= self.remoteInputsList[start].name or self.remoteIn == start
     else
       repeat
         self.remoteIn = cycleToInputCategory(self.remoteIn,change)
       until self.remoteInputsList[self.remoteIn].name ~= self.remoteInputsList[start].name or self.remoteIn == start
     end
   else
     self.remInputCat = math.wrap(self.remInputCat+(change and -1 or 1),1,#self.remoteInputCats)
     if not matchCategory(self.remoteInputsList[self.remoteIn].cat,self.remoteInputCats[self.remInputCat]) then
       self.remoteIn = cycleToInputCategory(self.remInputCat,change)
     end
   end
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "multiremoteoutput" and next(self.remoteOutputsList) then
   if not alt then
     local start = self.remoteOut
     if self.remOutputCat == 1 then
       repeat
         self.remoteOut = math.wrap(self.remoteOut+(change and -1 or 1),1,#self.remoteOutputsList)
       until self.remoteOutputsList[self.remoteOut].name ~= self.remoteOutputsList[start].name or self.remoteOut == start
     else
       repeat
         self.remoteOut = cycleToOutputCategory(self.remoteOut,change)
       until self.remoteOutputsList[self.remoteOut].name ~= self.remoteOutputsList[start].name or self.remoteOut == start
     end
   else
     self.remOutputCat = math.wrap(self.remOutputCat+(change and -1 or 1),1,#self.remoteOutputCats)
     if not matchCategory(self.remoteOutputsList[self.remoteOut].cat,self.remoteOutputCats[self.remOutputCat]) then
       self.remoteOut = cycleToOutputCategory(self.remOutputCat,change)
     end
   end
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "timer" or sel == "countdowntimer" or sel == "delay" then
   -- one setting up or down, five with Alt (see TIMED_TICKS in circuitinfo.lua)
   self.interval = stepInterval(self.interval,change,self.updateDelta,alt)
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 elseif sel == "hexdisplay" or sel == "indicator" then
   self.wireColor = math.wrap(self.wireColor+(change and -1 or 1),0,4)
   SUI.screen.board.element.wiringmode.alternate = self.wireColor
   pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
 end
end

-- A placed (or moved) node's link, cycled with right-click, skipping
-- nodes this player may not choose as above.
function inspectComponent(occupied,change,alt)
  local sel = occupied.byName
  local list = remoteListFor(sel)
  local part = self.netlist[occupied.pos]
  if not list or not part or #list == 0 then
    inspectComponentStep(occupied,change,alt)
    return
  end
  local multi = sel == "multiremoteinput" or sel == "multiremoteoutput"
  local wasPos, wasName = part.remotePos, part.remoteName
  local function ok()
    if multi then return alt or nameFree(list, part.remoteName) end
    for _, entry in ipairs(list) do
      if entry.pos == part.remotePos then return remoteFree(entry) end
    end
    return true
  end
  inspectComponentStep(occupied,change,alt)
  for _ = 1, #list do
    if ok() then return end
    inspectComponentStep(occupied,change,false)
  end
  -- every node is protected: the link stays as it was
  part.remotePos, part.remoteName = wasPos, wasName
  saveData()
end

function inspectComponentStep(occupied,change,alt)
  local sel = occupied.byName
  if sel == "maininput" and #self.mainInputs > 1 then
    -- change node of placed Main Input
    self.netlist[occupied.pos].node = math.wrap(self.netlist[occupied.pos].node+(change and -1 or 1),1,#self.mainInputs)
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif sel == "mainoutput" and #self.mainOutputs > 1 then
    -- change node of placed Main Output
    self.netlist[occupied.pos].node = math.wrap(self.netlist[occupied.pos].node+(change and -1 or 1),1,#self.mainOutputs)
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif sel == "timer" or sel == "countdowntimer" or sel == "delay" then
    -- one setting up or down, five with Alt (see TIMED_TICKS in circuitinfo.lua)
    local part = self.netlist[occupied.pos]
    part.interval = stepInterval(part.interval,change,self.updateDelta,alt)
    if sel == "countdowntimer" then part.timer = part.interval end
    if sel == "timer" and (part.timer or 0) > part.interval then part.timer = 0 end
    if sel == "delay" then resetDelay(part) end
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif SUI.table.contains({"and","nand","or","nor","xor","xnor"},sel) then
    local comp = {"and","nand","or","nor","xor","xnor"}
    local current = SUI.table.contains(comp,occupied.byName)
    self.netlist[occupied.pos].name = comp[math.wrap(current+(change and -1 or 1),1,6)]
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif SUI.table.contains({"and3","nand3","or3","nor3","xor3","xnor3"},sel) then
    local comp = {"and3","nand3","or3","nor3","xor3","xnor3"}
    local current = SUI.table.contains(comp,sel)
    self.netlist[occupied.pos].name = comp[math.wrap(current+(change and -1 or 1),1,6)]
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif sel == "not" or sel == "buffer" then
    self.netlist[occupied.pos].name = sel == "not" and "buffer" or "not"
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif sel == "remoteinput" and next(self.remoteInputsList) then
    local current = currentKeyVal(self.remoteInputsList,"pos",self.netlist[occupied.pos].remotePos)
    self.netlist[occupied.pos].remotePos = self.remoteInputsList[math.wrap(current+(change and -1 or 1),1,#self.remoteInputsList)].pos
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    if self.netlist[occupied.pos].remotePos ~= current then saveData() end
  elseif sel == "remoteoutput" and next(self.remoteOutputsList) then
    local current = currentKeyVal(self.remoteOutputsList,"pos",self.netlist[occupied.pos].remotePos)
    self.netlist[occupied.pos].remotePos = self.remoteOutputsList[math.wrap(current+(change and -1 or 1),1,#self.remoteOutputsList)].pos
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    if self.netlist[occupied.pos].remotePos ~= current then saveData() end
  elseif sel == "multiremoteinput" then
    if not alt then
      if #self.remoteInputsList > 1 then
        local start = findRemInput(self.netlist[occupied.pos].remoteName,self.netlist[occupied.pos].cat)
        local name,cat = self.remoteInputsList[start].name,self.netlist[occupied.pos].cat
        self.remoteIn = start
        repeat
          self.remoteIn = math.wrap(self.remoteIn+(change and -1 or 1),1,#self.remoteInputsList)
          newName = self.remoteInputsList[self.remoteIn].name
          newCat = self.remoteInputsList[self.remoteIn].cat
        until (newName ~= name and matchCategory(newCat,cat)) or self.remoteIn == start
        self.netlist[occupied.pos].remoteName = newName
        if newName ~= name then saveData() end
      end
    else
      local cat = self.netlist[occupied.pos].cat
      self.remInputCat = (currentVal(self.remoteInputCats,cat))
      self.remInputCat = math.wrap(self.remInputCat+(change and -1 or 1),1,#self.remoteInputCats)
      self.netlist[occupied.pos].cat = self.remoteInputCats[self.remInputCat]
      if cat ~= self.netlist[occupied.pos].cat then saveData() end
    end
    self.netlist[occupied.pos].matches = nil
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
  elseif sel == "multiremoteoutput" then
    if not alt then
      if #self.remoteOutputsList > 1 then
        local start = findRemOutput(self.netlist[occupied.pos].remoteName,self.netlist[occupied.pos].cat)
        self.remoteOut = start
        local name,cat = self.remoteOutputsList[start].name,self.netlist[occupied.pos].cat
        --sb.logInfo("Running check")
        repeat
          self.remoteOut = math.wrap(self.remoteOut+(change and -1 or 1),1,#self.remoteOutputsList)
          newName = self.remoteOutputsList[self.remoteOut].name
          newCat = self.remoteOutputsList[self.remoteOut].cat
          --sb.logInfo(self.remoteOut.."  checking %s, %s fits ~=%s, ==%s",newName,newCat,name,cat)
        until (newName ~= name and matchCategory(newCat,cat)) or self.remoteOut == start
        self.netlist[occupied.pos].remoteName = newName
        if newName ~= name then saveData() end
      end
    else
      local cat = self.netlist[occupied.pos].cat
      self.remOutputCat = (currentVal(self.remoteOutputCats,cat))
      self.remOutputCat = math.wrap(self.remOutputCat+(change and -1 or 1),1,#self.remoteOutputCats)
      self.netlist[occupied.pos].cat = self.remoteOutputCats[self.remOutputCat]
      if cat ~= self.netlist[occupied.pos].cat then saveData() end
    end
    self.netlist[occupied.pos].matches = nil
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
  elseif sel:sub(1,12) == "3statebuffer" then
    local comp = {"3statebufferhigh","3statebufferhighinverting","3statebufferlow","3statebufferlowinverting"}
    local current = SUI.table.contains(comp,sel)
    self.netlist[occupied.pos].name = comp[math.wrap(current+(change and -1 or 1),1,4)]
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  elseif sel == "hexdisplay" or sel == "bcddisplay" or sel == "indicator" then
    self.netlist[occupied.pos].color = math.wrap(self.netlist[occupied.pos].color+(change and -1 or 1),0,4)
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    saveData()
  end
end

function placeComponent(x,y)
  local name = self.selectedComponent
  local comp = component[name]
  local ori = self.ori
  local ax,ay,aw,ah = partArea(name,ori)

  -- check area is clear
  if boardIsOccupied(x+ax,y+ay,aw,ah) then
    pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
    return
  end

  -- place component
  local pos = table.concat({x,",",y})
  local newComponent = SUI.table.deepcopy(comp.data)
  if newComponent.interval then
    newComponent.interval = newComponent.interval ~= 0 and newComponent.interval or self.interval
    newComponent.interval = clampInterval(name, newComponent.interval)
  end
  if newComponent.timer then newComponent.timer = newComponent.timer > 0 and newComponent.interval or 0 end
  if newComponent.color then newComponent.color = self.wireColor end
  if newComponent.special then newComponent.special = nil end         -- don't need to note this within the netlist

  if name == "not" then wizardHint("Notjoke") end

  newComponent.name = name
  newComponent.inputPins,newComponent.outputPins = setComponentPins(name,ori,pos,true,self.mirror)

  self.netlist[pos] = newComponent
  self.occupied[pos] = {x+ax,y+ay,aw,ah}

  -- extra component data
  if component[name].ori then self.netlist[pos].ori = self.ori end
  if isMirrored(name,self.mirror) then self.netlist[pos].mirror = true end
  if name == "edgeswitch" then self.netlist[pos].falling = self.edgeFalling == true end
  if comp.sub and self.selectedSub then
    -- the block keeps its own copy of the table, so it works without the stick
    -- the stick's tables join the circuit's library; the block names them
    local sub = SUI.table.deepcopy(self.selectedSub.sub)
    self.subLibrary = self.subLibrary or {}
    local added, shared = {}, {}
    for id, tbl in pairs(sub.lib or {}) do
      if self.subLibrary[id] then shared[#shared + 1] = id else added[#added + 1] = id end
      self.subLibrary[id] = self.subLibrary[id] or tbl
    end
    table.sort(added); table.sort(shared)
    editorLog("sublibrary", {action = "place", block = pos, name = self.selectedSub.name,
      added = added, shared = shared})
    sub.lib = nil
    self.netlist[pos].sub = sub
    self.netlist[pos].subName = self.selectedSub.name
    self.netlist[pos].shape = SUI.table.deepcopy(comp.shape)
    editorLog("subcircuit", {result = "placed", name = self.selectedSub.name, pos = pos, ori = self.ori})
  end
  if name == "maininput" then
    if self.main > #self.mainInputs then self.main = #self.mainInputs end
    self.netlist[pos].node = self.main
  elseif name == "mainoutput" then
    if self.main > #self.mainOutputs then self.main = #self.mainOutputs end
    self.netlist[pos].node = self.main
  elseif name == "remoteinput" then
    -- (the held node, or the next one this player may choose; none: unlinked)
    local free = freeRemoteIndex(self.remoteInputsList or {},self.remoteIn)
    if free then
      self.remoteIn = free
      self.netlist[pos].remotePos = self.remoteInputsList[free].pos
      self.netlist[pos].cat = self.remoteInputsList[free].cat
    end
  elseif name == "remoteoutput" then
    -- (the held node, or the next one this player may choose; none: unlinked)
    local free = freeRemoteIndex(self.remoteOutputsList or {},self.remoteOut)
    if free then
      self.remoteOut = free
      self.netlist[pos].remotePos = self.remoteOutputsList[free].pos
      self.netlist[pos].cat = self.remoteOutputsList[free].cat
    end
  elseif name == "multiremoteinput" then
    local free = freeRemoteIndex(self.remoteInputsList or {},(self.remoteIn or 0) > 0 and self.remoteIn or 1)
    if free then
      self.remoteIn = free
      self.netlist[pos].remoteName = self.remoteInputsList[free].name
      self.netlist[pos].cat = self.remoteInputCats[self.remInputCat]
    end
  elseif name == "multiremoteoutput" then
    local free = freeRemoteIndex(self.remoteOutputsList or {},(self.remoteOut or 0) > 0 and self.remoteOut or 1)
    if free then
      self.remoteOut = free
      self.netlist[pos].remoteName = self.remoteOutputsList[free].name
      self.netlist[pos].cat = self.remoteOutputCats[self.remOutputCat]
    end
  elseif name == "delay" then
    resetDelay(self.netlist[pos])
  elseif name == "16x4memory" then
    self.netlist[pos].memory = {}
    for address = 1,16 do
      self.netlist[pos].memory[address] = {false,false,false,false}
    end
  end

  saveData()
  pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
end

function liftComponent(x,y)
  local occupied = boardOccupied(x,y)
  if not occupied then
    self.dragging,self.endDrag = "board","move"
    action("drag")
    return
  elseif component[occupied.byName] then
    self.moveComponent = { pos = occupied.pos }
    self.moveComponent.data = self.netlist[occupied.pos]
    self.moveComponent.ori = component[occupied.byName].ori and (self.netlist[occupied.pos].ori or 0)
    self.moveComponent.oldOri = self.moveComponent.ori
    self.moveComponent.mirror = self.netlist[occupied.pos].mirror == true
    self.moveComponent.oldMirror = self.moveComponent.mirror
    if self.ori > 0 and not component[occupied.byName].ori then self.ori = 0 end
    action("moving")
    pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
  elseif occupied.byName == "node" then
    local pin = self.pins[occupied.pos]
    local color = pin.connections.from[next(pin.connections.from)]
    local wire = wireConnections(occupied.pos)
    self.moveNode = { pos = occupied.pos, color = color, wire = wire }
    action("movingnode")
    pane.playSound("/sfx/tools/wiretool.ogg",0,1)
  elseif occupied.byName == "label" then
    self.moveLabel = { pos = occupied.pos }
    self.tempLabel = { text = self.labelData[occupied.pos].text,backing = self.labelData[occupied.pos].backing,color = self.labelData[occupied.pos].color,h = self.labelData[occupied.pos].h }
    pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
    action("movinglabel")
  end
end

function reinsertComponent(x,y)
  local name = self.moveComponent.data.name
  local ori = self.moveComponent.ori
  local ax,ay,aw,ah = partArea(name,ori or 0)
  local occupied = boardIsOccupied(x+ax,y+ay,aw,ah,self.moveComponent.pos)
  local pos = table.concat({x,",",y})

  if occupied then -- can't place there
    pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
    return
  end

  if pos == self.moveComponent.pos and self.moveComponent.ori == self.moveComponent.oldOri
    and self.moveComponent.mirror == self.moveComponent.oldMirror then -- component hasn't been moved!
    pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
    action("move")
    return
  end

  self.netlist[pos] = self.moveComponent.data
  if component[name].ori then self.netlist[pos].ori = ori end
  self.netlist[pos].mirror = isMirrored(name,self.moveComponent.mirror) or nil
  self.netlist[pos].inputPins,self.netlist[pos].outputPins = movePins(name,self.netlist[pos].ori,pos,self.netlist[pos].mirror)
  if self.moveComponent.pos ~= pos then
    self.netlist[self.moveComponent.pos] = nil
    self.occupied[self.moveComponent.pos] = nil
  end
  self.occupied[pos] = {x+ax,y+ay,aw,ah}
  setPins()
  setWiring()
  saveData()
  pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
  action("move")
end

-- Removes the parts the mod no longer has (see unknownParts in
-- circuitinfo.lua) with all their wires, as the Delete tool would, so no
-- wire is left with a loose end. Returns the names removed.
function removeUnknownParts()
  local names = unknownParts(self.netlist)
  if #names == 0 then return names end
  local removed = {}
  for pos, part in pairs(self.netlist) do
    if not component[part.name] then removed[#removed + 1] = part end
  end
  -- out of the netlist first: the wire clean-up recalculates the pins of
  -- every part still in it
  for pos, part in pairs(self.netlist) do
    if not component[part.name] then
      self.netlist[pos] = nil
      if self.occupied then self.occupied[pos] = nil end
    end
  end
  for _, part in ipairs(removed) do
    for _, pin in ipairs(part.inputPins or {}) do
      if self.pins[pin] then deleteInput(pin) end
    end
    for _, pin in ipairs(part.outputPins or {}) do
      if self.pins[pin] then deleteOutput(pin) end
    end
    for _, pin in ipairs(part.inputPins or {}) do self.pins[pin] = nil end
    for _, pin in ipairs(part.outputPins or {}) do self.pins[pin] = nil end
  end
  setPins()
  setWiring()
  return names
end

function deleteComponent(x,y)
  local occupied = boardOccupied(x,y)
  if not occupied then
    self.dragging,self.endDrag = "board","delete"
    action("drag")
    return
  end

  if occupied.byName == "label" then
    pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
    self.labelData[occupied.pos] = nil
    saveData({labelData = self.labelData})
    return
  end

  if occupied.nodeType and occupied.nodeType == "input" then
    -- delete wires to this input from...
    local deleted = deleteInput(occupied.nodePos)
    if deleted then
      for pin in pairs (self.pins[occupied.nodePos].OC) do
        self.pins[occupied.nodePos].OC[pin] = nil
        if self.pins[pin] then self.pins[pin].IC[occupied.nodePos] = nil end
      end
      setPins()
      setWiring()
      saveData()
    end
    pane.playSound("/sfx/tools/wiretool.ogg",0,1)
    return
  end

  if occupied.nodeType and occupied.nodeType == "output" then
    -- delete wires from this output to...
    local deleted = deleteOutput(occupied.nodePos)
    if deleted then
      for pin in pairs (self.pins[occupied.nodePos].IC) do
        self.pins[occupied.nodePos].IC[pin] = nil
        if self.pins[pin] then self.pins[pin].OC[occupied.nodePos] = nil end
      end
      setPins()
      setWiring()
      saveData()
    end
    pane.playSound("/sfx/tools/wiretool.ogg",0,1)
    return
  end

  if occupied.byName == "node" then
    local wire = wireConnections(occupied.pos)
    local deleted = deletePin(occupied.pos)
    if deleted then
      setPins()
      setWiring()
      saveData()
      pane.playSound("/sfx/tools/wiretool.ogg",0,1)
    else
      pane.playSound("/sfx/interface/clickon_error.ogg",0,1)
      return
    end
  end

  if component[occupied.byName] then
    local inputPins,outputPins = self.netlist[occupied.pos].inputPins,self.netlist[occupied.pos].outputPins
    for i in ipairs(inputPins) do
      deleteInput(inputPins[i])
    end
    for o in ipairs(outputPins) do
      deleteOutput(outputPins[o])
    end
    for i in ipairs(inputPins) do
      self.pins[inputPins[i]] = nil
    end
    for o in ipairs(outputPins) do
      self.pins[outputPins[o]] = nil
    end
    pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
  end
  self.netlist[occupied.pos] = nil
  self.occupied[occupied.pos] = nil
  setPins()
  setWiring()
  saveData()
  return
end

-- Board occupied checks

function boardIsOccupied(x,y,w,h,exclude)
  if h == nil then exclude,w,h = w,0,0 end
  -- quick spotcheck
  --local xy = table.concat({x,",",y})
  --if ((exclude and xy ~= exclude) or exclude == nil) and (self.netlist[xy] or self.pins[xy] or self.labelData[xy]) then return true end

  local area = {x,y,w,h}
  --components?
  for pos in pairs(self.occupied) do
    if pos ~= exclude and rect.overlap(area,self.occupied[pos]) then
      return true
    end
  end
  -- labels?
  for pos in pairs(self.labelData) do
    local label = self.labelData[pos]
    if pos ~= exclude and rect.overlap(area,{label.x,label.y,label.w,label.h}) then
      return true
    end
  end
  -- pins?
  local exA
  if not self.moveNode and not self.moveLabel then
    exA = exclude and -- x,y,x+w,y+h excludedArea
    {self.occupied[exclude][1],self.occupied[exclude][2],
     self.occupied[exclude][1]+self.occupied[exclude][3],
     self.occupied[exclude][2]+self.occupied[exclude][4]}
    or nil
  end
  local area = {x,y,x+w,y+h}
  if self.pins[xy] and not (self.moveNode and self.moveNode.pos == xy) and not (exA and rect.contains(exA,{x,y})) then
    return true
  end
  for pos in pairs(self.pins) do
    local px,py = getXY(pos)
    if pos ~= exclude and self.pins[pos].node == nil and rect.contains(area,{px,py}) then return true end
  end
end

function boardOccupied(x,y,w,h,exclude)
  if type(w) == "nil" then w,h = 0,0 end
  if type(x) == "string" then x,y = getXY(x) end
  local xy = table.concat({x,",",y})
  local area = {x,y,w,h}

  -- components?
  for pos in pairs(self.occupied) do
    if pos ~= exclude and rect.overlap(area,self.occupied[pos]) then
      local comp = self.netlist[pos]
      local name,ori,info = comp.name,comp.ori
      if component[name].info then
        info = {}
        for key in pairs(component[name].info) do
          info[key] = comp[key]
        end
      end
      if self.pins[xy] then
        local pin = self.pins[xy]
        local nodeName = pin.node == "input" and component[name].inputName[pin.num] or component[name].outputName[pin.num]
        -- a sub-circuit's pins show the names etched in the Pilec
        if type(comp.sub) == "table" then
          local list = pin.node == "input" and comp.sub.inputs or comp.sub.outputs
          local named = type(list) == "table" and list[pin.num] and list[pin.num].name
          if type(named) == "string" and named ~= "" then nodeName = named end
        end
        return { byName = name, pos = pos, info = info, ori = ori,
                 nodeType = pin.node, node = pin.num, nodePos = xy,
                 nodeName = nodeName,
                 nodeOffset = pin.node == "input" and component[name].inputPosition[pin.num] or component[name].outputPosition[pin.num] }
      end
      return { byName = name, pos = pos, info = info, ori = self.netlist[pos].ori }
    end
  end

  -- labels?
  for pos in pairs(self.labelData) do
    local label = self.labelData[pos]
    if pos ~= exclude and rect.overlap(area,{label.x,label.y,label.w,label.h}) then
      return { byName = "label", pos = pos }
    end
  end

  -- pins?
  local exA
  if not self.moveNode and not self.moveLabel then
    exA = exclude and -- x,y,x+w,y+h excludedArea
    {self.occupied[exclude][1],self.occupied[exclude][2],
     self.occupied[exclude][1]+self.occupied[exclude][3],
     self.occupied[exclude][2]+self.occupied[exclude][4]}
    or nil
  end

  local area = {x,y,x+w,y+h}
  if self.pins[xy] and not (self.moveNode and self.moveNode.pos == xy) and not (exA and rect.contains(exA,{x,y})) then
    return { byName = "node", pos = xy }
  end

  for pos in pairs(self.pins) do
    local px,py = getXY(pos)
    if pos ~= exclude and self.pins[pos].node == nil and rect.contains(area,{px,py}) then
      return { byName="node(s)" }
    end
  end
end

-- Remote nodes / Categories

function findRemInput(name,cat)
  for i in ipairs(self.remoteInputsList) do
    if self.remoteInputsList[i].name == name and matchCategory(self.remoteInputsList[i].cat,cat) then
      return i
    end
  end
  return 1
end

function findRemOutput(name,cat)
  for i in ipairs(self.remoteOutputsList) do
    if self.remoteOutputsList[i].name == name and matchCategory(self.remoteOutputsList[i].cat,cat) then
      return i
    end
  end
  return 1
end

function cycleToInputCategory(start,change,cat)
  local list = self.remoteInputsList
  local number = start
  local wanted = cat or self.remoteInputCats[self.remInputCat]
  repeat
    number = math.wrap(number+(change and -1 or 1),1,#list)
    local found = matchCategory(list[number].cat,wanted)
  until found or number == start
  return number
end

function cycleToOutputCategory(start,change,cat)
  local list = self.remoteOutputsList
  local number = start
  local wanted = cat or self.remoteOutputCats[self.remOutputCat]
  repeat
    number = math.wrap(number+(change and -1 or 1),1,#list)
    local found = matchCategory(list[number].cat,wanted)
  until found or number == start
  return number
end

-- Macrochip Wizard

function wizardHint(hint)
  if not hint or self.hint.text or self.hinted[hint] then return end -- already displaying a hint or have given this hint
  --local _,lines = x:gsub("\n","")
  --lines = lines+1
  if hint == "Buttons" then
    self.hint.text = "Buttons and Switches are helpful to test\na circuit with. You can operate them once\nplaced whilst you are in ^yellow;Inspect Mode^white;."
  elseif hint == "Circuitname" then
    self.hint.text = "Hmm, the circuits current name...\n  ^cyan;"..self.circuitname.."^white;\n...not very descriptive, is it?"
  elseif hint == "Circuitname2" then
    self.hint.text = "You can change the circuits name in\nthe Options menu, if you like."
  elseif hint == "Greetings" then
    local greeting = {
	  "Overjoyed. ",
	  "Delighted. ",
	  "Humble. ",
	  "Respectful. ",
	  "Hello! I am your Macrochip's consoles\nWizard!",
	  "Hello! I am your Macrochip Wizard!",
	  "I bid thee greetings!\nI am your Macrochip Wizard!",
	  "Greetings! I am your Macrochip Wizard.\n I'll try to provide some useful tips for you."
	}
    self.hint.text = greeting[math.random(1,4)]..greeting[math.random(5,8)]
  elseif hint == "Notjoke" and math.random(1,3) == 1 then
    self.hinted.jokes = self.hinted.jokes + 1
    local joke = {
  	  "The basic logic gates are all available\nI see... even the one thats NOT!",
      "I may be a Wizard but that doesn't mean\nthat I can NOT be a comedian too.",
      "It's NOT too late to laugh at my jokes,\nyou know!",
      "How can these NOT be funny! *sigh*",
	}
    self.hint.text = joke[self.hinted.jokes]
  elseif hint == "Movement" then
    self.hint.text = "You can hold ^green;shift^white; to scroll about faster\nwith the cursor keys or board arrows."
  elseif hint == "Movemode" then
    self.hint.text = "Click on a placed component to 'lift'\nit up and then once more to place it down.\nComponents will retain their wire connections."
  elseif hint == "Orientations" then
    self.hint.text = "You can rotate most components with\nthe ^green;Pageup^white; and ^green;Pagedown^white; keys whilst\nyou are placing or moving them."
  elseif hint == "Wirecolor" then
    self.hint.text = "The current wire color can be changed\nwith the ^green;+/-^white; or ^green;</>^white; keys or by right clicking\nthe ^yellow;Wiring Mode^white; icon."
  elseif hint == "Delete" then
    self.hint.text = "Click on a placed component to delete it and all\nof its connected wires. If you click on a components\nnode you will delete all wires to that node instead."
  end
  if self.hint.text then
    self.hint.timer = 0
	if hint ~= "Notjoke" then 
	  self.hinted[hint] = true
	else
	  self.hinted["Notjoke"] = self.hinted.jokes > 4
    end
  end
end

-- Logger

function boardInfo()
  -- Currently broke!
  if not next(self.netlist) then sb.logInfo("\n\n  * NETLIST DATA *\n  Empty\n") return end
  local info = "\n\n  * NETLIST DATA *"
  for pos in pairs(self.netlist) do
    local comp = self.netlist[pos]
    info = info.."\n\n  netlist["..pos.."] '"..tooltipData[comp.name].name.."'"
    if comp.name == "maininput" or comp.name == "remoteinput" then goto outputs end
    for node in ipairs(comp.inputPins) do
      info = info.."\n    ○ Input Node "..node.." {"..tostring(comp.inputLevel[node]).."}"
      if not next(comp.inputPins[node]) then info = info.." - No connections" end
      for connection in pairs(comp.inputPins[node]) do
        local compPos,compNode = comp.inputPins[node][connection].pos,comp.inputPins[node][connection].node
        info = info.."\n    └── Connected to netlist["..compPos.."] '"..tooltipData[self.netlist[compPos].name].name.."' Output Node "..compNode
      end
    end
    ::outputs::
    if comp.name == "mainoutput" or comp.name == "remoteoutput" then goto next end
    for node in ipairs(comp.outputPins) do
      info = info.."\n    ● Output Node "..node.." {"..tostring(comp.outputLevel[node]).."}"
      --[[
      if not next(comp.outputPins[node]) then info = info.." - No connections" end
      for connection in pairs(comp.outputPins[node]) do
        local compPos,compNode = comp.outputPins[connection].pos,comp.outputPins[connection].node
        info = info.."\n    └── Connected to netlist["..compPos.."] '"..tooltipData[self.netlist[compPos].name].name.."' Input Node "..compNode
      end
      --]]
    end
    ::next::
  end
  sb.logInfo(info.."\n")
end


-- Find table value/key positions

function currentVal(t,v)
  -- find (v)alue in (t)able
  for i in ipairs(t) do
    if t[i] == v then return i end
  end
  return 0
end

function currentKeyVal(t,key,v)
  for i in ipairs(t) do
    if t[i][key] == v then return i end
  end
  return 0
end

-- Chip timing shown in the Options panel. The same lists as the chip uses
-- (macrochip.lua); a value the list does not hold snaps to the nearest one.
UPDATE_DELTAS = {1, 2, 3, 4, 5, 6, 11, 16, 21, 31, 46, 61}
REST_INTERVALS = {0, 0.05, 0.1, 0.15, 0.2, 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 5}

-- Arrows step through the list and wrap around at either end.
function stepTiming(list, value, dir)
  local index = 1
  for i, v in ipairs(list) do
    if v <= (value or list[1]) + 1e-9 then index = i end
  end
  return list[(index - 1 + dir) % #list + 1]
end

-- The defaults from macrochipce.config, as the chip reads them, so values
-- faster than the defaults can be shown in red and the rest in green.
function timingDefaultsClient()
  if not self.timingDefaults then
    local ok, settings = pcall(root.assetJson, "/macrochipce.config")
    settings = ok and type(settings) == "table" and settings or {}
    local delta, rest = 2, 0.25
    if type(settings.defaultUpdateDelta) == "number" then
      for _, v in ipairs(UPDATE_DELTAS) do
        if v == settings.defaultUpdateDelta + 1 then delta = v end
      end
    end
    for _, v in ipairs(REST_INTERVALS) do
      if v == settings.defaultRestInterval then rest = v end
    end
    self.timingDefaults = {delta = delta, rest = rest}
  end
  return self.timingDefaults.delta, self.timingDefaults.rest
end

-- In the Options panel the update delta shows as ticks waited (0 ticks is
-- the fastest) and the rest interval in seconds, including "0 s".
function showTiming()
  local delta, rest = self.newDelta or 2, self.newRest or 0.25
  local defaultDelta, defaultRest = timingDefaultsClient()
  local element = SUI.screen.board.element
  local waited = delta - 1
  element.options_delta.text = waited == 1 and "1 tick" or waited.." ticks"
  element.options_rest.text = (string.format("%.2f", rest):gsub("0+$", ""):gsub("%.$", "")).." s"
  setTextColor("options_delta", delta < defaultDelta and {255,96,96} or {96,224,96})
  setTextColor("options_rest", rest < defaultRest and {255,96,96} or {96,224,96})
end

-- An element's text parts live in the screen's part list, not on the element.
function setTextColor(elementName, color)
  for _, part in ipairs(SUI.screen.board.parts or {}) do
    if part.elementName == elementName and part.text then part.color = color end
  end
end

-- SUB-CIRCUIT LIST
-- Lists the Sub-Circuit Datasticks in the player's inventory (found by
-- scanSubCircuits in console.lua), by circuit name, each with its block
-- drawn at half size. Clicking one selects it for placing. Drawn over the
-- board, beside the toolbar.
SUBMENU_ROWS = 7
SUBMENU_WIDTH = 260
SUBMENU_ROW_HEIGHT = 24
SUBMENU_THUMB_W, SUBMENU_THUMB_H = 70, 21   -- room for a block's picture

function setSubCircuitMenu(open)
  self.subMenuOpen = open
  if open and SUI.screen.board.element.componentmenu.visible then SUI.hideElement("componentmenu") end
  self.subPage = self.subPage or 1
end

-- The panel's rectangle and the rows on the current page.
function subCircuitMenuLayout()
  local list = self.subList or {}
  local pages = math.max(1, math.ceil(#list / SUBMENU_ROWS))
  self.subPage = math.max(1, math.min(self.subPage or 1, pages))
  local first = (self.subPage - 1) * SUBMENU_ROWS + 1
  local rows = math.max(1, math.min(SUBMENU_ROWS, #list - first + 1))
  if #list == 0 then rows = 2 end
  local height = 16 + rows * SUBMENU_ROW_HEIGHT + (pages > 1 and 12 or 0) + 4
  local top = self.pane.height - 48
  local left = 52
  return {left = left, top = top, right = left + SUBMENU_WIDTH, bottom = top - height,
          first = first, rows = rows, pages = pages, list = list}
end

function drawSubCircuitMenu()
  if not self.subMenuOpen then return end
  local m = subCircuitMenuLayout()
  self.canvas:drawRect({m.left - 1, m.bottom - 1, m.right + 1, m.top + 1}, {0, 0, 0, 255})
  self.canvas:drawRect({m.left, m.bottom, m.right, m.top}, {14, 36, 72, 235})
  hobo.drawText("^shadow;SUB-CIRCUITS", (m.left + m.right) / 2, m.top - 8, "mid", "mid", 8, "white")
  if #m.list == 0 then
    hobo.drawText("^shadow;No Sub-Circuit Datasticks", m.left + 6, m.top - 22, "left", "mid", 8, {180, 180, 180})
    hobo.drawText("^shadow;in your inventory.", m.left + 6, m.top - 34, "left", "mid", 8, {180, 180, 180})
    return
  end
  for row = 1, m.rows do
    local entry = m.list[m.first + row - 1]
    local y = m.top - 16 - (row - 0.5) * SUBMENU_ROW_HEIGHT
    local hover = mouse.x >= m.left and mouse.x <= m.right and math.abs(mouse.y - y) < SUBMENU_ROW_HEIGHT / 2
    if hover then
      self.canvas:drawRect({m.left + 1, y - SUBMENU_ROW_HEIGHT / 2, m.right - 1, y + SUBMENU_ROW_HEIGHT / 2}, {60, 110, 180, 200})
    end
    local chosen = self.selectedSub and self.selectedSub.key == entry.key
    drawSubThumb(entry, m.left + 4 + SUBMENU_THUMB_W / 2, y)
    local name = entry.name
    if #name > 22 then name = name:sub(1, 21).."..." end
    hobo.drawText((chosen and "^shadow;^yellow;" or "^shadow;")..name, m.left + 10 + SUBMENU_THUMB_W, y, "left", "mid", 8, "white")
    hobo.drawText("^shadow;"..#entry.sub.inputs.." in, "..#entry.sub.outputs.." out", m.right - 6, y, "right", "mid", 7, {170, 200, 255})
  end
  if m.pages > 1 then
    local y = m.bottom + 8
    hobo.drawText("^shadow;< "..self.subPage.." / "..m.pages.." >", (m.left + m.right) / 2, y, "mid", "mid", 8, "white")
  end
end

-- A list entry's block layout: the one its stick carries, if that fits its
-- table, else worked out now (once; subShape remembers it).
function subEntryShape(entry)
  local shape = entry.shape
  if not (type(shape) == "table" and shape.v == 2 and shape.ins == #entry.sub.inputs
    and shape.outs == #entry.sub.outputs) then
    shape = subShape(entry.sub, entry.name)
    entry.shape = shape
  end
  return shape
end

-- A list entry's block, upright, at half size (smaller if a long block
-- would not fit SUBMENU_THUMB_W x SUBMENU_THUMB_H), centred on (cx, cy).
-- Its corner sits on a whole canvas unit, as the component menu's pictures
-- do: off that grid, half-size sampling drops or doubles every other pixel
-- (an A read as H) and picks up pixels from beside each frame.
-- Only from the layout the stick carries: working one out here, for every
-- row in one frame, runs past Starbound's instruction limit for a frame.
function drawSubThumb(entry, cx, cy)
  local shape = entry.shape
  if not (type(shape) == "table" and shape.v == 2 and shape.ins == #entry.sub.inputs
    and shape.outs == #entry.sub.outputs) then return end
  local name = registerSubCircuitType(shape)
  local style = self.defaults.iconstyle or 0
  local W, H = shape.w * 5, shape.h * 5
  local s = math.min(0.5, SUBMENU_THUMB_W / W, SUBMENU_THUMB_H / H)
  local left, top = math.floor(cx - W * s / 2), math.floor(cy + H * s / 2)
  local sheet = self.dir.."components/tilecircuit.png:"
  local g = subBlockGrid(name, style, 0, false)
  for gy = 0, shape.h - 1 do
    for gx = 0, shape.w - 1 do
      local t = g[gy][gx]
      self.canvas:drawImage(table.concat({sheet, t[1], ".", t[2]}), {left + gx * 5 * s, top - (gy + 1) * 5 * s}, s)
    end
  end
  local lines = (shape.lines and #shape.lines > 0) and shape.lines or subLabelLines(entry.name)
  local block = subLabelBlock(lines, shape.h * 5)
  if block.w == 0 then return end
  local tx, ty = shape.tx or 0, shape.ty or 0
  if style == 2 then tx, ty = shape.ptx or 0, shape.pty or 0 end
  local x, y = math.floor((W - block.w) / 2) + tx, math.floor((H - block.h) / 2) + ty
  local font = self.dir.."components/tilefont.png:"
  for _, glyph in ipairs(block.glyphs) do
    local i = glyph.i
    local frame = table.concat({font, math.floor((i - 1) / 8) + style * 12 + 1, ".", ((i - 1) % 8) * 2 + 1})
    self.canvas:drawImage(frame, {left + (x + glyph.x) * s, top - (y + glyph.y + 7) * s}, s)
  end
end


-- Handles a left click while the list is open. Returns true if the click
-- was on the panel (so nothing else acts on it).
function subCircuitMenuClick()
  if not self.subMenuOpen then return false end
  local m = subCircuitMenuLayout()
  if mouse.x < m.left or mouse.x > m.right or mouse.y < m.bottom or mouse.y > m.top then return false end
  if m.pages > 1 and mouse.y < m.bottom + 14 then
    local mid = (m.left + m.right) / 2
    self.subPage = self.subPage + (mouse.x < mid and -1 or 1)
    if self.subPage < 1 then self.subPage = m.pages elseif self.subPage > m.pages then self.subPage = 1 end
    pane.playSound("/sfx/interface/actionbar_select.ogg",0,1)
    return true
  end
  for row = 1, m.rows do
    local entry = m.list[m.first + row - 1]
    local y = m.top - 16 - (row - 0.5) * SUBMENU_ROW_HEIGHT
    if entry and math.abs(mouse.y - y) < SUBMENU_ROW_HEIGHT / 2 then
      -- pick it up for placing, like a component from the Components menu
      self.selectedSub = entry
      local shape = subEntryShape(entry)
      self.selectedComponent = registerSubCircuitType(shape)
      -- held as the stick's orientation says (set in the MCE Pilec Assembly)
      local orient = subOrient(entry.orient)
      self.ori, self.mirror = orient.rot, orient.mirror
      action("component")
      pane.playSound("/sfx/interface/clickon_success.ogg",0,1)
      editorLog("subcircuit", {result = "selected", name = entry.name, inputs = #entry.sub.inputs, outputs = #entry.sub.outputs,
        size = shape.w.."x"..shape.h})
      return true
    end
  end
  return true
end

-- SUB-CIRCUIT BLOCKS
-- Draws a sub-circuit block from Katherine's tile sheet and font
-- (tilecircuit.png and tilefont.png, frames "<row>.<column>"; the layout
-- comes from subGrid in subcircuit.lua). name is the block's component type,
-- (bx, by) its board position, ori its rotation, mirror whether it is
-- flipped top to bottom (after turning, as components are); the art turns
-- and flips with the block, as a component's sheet does (columns 1-4 and
-- 5-8 of the tile sheet are each other's flips). The name reads from bottom
-- to top when the block stands on its end, and is never mirrored: only its
-- place flips. pins is no longer needed (the layout knows its pins).

function subBlockRect(name, bx, by, ori)
  local ax,ay,aw,ah = component[name].area()
  if ori == 1 or ori == 3 then ax,ay,aw,ah = ay,ax,ah,aw end
  return bx+ax, by+ay, bx+ax+aw, by+ay+ah
end

-- The tiles of a block in one style, rotation and flip, kept once worked out.
function subBlockGrid(name, style, ori, mirror)
  self.subGridCache = self.subGridCache or {}
  local key = name..":"..style..":"..ori..(mirror and ":m" or "")
  local cached = self.subGridCache[key]
  if cached then return cached end
  local shape = component[name].shape
  local g, W, H = subGrid(shape, style), shape.w, shape.h
  for _ = 1, ori do
    g = subTurnGrid(g, H, W)
    W, H = H, W
  end
  if mirror then g = subFlipGrid(g, H, W) end
  self.subGridCache[key] = g
  return g
end

function drawSubBlock(name, bx, by, ori, pins, label, directives, mirror)
  local comp = component[name]
  local shape = comp and comp.shape
  if not (shape and shape.v == 2) then return end
  ori = ori or 0
  local style = self.defaults.iconstyle or 0
  directives = directives or ""
  local x1, y1, x2, y2 = subBlockRect(name, bx, by, ori)
  local left, top = x1*5 - self.offset.x, (y2+1)*5 - self.offset.y
  local sheet = self.dir.."components/tilecircuit.png:"
  mirror = isMirrored(name, mirror)
  local g = subBlockGrid(name, style, ori, mirror)
  for gy = 0, y2 - y1 do
    for gx = 0, x2 - x1 do
      local t = g[gy][gx]
      self.canvas:drawImage(table.concat({sheet, t[1], ".", t[2], directives}),
        {left + gx*5, top - (gy+1)*5}, 1)
    end
  end
  -- the name, centred on the body (or moved where its layout says), upright
  -- or reading from bottom to top
  if not label or label == "" then return end
  -- on the lines its layout chose (one or two), else as the name splits
  local lines = (shape.lines and #shape.lines > 0) and shape.lines or subLabelLines(label)
  local block = subLabelBlock(lines, shape.h*5)
  if block.w == 0 then return end
  local BW, BH = shape.w*5, shape.h*5
  -- (Printed has no panel, so it has its own offset)
  local tx, ty = shape.tx or 0, shape.ty or 0
  if style == 2 then tx, ty = shape.ptx or 0, shape.pty or 0 end
  local x, y, w, h = math.floor((BW - block.w)/2) + tx, math.floor((BH - block.h)/2) + ty, block.w, block.h
  for _ = 1, ori do
    x, y, w, h = BH - (y + h), x, h, w
    BW, BH = BH, BW
  end
  if mirror then y = BH - (y + h) end
  local font = self.dir.."components/tilefont.png:"
  for _, glyph in ipairs(block.glyphs) do
    local i = glyph.i
    local frame = table.concat({font, math.floor((i-1)/8) + style*12 + 1, ".", ((i-1)%8)*2 + 1, directives})
    if ori % 2 == 0 then
      self.canvas:drawImage(frame, {left + x + glyph.x, top - (y + glyph.y + 7)}, 1)
    else
      -- turned a quarter anticlockwise: the glyph cell's corner moves to
      -- (its y, block width - its x - 7) in the turned box
      local cx, cy = x + glyph.y + 3.5, y + (block.w - glyph.x - 7) + 3.5
      self.canvas:drawImageDrawable(frame, {left + cx, top - cy}, 1, {255,255,255,255}, math.pi/2)
    end
  end
end

-- The pins of a block as a map of board cells to "in"/"out".
function subBlockPins(inputPins, outputPins)
  local pins = {}
  for _, cell in ipairs(inputPins or {}) do pins[cell] = "in" end
  for _, cell in ipairs(outputPins or {}) do pins[cell] = "out" end
  return pins
end
