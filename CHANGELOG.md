# Changelog

## 0.1.0 (in development)

Baseline: Macrochip v4.11 by Storm_UK.

Fixes:
- The 16x4 Memory's Master Reset never wiped its words (its "wipe" was lost
  on the way back from the part), and a chip writing to a Memory never
  settled while Read/Write stayed high. Both are fixed.
- The node list on Datastick tooltips ran past the frame with 16 named
  pins; it now fits.
- Removing a Remote Output that a Multi-Remote Output was driving stopped
  the chip's script with an error, freezing its outputs (lights stayed on).
  Removing a Remote Input or Output now clears every Multi-Remote's list of
  matches (the old code removed entries by the wrong key, so none were ever
  removed), and a node removed mid-evaluation is skipped.
- Every wire change on a Remote Input messaged every Macrochip in the world,
  loading any that were unloaded to do it (from the original mod: the
  engine's call was mistaken for the object's own start-up call). Remote
  Inputs now message chips only when placed or renamed, and neither kind of
  remote node loads chips to message them, which made removing many at once
  stall the game. An unloaded chip reads the node list when it next loads.
- A Multi-Remote just placed or assigned showed its name in red (matching
  nothing) until the editor was reopened; it now counts its matches at once.
- The Macrowizard's backdrop grows to fit long notes (it held three lines).
- Tooltips for the Main, Remote and Multi-Remote nodes no longer draw their
  picture over the description, and the Main Input and Output show their
  line in tooltips and the component menu.
- Placed Multi-Remote Outputs cycled names in one direction only, whichever
  way you clicked.
- Tooltips for the Switch, Switch Bank, Buttons and the Main, Remote and
  Multi-Remote nodes show the chosen icon style, with their pins named (they
  showed fixed pictures in the default style).
- Choosing the Multi-Remote Output in the component menu now resets its
  category, as the Remote Output does (it checked the Multi-Remote Input).
- 4-bit ALU: Select inputs read in the documented order (pin 10 = S3 down to
  pin 13 = S0), matching the Macrochip Patch. Circuits built for the original
  Macrochip without the patch may need their ALU Select wiring reversed.
- `alu.lua` (an unused work-in-progress ALU file from the original mod, not
  loaded by anything): fixed an unbalanced parenthesis, removed a leftover
  duplicate gate definition, and aligned its Select order. No effect in game.
- ALU manual page: corrected the Select order and the notation legend
  (+ is Or, letters side by side are And, a circled + is Exclusive Or).
- Decimal and hexadecimal displays: restore their chosen colour when loaded;
  colour can be cycled by hand at any time, even when wired; the fifth input
  acts as Enable (when wired and low, the display turns off), matching the
  Macrochip Patch.
- 3-input OR, IEC style: two of its four rotations showed the nodes on the
  wrong sides; the art now matches the real nodes.
- The component menu now switches to the new icon style as soon as it is
  chosen, instead of after reopening the editor.
- Component tooltips in the editor now show the chosen icon style (they always
  showed the default art).
- Random circuit names can now use every character, and names made in quick
  succession no longer repeat.
- Data flip-flop: with Set and Reset both high, Q and Q' are now both high, as
  the manual describes (before, Reset won and Q' alone was high).
- JK flip-flop: added its missing manual page (after the Data flip-flop).
- SR Latch: added its own manual page (after the JK flip-flop); later pages
  move up one.
- Toggle flip-flop manual page: no longer mentions inverting T, which went
  with the Inverted T Flip-flop; it suggests a NOT gate in front of T.
- SR Latch and JK flip-flop follow real chips too. On the SR Latch, Set and
  Reset both high make Q and Q' both low (before, Reset won). On the JK
  flip-flop, S' and R' both low make Q and Q' both high (before, it kept its
  state and its clock still worked).
- Priority encoders follow real chips: with no input on, every output goes
  off (they held their last value), and they gain a Valid (V) output that is
  on whenever an input is. Chips whose encoder outputs are wired are held
  for review, like the latch changes.
- Flip-flops and the SR Latch race when Set and Reset are released on the
  same tick, as real latches do: Q settles high or low at random (45% each),
  and 10% of the time it rings first (Q high for a tick, then Q' high for a
  tick, then it rolls again). Set or Reset switched back on, or a clock
  edge that drives the part, ends a ring at once. While a part rings, its
  chip evaluates every tick, as though its Update Delta and Rest Interval
  were both instant, and the whole circuit runs at that pace until the ring
  settles (a badly wired latch costs the circuit its timing). The chip's
  settings are not changed, Delays keep their real time through a ring, and
  the editor's preview rings the same way.
  The new `fixedChaosSeed` setting in macrochipce.config gives each chip its own
  generator seeded from its circuit, so results repeat for testing.
- Circuits saved before a part's behaviour changed, where the change can
  show (here, a Data, JK or SR part with both Set and Reset wired), power
  off when loaded, and the editor names the parts. Switching the chip on
  accepts the change. Other circuits run as before.
- 4-bit Carry Look-Ahead (now in the menu): its carry outputs are fixed
  (a typo made it compute them twice, the second time wrongly), and it now
  pairs with the 4-bit ALU directly. Four ALUs and a CLA add 16 bits, and
  its PG and GG outputs feed a second CLA for 64; checked against ripple
  carry over thousands of random sums.
- Pressing [I] over a component in the menu now opens its own manual page;
  most opened the page before it, and the shift registers opened the
  Demux page.
