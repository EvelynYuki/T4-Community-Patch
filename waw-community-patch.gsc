#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;
#include maps\_hud_util;
#include maps\_gameskill;
#include maps\_music;

/*

    ########################################################################################################################
    ########################################################################################################################

                                                            ! NOTICE !

        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!
        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!
        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!

                                                            ! NOTICE !
    
    ########################################################################################################################
    ########################################################################################################################

*/

init()
{
    // stop running on campaign missions
    if ( !IsDefined( level.zombiemode ) || level.zombiemode == false )
    {
        return;
    }

    // replace the round end function on der riese
    if ( level.script == "nazi_zombie_factory" )
    {
        replaceFunc( maps\_zombiemode::chalk_round_hint, ::chalk_round_hint );
    }

    // setup custom dvars
    // on pre-refactor pluto, also does value checking of certain dvars
    thread init_dvars();

    // wait til players have spawned
    level thread on_connect();
}

on_connect()
{
    level endon( "intermission" );

    for ( ;; )
    {
        level waittill( "connected", player );
        player thread on_player_spawned();
    }
}

on_player_spawned()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    // total timer and round timer
    level thread init_hud();

    wait 1.5;
    self thread print_watermark_messages();
    
    // toggle flashing of checksums on certain rounds
    // only do this on stock maps
    if ( is_stock_map() && !is_pre_refactor() )
    {
        level thread checksums_watcher();
    }

    // destroy the fixed waffe hud at the end of round 1
    // also lock the value down
    if ( level.script == "nazi_zombie_factory" )
    {
        self thread fixed_waffe_watcher();
    }
}

/*

    ########################################################################################################################

                                                    INITIALIZATION FUNCTIONS

    ########################################################################################################################

*/

