# ShiftZones setup guide (lcr1017 fork)

**English** · [中文](GUIDE.zh-CN.md) · [日本語](GUIDE.ja.md)

This fork of [ShiftZones](https://github.com/AndreaGiulianini/shiftzones) brings two behaviors from
PowerToys **FancyZones** to the Mac, and adds a ready-made layout plus a guide you can hand to an AI
assistant ("set up my zones like this…").

## Why this fork

Coming from FancyZones on Windows, the habit is: drag a window, release it where you want it, done —
no key held. Many people also keep **quarters, halves and one big zone** in a single layout, so the
same screen can be split in four, in two (left/right or top/bottom) or used whole.

Upstream ShiftZones could already show zones without a key, but with overlapping zones it always
picked the **smallest** one under the cursor, so the halves and the full-screen zone could never be
reached. FancyZones solves this with a setting, and this fork copies it:

| FancyZones setting | ShiftZones (this fork) | Preference key |
| --- | --- | --- |
| *Hold Shift key to activate zones while dragging* (off) | Hold to use zones: **No key**. As in FancyZones, holding ⇧ Shift then moves the window **without** snapping | `activationModifier = off` |
| *When multiple zones overlap* → *Activate the zone whose center is closest to the cursor* | When multiple zones overlap: **closest center** (also *smallest*, *largest*) | `overlapRule = closestCenter` |

The closest-center rule is ported from FancyZones (`ZoneSelectClosestCenter`): the zone whose center
is nearest the cursor wins; zones whose centers coincide (within √75 pt) fall back to the smaller one.
The defaults are unchanged from upstream (Shift to use zones, smallest zone wins).

## Quick start: the nine-grid preset

[`presets/nine-grid.conf`](../presets/nine-grid.conf) holds 4 quarters + 2 vertical halves +
2 horizontal halves + full screen, in one layer. With the closest-center rule their centers form a
3 × 3 grid, so **where you release the window picks the zone**:

```
┌──────────────┬──────────────┬──────────────┐
│ top-left  ¼  │  top half    │ top-right ¼  │
├──────────────┼──────────────┼──────────────┤
│ left half    │  full screen │ right half   │
├──────────────┼──────────────┼──────────────┤
│ bottom-left ¼│ bottom half  │bottom-right ¼│
└──────────────┴──────────────┴──────────────┘
```

```bash
git clone https://github.com/lcr1017/shiftzones.git && cd shiftzones
./scripts/build.sh                                   # needs the Command Line Tools
ditto build/ShiftZones.app /Applications/ShiftZones.app
open -a ShiftZones                                   # grant Accessibility when asked
./scripts/apply-preset.sh presets/nine-grid.conf     # zones for every display + preferences
osascript -e 'quit app "ShiftZones"'; open -a ShiftZones
```

Also turn off macOS's own tiling so it doesn't fight the zones: **System Settings › Desktop & Dock ›
Windows › Drag windows to screen edges to tile** (and *to menu bar to fill screen*).

## Ask an AI to set it up

Give your AI assistant (Claude, ChatGPT, …) this file and say what you want, for example:

- "Install ShiftZones from this fork with the nine-grid preset."
- "I want three columns 25 / 50 / 25 on my ultrawide, plus the two halves."
- "Zones only while I hold ⌥ Option, and leave 8 pt between windows."
- "Put the full-screen zone in a second layer that I switch to with ⌘."

**Instructions for the AI:**

1. Zones live in `~/.config/shiftzones/zones.conf`. Each display is a section: a `[name · resolution]`
   line, an `id = …` line, then one line per zone: `x y width height` in **percent of the usable
   screen** (menu bar and Dock excluded), origin top-left. `#` starts a comment. A `---` line starts a
   new layer. Keep the `[…]` and `id` lines as they are; change only the zone lines. The app reloads
   the file on save and shows errors with their line number in its menu.
2. Preferences are `defaults write com.giulianini.ShiftZones <key> …` (table below), then restart the
   app: `osascript -e 'quit app "ShiftZones"'; open -a ShiftZones`.
3. Overlapping zones in one layer need `overlapRule` set to `closestCenter` (or put them in separate
   layers). Check the layout: with closest center, each zone should own the area nearest its center.
4. The app moves windows through the Accessibility API: the user has to grant that permission
   themselves. Don't click permission dialogs for them.

| Key | Values | Default | FancyZones equivalent |
| --- | --- | --- | --- |
| `enabled` | bool | `true` | *Enable FancyZones* |
| `activationModifier` | `off` `shift` `option` `control` `command` | `shift` | *Hold Shift key to activate zones* |
| `overlapRule` | `smallest` `largest` `closestCenter` | `smallest` | *When multiple zones overlap* |
| `spanModifier` | same as above | `control` | — (FancyZones: hold Ctrl while dragging, built in) |
| `layerModifier` | same as above | `command` | — (layers are a ShiftZones feature) |
| `spacing` | points (float) | `8` | zone spacing in the layout editor |
| `showOnAllScreens` | bool | `true` | *Show zones on all monitors while dragging* |
| `restoreSizeOnUnsnap` | bool | `true` | *Restore the original size of windows when unsnapping* |
| `restoreWindowsOnReconnect` | bool | `true` | *Keep windows in their zones when the screen resolution or work area changes* (closest match) |

Avoid ⌥ Option for zone keys: on macOS 15+ it triggers the native tiling while dragging.

## Notes

- With the default ad-hoc signature every rebuild looks like a new app to macOS: remove ShiftZones from
  the Accessibility list and add it again, or run `scripts/create-signing-cert.sh` once.
- FancyZones' *Split the overlapped area into multiple activation targets* is not implemented.