- Menu: "Multiplexer" and "Demultiplexer" spelling fixed.
- Circuits saved before a part gained its Enable (E) or Clear (CLR)
  input no longer stop the Macrochip (opening one dropped you from the
  world). The missing pins are added, unwired, when the chip loads, so E
  counts as on and the circuit behaves as before; the 4-bit Shift
  Register's E moves to its new spot unless it is already wired.
- A Macrochip whose script has stopped no longer disconnects you when you
  interact with it (its fallback interaction used a name Starbound 1.4.4 no
  longer has).

Performance:
- Chips rest when idle. After a tick in which nothing in the circuit changes
  (no output, pin, timer, counter or in-flight delay), the chip stops
  re-evaluating until a main input changes or the circuit is edited. Chips
  that use remote inputs passively scan instead (see below). Circuit behaviour is unchanged. This is `"sleepLevel" : "low"` in
  `macrochipce.config`.

Changes:
- Delay rebuilt: instead of a string with one character per tick, it keeps
  only the changes still travelling through it. Output is identical tick for
  tick; long delays no longer cost more than short ones. Delays saved by
  older versions are converted when the chip loads, including any signal
  already in flight.
- A Macrochip that is picked up and placed again keeps its editor window size.

Performance:
- Timed sleep (`"sleepLevel" : "high"` in `macrochipce.config`, the default).
  When the only thing changing in a circuit is its running clocks (timers,
  countdown timers, edge detector pulses, held buttons, signals travelling
  through delays), the chip advances just those clocks each tick and
  evaluates the circuit again on the exact tick a clock reaches its event.
  When nothing is running at all, the engine stops updating the chip until a
  main input changes or the circuit is edited. Circuit behaviour is
  unchanged.
- Passive scanning. Remote Inputs send no wake signal, so chips that read
  them used to stay fully awake. Where such a chip would sleep, it now only
  looks at the remote inputs it reads (a Remote Input's node, every node a
  Multi-Remote Input matched) and evaluates the circuit only when one has
  changed; in timed sleep it looks at them between clock events. It looks
  once per Rest Interval, or once per Update Delta without one, and these
  chips now rest like any other. Remote Inputs being placed, renamed or
  removed wake it at once. Scans show it as "Passively Scanning". With
  `"sleepLevel" : "off"` these chips run as before.
- Remote Inputs keep their changes like main inputs. Each Remote Input
  numbers every change of its level and keeps its last 8 changes in a world
  property of its own; every chip that reads it remembers the last change it
  saw and replays the newer ones, one per evaluation. No change is lost to
  a rest, an update delta or a passive scan, however short, and chips read
  only the nodes they use instead of the table of every Remote Input in the
  world (which the plain Remote Input read again for each one, every
  evaluation). World properties do not depend on loaded chunks, so this
  works wherever the chips and nodes are.
- With `"verboseLog" : true`, chips log passive scanning ("scan": started,
  with how many nodes and how often; woke, with why) and each catch-up on a
  Remote Input ("remote": the change numbers seen and now, how many changes
  were queued, and any lost to the history limit, merged, or from a node
  placed again). Remote Inputs log their own changes ("src":"remote"). After
  loading, each chip that reads remote inputs logs one summary ("remotes":
  how many it reads, how many have their own record, and which have none
  yet).

Settings:
- `sleepEnabled` and `timedSleep` are replaced by one setting, `sleepLevel`:
  `"off"`, `"low"` (was `sleepEnabled`) or `"high"` (was `timedSleep`).
  Configs that still use the old settings keep working. The default is
  `"high"`; set `"off"` for the original behaviour.

Chip timing:
- Each chip has an update delta (ticks between evaluations while active) and a
  rest interval (how long a settled chip waits before it responds again), set
  in the editor's Options panel and saved with the chip. Defaults come from
  `defaultUpdateDelta` (1 tick) and `defaultRestInterval` (0.25 s) in
  `macrochipce.config`.
- When a chip does not evaluate every tick, main input changes are queued and
  applied in order, so pulses shorter than a rest or an update delta are not
  lost.
- Delays keep their real time at any update delta.
- The update delta is shown as ticks waited between evaluations: 0 ticks
  ("Instant") is every tick, as in the original mod. The default is 1 tick
  (every other tick), about half the work while a chip is active.
- A chip's scan and item text always show its timing, one setting per line,
  with "Instant" and "None" for no waiting; values faster than the defaults
  show in red, the defaults and slower in green (also in the Options panel).
- Chip scans, chip items, Circuit Datasticks and chips written at the
  workstation share one layout: their own opening sentence, then "Stored Data
  Identification" with the circuit name ("No Data Written" for a blank chip),
  then the timing. Scans also show the status, and blank chips read
  "No Circuitry".
- Scans of programmed chips show their status: Active, Resting, Asleep,
  Timed Sleep or Deep Sleep. Active shows as soon as the chip evaluates its
  circuit and stays until it has been quiet for a second, so a busy chip
  reads as Active; the other states show after a quiet second.
- Circuit Datasticks and circuits stored in the Macrochip CE Workstation keep
  their timing, and a chip written from either gets it back. Datasticks show
  the timing under the circuit name; a chip written at the workstation gets
  the same text as a picked-up chip. Circuits stored before this use the
  defaults.
- The timing arrows in the Options panel wrap around at either end.
- The editor's live preview follows the chip's timing: it evaluates every
  update delta, rests after the circuit settles and queues input changes,
  so what you see in the editor matches the chip in the world (to within
  one update and one rest, since the editor cannot know the exact tick the
  chip is on).
- The Options panel is taller, with a new row for the timing settings, and
  some labels are reworded.