init_dvars()
{
    level endon( "intermission" );

    // automatically flash at the start of each game
    SetDvar( "cg_flashScriptHashes", "1" );

    // create custom fixed waffe dvar
    init_dvar( "fixed_waffe", "0" );

    // make sure the internal fixed waffe dvar is reset
    if ( !fixed_waffe_matches_internal() )
    {
        fixed_waffe_value = GetDvar( "fixed_waffe" );

        if ( !validate_fixed_waffe() )
        {
            fixed_waffe_value = "0";
        }

        SetDvar( "g_fix_tesla_bug", fixed_waffe_value );
    }

    // quick toggle for backspeed dvars
    init_dvar( "fixed_backspeed", "1" );

    // display insta rounds
    init_dvar( "display_instas",                                 "1" );
    init_dvar( "display_instas_start",                           163 ); 

    // game timer commands
    init_dvar( "game_timer_x",                                    5 );
    init_dvar( "game_timer_y",                                   25 );
    init_dvar( "game_timer_font_scale",                         8.0 );
    init_dvar( "game_timer_r",                                  255 );
    init_dvar( "game_timer_g",                                  255 );
    init_dvar( "game_timer_b",                                  255 );
    init_dvar( "game_timer_vertical_anchor",                  "top" );
    init_dvar( "game_timer_horizontal_anchor",               "left" );
    init_dvar( "game_timer_font",                         "default" );

    // round timer commands
    init_dvar( "round_timer_x",                                   5 );
    init_dvar( "round_timer_y",                                  40 );
    init_dvar( "round_timer_font_scale",                        8.0 );
    init_dvar( "round_timer_r",                                 255 );
    init_dvar( "round_timer_g",                                 255 );
    init_dvar( "round_timer_b",                                 255 );
    init_dvar( "round_timer_vertical_anchor",                 "top" );
    init_dvar( "round_timer_horizontal_anchor",              "left" );
    init_dvar( "round_timer_font",                        "default" );

    init_dvar( "disable_timers", 0 );

    // dvar_name, expected_value, reset_value, change_func
    dvar_queue = [];

    // cheat dvars
    if ( is_pre_refactor() )
    {
        dvar_queue[ dvar_queue.size ] = watch_dvar( "cl_noprint",                           "0",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "magic_chest_movable",                  "1",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "ai_disableSpawn",                      "0",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "zombie_reachin_freq",                  "50",                   true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "zombie_taunt_freq",                    "5",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_hudDamageIconTime",                 "2000",                 true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "player_reviveTriggerRadius",           "64",                   true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "magic_box_explore_only",               "1",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "jump_height",                          "39",                   true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "jump_stepSize",                        "18",                   true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "player_clipSizeMultiplier",            "1",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "perk_weapReloadMultiplier",            "0.5",                  true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "perk_weapRateMultiplier",              "0.75",                 true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "player_burstFireCooldown",             "0.2",                  true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "player_sprintStrafeSpeedScale",        "0.667",                true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "perk_weapRateEnhanced",                "0",                    true,                   undefined );
    }

    // force certain pluto things off
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_disable_zombie_grab",                "0",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_resets",                         "0",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_health_sets_max",                "0",                    true,                   undefined );

    // force certain pluto things on
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_drawIdentifier",                    "1",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_flashScriptHashes",                 "1",                    true,                   undefined );
    
    // fixed waffe feature
    if ( level.script == "nazi_zombie_factory" )
    {
        dvar_queue[ dvar_queue.size ] = watch_dvar( "fixed_waffe",                      "0",                    false,                  ::fixed_waffe_changed );
    }
    else
    {
        // force off fixed waffe on other maps, its not needed
        dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_tesla_bug",                  "0",                    true,                   undefined );
        dvar_queue[ dvar_queue.size ] = watch_dvar( "fixed_waffe",                      "0",                    true,                   undefined );
    }

    // quick dvar for toggling backspeed
    dvar_queue[ dvar_queue.size ] = watch_dvar( "fixed_backspeed",                      "1",                    false,                  ::set_backspeed );

    // dvar that people can use to remove hud to save vars later on in a game
    dvar_queue[ dvar_queue.size ] = watch_dvar( "disable_timers",                       "0",                    false,                  ::disable_timers );
    
    // game timer watchers
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_x",                         "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_y",                         "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_horizontal_anchor",         "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_vertical_anchor",           "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_font_scale",                "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_font",                      "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_r",                         "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_g",                         "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "game_timer_b",                         "",                     false,                  ::update_timers );
    
    // round timer watchers
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_x",                        "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_y",                        "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_horizontal_anchor",        "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_vertical_anchor",          "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_font_scale",               "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_font",                     "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_r",                        "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_g",                        "",                     false,                  ::update_timers );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "round_timer_b",                        "",                     false,                  ::update_timers );

    // look for specific dvar changes
    level thread dvar_watcher( dvar_queue );

    // delete the array
    dvar_queue = undefined;
}

init_hud()
{
    level endon( "intermission" );

    // timer huds
    create_game_timer_hud();
    create_round_timer_hud();
    update_timers(); // populate timer dvars

    // insta rounds indicator, only on nacht and verruckt
    if ( level.script == "nazi_zombie_prototype" || level.script == "nazi_zombie_asylum" )
    {
        level thread insta_round_indicator();
    }

    // if fixed waffe is enabled at the start, create the hud
    if ( level.script == "nazi_zombie_factory" && is_fixed_waffe_enabled() )
    {
        create_fixed_waffe_hud();
    }
}

/*

    ########################################################################################################################

                                                        WATCHER FUNCTIONS

    ########################################################################################################################

*/

dvar_watcher( dvar_queue )
{
    level endon( "intermission" );
    
    prev_values = [];

    while ( true )
    {
        for ( i = 0; i < dvar_queue.size; i++ )
        {
            dvar_data = dvar_queue[i];
            dvar_name = dvar_data.dvar_name;
            expected_value = dvar_data.expected_value;
            reset_value = dvar_data.reset_value;
            change_func = dvar_data.change_func;

            current_value = GetDvar( dvar_name );

            // change the behavior of the waffe fix so they can't change it mid game
            if ( dvar_name == "fixed_waffe" && level.round_number > 1 )
            {
                continue;
            }

            // reset the value if needed
            if ( current_value != expected_value && reset_value == true )
            {
                SetDvar( dvar_name, expected_value );
                continue;
            }

            // check if this is the first time seeing this dvar
            if ( !IsDefined( prev_values[ dvar_name ] ) )
            {
                prev_values[ dvar_name ] = current_value;
                continue;
            }

            // if the value hasnt changed, do nothing
            if ( prev_values[ dvar_name ] == current_value )
            {
                continue;
            }

            // update prev value
            prev_values[ dvar_name ] = current_value;

            // call the change function once on actual value change
            if ( IsDefined( change_func ) )
            {
                [[ change_func ]]();
            }
        }

        wait 0.05;
    }
}

