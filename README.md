# Macrochip: Community Edition

A community-maintained spiritual successor to **Macrochip** by Storm_UK for
Starbound. Build virtual logic circuits inside Macrochips, Minimacrochips and
Megamacrochips, plus the revised logic objects that came with the original.

Macrochip: Community Edition is a separate mod, not an official update to the
original. It works on its own and does not require any other mod.

## What's new

- **Bug fixes** for the 4-bit ALU, its manual page, and the decimal and
  hexadecimal displays. See `CHANGELOG.md`.
- **Experimental, under evaluation, off by default:** chips that stop
  re-evaluating once their circuit has settled, to reduce CPU use. Not yet
  tested in game; it may change or be removed before release. See Settings.

## Settings

Settings live in `macrochipce.config` at the root of the mod. Edit the file,
or make a small mod with a `macrochipce.config.patch`, then restart Starbound.

| Setting | Default | What it does |
|---|---|---|
| `sleepLevel` | `"high"` | How hard chips work to save server performance while idle, like a graphics preset. `"off"`: every chip evaluates every tick, exactly like the original Macrochip. `"low"`: a chip pauses once nothing in its circuit is changing (about 30% less chip work in testing). `"high"`: chips whose only activity is running timers, countdowns or delays advance just those, and fully idle chips are not updated at all (about 88% less chip work in testing). Circuit behaviour is the same at every level. |
| `sleepVerify` | `false` | Developer tool for testing sleep. Every chip runs every tick and logs to `starbound.log` when it would sleep and wake at the chosen `sleepLevel`, and any change that sleep would have missed. Summarise the log with `tools/verify_report.py`. Slow, with a large log; leave off for normal play. |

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