- Timers, Countdown Timers and Delays use one list of settings: 1, 2, 3, 4,
  5, 10, 15, 20, 30 and 45 ticks; 1 s to 5 s in quarter seconds; 10, 15, 20,
  30 and 45 s; and 1 minute. Each click of the arrows moves one setting, or
  five while Alt is held.
  Values from older versions that are not on the list (such as 0.35 s) move
  to the nearest setting when the chip loads; a 0.35 s Timer becomes 20
  ticks, so it runs slightly faster or slower than before.
- A timed setting is never shorter than the update delta (at 10 ticks, the
  shortest is 10 ticks; at Instant, 1 tick). Changing the update delta raises
  any that are too short, and the arrows stop at the minimum.
- Button: a press lasts 1 second or one evaluation, whichever is longer, so
  chips with an update delta of 60 ticks or more see it (it was lost). It
  shows pressed for exactly as long as it outputs.
- New Pulse Button: a press outputs for exactly one evaluation. Select the
  Button in the component menu and press Page Up or Page Down to switch to
  it, the same way the Switch Bank is reached from the Switch.
- Edge Detector: the Rise or Fall pulse now lasts exactly one evaluation
  (it was 4 ticks). Circuits that relied on the longer pulse may need a
  Delay or a Countdown Timer to stretch it.
- Countdown Timer: the output now stays on for the full interval after the
  input falls (it turned off one tick early). A 1-tick countdown holds one
  tick longer than a plain gate.
- Delay: the old "1 tick" setting always delayed by 2 ticks, and now shows
  as 2 ticks. A Delay of N ticks holds each change N ticks longer than a
  plain gate.
- Timers fire on the exact tick of their interval (rounding sometimes made
  them one tick late).

Power states:
- Three buttons below the editor's Options gear: Power On, Pause and Power
  Off. The chosen state is the chip's, for every player.
- Pause: the chip stops evaluating and its inputs and outputs hold their
  levels. The editor simulates the circuit from the chip's exact state, with
  the inputs held, so it can be edited and tested safely. Selecting Power On
  or closing the editor resumes the chip with the edited circuit and state
  exactly. If the editor stops checking in for a second (closed,
  disconnected, crashed), the chip powers back on by itself.
- Power Off: the chip stops evaluating, ignores its inputs, and every output
  (main and remote) goes low. The chip looks unlit, its scan says
  "Powered Off", and the editor's grid turns dark red (blue means running;
  the parts keep their full brightness). The editor simulates with
  every main input off, as a test bench. Leaving Power Off (to Power On or
  to Pause) is a cold start: all
  activity is wiped and every part returns to its starting state (switch
  positions, settings and layout are kept; memory chips are cleared). A
  powered-off chip stays off when picked up and placed again.
- Live view: in Power On, the editor no longer runs its own copy of the
  circuit. It shows the chip's real state (wires, lights, timers, counters,
  memory) as reported by the chip, which sends only what changed. What the
  editor shows always matches the chip in the world, at any update delta or
  rest interval. Edits still save the circuit to the chip, which keeps its
  own main inputs and queued input changes.
  Laying or moving a wire now saves to the chip at once (the original
  editor only saved wires with the next other edit or on closing).
- In Power On, clicking a switch, switch bank or button in the editor sends
  the chip a small press message instead of saving the whole circuit, so
  nothing else in the circuit is touched and the live view never flickers.
  While paused or off, clicks act on the editor's own copy as before.
- One editor at a time: while a player has a chip's editor open, others who
  try to open it are told it is in use. The lock is released when the
  editor closes or stops checking in.
- Force field protection: what players may do with a Macrochip or Remote
  node on protected ground (a protected world, outpost or ship) is set by
  "protectedChips" in macrochipce.config. "edit": anyone can edit it.
  "view": the editor opens view-only (drag and scroll the board, read
  tooltips and the Manual, and while the chip is powered on press its
  switches and buttons; nothing else can be changed, and closing saves
  nothing), and a Remote node's window shows its name and category only.
  "refuse" (the default): opening it says it is under force field
  protection and can't be edited. "hidden": the same without the message.
  A chip counts as protected if any tile it covers is. Protected Remote
  nodes are greyed out in the editor's and the Pilec Assembly's node lists
  and skipped by right-click cycling ("view", "refuse"), or left out
  ("hidden"); existing links are kept. A refused player never sees the
  editor open: a protected chip or node answers with an invisible window
  that decides on the player's side. In "refuse" and "hidden", scans of
  protected chips and nodes show no names ("view" shows them as usual), and follow protection as it changes (players nearby
  notice the change and tell the chip or node). Admins can always edit;
  scans are the same for everyone.
- One set of scan rules for chips and Remote nodes. Camouflaged and
  invisible ones read the same way, protected or not: "This wall conceals
  a <chip>." with a wall behind most of it, otherwise "An invisible <chip>
  is located here." In "hidden", they read instead as the wall's own scan
  text with "Though... something seems amiss.", or a failed scan with no
  wall behind most of them; and protected ones that are neither read as an
  ordinary object, with lines per chip skin and for Remote nodes, written
  for each vanilla race. Every chip scan now opens with one of those
  panel lines (for its skin, in the scanner's race's voice) in place of
  "A programmed <chip>." (races without lines of their own still see that).
  Frackin' Universe's Kirhos have their own lines.; in "refuse", a
  protected chip's scan is its panel line and the orange force field line. Remote nodes, which always sit on a wall, say
  "This wall conceals a Remote Input Node." when camouflaged and "An
  invisible Remote Input Node is located here." when invisible. Scans
  follow walls placed or mined behind camouflaged and invisible objects,
  and camouflaged chips and nodes re-copy those walls to their front
  within a couple of seconds, without needing to be interacted with.