checksums_watcher()
{
    level endon( "intermission" );

    // tracker for the checksum rounds, starting at 29
    next_checksum_round = 29;

    // for the rest of the game, display checksums at the end of certain rounds
    while ( true )
    {
        level waittill( "between_round_over" );

        if ( level.round_number == next_checksum_round )
        {
            wait RandomFloatRange( 0.05, 1.0 );
            level thread toggle_checksums();

            if ( level.script != "nazi_zombie_factory" )
            {
                next_checksum_round += RandomIntRange( 75, 100 );
            }
            else
            {
                next_checksum_round += RandomIntRange( 15, 20 );
            }
        }

        wait 0.05;
    }
}

fixed_waffe_watcher()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    while ( true )
    {
        while ( is_round_over() == false )
        {
            wait 0.05;
        }

        // lock fixed waffe value at the start of round 2
        if ( level.round_number == 2 )
        {
            destroy_fixed_waffe_hud();
            self IPrintLn( "^6Fixed Waffe: ^1Locked" );
            level thread fixed_waffe_locker();
            break;
        }

        wait 0.05;
    }
}

fixed_waffe_locker()
{
    level endon( "intermission" );

    locked_value = GetDvar( "fixed_waffe" );

    // if they set it to some other random garbage, default to 0
    if ( !validate_fixed_waffe() )
    {
        locked_value = "0";
    }

    // ensure this value never changes
    while ( true )
    {
        if ( GetDvar( "g_fix_tesla_bug" ) != locked_value )
        {
            SetDvar( "fixed_waffe",                locked_value );
            SetDvar( "g_fix_tesla_bug",            locked_value );
        }

        wait 0.05;
    }
}

/*

    ########################################################################################################################

                                                        HUD FUNCTIONS

    ########################################################################################################################

*/

print_watermark_messages()
{
    level endon( "intermission" );
    self endon( "disconnect" );
    
    messages = [];
    messages[ messages.size ] = "^6WAW Community Patch ^22.0";

    // still print out the version on pre-pluto refactor update
    if ( is_pre_refactor() )
    {
        messages[ messages.size ] = "^6Plutonium Version: ^2r" + get_plutonium_version();
    }

    messages[ messages.size ] = "^6Campaign Difficulty: ^2" + get_difficulty_str();
    messages[ messages.size ] = "backspeed_message";

    for ( i = 0; i < messages.size; i++ )
    {
        message = messages[i];

        // toggle backspeed and print it
        if ( message == "backspeed_message" )
        {
            set_backspeed();
            wait 0.85;
            continue;
        }
        
        self IPrintLn( message );
        wait 0.85;
    }

    // destroy the array
    messages = undefined;

    // make the timers visible
    wait 4.5;
    level.game_timer_hud.alpha = 1;
    level.round_timer_hud.alpha = 1;
}

create_game_timer_hud()
{
    level endon( "intermission" );

    // prevent duplicate timers
    if ( IsDefined( level.game_timer_hud ) )
    {
        return;
    }

    level.game_timer_hud =        create_simple_hud();
    level.game_timer_hud.alpha =  0;
    level.game_timer_hud          SetTimerUp(0);
}

create_round_timer_hud()
{
    level endon( "intermission" );

    // prevent duplicate timers
    if ( IsDefined( level.round_timer_hud ) )
    {
        return;
    }
    
    level.round_timer_hud =       create_simple_hud();
    level.round_timer_hud.alpha = 0;
    level.round_timer_hud         SetText( "0:00" );

    // start the loop for the round timer
    level thread round_timer_think();
}

