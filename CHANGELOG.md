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

Experimental (under evaluation, not yet tested in game):
- Chips rest when idle. After a tick in which nothing in the circuit changes
  (no output, pin, timer, counter or in-flight delay), the chip stops
  re-evaluating until a main input changes or the circuit is edited. Chips
  that use remote inputs stay awake, since remote inputs have no wake signal.
  Circuit behaviour is unchanged. Off by default; turn it on with
  `"sleepEnabled" : true` in `macrochipce.config`.

Other:
- Renamed to Macrochip: Community Edition.
