# SM64 Co-op DX — Speedrun Practice Tool

A Lua mod for **Super Mario 64 Co-op Deluxe** focused on speedrun practice, per-level time tracking, checkpoints, and run analysis tools.

---

## Description

Speedrun Practice Tool adds a full interactive HUD with a real-time timer, personal best tracking, a checkpoint system, multiple practice modes, and a sum-of-best calculator. All data is saved automatically across sessions. Compatible with all levels from the base game.

---

## Features

- Real-time timer with pause and resume support
- Three timer modes:
  - `NORMAL` — standard per-level timer
  - `ONE STAR` — timer stops automatically when the first star is collected
  - `SPEEDRUN` — full-game mode with a 3-second countdown and reset to Castle Grounds
- Automatic time recording with full attempt history per level
- Personal best display on the HUD and inside the menu
- Sum of Best calculator — select any combination of levels to compute the optimal accumulated time
- Checkpoint system — save up to 10 positions (level, area, X/Y/Z coordinates, and facing angle) to respawn at exact locations
- Input display overlay — shows the analog stick position, button states, and current angle in real time
- Speedometer showing current and maximum speed for the current attempt
- Instant warp to any level via chat commands or the in-game menu
- All data persists between sessions using `mod_storage`

---

## Controls

### In-Game

| Input | Action |
|---|---|
| R + D-Pad Up | Open / close the menu |
| D-Pad Down + A | Pause / resume / restart the timer |
| L + R + Z | Reset the current attempt (saves time if minimum stars are met) |

### Inside the Menu

| Button | Action |
|---|---|
| Up / Down | Move cursor |
| L / R | Switch tab |
| A | Confirm / Warp to level / Load checkpoint |
| B | Close / Go back |
| Z | Save checkpoint / Delete times for selected level |
| Analog Left/Right | Adjust minimum star requirement (Settings tab) |
| D-Pad Right | Clear a checkpoint slot (Checkpoints tab) |

---

## Chat Commands

| Command | Description |
|---|---|
| `/bob`, `/wf`, `/jrb`, etc. | Instant warp to the corresponding level |
| `/speedrun` | Toggle Speedrun mode |
| `/onestar` | Toggle One Star mode |
| `/input` | Toggle the input display overlay |
| `/hud` | Toggle the entire HUD |

### Level Abbreviations

| Abbreviation | Level |
|---|---|
| `bob` | Bob-omb Battlefield |
| `wf` | Whomp's Fortress |
| `jrb` | Jolly Roger Bay |
| `ccm` | Cool Cool Mountain |
| `bbh` | Big Boo's Haunt |
| `hmc` | Hazy Maze Cave |
| `lll` | Lethal Lava Land |
| `ssl` | Shifting Sand Land |
| `ddd` | Dire Dire Docks |
| `sl` | Snowman's Land |
| `wdw` | Wet-Dry World |
| `ttm` | Tall Tall Mountain |
| `thi` | Tiny-Huge Island |
| `ttc` | Tick Tock Clock |
| `rr` | Rainbow Ride |
| `bitdw` | Bowser in the Dark World |
| `bitfs` | Bowser in the Fire Sea |
| `bits` | Bowser in the Sky |
| `b1` / `b2` / `b3` | Bowser Fight 1 / 2 / 3 |
| `totwc` | Tower of the Wing Cap |
| `cotmc` | Cavern of the Metal Cap |
| `vcutm` | Vanish Cap Under the Moat |
| `pss` | Princess Secret Slide |
| `sa` | Secret Aquarium |
| `wmotr` | Wing Mario Over the Rainbow |
| `speedrun` | Full Game Speedrun |

---

## Menu Tabs

### LEVELS
Full level list with PB displayed inline. Select an entry to warp there instantly.

### TIMES
Complete run history per level, sorted from most recent to oldest. The personal best is marked with `<< PB`. Press Z on any level to delete all recorded times for it.

### SETTINGS
- Set the minimum number of stars required for a time to be saved as valid.
- Toggle the input display overlay on or off.
- Reset the entire save file (requires double confirmation).

### CALCULATOR
Select which levels to include in the calculation. The mod computes and displays the theoretical Sum of Best in real time.

### CHECKPOINTS
Save up to 10 checkpoints with exact position data. When resetting with L+R+Z, the game warps to the active checkpoint slot instead of the level start. Checkpoints persist across sessions.

---

## Installation

1. Download or clone this repository.
2. Copy the `.lua` and the `.json` file into the SM64 Co-op DX mods folder: /mods/
3. Enable the mod from the in-game mod menu.
4. On load, the following confirmation will appear in chat: "SPEEDRUN PRACTICE TOOL v1.5 loaded!"

---

## Save Data

All data is stored automatically via `mod_storage`:

| Key | Content |
|---|---|
| `times_<abbr>` | Recorded times for the level (CSV format) |
| `minstars_<abbr>` | Minimum stars required to save a time |
| `calc_<abbr>` | Whether the level is active in the calculator |
| `cp_1` ... `cp_10` | Checkpoint slot data |
| `input_display` | Input display toggle state |

---

## Notes

- The timer does not advance while the menu is open.
- In Speedrun mode, every reset returns to Castle Grounds with a 3-second countdown.
- The full-game speedrun time is saved when the Grand Star from Bowser 3 is collected.
- Times are only recorded if the attempt meets the minimum star count configured in Settings.
- There's a LOT of bugs, I'll fix them eventually

---

