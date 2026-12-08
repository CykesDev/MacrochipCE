# Macrochip: Community Edition

A community-maintained spiritual successor to **Macrochip** by Storm_UK for
Starbound. Build virtual logic circuits inside Macrochips, Minimacrochips and
Megamacrochips, plus the revised logic objects that came with the original.

Macrochip: Community Edition is a separate mod, not an official update to the
original. It works on its own and does not require any other mod.

## What's new

- **Bug fixes** for the 4-bit ALU, its manual page, and the decimal and
  hexadecimal displays. See `CHANGELOG.md`.
- **Performance:** idle chips sleep, and chips whose only activity is
  counting timers, countdowns or delays advance just those (about 88% less
  chip work in testing). Each chip can also be given its own update delta and
  rest interval in the editor's Options panel. See Settings and Chip timing.

## Settings

Settings live in `macrochipce.config` at the root of the mod. Edit the file,
or make a small mod with a `macrochipce.config.patch`, then restart Starbound.

| Setting | Default | What it does |
|---|---|---|
| `sleepLevel` | `"high"` | How hard chips work to save server performance while idle, like a graphics preset. `"off"`: every chip evaluates every tick, exactly like the original Macrochip. `"low"`: a chip pauses once nothing in its circuit is changing (about 30% less chip work in testing). `"high"`: chips whose only activity is running timers, countdowns or delays advance just those, and fully idle chips are not updated at all (about 88% less chip work in testing). Circuit behaviour is the same at every level. |
| `defaultUpdateDelta` | `1` | Ticks a chip waits between evaluations while active, for chips without their own setting. 0 ("Instant") is the original behaviour. |
| `defaultRestInterval` | `0.25` | Seconds a chip waits after its circuit settles before it responds again, for chips without their own setting. 0 is the original behaviour. |
| `sleepVerify` | `false` | Developer tool for testing sleep. Every chip runs every tick and logs to `starbound.log` when it would sleep and wake at the chosen `sleepLevel`, and any change that sleep would have missed. Slow, with a large log; leave off for normal play. |

## Chip timing

Each chip has two timing settings in the editor's Options panel (the gear
icon), applied with **ACCEPT** and saved with the chip, so they stay when the
chip is picked up and placed again. Chips without their own settings use the
defaults above.

- **Update Delta** (0, 1, 2, 3, 4, 5, 10, 15, 20, 30, 45 or 60 ticks; 60
  ticks is one second): how many ticks an active chip waits between
  evaluations. 0 ("Instant") evaluates every tick, like the original mod;
  the default of 1 tick evaluates every other tick for about half the work.
  Signals move one gate per evaluation, so higher values make a circuit
  slower to respond and cheaper to run. Times you set (timers, countdowns,
  delays) keep their real length; an event lands on the first evaluation at
  or after its time, and nothing can happen faster than one evaluation. A
  very fast clock (a 0.05 s timer, say) therefore runs at most once per
  evaluation; set that chip to 0 ticks if it needs every tick.
- **Rest Interval** (0 to 5 s): once a chip's circuit has settled, it waits
  this long before it responds again. Input changes during a rest are queued
  in order and handled when the rest ends, so no pulse is lost; changes you
  make in the editor end a rest at once. A chip with running timers,
  countdowns or delays never counts as settled, so its timing is unaffected.
  Chips that use remote inputs never rest.

Whenever a chip does not evaluate every tick (an update delta above 1 or a
rest above 0), its main input changes are queued and applied one change per
input per evaluation. If an input changes faster than that for a long time,
the oldest queued changes are merged once 128 are waiting. A chip's timing
is shown in its scan text and item description: "Instant" and "None" mean no
waiting, values faster than the defaults show in red, and the defaults or
slower in green.

## Relationship to the original mods

- **Replaces** Macrochip (Workshop 729444820) and the Macrochip Patch
  (Workshop 1923815089). Unsubscribe from both before using this mod; they
  ship files at the same paths and will conflict.
- **Keeps compatibility** with existing chips: object names and the saved
  circuit format are unchanged, so programmed chips and their item copies
  keep working. Behavior matches the original mod with the Macrochip Patch
  applied.
- **Coming from the original Macrochip without the patch?** The patch
  corrected the 4-bit ALU's Select order and changed how the displays' fifth
  input works. Circuits built around the old ALU order may need their Select
  wiring reversed.

## Contributing

Bug reports, fixes and pull requests are very welcome. If you find something
that's broken or could be better, please say so.

### Reporting a bug

Open an issue and include:

- What you expected to happen, and what happened instead.
- Steps to reproduce it. A screenshot of the circuit, or the circuit itself,
  helps a lot.
- Your other installed mods, especially any that touch wiring or logic
  objects, and whether you play on vanilla Starbound or OpenStarbound.
- Any errors from `starbound.log` (in your Starbound `storage` folder).

### Submitting changes

1. Fork the repository and make your changes on a branch.
2. **Test in a separate universe**, not a save you care about. Back up your
   `storage` folder first.
3. **Keep existing chips working.** Don't rename objects or change the saved
   circuit format (netlist, pins, wiring, labels). Programmed chips, chip
   items and datachips from earlier versions must still load and behave the
   same.
4. **Write your own code.** Only contribute work you wrote yourself or have
   permission to share, and credit others where it's due.
5. Add a line to `CHANGELOG.md` describing the change.
6. Open a pull request explaining what changed and how you tested it.

### Code style

- LF line endings, UTF-8, 2-space indentation. The repository's
  `.editorconfig` and `.gitattributes` set this up for most editors.
- Comment the *why*, not just the *what*, especially in the circuit engine
  (`objects/wired/chips/scripts/`).

### Forks

Forks are welcome. Please give your fork a different name so it isn't
confused with Macrochip: Community Edition.

## Credits

- **Storm_UK**: original Macrochip mod, its code, art and manual.
  Storm_UK has publicly said: "Feel free to tinker though with the scripts."
  https://steamcommunity.com/sharedfiles/filedetails/?id=729444820
- **mathgeniuszach**: Macrochip Patch, which first identified the bugs fixed
  in 0.1.0. The fixes in this mod are written independently.
  https://steamcommunity.com/sharedfiles/filedetails/?id=1923815089
- **kotofey**: Macrochip 2in1, prior work combining the original and the patch.
  https://steamcommunity.com/sharedfiles/filedetails/?id=3037236777
- **EmpathicEye** (Steam) / **CykesDev** (GitHub): Macrochip: Community Edition.

## Licensing

- **Macrochip: Community Edition code**: MIT License. Clone it, fork it,
  modify it. See `LICENSE.md`.
- **Macrochip by Storm_UK**: remains Storm_UK's work, included under their
  public permission. Not covered by the MIT License.

Full details are in `NOTICE.md`.

## Status

See `CHANGELOG.md`.