- All scan text for chips and Remote nodes now lives in
  racescantext.config, a plain JSON file. Players and other mods
  can add a race or change a line with a small patch mod, without
  unpacking MacrochipCE (the file's header shows how).
- Both config files are optional: every setting in macrochipce.config and
  every line in racescantext.config is checked when read, and anything
  missing, misspelled or of the wrong kind falls back to its built-in
  default (an invalid setting is noted once in starbound.log). Deleting
  either file just runs the mod on its defaults. Chips and nodes remember which
  races' scan lines they set, so a line from a race that's since been
  removed (or a missing racescantext.config) never lingers. Remote node scans now show their
  category, and camouflaged ones no longer write the wall's whole config
  to starbound.log.

Sub-circuits (phase 1, in progress):
- Pressing E in the editor checks whether the circuit can be a sub-circuit:
  no memory, timing or loops. If it can, the editor ejects a Sub-Circuit
  Datastick holding its name and truth table (every combination of
  its inputs, up to 12 inputs and 12 outputs); otherwise a Circuit
  Datastick. The wizard says which stick came out and why (so does the log
  with verboseLog on).
- Inside a sub-circuit, Delays and Countdown Timers act as plain buffers,
  switches and buttons are frozen as they were when E was pressed, and
  lights and displays are ignored. Main inputs and outputs become the block's pins, numbered by node;
  remote inputs and outputs become pins numbered after them.
- A new Sub-circuits button in the editor's toolbar (below Components) lists
  the Sub-Circuit Datasticks in the player's inventory (blank or damaged
  sticks are skipped) by circuit name, with
  their pin counts. The list updates about once a second, so a stick just
  ejected appears without reopening the editor.
- Picking a sub-circuit from the list places it like a component: a block
  sized to its pins and name, rotatable with Page Up / Page Down and
  mirrored top to bottom with Shift + Page Up / Page Down, like components
  (the pins and art turn and flip with it; the name never reads mirrored).
  Each block keeps its own copy of the truth table and gives its outputs in
  one evaluation.
- Sub-circuit blocks are built from the component tile sheet and font
  (tilecircuit.png, tilefont.png), in all three icon styles, by the same
  rules as the hand-made parts: the name runs along a wide body (wrapped to
  two lines when long) inside a panel with a little room all round; inputs
  and outputs sit on opposite sides, on the short ends when they fit, else
  the long sides, else both; pins are spaced a cell apart when there is
  room, else packed, and centred on their sides, the body giving or taking a
  row or column for it. E sits alone on a side when it can, else after the
  inputs. Of the layouts that fit, the generator keeps the best by these
  rules. The panel stands back from the edge to reach a lone
  pin, drawn large with a line, and meets the edge at packed pins, at E and
  where there is no room for a step, with small pins. In the Printed style
  the busier sides carry the pin legs. tilesubcircuit.png is no longer used.
- A Sub-Circuit Datastick carries its block's layout, worked out once when
  it is ejected, so picking it from the Sub-circuits list costs nothing. The
  list shows each block at half size beside its name and pin counts.
- Every sub-circuit block has an Enable (E) input, its last: wired and low,
  all outputs are off; unwired or high, the truth table applies. Blocks
  placed before this are laid out again, so their wires need redoing.
  Sub-circuits can be used inside circuits that are themselves saved as
  sub-circuits.
- The small and medium editor windows are taller, to fit the new button:
  small is 400 x 290 (was 400 x 250) and medium 500 x 370 (was 500 x 350).
  Large stays 600 x 450 so it still fits a 1080p screen. Chips saved at the
  old sizes open at the new ones.
- Macrochip CE Workstation: a second slot, Mount Data, takes Datasticks;
  Insert Chip now takes only chips. Upload stores the circuit of whichever
  slot is filled (with both filled, Upload waits until one is removed).
  Sub-circuits are stored as truth tables, shown with their pin counts and
  their own marker, and can be renamed and deleted like any circuit.
- Datasticks are read-only, as intended by the original mod: the workstation
  never writes or erases one. Download writes the selected circuit to the
  inserted chip(s); for a sub-circuit, or with no chip inserted, it ejects a
  new Datastick of the circuit instead (Datasticks cost nothing). The new
  Write To button copies a mounted Circuit Datastick straight onto the chip,
  without storing it first. Sub-circuits are never written to a chip, they
  are placed in the editor. Erase works on chips only. The help line says
  what the slots hold and what is missing.
- The workstation now keeps a chip it has written or erased, so reopening
  the window no longer shows the chip as it was before.

Interface:
- New "IC blocks" component icon style (printed chips), alongside the default
  ANSI/IEEE and IEC 60617 styles, for all logic gates, in the editor, the
  component menu and component tooltips. The IEC style is redrawn in
  blueprint white.
- Macrochips and Datasticks have their own wider, taller item tooltip with
  circuit-themed art, so long circuit names and the timing lines fit.
- New Sub-Circuit Datastick item; the Circuit Datastick is redrawn.
- Mirroring: Shift + Page Up flips a part top to bottom and Shift + Page
  Down left to right, while placing or moving it. Each mirrored part has its
  own art (columns 5 to 8 of its sheet); a mirrored part keeps the cells it
  covers, and Page Up / Page Down still turn it the same way on screen. The
  four 3-state buffers mirror first, and gain IEC and Printed styles.
  Gates, the Delay, Countdown Timer and Indicator are symmetric and don't
  mirror.
