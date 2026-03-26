#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;
#include maps\_hud_util;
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
    
    // so we have proper round end notifiers
    fs_game = GetDvar( "fs_game" );
    if ( IsDefined( fs_game ) && !IsSubStr( fs_game, "mods/^5Strat Tester" ) )
    {
        switch ( level.script )
        {
            case "nazi_zombie_prototype":
                func = getFunction( "maps/_zombiemode_prototype", "round_think" );
                replaceFunc( func, ::prototype_round_think );
                break;

            case "nazi_zombie_asylum":
                func = getFunction( "maps/_zombiemode_asylum", "round_think" );
                replaceFunc( func, ::asylum_round_think );
                break;

            case "nazi_zombie_sumpf":
                func = getFunction( "maps/_zombiemode", "round_think" );
                replaceFunc( func, ::sumpf_round_think );
                break;

            case "nazi_zombie_factory":
                func = getFunction( "maps/_zombiemode", "round_think" );
                replaceFunc( func, ::factory_round_think );
                break;

            default:
                break;
        }
    }

    // setup custom dvars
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

    // watch for banned fps changes
    // keep the IsBot check though
    if ( !self IsBot() )
    {
        self thread watch_player_maxfps();
    }

    // total timer and round timer
    level thread init_hud();

    wait 1.5;
    self thread print_watermark_messages();
    
    // toggle flashing of checksums on certain rounds
    // only do this on stock maps
    if ( is_stock_map() )
    {
        level thread checksums_watcher();
    }

    // destroy the fixed waffe hud at the end of round 1
    // also lock the value down
    if ( is_map( "factory" ) )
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
    SetDvar( "cg_drawChecksums", "0" );

    // create custom fixed waffe dvar
    init_dvar( "fixed_waffe", "0" );

    // some people like to make their cg_draw* dvars conflict
    // with the identifier, so we'll need to fix that
    reset_debug_offset_if_needed();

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

    // force certain pluto things off
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_disable_zombie_grab",                "0",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_resets",                         "0",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_health_sets_max",                "0",                    true,                   undefined );

    // force certain pluto things on
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_drawIdentifier",                    "1",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_flashScriptHashes",                 "1",                    true,                   undefined );

    // FPS changes mid-game must always be visible
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_drawFPS",                           "1",                    true,                   undefined );
    
    // fixed waffe feature
    if ( is_map( "factory" ) )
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
    if ( is_map( "prototype" ) || is_map( "asylum" ) )
    {
        level thread insta_round_indicator();
    }

    // if fixed waffe is enabled at the start, create the hud
    if ( is_map( "factory" ) && is_fixed_waffe_enabled() )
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
            if ( dvar_name == "fixed_waffe" && IsDefined( level.round_number ) && level.round_number > 1 )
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

is_early_round()
{
    // round 5sr, round 10sr, round 30sr, round 50sr, round 70sr
    return level.round_number == 4 || level.round_number == 9 || level.round_number == 29 || level.round_number == 49 || level.round_number == 69;
}

checksums_watcher()
{
    level endon( "intermission" );

    next_checksum_round = 99; // round 99 for 100sr games

    // for the rest of the game, display checksums at the start of certain rounds
    while ( true )
    {
        level waittill( "end_of_round" );

        is_early = is_early_round();
        if ( is_early || level.round_number == next_checksum_round )
        {
            cmdexec( "flashScriptHashes" );
            
            if ( !is_early )
            {
                next_checksum_round += 50;
            }
        }
    }
}

