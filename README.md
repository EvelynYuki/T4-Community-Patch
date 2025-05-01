# WAW-Community-Patch
A patch for playing High Rounds, First Rooms, etc. on Call of Duty: World at War.

There are two patches, and each one is intended for use on specific categories.

## [High Rounds & No Powers]()
## [First Rooms]()

# Installing
This is a Plutonium only patch, this will not work on Steam.

If you have any other custom scripts in your folder, go ahead and remove them as they will conflict with this and also create game verification problems in a future Plutonium updates.

1. Navigate to `%LocalAppData%\Plutonium\storage\t4\raw\scripts\sp\`
1. Place `waw-community-patch.gsc` or `waw-fr-community-patch.gsc` in the folder
1. Run the game and load any map

# Fixed Backspeed
I have added the `fixed_backspeed` command to toggle fixed backspeed on and off:

- Enabling: `fixed_backspeed 1`

- Disabling: `fixed_backspeed 0`

Fixed backspeed is entirely disabled on the First Rooms patch.

# Timer Commands
You can customize the timers positions and colors on the screen.

You should probably put these in your config, you can find this at `%LocalAppData%\Plutonium\storage\t4\players\plutonium.cfg`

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

# Credits
- Rabley, for creating the initial vote of the features in the patch
- Racroxx and Wonder, for testing early versions of the patch