round_timer_think()
{
    level endon( "intermission" );
    level endon( "timers_destroyed" );
    
    while ( true )
    {
        start_time = GetTime();

        // actually wait til the round ends on der riese
        // the mid-round dogs mess with the zombie total
        if ( level.script == "nazi_zombie_factory" )
        {
            level waittill( "end_of_round" );
        }
        else
        {
            // wait for the round to end
            while ( is_round_over() == false )
            {
                wait 0.05;
            }
        }
        
        // get the time in seconds
        time = int( ( GetTime() - start_time ) / 1000 );

        // pause the timer
        while ( level.zombie_total < 1 )
        {
            if ( time < 1 )
            {
                wait 0.05;
                continue;
            }

            level.round_timer_hud SetTimer( time );
            wait 0.05;
        }

        level.round_timer_hud SetTimerUp( 0 );
        wait 0.05;
    }
}

update_timers()
{
    level endon( "intermission" );

    // total timer
    game_timer_r =                          validate_color( GetDvarInt( "game_timer_r" ) / 255.0 );
    game_timer_g =                          validate_color( GetDvarInt( "game_timer_g" ) / 255.0 );
    game_timer_b =                          validate_color( GetDvarInt( "game_timer_b" ) / 255.0 );

    level.game_timer_hud.color =            ( game_timer_r, game_timer_g, game_timer_b );
    level.game_timer_hud.x =                GetDvarInt( "game_timer_x" );
    level.game_timer_hud.y =                GetDvarInt( "game_timer_y" );
    level.game_timer_hud.font =             GetDvar( "game_timer_font" );
    level.game_timer_hud.alignX =           GetDvar( "game_timer_horizontal_anchor" );
    level.game_timer_hud.alignY =           GetDvar( "game_timer_vertical_anchor" );
    level.game_timer_hud.horzAlign =        GetDvar( "game_timer_horizontal_anchor" );
    level.game_timer_hud.vertAlign =        GetDvar( "game_timer_vertical_anchor" );
    level.game_timer_hud.fontScale =        GetDvarFloat( "game_timer_font_scale" );

    // round timer
    round_timer_r =                         validate_color( GetDvarInt( "round_timer_r" ) / 255.0 );
    round_timer_g =                         validate_color( GetDvarInt( "round_timer_g" ) / 255.0 );
    round_timer_b =                         validate_color( GetDvarInt( "round_timer_b" ) / 255.0 );

    level.round_timer_hud.color =           ( round_timer_r, round_timer_g, round_timer_b );
    level.round_timer_hud.x =               GetDvarInt( "round_timer_x" );
    level.round_timer_hud.y =               GetDvarInt( "round_timer_y" );
    level.round_timer_hud.font =            GetDvar( "round_timer_font" );
    level.round_timer_hud.alignX =          GetDvar( "round_timer_horizontal_anchor" );
    level.round_timer_hud.alignY =          GetDvar( "round_timer_vertical_anchor" );
    level.round_timer_hud.horzAlign =       GetDvar( "round_timer_horizontal_anchor" );
    level.round_timer_hud.vertAlign =       GetDvar( "round_timer_vertical_anchor" );
    level.round_timer_hud.fontScale =       GetDvarFloat( "round_timer_font_scale" );
}

disable_timers()
{
    level endon( "intermission" );

    if ( !IsDefined( level.game_timer_hud ) || !IsDefined( level.round_timer_hud ) )
    {
        SetDvar( "disable_timers", "0" );
        return;
    }

    if ( GetDvar( "disable_timers" ) == "1" )
    {
        level.game_timer_hud   destroy_hud();
        level.game_timer_hud = undefined;

        level.round_timer_hud   destroy_hud();
        level.round_timer_hud = undefined;

        level notify( "timers_destroyed" );

        SetDvar( "disable_timers", "0" );
    }
}