- The Inverted T Flip-flop is removed: mirror a T Flip-flop instead, or add a
  NOT gate in front of T for the old active-low behaviour.
- The Switch, Switch Bank, Button and Pulse Button, and the Main, Remote and
  Multi-Remote Inputs and Outputs, turn with Page Up / Page Down like other
  parts, and have all three styles. The Switch Bank also mirrors (Shift +
  Page Up / Page Down), with A at either end; clicking it still flips the
  switch under the cursor, however it is turned. Page Up / Page Down no
  longer swap between the Switch and the Switch Bank or between the Button
  and the Pulse Button: each has its own place in the component menu.
- Node numbers, Multi-Remote counts and remote distances turn with their
  art; remote names and categories stay under and over it, upright. The
  Main Input and Output's glowing line turns with them.
- Node names and categories are drawn over the board, after every part and
  wire, so a neighbouring part never covers them; remote nodes no longer
  keep empty rows for them, and you can place parts as close as you like.
- Main Inputs and Outputs can be named: a name of up to 5 characters
  belongs to its node number, so every Main Input on that number shows it,
  under the node like a remote node's name. Names are kept per circuit,
  travel on an ejected Datastick as they were at eject (a Sub-Circuit
  Datastick keeps them on its pins), and do not change other chips.
- Named Main Inputs and Outputs show on items and scans. A Circuit or
  Sub-Circuit Datastick or a programmed Macrochip item (picked up, or
  written at the Workstation) with named nodes uses a wider tooltip, listing
  them in a side panel one per line, inputs first; one with none keeps the
  usual tooltip. Scans of placed chips list them inline under "Named
  nodes", inputs and outputs numbered separately. Items keep the names they
  had when they were made; scans follow the editor.
- New station: the MCE Pilec Assembly (Pin-Insertion and Laser-Etching
  Cell), crafted at the same table as the Workstation, for the same
  materials, and known from the start. Mount a Circuit or Sub-Circuit
  Datastick to work on its nodes. Circuit Nodes lists what the circuit has:
  its Main Input and Output numbers, then its Remote and Multi-Remote
  components (a sub-circuit lists its pins). Choose a Main node or pin and
  Rename it (up to 5 characters, Enter to etch) or Unset its name. Remote
  Nodes lists the Remote nodes placed in this world: choose a Remote or
  Multi-Remote component, highlight a node, and Transmit to assign it, or
  Unlink to clear it. A Remote aimed at a node that is not in this world
  shows in orange, with a warning in the info strip. Every change is etched
  onto the stick at once; Reset puts it back as it was when mounted, and
  Erase clears every name and assignment. It never changes a truth table;
  block size and pin positions come later, and the circuit's own name is
  the Datastick Labeler's. Remote parts now remember their node's name, so
  it can be shown where the node is out of reach.
- Sub-Circuit Datasticks carry an orientation (rotation and mirroring)
  beside their block's layout. The editor picks a block up turned and
  flipped as its stick says, and a stick's tooltip, the Workstation's list
  and the Pilec show its Dimensions and Orientation (in place of update
  delta and rest interval, which a sub-circuit does not have). Sticks made
  before this are upright and unmirrored. Groundwork for editing a block's
  size and pin places in the Pilec: a layout can be rebuilt from where its
  pins are, resized up to 25 x 25, and checked against the block layout
  rules, with the reason when an edit is refused.
- The MCE Pilec Assembly lays out Sub-Circuit Datasticks: the Block Layout
  panel draws the block on a 25 x 25 grid with every pin slot around it.
  Click a pin to pick it up, then a free slot to put it down (clicking
  another pin swaps them, keeping the other in hand); anything else puts
  it back. Width and height grow and shrink as the block is seen, from
  alternating ends, and a block grown taller than wide is stored turned so
  it looks the same. Rotate turns it either way; mirror flips it top to
  bottom or left to right. Every change is etched at once and checked
  against the block layout rules, with the reason when one is refused. E
  shows in the Circuit Nodes list but cannot be renamed; its place is set
  on the block. Where a lone pin's large art would leave the name no room,
  it is drawn small instead. Pin names etched here show on the block's pins
  in the editor (they showed numbers).
- The editor's node pop-up (right-click a placed Main, Remote or
  Multi-Remote node in Inspect mode) is redrawn as a narrow node selector:
  a list of nodes, the part's current node below it, and an info strip.
  Every change is saved at once; a click outside closes it. A Main node
  lists every number of its direction: highlight one and press Select to
  make it current, or Rename it (or just type) and press Enter to save the
  name. A Remote or Multi-Remote lists that direction's Remote nodes in this
  world, with each node's position (Remote) or how many share a name, as
  "x2" (Multi-Remote): highlight one and press Transmit to link it; Unlink
  asks first. Typing filters the Remote nodes by name. Categories are no
  longer shown in the pop-up. It fits the small editor.
- Node names may use every printable character except ^ (which starts a
  colour code); they were limited to letters, digits and a few marks.
