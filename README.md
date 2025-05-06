# WAW-Community-Patch
A patch for playing High Rounds, First Rooms, etc. on Call of Duty: World at War.

There are two patches, and each one is intended for use on specific categories.

## [High Rounds, No Powers, Etc.](https://gitlab.com/-/project/69300023/uploads/c02efce676183623dd61e4fee80d9c14/waw-community-patch.gsc)
## [First Rooms](https://gitlab.com/-/project/69300023/uploads/302f5dd4ea0795bcbdf02631160d0b1e/waw-fr-community-patch.gsc)

# Installing
Simply place the patch in `%LocalAppData%\Plutonium\storage\t4\raw\scripts\sp\`

- This is a Plutonium only patch, this will not work on Steam.
- If you have any other custom scripts in your folder, remove them as they will conflict and create game verification problems in future Plutonium updates.

# Fixed Backspeed
This feature allows you to quickly toggle on and off via the `fixed_backspeed` dvar:

- Enabling: `fixed_backspeed 1`

- Disabling: `fixed_backspeed 0`

Fixed backspeed is entirely disabled on the First Rooms patch.

# Fixed Waffe
- Be sure you set the `g_fix_tesla_bug` command before the end of round 1 or before you enter the map.
- The patch will automatically lock the value of `g_fix_tesla_bug` once round 1 ends.
- Having fixed waffe enabled will display text on the screen, this is to help with game verification.

# Insta Kill Tracker
This feature tells you if the next round or the next two rounds will be an insta kill round or not, this is a toggleable feature via the `insta_tracker` dvar.

You can also set when you want the tracker to start displaying which rounds will be an insta kill round or not via the `insta_tracker_start` dvar.

# Timer Attributes
You can change all attributes about both timers featured in the patch, such as the colors or positions.

You should probably put these in your config at `%LocalAppData%\Plutonium\storage\t4\players\plutonium.cfg`

## Game Timer

| Command                                     |                          Description                          |
| :------------------------------------------ | :-----------------------------------------------------------: |
| `seta game_timer_x [value]`                 |                     Horizontal position.                      |
| `seta game_timer_y [value]`                 |                      Vertical position.                       |
| `seta game_timer_horizontal_anchor [value]` | Horizontal anchor, can be used to easily change the position. |
| `seta game_timer_vertical_anchor [value]`   |  Vertical anchor, can be used to easily change the position.  |
| `seta game_timer_font_scale [value]`        |                   Font scale of the timer.                    |
| `seta game_timer_font [value]`              |                      Font of the timer.                       |
| `seta game_timer_r [value]`                 |               Red component of the timer color.               |
| `seta game_timer_g [value]`                 |              Green component of the game color.               |
| `seta game_timer_b [value]`                 |              Blue component of the timer color.               |

## Round Timer

| Command                                      |                          Description                          |
| :------------------------------------------- | :-----------------------------------------------------------: |
| `seta round_timer_x [value]`                 |                     Horizontal position.                      |
| `seta round_timer_y [value]`                 |                      Vertical position.                       |
| `seta round_timer_horizontal_anchor [value]` | Horizontal anchor, can be used to easily change the position. |
| `seta round_timer_vertical_anchor [value]`   |  Vertical anchor, can be used to easily change the position.  |
| `seta round_timer_font_scale [value]`        |                   Font scale of the timer.                    |
| `seta round_timer_font [value]`              |                      Font of the timer.                       |
| `seta round_timer_r [value]`                 |               Red component of the timer color.               |
| `seta round_timer_g [value]`                 |              Green component of the game color.               |
| `seta round_timer_b [value]`                 |              Blue component of the timer color.               |

# Disabling Timers
You can run the `disable_timers 1` command to disable both timers for the rest of your game, this only matters if you are trying to save variables when close to error.