create_fixed_waffe_hud()
{
    level endon( "intermission" );

    // prevent any duplicates
    if ( IsDefined( level.fixed_waffe_hud ) || level.script != "nazi_zombie_factory" )
    {
        return;
    }

    level.fixed_waffe_hud =             create_simple_hud();
    level.fixed_waffe_hud.y =           25;
    level.fixed_waffe_hud.alignX =      "center";
    level.fixed_waffe_hud.alignY =      "top";
    level.fixed_waffe_hud.horzAlign =   "center";
    level.fixed_waffe_hud.vertAlign =   "top";
    level.fixed_waffe_hud.label =       "Fixed Waffe";
    level.fixed_waffe_hud.color =       ( 1, 1, 1 );
    level.fixed_waffe_hud.alpha =       0.35;
    level.fixed_waffe_hud.fontScale =   8;
    level.fixed_waffe_hud.font =        "default";
    level.fixed_waffe_hud.foreground =  true;
}

fixed_waffe_changed()
{
    level endon( "intermission" );

    if ( level.round_number > 1 )
    {
        return;
    }

    // get the current value
    value = GetDvar( "fixed_waffe" );

    // validate the custom dvar value
    if ( !validate_fixed_waffe() )
    {
        value = "0";
    }

    // set pluto's dvar
    SetDvar( "g_fix_tesla_bug", value );

    // prevent duplicate hud elements from appearing
    destroy_fixed_waffe_hud();

    // if we're disabling it then don't create the hud again
    if ( value == "0" )
    {
        return;
    }

    // create the hud and put that on the top of the screen
    create_fixed_waffe_hud();
}

destroy_fixed_waffe_hud()
{
    level endon( "intermission" );
    
    if ( IsDefined( level.fixed_waffe_hud ) )
    {
        level.fixed_waffe_hud destroy_hud();
        level.fixed_waffe_hud = undefined;
    }
}

// this function handles the insta round indicator
// it will display the following information:
// - if the current round is an insta
// - if the next round is an insta
// - if both the next round and the round after are instas
insta_round_indicator()
{
    level endon( "intermission" );

    last_health = 0;

    while ( true )
    {
        // watch for level.zombie_health to change
        if ( level.zombie_health == last_health )
        {
            wait 0.05;
            continue;
        }

        last_health = level.zombie_health;

        // calculate the next two rounds
        next_round_health = simulate_round_health( 1 );
        second_round_health = simulate_round_health( 2 );

        if ( GetDvar( "display_instas" ) == "1" && level.round_number >= GetDvarInt( "display_instas_start" ) )
        {
            // check if current round is an insta
            if ( level.zombie_health <= 0 )
            {
                IPrintLn( "^6This round is an insta." );
            }

            // check the next round health
            if ( next_round_health <= 0 )
            {
                // check the round after the next
                if ( second_round_health <= 0 )
                {
                    IPrintLn( "^6The next two rounds will be instas." );
                }
                else
                {
                    IPrintLn( "^6Next round will be an insta." );
                }
            }
        }

        wait 0.05;
    }
}

set_backspeed()
{
    level endon( "intermission" );

    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        players[i] thread toggle_backspeed();
        wait 0.05;
    }
}

toggle_backspeed()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    if ( GetDvar( "fixed_backspeed" ) == "1" )
    {
        self SetClientDvar( "player_backSpeedScale", 1 );
        self SetClientDvar( "player_strafeSpeedScale", 1 );
        self IPrintLn( "^6Fixed Backspeed: ^2Enabled" );
    }
    else
    {
        self SetClientDvar( "player_backSpeedScale", 0.7 );
        self SetClientDvar( "player_strafeSpeedScale", 0.8 );
        self IPrintLn( "^6Fixed Backspeed: ^1Disabled" );
    }
}

toggle_checksums()
{
    level endon( "intermission" );
    cmdexec( "flashScriptHashes" );
}

/*

    ########################################################################################################################

                                                        UTILITY FUNCTIONS

    ########################################################################################################################

*/

// credit: zio
// this is intended for pre-refactor builds of pluto
// will not work properly on versions after that
get_plutonium_version()
{
    version = GetDvar( "version" );

    // steam
    if ( !isSubStr( version, "Plutonium" ) )
    {
        return 0;
    }

    parsed = getSubStr( version, 28, 32 );
    return int( parsed );
}

is_pre_refactor()
{
    version = get_plutonium_version();
    return version != 0;
}