- Sub-circuits 2.0. A circuit is the full, editable design; a sub-circuit
  is a sealed, predictable block of logic:
  - E always ejects a Circuit Datastick; Shift+E ejects a Sub-Circuit
    Datastick, or says why it can't (nothing is ejected then, and you can
    eject again at once). Two new buttons below the power buttons do the
    same: Eject Circuit Datastick and Eject Sub-Circuit Datastick.
  - Logic only: Delays, Countdown Timers, the Timer and the Randomizer keep
    a circuit from becoming a sub-circuit, as Remote nodes do. Gates,
    switches and buttons (frozen as they are), flip-flops, latches, the
    edge detector, Edge Switch, shift registers, counters and the 16x4
    Memory all work inside one, and so do sub-circuits (always built in).
  - Races are tamed inside a block: Set and Reset together give a fixed
    result instead of a random one, kept until a clean input changes it.
    SR flip-flops and latches turn both outputs off; JK parts turn both on;
    D parts let Reset win; T parts let Set win.
  - A block works out its whole circuit in one evaluation, and its outputs
    all change together, at once. Stored bits (latches, flip-flops,
    memory) step once per evaluation, reading their own state as it was.
    Put Delays around a block for slower timing.
  - A block is built from as few truth tables as it can be, for the least
    Lua work per evaluation, while staying within the storage limit; only
    then is storage kept small. Its Operations (the tables looked up per
    evaluation, at least one) show on the stick as its Cost, e.g.
    "Cost: 44 operations".
  - A block that isn't changing lets its chip sleep, and parts of it whose
    inputs are unchanged are not worked out again. A block still changing
    inside (a stored bit settling) keeps its chip awake until it stops, even
    while its outputs hold still.
  - Blocks are reduced before they are stored: Main Inputs with the same
    node number count once, pins that are never powered and stored bits
    that can never be set are treated as fixed, and anything that never
    reaches an output is left out. A 16x4 Memory with Chip Select unwired,
    or with Master Reset tied to Chip Select, now stores nothing at all.
    Then, as long as anything still changes: a part that only repeats an input
    (an OR with one input wired) is replaced by that input, two identical
    pieces of logic become one, and logic split only to keep tables small
    is joined back wherever it still fits.
  - "subcircuitTableBits" is now only a cap on any one table's inputs
    (default 16, was 12). No table is planned bigger than the storage
    limit could hold on its own, so a stick is not built twice.
  - Building a big sub-circuit pauses often, so the editor stays
    responsive (a 16-input AND used to stop the editor).
  - Grouping counts tables alike (stored once) as one, so a block built of
    many identical parts, like a wide memory, gets far fewer operations.
    Merges that save storage are always made, so a stick over its limit
    shrinks before it is refused, and a retry only lowers the table cap
    below the widest table the last try made.
  - The board stays locked while a sub-circuit is built (clicks could still
    move parts, which the stick then missed).
  - While a sub-circuit is worked out, the editor shows a progress bar with
    each step (one per stateful part), stays responsive, and locks the
    board; Backspace cancels.
  - Each Sub-Circuit Datastick has a storage size, limited by
    "subcircuitStorageKB" (new in macrochipce.config, default 64). A
    circuit that needs more is retried smaller, then refused with how much
    it needed. Storage and Cost replace Dimensions and Orientation in the
    stick's tooltip and the MCE Pilec Assembly; the Workstation shows
    Storage and operations.
  - On a server, the server's settings are used for sub-circuits (and every
    other chip setting except verboseLog).
  - With verboseLog on, every eject logs a /spawnitem line for the stick,
    and how it was built: each part and how it became logic, each table
    size tried with its storage, and the tables the stick holds. Placing a
    block, saving a circuit and opening the editor log the tables added,
    shared, removed and sent, and the server settings the editor received.
  - New "subcircuitTraceLog" in macrochipce.config (default false): logs
    sub-circuit blocks at work, each time a block's outputs change (inputs,
    outputs, parts worked out and parts skipped as idle) and a count every
    few seconds for blocks that stay busy, with their real average time per
    evaluation. For testing.
- New Gigamacrochip: 16 Main Inputs and 16 Main Outputs, four tiles wide by
  eight tall, crafted at the Wiring Station (3 small batteries, 6 silicon
  boards, 8 wire). It wears the Megamacrochip's art, stretched, until it has
  its own. Sub-circuits can now have up to 16 inputs and 16 outputs (was 12).
- Main, Remote and Multi-Remote Input and Output tooltips show their new
  pictures in each icon style.
