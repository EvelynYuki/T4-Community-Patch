# [DOWNLOAD HERE](https://gitlab.com/-/project/69300023/uploads/3ea0298c3d2a9327a13b219a1f1a19b5/waw-community-patch.gsc)

# WAW-Community-Patch
The community patch for playing World at War Zombies competitively. This patch is mandatory for all competitive runs.

# Installing
1. Download the patch from [this link](https://gitlab.com/-/project/69300023/uploads/3ea0298c3d2a9327a13b219a1f1a19b5/waw-community-patch.gsc) or from the blue text above, DO NOT download from anywhere else.
2. Navigate to `%LocalAppData%\Plutonium\storage\t4\raw\scripts\sp` and place the patch in there.

> [!TIP]
> This is a Plutonium only patch, it will not work on Steam.

> [!CAUTION]
> If you have any other patches in this folder that are not from the Plutonium client, remove them.
> 
> If you are not sure about what is custom or not, simply delete the `raw` folder and re-open `plutonium.exe`, it will automatically re-download the necessary files. You will have to re-install the community patch after this.

> [!CAUTION]
> If the patch gives you an outdated warning message, simply re-open `plutonium.exe` and it will update for you, this is how you should be opening the client every time.

# Features

## Fixed Backspeed
On PC, side to side and backwards movement is slower than moving forwards. This is not the case on console and this feature allows you to fix that.

|       Command       |                       Description                        |
| :-----------------: | :------------------------------------------------------: |
| `fixed_backspeed 1` |                 Enables fixed backspeed.                 |
| `fixed_backspeed 0` | Disables fixed backspeed, restores to vanilla mechanics. |

> [!TIP]
> You can set this in your config so it automatically sets the backspeed values.
> 
> The config is located at `%LocalAppData%\Plutonium\storage\t4\players\profiles\$$$\config.cfg`

## Fixed Waffe
On Der Riese, the Wunderwaffe will bug out your health and is a run ending factor, this feature allows you to fix that.

> [!CAUTION]
> You must set this before the end of round 1, as the patch will lock this value for the remainder of the game.

|     Command     |            Description            |
| :-------------: | :-------------------------------: |
| `fixed_waffe 1` | Enables the fixed waffe feature.  |
| `fixed_waffe 0` | Disables the fixed waffe feature. |

> [!TIP]
> You can set this in your config so it automatically sets the fixed waffe value.
> 
> The config is located at `%LocalAppData%\Plutonium\storage\t4\players\profiles\$$$\config.cfg`

## Insta Rounds Indicator
This allows you to display what the next few insta-kill rounds are on Nacht and Verruckt.

### This does not display non-insta rounds, if nothing comes up then assume it is a non-insta. 

|                Command                |                             Description                             |
| :-----------------------------------: | :-----------------------------------------------------------------: |
|          `display_instas 1`           |                  Enables the insta-kill indicator.                  |
|          `display_instas 0`           |                 Disables the insta-kill indicator.                  |
| `display_instas_start [round_number]` | The round that the insta-kill indicator should start displaying at. |

> [!TIP]
> You can set these in your config so it automatically sets the indicator settings to what you need them to be.
> 
> The config is located at `%LocalAppData%\Plutonium\storage\t4\players\profiles\$$$\config.cfg`

# Configurable Timers
You can configure both timers featured in the patch to your liking, such as the colors or positions.

> [!TIP]
> You should put these in your config, as they will not save if simply entered into the console.
> 
> The config is located at `%LocalAppData%\Plutonium\storage\t4\players\profiles\$$$\config.cfg` 

> [!TIP]
> You can also run the command `disable_timers 1` to disable both timers for the rest of your game, as hud elements contribute to errors.

## Game Timer

| Command                                     |                          Description                          |
| :------------------------------------------ | :-----------------------------------------------------------: |
| `seta game_timer_x [value]`                 |                     Horizontal position.                      |
| `seta game_timer_y [value]`                 |                      Vertical position.                       |
| `seta game_timer_horizontal_anchor [value]` | Horizontal anchor, can be used to easily change the position. |
| `seta game_timer_vertical_anchor [value]`   |  Vertical anchor, can be used to easily change the position.  |
| `seta game_timer_font_scale [value]`        |                 Font scale of the game timer.                 |
| `seta game_timer_font [value]`              |                    Font of the game timer.                    |
| `seta game_timer_r [value]`                 |            Red component of the game timer color.             |
| `seta game_timer_g [value]`                 |           Green component of the game timer color.            |
| `seta game_timer_b [value]`                 |            Blue component of the game timer color.            |

## Round Timer

| Command                                      |                          Description                          |
| :------------------------------------------- | :-----------------------------------------------------------: |
| `seta round_timer_x [value]`                 |                     Horizontal position.                      |
| `seta round_timer_y [value]`                 |                      Vertical position.                       |
| `seta round_timer_horizontal_anchor [value]` | Horizontal anchor, can be used to easily change the position. |
| `seta round_timer_vertical_anchor [value]`   |  Vertical anchor, can be used to easily change the position.  |
| `seta round_timer_font_scale [value]`        |                Font scale of the round timer.                 |
| `seta round_timer_font [value]`              |                   Font of the round timer.                    |
| `seta round_timer_r [value]`                 |            Red component of the round timer color.            |
| `seta round_timer_g [value]`                 |           Green component of the round timer color.           |
| `seta round_timer_b [value]`                 |           Blue component of the round timer color.            |

## For game verificators
Every file loaded into the game has a unique checksum, if a file is not from vanilla, that file will be displayed on the top left of Plutonium.

The patch will automatically show these at the start of the game and during the run at the end of round 4, 9, 29, 49, 69 & 99. From then on, it will display every 50 rounds, for example 149, 199, etc.