is_stock_map()
{
    prefix = "nazi_zombie_";
    return level.script == prefix + "prototype" || level.script == prefix + "asylum" || level.script == prefix + "sumpf" || level.script == prefix + "factory";
}

get_difficulty_str()
{
    difficulty = GetDvar( "currentDifficulty" );

    switch ( difficulty )
    {
        case "easy":        return "Recruit";
        case "normal":      return "Regular";
        case "hardened":    return "Hardened";
        case "veteran":     return "Veteran";
    }

    return "Unknown";
}

fixed_waffe_matches_internal()
{
    return GetDvar( "g_fix_tesla_bug" ) == GetDvar( "fixed_waffe" );
}

validate_fixed_waffe()
{
    value = GetDvar( "fixed_waffe" );
    return value == "0" || value == "1";
}

is_fixed_waffe_enabled()
{
    return GetDvar( "g_fix_tesla_bug" ) == "1" || GetDvar( "fixed_waffe" ) == "1";
}

simulate_round_health( rounds )
{
    health = level.zombie_health;

    for ( i = 0; i < rounds; i++ ) {
        health += Int( health * level.zombie_vars["zombie_health_increase_percent"] );
    }

    return health;
}

init_dvar( name, value )
{
    if ( GetDvar( name ) == "" )
    {
        SetDvar( name, value );
    }
}

watch_dvar( dvar_name, expected_value, reset_value, change_func )
{
    data =                  SpawnStruct();
    data.dvar_name =        dvar_name;
    data.expected_value =   expected_value;
    data.reset_value =      reset_value;
    data.change_func =      change_func;
    return data;
}

validate_color( value )
{
    if ( value > 1.0 )
    {
        value = 1.0;
    }

    if ( value < 0 )
    {
        value = 1.0;
    }

    return value;
}

is_round_over()
{
    if ( GetAiSpeciesArray( "axis", "all" ).size > 0 )
    {
        return false;
    }

    if ( level.zombie_total > 0 )
    {
        return false;
    }

    return true;
}

/*

    ########################################################################################################################

                                                    MODIFIED VANILLA FUNCTIONS

    ########################################################################################################################

*/
chalk_round_hint()
{
    level notify( "end_of_round" );

	huds = [];
	huds[huds.size] = level.chalk_hud1;

	if( level.round_number > 5 && level.round_number < 11 )
	{
		huds[huds.size] = level.chalk_hud2;
	}

	time = level.zombie_vars["zombie_between_round_time"];
	for( i = 0; i < huds.size; i++ )
	{
		huds[i] FadeOverTime( time * 0.25 );
		huds[i].color = ( 1, 1, 1 );
	}
	if(IsDefined(level.eggs) && level.eggs !=1)
	{
		if(IsDefined(level.doground_nomusic  && level.doground_nomusic == 0 ))
		{
		setmusicstate("round_end");
		wait( time * 0.25 );
	}
		else if(IsDefined(level.doground_nomusic  && level.doground_nomusic == 1 ))
		{
			play_sound_at_pos( "bright_sting", ( 0, 0, 0 ) );
				
		}
	}

	// Pulse
	fade_time = 0.5;
	steps =  ( time * 0.5 ) / fade_time;
	for( q = 0; q < steps; q++ )
	{
		for( i = 0; i < huds.size; i++ )
		{
			if( !IsDefined( huds[i] ) )
			{
				continue;
			}

			huds[i] FadeOverTime( fade_time );
			huds[i].alpha = 0;
		}

		wait( fade_time );

		for( i = 0; i < huds.size; i++ )
		{
			if( !IsDefined( huds[i] ) )
			{
				continue;
			}

			huds[i] FadeOverTime( fade_time );
			huds[i].alpha = 1;		
		}

		wait( fade_time );
	}

	for( i = 0; i < huds.size; i++ )
	{
		if( !IsDefined( huds[i] ) )
		{
			continue;
		}

		huds[i] FadeOverTime( time * 0.25 );
		//		huds[i].color = ( 0.8, 0, 0 );
		huds[i].color = ( 0.423, 0.004, 0 );
		huds[i].alpha = 1;
	}
}