- The editor's Options choose the keyboard layout for typing (US or UK,
  under Keys; US by default). The editor typed as a UK keyboard only, so on
  a US keyboard some shifted keys gave the wrong character or none, and
  [ ] \ ` never typed at all.
- A circuit with Remote or Multi-Remote Inputs or Outputs is never made a
  sub-circuit: E ejects it as a Circuit Datastick, which says why.
  (Previously its remote nodes became extra pins on the block.)
- Scans of a programmed chip list its Remote and Multi-Remote nodes under
  "Remote nodes", by `[Category] Name`; a Remote aimed where no node stands
  shows as missing. Items and Datasticks leave them out.
- Right-click on a placed Main, Remote or Multi-Remote Input or Output (in
  Inspect mode) opens a list instead of cycling. Main nodes list the chip's
  node numbers with their names: pick a number, type a name, then Accept.
  Remote nodes list every node in reach as `[Category] Name` with its
  position and how many share the name (a Multi-Remote lists each name
  once); typing searches the list, then Assign. Cancel changes nothing.
  Long lists scroll (arrows, dragging the bar, or the Up/Down, Page Up/Down,
  Home and End keys), and the panel can be dragged by its title. While a
  node is held, including one picked up with Move, right-click still cycles
  its number or remote node.
- The Switch, Button and Pulse Button's input is named E (Enable), as their
  art now shows it: with E wired low the output stays off; unwired or high,
  the switch or button works as before.
- The 2-to-4 and 3-to-8 Decoders, the 4-to-2 and 8-to-3 Encoders, the
  Full Adder, the Full Subtractor and the 4-bit Shift Register are redrawn in the sub-circuit tile style, mirror, and
  have all three styles.
- The 4-to-16 Decoder, 16-to-4 Encoder, Half Adder and Half Subtractor,
  4-bit Comparator, 4-bit Sync. Counter, 8-bit Shift Register, 16x4 Memory,
  Data, JK and T Flip-flops and the SR Latch join them: built from the new
  circuit tile set, they mirror and have all three styles. Enable (E) pins
  are drawn as green squares and Clear (CLR) pins as orange
  diamonds.
- New component menu: a larger panel holding every part, laid out by
  group (inputs and outputs, buttons and switches, gates, buffers, timers,
  bus parts, latches and flip-flops, encoders and decoders, multiplexers,
  memory, registers and counters, arithmetic and parity), with each icon's
  hover box fitted to its part.
- Bus Splitters, Combiners, Interleavers, Reversers and Unweavers are two
  cells wider, in line with the other parts; the 6-to-12 Splitter and
  12-to-6 Combiner are also a cell taller at each end, with Enable at the
  bottom.
- Tile-built parts are labelled with their name in the new circuit font, in
  every style, turn and mirror. Labels read bottom to top on parts standing
  on end and never mirror.
- New signal bus parts, each with an Enable (E) input:
  - Bus Splitters (2-to-4, 4-to-8, 6-to-12) copy every input to an A and a
    B output.
  - Bus Combiners (4-to-2, 8-to-4, 12-to-6) OR each A and B input pair.
  - Bus Reversers (4, 8 and 12-bit) flip the order of a bus.
  - Bus Interleavers and Unweavers (4, 8 and 12-bit) weave an A and a B bus
    together and back. Their Mode (M) input, high or unwired, gives
    A1 B1 A2 B2...; low gives B1 A1 B2 A2..., which moves every signal, so
    repeated passes shuffle a bus (three passes reverse 8 bits).
- Multiplexers and demultiplexers are redrawn in all three styles, can be
  mirrored, and gain an Enable (E) input on top. New 8-to-1 Multiplexer and
  1-to-8 Demultiplexer (selects S3 S2 S1; all low picks the top line).
- New 8-bit Sync. Counter (0 to 255), working like the 4-bit one: clock,
  U/D, Set, Min and Max from S1-S8, C-out and B-out, Enable and Master
  Reset.
- Latches and flip-flops, redrawn in all three styles and mirrorable.
  Latches are level-sensitive (they follow their inputs while Enable (E) is
  on; unwired, E counts as on); flip-flops act on the rising clock edge.
  Set (S) and Reset (R) are active high on every one of them, as on CMOS
  4000-series chips, so unwired they do nothing.
  - The original SR Latch is now the Basic SR Latch (same part, so saved
    circuits keep it).
  - New SR Latch: the Basic SR Latch gated by an Enable (E) input. E
    turning off while S and R are both high releases them together, so
    they race.
  - New Data Latch: transparent while E is on, holds while it is off.
  - New JK Latch: while E is on, J sets, K clears, and both together make Q
    oscillate once per evaluation (paced by the chip's Update Delta).
  - New T Latch: Q oscillates once per evaluation while T and E are on.
  - New Earle Latch: a hazard-free Data Latch driven by complementary
    enables E and E', modelled on its real circuit, Q = E·D + E'·Q + D·Q,
    so mismatched enables misbehave as they do in hardware. With one of
    them wired, the other counts as its inverse; with neither, it stays
    closed and holds.
  - New SR Flip-Flop: S sets and R clears Q on each rising clock edge; both
    high at an edge race.
  - New Earle Flip-Flop: copies D to Q only when C rises and C' falls on
    the same tick. With one of them wired, the other counts as its inverse.
  - T Flip-Flop gains Set (S) and Reset (R) on its top and bottom edges;
    existing ones have them unwired and behave as before.
  - JK Flip-Flop: Set and Reset are now active high (S and R), like every
    other part (they were active low, S' and R'). Circuits with either one
    wired power off when loaded so the change is noticed.
  - Each has its own tooltip and manual page; the flip-flop pages are
    rewritten to match.
- New Parity Generators (3 and 7-bit) and Parity Checkers (4 and 8-bit, the
  data bits plus a parity bit), each with even and odd outputs and an
  Enable (E) input.
- Enable inputs: complex parts gain an Enable (E) input, placed inside their
  existing footprint so wires on existing circuits keep their pins. Unwired,
  E counts as on, so existing circuits behave as before. As in real
  hardware, E off sets a combinational part's outputs low and freezes a
  stateful part: it keeps its state and ignores its inputs, though Clear
  still works. So far: the 4-to-2, 8-to-3 and 16-to-4 Encoders, the Half
  and Full Adders and Subtractors, the 4-bit Comparator, the 4-bit and
  8-bit Shift Registers, the 4-bit Sync. Counter and the 16x4 Memory (the
  Decoders already had one). On the 4-bit Shift Register, E moves to the
  top edge beside CLR, matching the 8-bit one.
- Clear inputs: the 4-bit Sync. Counter gains CLR (back to its minimum
  count) and the 16x4 Memory gains CLR (wipes all 16 addresses).
  Both work even while E is off. On the memory, CS low still switches the
  chip off; E low instead freezes it with its outputs held.
- New part: the Edge Switch. It flips its Q and Q' outputs each time its C
  input rises, or each time it falls; the lit R or F on the part shows
  which. Right click while placing an Edge Switch toggles Rising and
  Falling (the Edge Detector has its own button and no right click). Like
  the Edge Detector it has a single input, A. An input already high when the
  chip powers on is not an edge.
- The Edge Detector is redrawn and gains the Printed style.
- Every part now has all three icon styles: the 4-bit ALU, Decimal and
  Hexadecimal Displays, Indicator LED, Randomizer, Timer, Delay and
  Countdown Timer are redrawn. The Hexadecimal and Decimal Displays and the
  Timer now turn with Page Up / Page Down; the 4-bit ALU, both displays,
  the Randomizer and the Timer also mirror (the Hexadecimal Display's E pin
  is green, so its mirror is a different part layout). A display's digits stand upright when it
  lies flat and turn a quarter counterclockwise when it stands up (reading
  bottom to top), like all text in the mod, whatever its turn or mirror.
- The Decimal Display gets its own button in the component menu (Page Up /
  Page Down no longer swaps the Hexadecimal Display for it while placing).
  The component menu is 15 pixels taller and rearranged to make room. The
  2-to-4 Splitter and 4-to-2 Combiner show on their side there, like their
  bigger siblings.
- Every tooltip shows Katherine's redrawn picture in the current icon style
  (one column of style rows per part), with the part's pins named around it
  from the component data, so all tooltips are laid out the same way. The
  Manual's node and Timer pictures show the current style too.
- A part picked from the component menu starts the way its icon shows it
  (the long bus parts on their side, labels reading across), unmirrored; it
  keeps its turn and mirror while you place more of it.
- Pin names follow one standard: CLK for every clock input (the flip-flops,
  with CLK and CLK' on the Earle Flip-Flop, the counters and the Shift
  Registers, and the Randomizer, which rolls on each clock edge); CLR for every clear input (the gold pins on the Shift
  Registers, the counters and the 16x4 Memory, which were MR); E only for
  real Enables; Ctrl for the tri-state buffers' control input; and A for a
  plain signal input (the Countdown Timer, Edge Detector and Edge Switch,
  whose inputs were E or C). Only the names change: saved
  circuits keep working. An Enable wired and off turns every output low,
  except on parts with memory (latches, flip-flops, registers, counters,
  the memory), which hold.
- The Timer's E and R are now an E / E' pair, like the Earle Latch's: it
  runs while E is on and E' off, an unwired one counting as the other's
  inverse; off, it is reset with Q low; when they disagree (both on or both
  off) its clock is gated and it freezes until they agree. It needs at
  least one of them wired (an unwired E used to count as on), so a chip
  holding a Timer with neither or both wired powers off on load until
  switched back on. P still pauses.
- Tooltips: a gap under the header and above the description; parts too
  wide for the tooltip (the Decimal Display) are drawn at half size; the
  Decimal Display's pins get one short name per side; the Randomizer's
  outputs read 1 - 6.
- Parts the mod no longer has: a chip loading a circuit that holds one
  powers itself Off (and can't be switched on), and the editor removes them
  with their wires, says which, and logs it. Nothing is changed silently.
- Macrochips and Datasticks show a proper description panel in crafting
  windows (it crashed the game, as only the hover tooltip layout existed).
- Circuits always have a name: a chip saved without one, or whose name is
  cleared in the editor, gets a new random name.
- Tooltips and Manual pages for parts drawn on turn sheets (flip-flops and
  latches, adders, multiplexers, encoders and decoders, shift registers,
  memory, counter, comparator, bus parts, parity parts, 3-state buffers and
  the 4-bit CLA) now show the part's own board art, turned as in the
  component menu, with every pin named from the part's data. Crowded sides
  shorten counting runs to one centred name (D1 - D16) and nudge the rest
  apart. Enable pins are named in green and Master Reset / Clear in gold.
  Tooltips size their body to fit the description, so long descriptions no
  longer run off the bottom; Manual diagrams are drawn at twice size where
  the page has room.
- Tooltip descriptions: every latch and flip-flop now sums up how it works
  (the Earle Latch's two Enables included), the decoders mention Enable, and
  right-click hints sit on their own line.
- Tooltips added for the Switch Bank and the 4-bit CLA; the Button and Pulse
  Button tooltips show their pictures again.
- A chip held for parts the mod no longer has also names any parts whose
  behaviour changed, so removing the missing parts and switching on doesn't
  accept those changes unseen.

Developer tools:
- Bug-report logging (`"verboseLog" : true` in `macrochipce.config`). Chips
  and the editor log power changes and their causes, cold starts, presses of
  in-editor switches and buttons, live view reports (sizes only), inputs
  ignored while paused or off, and the editor lock. Each line starts with
  `[MCE:log]` and names the chip by position and circuit name.
- Verification mode for sleep (`"sleepVerify" : true` in `macrochipce.config`).
  Chips run every tick with sleep forced off, and log to `starbound.log` a
  snapshot on load and after each edit, every input change, every change in
  the circuit, when each chip would sleep and what would wake it, and any
  mismatch (a change that sleep would have frozen). With `sleepLevel` set to
  `"high"`, verification checks timed sleep instead: every clock must match
  its predicted value on every tick, and every clock event must land on its
  predicted tick. Verification runs every chip with update delta 1 and no
  rest, whatever their own timing settings.

Other:
- Renamed to Macrochip: Community Edition.
- Removed a duplicate copy of `setMacrochipAnim` from `macrochip.lua` (present
  since the original mod; both copies were identical).