fixed_waffe_watcher()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    // lock fixed waffe value at the end of round 1
    while ( true )
    {
        level waittill( "end_of_round" );

        destroy_fixed_waffe_hud();
        self IPrintLn( "^6Fixed Waffe: ^1Locked" );
        level thread fixed_waffe_locker();

        break;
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

// credit: pluto t5
// - less than 20 fps will start to affect the reset time
// - over 250 has a lot of weird movement changes
watch_player_maxfps()
{
    self endon( "disconnect" );

    for ( ;; )
    {
        wait 1.5;

        max_fps = self getreportedmaxfps();
        if ( max_fps < 20 || max_fps > 250 )
        {
            setcheatstate();
        }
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
    
    // current version, use this to cross ref the checksum
    patch_version = "2.8";
    messages[ messages.size ] = "^6WAW Community Patch ^2" + patch_version;
    messages[ messages.size ] = "^6Source: ^2gitlab.com/EvelynYuki/WAW-Community-Patch";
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
    // custom maps are very different and don't always work with the new timer logic
    if ( !is_stock_map() )
    {
        level thread round_timer_think_old();
    }
    else
    {
        level thread round_timer_think();
    }
}

round_timer_think()
{
    level endon( "intermission" );
    level endon( "timers_destroyed" );
    
    while ( true )
    {
        // restart the timer
        level waittill( "start_of_round" );
        level.round_timer_hud SetTimerUp( 0 );
        start_time = GetTime();

        // pause when the round ends
        level waittill( "end_of_round" );
        time = int( ( GetTime() - start_time ) / 1000 );
        level.round_timer_hud thread pause_timer( time );
    }
}

round_timer_think_old()
{
    level endon( "intermission" );
    level endon( "timers_destroyed" );
    
    while ( true )
    {
        start_time = GetTime();

        // wait for the round to end
        while ( is_round_over() == false )
        {
            wait 0.05;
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


pause_timer( time )
{
    level endon( "intermission" );
    level endon( "timers_destroyed" );
    level endon( "start_of_round" );

    // pause the timer
    while ( true )
    {
        self SetTimer( time );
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
    if ( IsDefined( level.fixed_waffe_hud ) )
    {
        return;
    }

    level.fixed_waffe_hud =             create_simple_hud();
    level.fixed_waffe_hud.y =           15;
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
                IPrintLnBold( "^6This round is an insta." );
            }

            // check the next round health
            if ( next_round_health <= 0 )
            {
                // check the round after the next
                if ( second_round_health <= 0 )
                {
                    IPrintLnBold( "^6The next two rounds will be instas." );
                }
                else
                {
                    IPrintLnBold( "^6Next round will be an insta." );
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

reset_debug_offset_if_needed()
{
    debug_offset = parse_dvar_vec( "cg_debugInfoCornerOffset" );
    x = debug_offset[0];
    y = debug_offset[1];

    good_y = 16;
    is_vanilla_default = x == 0 && y == 0;
    conflicts_with_identifier = y < 16;

    // just fully reset it if its the old one
    if ( is_vanilla_default )
    {
        non_conflicting_value = "0 " + good_y;
        SetDvar( "cg_debugInfoCornerOffset", non_conflicting_value );
        return;
    }

    // make sure its not able to conflict at all with the top of the game, since theres a left and right identifier on certain versions
    if ( conflicts_with_identifier )
    {
        non_conflicting_value = x + " 16";
        SetDvar( "cg_debugInfoCornerOffset", non_conflicting_value );
    }
}

/*

    ########################################################################################################################

                                                        UTILITY FUNCTIONS

    ########################################################################################################################

*/

parse_dvar_vec( dvar_name )
{
    str_value = string( GetDvar( dvar_name ) );
    tokens = StrTok( str_value, " " );

    if ( !IsDefined( tokens ) || tokens.size < 2 )
    {
        return array( 0, 0 );
    }

    x = int( tokens[0] );
    y = int( tokens[1] );

    return array( x, y );
}

is_stock_map()
{
    return is_map( "prototype" ) || is_map( "asylum" ) || is_map( "sumpf" ) || is_map( "factory" );
}

is_map( map_name )
{
    return level.script == "nazi_zombie_" + map_name;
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

array( a, b, c, d, e, f, g, h, i, j, k, l, m, n )
{
	array = [];
	if ( IsDefined( a ) ) array[ 0] = a; else return array;
	if ( IsDefined( b ) ) array[ 1] = b; else return array;
	if ( IsDefined( c ) ) array[ 2] = c; else return array;
	if ( IsDefined( d ) ) array[ 3] = d; else return array;
	if ( IsDefined( e ) ) array[ 4] = e; else return array;
	if ( IsDefined( f ) ) array[ 5] = f; else return array;
	if ( IsDefined( g ) ) array[ 6] = g; else return array;
	if ( IsDefined( h ) ) array[ 7] = h; else return array;
	if ( IsDefined( i ) ) array[ 8] = i; else return array;
	if ( IsDefined( j ) ) array[ 9] = j; else return array;
	if ( IsDefined( k ) ) array[10] = k; else return array;
	if ( IsDefined( l ) ) array[11] = l; else return array;
	if ( IsDefined( m ) ) array[12] = m; else return array;
	if ( IsDefined( n ) ) array[13] = n;
	return array;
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

get_plutonium_version()
{
    short_ver = GetDvar( "shortversion" );
    parsed = getSubStr( short_ver, 1 );
    return int( parsed );
}

/*

    ########################################################################################################################

                                                    MODIFIED VANILLA FUNCTIONS

    ########################################################################################################################

*/

prototype_round_think()
{
    ai_calculate_health = getFunction( "maps/_zombiemode_prototype", "ai_calculate_health" );
    chalk_one_up = getFunction( "maps/_zombiemode_prototype", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode_prototype", "award_grenades_for_survivors" );
    round_spawning = getFunction( "maps/_zombiemode_prototype", "round_spawning" );
    round_wait = getFunction( "maps/_zombiemode_prototype", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode_prototype", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode_prototype", "chalk_round_hint" );

	maps\_music::setmusicstate( "WAVE_1" );

	for ( ;; )
	{
		maxreward = 50 * level.round_number;
		if ( maxreward > 500 )
        {
			maxreward = 500;
        }
		level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
		level.round_timer = level.zombie_vars["zombie_round_time"];

        [[ ai_calculate_health ]]();
        maps\_zombiemode_utility::add_later_round_spawners();
        [[ chalk_one_up ]]();
        maps\_zombiemode_powerups::powerup_round_start();

		players = get_players();
		array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

		level thread [[ award_grenades_for_survivors ]]();
		level thread [[ round_spawning ]]();
        
        level notify( "start_of_round" );
        
		[[ round_wait ]](); 
		level.first_round = false;
        level notify( "end_of_round" );

		level thread [[ spectators_respawn ]]();
		level thread [[ chalk_round_hint ]]();

		wait( level.zombie_vars["zombie_between_round_time"] ); 

		// here's the difficulty increase over time area
		timer = level.zombie_vars["zombie_spawn_delay"];
		if ( timer < 0.08 )
		{
			timer = 0.08; 
		}	

		level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;

		// Increase the zombie move speed
		level.zombie_move_speed = level.round_number * 8;
		level.round_number++; 

		level notify( "between_round_over" );
	}
}

asylum_round_think()
{
    ai_calculate_health = getFunction( "maps/_zombiemode_asylum", "ai_calculate_health" );
    chalk_one_up = getFunction( "maps/_zombiemode_asylum", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode_asylum", "award_grenades_for_survivors" );
    round_spawning = getFunction( "maps/_zombiemode_asylum", "round_spawning" );
    round_wait = getFunction( "maps/_zombiemode_asylum", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode_asylum", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode_asylum", "chalk_round_hint" );

	for ( ;; )
	{
		maxreward = 50 * level.round_number;
		if ( maxreward > 500 )
        {
			maxreward = 500;
        }
		level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
		level.round_timer = level.zombie_vars["zombie_round_time"]; 

		[[ ai_calculate_health ]](); 
		maps\_zombiemode_utility::add_later_round_spawners();
		[[ chalk_one_up ]]();
		maps\_zombiemode_powerups::powerup_round_start();

		players = get_players();
		array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

		level thread [[ award_grenades_for_survivors ]]();
        level thread [[ round_spawning ]]();
        
        level notify( "start_of_round" );
        
		[[ round_wait ]](); 
		level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ spectators_respawn ]]();
        level thread [[ chalk_round_hint ]]();

        wait( level.zombie_vars["zombie_between_round_time"] ); 

        // here's the difficulty increase over time area
        if ( !flag( "dog_round" ) )
        {
            timer = level.zombie_vars["zombie_spawn_delay"];
        }
        else
        {
            timer = level.zombie_vars["zombie_spawn_dog_delay"];
        }

        if ( timer < 0.08 )
        {
            timer = 0.08; 
        }	

        // keep scaling dog and human delays, but dog delay has a second at least so they dont clump as much
        level.zombie_vars["zombie_spawn_dog_delay"] = timer * 0.95;
        level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;

        // Increase the zombie move speed
        level.zombie_move_speed = level.round_number * 8;
        level.round_number++; 

        level notify( "between_round_over" );
	}
}

sumpf_round_think()
{
    chalk_one_up = getFunction( "maps/_zombiemode", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode", "award_grenades_for_survivors" );
    round_wait = getFunction( "maps/_zombiemode", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode", "chalk_round_hint" );

    for ( ;; )
	{
		maxreward = 50 * level.round_number;
		if ( maxreward > 500 )
        {
			maxreward = 500;
        }
		level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
		level.round_timer = level.zombie_vars["zombie_round_time"]; 
		
		maps\_zombiemode_utility::add_later_round_spawners();
		[[ chalk_one_up ]]();
		maps\_zombiemode_powerups::powerup_round_start();

		players = get_players();
		array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

		level thread [[ award_grenades_for_survivors ]]();
		level.round_start_time = getTime();
		level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );

		[[ round_wait ]](); 
		level.first_round = false;
        level notify( "end_of_round" );

		level thread [[ spectators_respawn ]]();
		level thread [[ chalk_round_hint ]]();

		wait( level.zombie_vars["zombie_between_round_time"] ); 

		// here's the difficulty increase over time area
		timer = level.zombie_vars["zombie_spawn_delay"];
		if ( timer < 0.08 )
		{
			timer = 0.08; 
		}	

		level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
		level.zombie_move_speed = level.round_number * 8;
		level.round_number++;

		level notify( "between_round_over" );
	}
}

factory_round_think()
{
    chalk_one_up = getFunction( "maps/_zombiemode", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode", "award_grenades_for_survivors" );
    round_wait = getFunction( "maps/_zombiemode", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode", "chalk_round_hint" );
    rebuild_barrier_reward_reset = getFunction( "maps/_zombiemode_blockers_new", "rebuild_barrier_reward_reset" );

	for ( ;; )
	{
		maxreward = 50 * level.round_number;
		if ( maxreward > 500 )
        {
			maxreward = 500;
        }
		level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
		level.round_timer = level.zombie_vars["zombie_round_time"]; 

		maps\_zombiemode_utility::add_later_round_spawners();
		[[ chalk_one_up ]]();
		maps\_zombiemode_powerups::powerup_round_start();

		players = get_players();
		array_thread( players, rebuild_barrier_reward_reset );
		level thread [[ award_grenades_for_survivors ]]();

		bbPrint( "zombie_rounds: round %d player_count %d", level.round_number, players.size );

		level.round_start_time = getTime();
		level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );

		[[ round_wait ]](); 
		level.first_round = false;
        level notify( "end_of_round" );

		level thread [[ spectators_respawn ]]();
		level thread [[ chalk_round_hint ]]();

		wait( level.zombie_vars["zombie_between_round_time"] ); 

		// here's the difficulty increase over time area
		timer = level.zombie_vars["zombie_spawn_delay"];
		if ( timer < 0.08 )
		{
			timer = 0.08; 
		}	

		level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
		level.zombie_move_speed = level.round_number * 8;
		level.round_number++;

		level notify( "between_round_over" );
	}
}