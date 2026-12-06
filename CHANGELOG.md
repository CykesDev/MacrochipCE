# Changelog

## 0.1.0 (in development)

Baseline: Macrochip v4.11 by Storm_UK.

Fixes:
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

Performance:
- Chips rest when idle. After a tick in which nothing in the circuit changes
  (no output, pin, timer, counter or in-flight delay), the chip stops
  re-evaluating until a main input changes or the circuit is edited. Chips
  that use remote inputs stay awake, since remote inputs have no wake signal.
  Circuit behaviour is unchanged. This is `"sleepLevel" : "low"` in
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

Settings:
- `sleepEnabled` and `timedSleep` are replaced by one setting, `sleepLevel`:
  `"off"`, `"low"` (was `sleepEnabled`) or `"high"` (was `timedSleep`).
  Configs that still use the old settings keep working. The default is
  `"high"`; set `"off"` for the original behaviour.

Developer tools:
- Verification mode for sleep (`"sleepVerify" : true` in `macrochipce.config`).
  Chips run every tick with sleep forced off, and log to `starbound.log` a
  snapshot on load and after each edit, every input change, every change in
  the circuit, when each chip would sleep and what would wake it, and any
  mismatch (a change that sleep would have frozen). `tools/verify_report.py`
  turns the log into a per-chip report. With `sleepLevel` set to `"high"`,
  verification checks timed sleep instead: every clock must match its predicted value on
  every tick, and every clock event must land on its predicted tick.

Other:
- Renamed to Macrochip: Community Edition.
