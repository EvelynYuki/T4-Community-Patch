#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;
#include maps\_hud_util;
#include maps\_gameskill;

/*

    ########################################################################################################################
    ########################################################################################################################

                                                            ! NOTICE !

        DO NOT MODIFY THIS SCRIPT, ONCE PLUTONIUM ADDS SCRIPT CHECKSUMS, WE WILL START USING THOSE FOR GAME VERIFICATION!
        DO NOT MODIFY THIS SCRIPT, ONCE PLUTONIUM ADDS SCRIPT CHECKSUMS, WE WILL START USING THOSE FOR GAME VERIFICATION!
        DO NOT MODIFY THIS SCRIPT, ONCE PLUTONIUM ADDS SCRIPT CHECKSUMS, WE WILL START USING THOSE FOR GAME VERIFICATION!

                                                            ! NOTICE !
    
    ########################################################################################################################
    ########################################################################################################################

*/

init()
{
    // fix campaign health regen abuse
    replaceFunc( maps\_gameskill::setSkill, ::override_setSkill );

    // add thread notify for when the health is incremented
    replaceFunc( maps\_zombiemode::ai_calculate_health, ::override_calculate_health );

    // watch certain dvars
    thread init_dvars();

    // wait til players have spawned
    level thread on_connect();
}

on_connect()
{
	level endon( "game_ended" );

    for ( ;; )
	{
        level waittill( "connected", player );
        player thread on_player_spawned();
	}
}

on_player_spawned()
{
    level endon( "end_game" );
    self endon( "disconnect" );

    // total timer and round timer
    level thread init_hud();

    wait 1.5;
    self thread print_watermark_messages();
    
    // toggle flashing of checksums on certain rounds
    level thread checksums_watcher();

    // destroy the fixed waffe hud at the end of round 1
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
    level endon( "end_game" );

    // set quick dvar for backspeed
    SetDvar( "fixed_backspeed", "1" );

    // display insta rounds
    init_dvar( "insta_tracker", "1" );
    init_dvar( "insta_tracker_start", 163 ); 

    // game timer commands
    init_dvar( "game_timer_x", 5 );
    init_dvar( "game_timer_y", 25 );
    init_dvar( "game_timer_horizontal_anchor", "left" );
    init_dvar( "game_timer_vertical_anchor", "top" );
    init_dvar( "game_timer_font_scale", 8.0 );
    init_dvar( "game_timer_font", "default" );
    init_dvar( "game_timer_r", 255 );
    init_dvar( "game_timer_g", 255 );
    init_dvar( "game_timer_b", 255 );

    // round timer commands
    init_dvar( "round_timer_x", 5 );
    init_dvar( "round_timer_y", 40 );
    init_dvar( "round_timer_horizontal_anchor", "left" );
    init_dvar( "round_timer_vertical_anchor", "top" );
    init_dvar( "round_timer_font_scale", 8.0 );
    init_dvar( "round_timer_font", "default" );
    init_dvar( "round_timer_r", 255 );
    init_dvar( "round_timer_g", 255 );
    init_dvar( "round_timer_b", 255 );

    init_dvar( "disable_timers", 0 );

    // dvar_name, expected_value, reset_value, change_func
    dvar_queue = [];

    // dvars from https://gitlab.com/EvelynYuki/Cheating-PSA/-/blob/main/pages/waw/Stealth-Cheating.md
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

    // force certain pluto things off
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_disable_zombie_grab",                "0",                    true,                   undefined );
    dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_resets",                         "0",                    true,                   undefined );

    // force the game identifier on
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_drawIdentifier",                    "1",                    true,                   undefined );

    // make sure the game id position does not conflict with the debug text
    dvar_queue[ dvar_queue.size ] = watch_dvar( "cg_debugInfoCornerOffset",             "0 20",                 true,                   undefined );
    
    // fixed waffe feature
    if ( level.script == "nazi_zombie_factory" )
    {
        dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_tesla_bug",                  "0",                    false,                  ::update_fixed_waffe_hud );
    }
    else
    {
        // force off fixed waffe on other maps, trust me this saves games
        dvar_queue[ dvar_queue.size ] = watch_dvar( "g_fix_tesla_bug",                  "0",                    true,                   undefined );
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
    level endon( "end_game" );

    create_game_timer_hud();
    create_round_timer_hud();
    update_timers();

    level thread insta_round_tracker();

    // if fixed waffe is enabled at the start, create the hud
    if ( level.script == "nazi_zombie_factory" && GetDvar( "g_fix_tesla_bug" ) == "1" )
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
    level endon( "end_game" );
    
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
            if ( dvar_name == "g_fix_tesla_bug" && level.round_number > 1 )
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
    level endon( "end_game" );

    // tracker for the checksum rounds, starting at round 9
    next_checksum_round = 9;

    // for the rest of the game, display checksums at the end of every 4th round
    while ( true )
    {
        level waittill( "between_round_over" );

        if ( level.round_number == next_checksum_round )
        {
            level thread toggle_checksums( 2 );
            next_checksum_round += 10; // do this again in 10 rounds from now
        }

        wait 0.05;
    }
}

fixed_waffe_watcher()
{
    level endon( "end_game" );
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
    level endon( "end_game" );

    locked_value = GetDvar( "g_fix_tesla_bug" );

    while ( true )
    {
        if ( GetDvar( "g_fix_tesla_bug" ) != locked_value )
        {
            SetDvar( "g_fix_tesla_bug", locked_value );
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
    level endon( "end_game" );
    self endon( "disconnect" );
    
    messages = [];
    messages[ messages.size ] = "^6WAW Community Patch ^2v1.2";
    messages[ messages.size ] = "^6Plutonium Version: ^2r" + get_plutonium_version();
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

    // show checksums
    level thread toggle_checksums( 2 );
}

create_game_timer_hud()
{
    level endon( "end_game" );

    // prevent duplicate timers
    if ( IsDefined( level.game_timer_hud ) )
    {
        return;
    }

    level.game_timer_hud = create_simple_hud();
    level.game_timer_hud.alpha = 0;
    level.game_timer_hud SetTimerUp(0);
}

create_round_timer_hud()
{
    level endon( "end_game" );

    // prevent duplicate timers
    if ( IsDefined( level.round_timer_hud ) )
    {
        return;
    }
    
    level.round_timer_hud = create_simple_hud();
	level.round_timer_hud.alpha = 0;
    level.round_timer_hud SetText( "0:00" );

    // start the loop for the round timer
    level thread round_timer_think();
}

round_timer_think()
{
    level endon( "end_game" );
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

update_timers()
{
    // total timer
    game_timer_r = validate_color( GetDvarInt( "game_timer_r" ) / 255.0 );
    game_timer_g = validate_color( GetDvarInt( "game_timer_g" ) / 255.0 );
    game_timer_b = validate_color( GetDvarInt( "game_timer_b" ) / 255.0 );

    level.game_timer_hud.color = ( game_timer_r, game_timer_g, game_timer_b );
    level.game_timer_hud.x = GetDvarInt( "game_timer_x" );
    level.game_timer_hud.y = GetDvarInt( "game_timer_y" );
    level.game_timer_hud.alignX = GetDvar( "game_timer_horizontal_anchor" );
	level.game_timer_hud.horzAlign = GetDvar( "game_timer_horizontal_anchor" );
    level.game_timer_hud.alignY = GetDvar( "game_timer_vertical_anchor" );
	level.game_timer_hud.vertAlign = GetDvar( "game_timer_vertical_anchor" );
    level.game_timer_hud.fontScale = GetDvarFloat( "game_timer_font_scale" );
	level.game_timer_hud.font = GetDvar( "game_timer_font" );

    // round timer
    round_timer_r = validate_color( GetDvarInt( "round_timer_r" ) / 255.0 );
    round_timer_g = validate_color( GetDvarInt( "round_timer_g" ) / 255.0 );
    round_timer_b = validate_color( GetDvarInt( "round_timer_b" ) / 255.0 );

    level.round_timer_hud.color = ( round_timer_r, round_timer_g, round_timer_b );
    level.round_timer_hud.x = GetDvarInt( "round_timer_x" );
    level.round_timer_hud.y = GetDvarInt( "round_timer_y" );
    level.round_timer_hud.alignX = GetDvar( "round_timer_horizontal_anchor" );
    level.round_timer_hud.horzAlign = GetDvar( "round_timer_horizontal_anchor" );
    level.round_timer_hud.alignY = GetDvar( "round_timer_vertical_anchor" );
	level.round_timer_hud.vertAlign = GetDvar( "round_timer_vertical_anchor" );
    level.round_timer_hud.fontScale = GetDvarFloat( "round_timer_font_scale" );
	level.round_timer_hud.font = GetDvar( "round_timer_font" );
}

disable_timers()
{
    if ( !IsDefined( level.game_timer_hud ) || !IsDefined( level.round_timer_hud ) )
    {
        SetDvar( "disable_timers", "0" );
        return;
    }

    if ( GetDvar( "disable_timers" ) == "1" )
    {
        level.game_timer_hud destroy_hud();
        level.game_timer_hud = undefined;

        level.round_timer_hud destroy_hud();
        level.round_timer_hud = undefined;

        level notify( "timers_destroyed" );
        SetDvar( "disable_timers", "0" );
    }
}

create_fixed_waffe_hud()
{
    // prevent any duplicates
    if ( IsDefined( level.fixed_waffe_hud ) || level.script != "nazi_zombie_factory" )
    {
        return;
    }

	level.fixed_waffe_hud = create_simple_hud();
	level.fixed_waffe_hud.y = 5;
	level.fixed_waffe_hud.alignX = "center";
	level.fixed_waffe_hud.alignY = "top";
	level.fixed_waffe_hud.horzAlign = "center";
	level.fixed_waffe_hud.vertAlign = "top";
	level.fixed_waffe_hud.label = "Fixed Waffe";
    level.fixed_waffe_hud.color = ( 1, 1, 1 );
	level.fixed_waffe_hud.alpha = 0.35;
	level.fixed_waffe_hud.fontScale = 8;
	level.fixed_waffe_hud.font = "default";
    level.fixed_waffe_hud.foreground = true;
}

update_fixed_waffe_hud()
{
    // get the current value
    fixed_waffe = GetDvar( "g_fix_tesla_bug" );

    // prevent duplicate hud elements from appearing
    destroy_fixed_waffe_hud();

    // if we're disabling it then don't create it again
    if ( fixed_waffe == "0" )
    {
        return;
    }

    // create the hud and put that on the top of the screen
    create_fixed_waffe_hud();
}

destroy_fixed_waffe_hud()
{
    if ( IsDefined( level.fixed_waffe_hud ) )
    {
        level.fixed_waffe_hud destroy_hud();
        level.fixed_waffe_hud = undefined;
    }
}

// this function handles the insta round tracking
// it will tell you:
// - if the current round is an insta
// - if the next round is an insta
// - if both the next round and the round after are instas
insta_round_tracker()
{
    level endon( "end_game" );

    while ( true )
    {
        level waittill ( "zombie_health_calculated" );
        
        // calculate the next two rounds
        next_round_health = simulate_round_health( 1 );
        second_round_health = simulate_round_health( 2 );

        if ( GetDvar( "insta_tracker" ) == "1" && level.round_number >= GetDvarInt( "insta_tracker_start" ) )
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
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        players[i] thread toggle_backspeed();
        wait 0.05;
    }
}

toggle_backspeed()
{
    level endon( "end_game" );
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

toggle_checksums( time )
{
    level endon( "end_game" );

    if ( GetDvar( "cg_drawChecksums" ) != "1" )
    {
        SetDvar( "cg_drawChecksums", "1" );
        wait time;
        SetDvar( "cg_drawChecksums", "0" );
    }
}

/*

    ########################################################################################################################

                                                        UTILITY FUNCTIONS

    ########################################################################################################################

*/

// credit: zio
get_plutonium_version()
{
    version = GetDvar( "version" );

    if ( !isSubStr( version, "Plutonium" ) )
    {
        return 0;
    }

    parsed = getSubStr( version, 28, 32 );
    
    return int( parsed );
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
    data = SpawnStruct();
    data.dvar_name = dvar_name;
    data.expected_value = expected_value;
    data.reset_value = reset_value;
    data.change_func = change_func;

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

override_setSkill( reset, skill_override )
{
    skill_override = 1;

	// CODER_MOD: Bryce (05/08/08): Useful output for debugging replay system
	/#
	if( getdebugdvar( "replay_debug" ) == "1" )
		println("File: _gameskill.gsc. Function: setSkill()\n");
	#/
	
	if ( !isdefined( level.script ) )
		level.script = tolower( getdvar( "mapname" ) );
	

	if ( !isdefined( reset ) || reset == false )
	{
		if ( isdefined( level.gameSkill ) )
		{
			// CODER_MOD: Bryce (05/08/08): Useful output for debugging replay system
			/#
			if( getdebugdvar( "replay_debug" ) == "1" )
				println("File: _gameskill.gsc. Function: setSkill() - COMPLETE EARLY\n");
			#/
			return;
		}
	
		if ( !isdefined( level.custom_player_attacker ) )
			level.custom_player_attacker = ::return_false;
	
		level.global_damage_func_ads = ::empty_kill_func; 
		level.global_damage_func = ::empty_kill_func; 
		level.global_kill_func = ::empty_kill_func; 
		if ( getdvar( "arcademode" ) == "1" )
			thread maps\_arcademode::main();
	
		// first init stuff
		set_console_status();
		flag_init( "player_has_red_flashing_overlay" );
		flag_init( "player_is_invulnerable" );
		flag_clear( "player_has_red_flashing_overlay" );
		flag_clear( "player_is_invulnerable" );
		level.difficultyType[ 0 ] = "easy";
		level.difficultyType[ 1 ] = "normal";
		level.difficultyType[ 2 ] = "hardened";
		level.difficultyType[ 3 ] = "veteran";
	
		level.difficultyString[ "easy" ] = &"GAMESKILL_EASY";
		level.difficultyString[ "normal" ] = &"GAMESKILL_NORMAL";
		level.difficultyString[ "hardened" ] = &"GAMESKILL_HARDENED";
		level.difficultyString[ "veteran" ] = &"GAMESKILL_VETERAN";
//		thread update_skill_on_change();
		/#
		thread playerHealthDebug();
		#/ 
	}

	level.gameSkill = getdvarint( "g_gameskill" );
	if ( isdefined( skill_override ) )
		level.gameSkill = skill_override;
	setdvar( "saved_gameskill", level.gameSkill );


	switch (level.gameSkill)
	{
		case 0:
			setdvar ("currentDifficulty", "easy");	
			break;
		case 1:
			setdvar ("currentDifficulty", "normal");
			break;
		case 2:
			setdvar ("currentDifficulty", "hardened");
			break;
		case 3:
			setdvar ("currentDifficulty", "veteran");	
			break;
	}
	
// 	createprintchannel( "script_autodifficulty" );
	
	if ( getdvar( "autodifficulty_playerDeathTimer" ) == "" )
		setdvar( "autodifficulty_playerDeathTimer", 0 );
	
	anim.run_accuracy = 0.5;

	logString( "difficulty: " + level.gameSkill );

	// if ( getdvar( "autodifficulty_frac" ) == "" )
	setdvar( "autodifficulty_frac", 0 );// disabled for now
	
	// Turn back on coop difficulty scaling!
	setdvar( "coop_difficulty_scaling", 1 );
	
	level.difficultySettings_stepFunc_percent = [];
	level.difficultySettings_frac_data_points = [];
	level.auto_adjust_threatbias = true;
		
	setTakeCoverWarnings();
	thread increment_take_cover_warnings_on_death();
		
	level.mg42badplace_mintime = 8;// minimum # of seconds a badplace is created on an mg42 after its operator dies
	level.mg42badplace_maxtime = 16;// maximum # of seconds a badplace is created on an mg42 after its operator dies

	 // anim.playerGrenadeBaseTime
	add_fractional_data_point( "playerGrenadeBaseTime", 0.0, 50000 );
	add_fractional_data_point( "playerGrenadeBaseTime", 0.25, 40000 ); // original easy
	add_fractional_data_point( "playerGrenadeBaseTime", 0.75, 25000 ); // original normal
	add_fractional_data_point( "playerGrenadeBaseTime", 1.0, 13500 );
	level.difficultySettings[ "playerGrenadeBaseTime" ][ "hardened" ] = 10000;
	level.difficultySettings[ "playerGrenadeBaseTime" ][ "veteran" ] = 0;

	 // anim.playerGrenadeRangeTime
	add_fractional_data_point( "playerGrenadeRangeTime", 0.0, 22000 );
	add_fractional_data_point( "playerGrenadeRangeTime", 0.25, 20000 ); // original easy
	add_fractional_data_point( "playerGrenadeRangeTime", 0.75, 15000 ); // original normal
	add_fractional_data_point( "playerGrenadeRangeTime", 1.0, 7500 );
	level.difficultySettings[ "playerGrenadeRangeTime" ][ "hardened" ] = 5000;
	level.difficultySettings[ "playerGrenadeRangeTime" ][ "veteran" ] = 1;

	// time between instances where 2 grenades land near player at once( hardcoded to never happen in easy )
	add_fractional_data_point( "playerDoubleGrenadeTime", 0.25, 60 * 60 * 1000 ); // original easy
	add_fractional_data_point( "playerDoubleGrenadeTime", 0.75, 120 * 1000 ); // original normal
	add_fractional_data_point( "playerDoubleGrenadeTime", 1.0, 20 * 1000 );
	level.difficultySettings[ "playerDoubleGrenadeTime" ][ "hardened" ] = 15 * 1000;
	level.difficultySettings[ "playerDoubleGrenadeTime" ][ "veteran" ] = 0;

	level.difficultySettings[ "double_grenades_allowed" ][ "easy" ] = false;
	level.difficultySettings[ "double_grenades_allowed" ][ "normal" ] = true;
	level.difficultySettings[ "double_grenades_allowed" ][ "hardened" ] = true;
	level.difficultySettings[ "double_grenades_allowed" ][ "veteran" ] = true;
	level.difficultySettings_stepFunc_percent[ "double_grenades_allowed" ] = 0.75;


	add_fractional_data_point( "player_deathInvulnerableTime", 0.25, 4000 ); // original easy
	add_fractional_data_point( "player_deathInvulnerableTime", 0.75, 1700 ); // original normal
	add_fractional_data_point( "player_deathInvulnerableTime", 1.0, 850 );
	level.difficultySettings[ "player_deathInvulnerableTime" ][ "hardened" ] = 600;
	level.difficultySettings[ "player_deathInvulnerableTime" ][ "veteran" ] = 100;
	
	add_fractional_data_point( "threatbias", 0.0, 80 );
	add_fractional_data_point( "threatbias", 0.25, 100 ); // original easy
	add_fractional_data_point( "threatbias", 0.75, 150 ); // original normal
	add_fractional_data_point( "threatbias", 1.0, 165 );
	level.difficultySettings[ "threatbias" ][ "hardened" ] = 200;
	level.difficultySettings[ "threatbias" ][ "veteran" ] = 400;

	 // level.longRegenTime
	 /* 
 	redFlashingOverlay() controls how long the overlay flashes, this var controls how long it takes
 	before your health comes back
	 */ 
	add_fractional_data_point( "longRegenTime", 1.0, 5000 );
	level.difficultySettings[ "longRegenTime" ][ "hardened" ] = 5000;
	level.difficultySettings[ "longRegenTime" ][ "veteran" ] = 5000;

	 // level.healthOverlayCutoff
	add_fractional_data_point( "healthOverlayCutoff", 0.25, 0.01 ); // original easy
	add_fractional_data_point( "healthOverlayCutoff", 0.75, 0.2 ); // original normal
	add_fractional_data_point( "healthOverlayCutoff", 1.0, 0.25 );
	level.difficultySettings[ "healthOverlayCutoff" ][ "hardened" ] = 0.3;
	level.difficultySettings[ "healthOverlayCutoff" ][ "veteran" ] = 0.5;

	// level.healthOverlayCutoff
	add_fractional_data_point( "base_enemy_accuracy", 0.25, 1 ); // original easy
	add_fractional_data_point( "base_enemy_accuracy", 0.75, 1 ); // original normal
	level.difficultySettings[ "base_enemy_accuracy" ][ "hardened" ] = 1.3;
	level.difficultySettings[ "base_enemy_accuracy" ][ "veteran" ] = 1.3;
	
	// lower numbers = higher accuracy for AI at a distance
	add_fractional_data_point( "accuracyDistScale", 0.25, 1.0 ); // original easy
	add_fractional_data_point( "accuracyDistScale", 0.75, 1.0 ); // original normal
	level.difficultySettings[ "accuracyDistScale" ][ "hardened" ] = 1.0;
	level.difficultySettings[ "accuracyDistScale" ][ "veteran" ]  = 0.5;

	 // level.playerDifficultyHealth
	add_fractional_data_point( "playerDifficultyHealth", 0.0, 550 );
	add_fractional_data_point( "playerDifficultyHealth", 0.25, 475 ); // original easy
	add_fractional_data_point( "playerDifficultyHealth", 0.75, 310 ); // original normal
	add_fractional_data_point( "playerDifficultyHealth", 1.0, 210 );
	level.difficultySettings[ "playerDifficultyHealth" ][ "hardened" ] = 165;
	level.difficultySettings[ "playerDifficultyHealth" ][ "veteran" ] = 115;

	// anim.min_sniper_burst_delay_time
	add_fractional_data_point( "min_sniper_burst_delay_time", 0.0, 3.5 );
	add_fractional_data_point( "min_sniper_burst_delay_time", 0.25, 3.0 ); // original easy
	add_fractional_data_point( "min_sniper_burst_delay_time", 0.75, 2.0 ); // original normal
	add_fractional_data_point( "min_sniper_burst_delay_time", 1.0, 1.80 );
	level.difficultySettings[ "min_sniper_burst_delay_time" ][ "hardened" ] = 1.5;
	level.difficultySettings[ "min_sniper_burst_delay_time" ][ "veteran" ] = 1.1;

	// anim.max_sniper_burst_delay_time
	add_fractional_data_point( "max_sniper_burst_delay_time", 0.0, 4.5 );
	add_fractional_data_point( "max_sniper_burst_delay_time", 0.25, 4.0 ); // original easy
	add_fractional_data_point( "max_sniper_burst_delay_time", 0.75, 3.0 ); // original normal
	add_fractional_data_point( "max_sniper_burst_delay_time", 1.0, 2.5 );
	level.difficultySettings[ "max_sniper_burst_delay_time" ][ "hardened" ] = 2.0;
	level.difficultySettings[ "max_sniper_burst_delay_time" ][ "veteran" ] = 1.5;


	add_fractional_data_point( "dog_health", 0.0, 0.2 );
	add_fractional_data_point( "dog_health", 0.25, 0.25 ); // original easy
	add_fractional_data_point( "dog_health", 0.75, 0.75 ); // original normal
	add_fractional_data_point( "dog_health", 1.0, 0.8 );
	level.difficultySettings[ "dog_health" ][ "hardened" ] = 1.0;
	level.difficultySettings[ "dog_health" ][ "veteran" ] = 1.0;


	add_fractional_data_point( "dog_presstime", 0.25, 415 ); // original easy
	add_fractional_data_point( "dog_presstime", 0.75, 375 ); // original normal
	level.difficultySettings[ "dog_presstime" ][ "hardened" ] = 250;
	level.difficultySettings[ "dog_presstime" ][ "veteran" ] = 225;
	
	level.difficultySettings[ "dog_hits_before_kill" ][ "easy" ] = 2;
	level.difficultySettings[ "dog_hits_before_kill" ][ "normal" ] = 1;
	level.difficultySettings[ "dog_hits_before_kill" ][ "hardened" ] = 0;
	level.difficultySettings[ "dog_hits_before_kill" ][ "veteran" ] = 0;
	level.difficultySettings_stepFunc_percent[ "dog_hits_before_kill" ] = 0.5;
	

	// anim.pain_test
	level.difficultySettings[ "pain_test" ][ "easy" ] = ::always_pain;
	level.difficultySettings[ "pain_test" ][ "normal" ] = ::always_pain;
	level.difficultySettings[ "pain_test" ][ "hardened" ] = ::pain_protection;
	level.difficultySettings[ "pain_test" ][ "veteran" ] = ::pain_protection;
	anim.pain_test = level.difficultySettings[ "pain_test"  ][ get_skill_from_index( level.gameskill ) ];

	 // missTime is a number based on the distance from the AI to the player + some baseline
	 // it simulates bad aim as the AI starts shooting, and helps give the player a warning before they get hit.
	 // this is used for auto and semi auto.
	 // missTime = missTimeConstant + distance * missTimeDistanceFactor
	
	level.difficultySettings[ "missTimeConstant" ][ "easy" ]     = 1.0; // 0.2;// 0.3;
	level.difficultySettings[ "missTimeConstant" ][ "normal" ]   = 0.05;// 0.1;
	level.difficultySettings[ "missTimeConstant" ][ "hardened" ] = 0;// 0.04;
	level.difficultySettings[ "missTimeConstant" ][ "veteran" ]  = 0;// 0.03;
	// determines which misstime constant to use based on difficulty frac. Hard and Vet use their own settings.
	level.difficultySettings_stepFunc_percent[ "missTimeConstant" ] = 0.5;

	
	level.difficultySettings[ "missTimeDistanceFactor" ][ "easy" ]     = 0.8  / 1000; // 0.4
	level.difficultySettings[ "missTimeDistanceFactor" ][ "normal" ]   = 0.1  / 1000;
	level.difficultySettings[ "missTimeDistanceFactor" ][ "hardened" ] = 0.05 / 1000;
	level.difficultySettings[ "missTimeDistanceFactor" ][ "veteran" ]  = 0;
	// determines which missTimeDistanceFactor to use based on difficulty frac. Hard and Vet use their own settings.
	level.difficultySettings_stepFunc_percent[ "missTimeDistanceFactor" ] = 0.5;
	
	add_fractional_data_point( "flashbangedInvulFactor", 0.25, 0.25 ); // original easy
	add_fractional_data_point( "flashbangedInvulFactor", 0.75, 0.0 ); // original normal
	level.difficultySettings[ "flashbangedInvulFactor" ][ "easy" ]     = 0.25;
	level.difficultySettings[ "flashbangedInvulFactor" ][ "normal" ]   = 0;
	level.difficultySettings[ "flashbangedInvulFactor" ][ "hardened" ] = 0;
	level.difficultySettings[ "flashbangedInvulFactor" ][ "veteran" ]  = 0;

		// level.invulTime_preShield: time player is invulnerable when hit before their health is low enough for a red overlay( should be very short )
		add_fractional_data_point( "invulTime_preShield", 0.0, 0.7 );
		add_fractional_data_point( "invulTime_preShield", 0.25, 0.6 ); // original easy
		add_fractional_data_point( "invulTime_preShield", 0.75, 0.35 ); // original normal
		add_fractional_data_point( "invulTime_preShield", 1.0, 0.3 );
		level.difficultySettings[ "invulTime_preShield" ][ "hardened" ] = 0.1;
		level.difficultySettings[ "invulTime_preShield" ][ "veteran" ] = 0.0;

		// level.invulTime_onShield: time player is invulnerable when hit the first time they get a red health overlay( should be reasonably long )
		add_fractional_data_point( "invulTime_onShield", 0.0, 1.0 );
		add_fractional_data_point( "invulTime_onShield", 0.25, 0.8 ); // original easy
		add_fractional_data_point( "invulTime_onShield", 0.75, 0.5 ); // original normal
		add_fractional_data_point( "invulTime_onShield", 1.0, 0.3 );
		level.difficultySettings[ "invulTime_onShield"  ][ "hardened" ] = 0.1;
		level.difficultySettings[ "invulTime_onShield"  ][ "veteran" ] = 0.05;

		// level.invulTime_postShield: time player is invulnerable when hit after the red health overlay is already up( should be short )
		add_fractional_data_point( "invulTime_postShield", 0.0, 0.6 );
		add_fractional_data_point( "invulTime_postShield", 0.25, 0.5 ); // original easy
		add_fractional_data_point( "invulTime_postShield", 0.75, 0.3 ); // original normal
		add_fractional_data_point( "invulTime_postShield", 1.0, 0.2 );
		level.difficultySettings[ "invulTime_postShield" ][ "hardened" ] = 0.1;
		level.difficultySettings[ "invulTime_postShield" ][ "veteran" ] = 0.0;

		// level.playerHealth_RegularRegenDelay
		// The delay before you regen health after getting hurt
		add_fractional_data_point( "playerHealth_RegularRegenDelay", 0.0, 3500 );
		add_fractional_data_point( "playerHealth_RegularRegenDelay", 0.25, 3000 ); // original easy
		add_fractional_data_point( "playerHealth_RegularRegenDelay", 0.75, 2400 ); // original normal
		add_fractional_data_point( "playerHealth_RegularRegenDelay", 1.0, 1500 );
		level.difficultySettings[ "playerHealth_RegularRegenDelay" ][ "hardened" ] = 1200;
		level.difficultySettings[ "playerHealth_RegularRegenDelay" ][ "veteran" ] = 1200;

		// level.worthyDamageRatio( player must recieve this much damage as a fraction of maxhealth to get invulTime. )
		add_fractional_data_point( "worthyDamageRatio", 0.25, 0.0 ); // original easy
		add_fractional_data_point( "worthyDamageRatio", 0.75, 0.1 ); // original normal
		level.difficultySettings[ "worthyDamageRatio" ][ "hardened" ] = 0.1;
		level.difficultySettings[ "worthyDamageRatio" ][ "veteran" ] = 0.1;

		// level.explosiveplanttime
		level.difficultySettings[ "explosivePlantTime" ][ "easy" ] = 10;
		level.difficultySettings[ "explosivePlantTime" ][ "normal" ] = 10; 
		level.difficultySettings[ "explosivePlantTime" ][ "hardened" ] = 5; 
		level.difficultySettings[ "explosivePlantTime" ][ "veteran" ] = 5; 
		level.explosiveplanttime = level.difficultySettings[ "explosivePlantTime"  ][ get_skill_from_index( level.gameskill ) ];

		// anim.difficultyBasedAccuracy
		level.difficultySettings[ "difficultyBasedAccuracy" ][ "easy" ] = 1;
		level.difficultySettings[ "difficultyBasedAccuracy" ][ "normal" ] = 1;
		level.difficultySettings[ "difficultyBasedAccuracy" ][ "hardened" ] = 1;
		level.difficultySettings[ "difficultyBasedAccuracy" ][ "veteran" ] = 1.25;
		anim.difficultyBasedAccuracy = getRatio( "difficultyBasedAccuracy", level.gameskill, level.gameskill );

		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "easy" ][0] 		= 1.0;
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "easy" ][1] 		= 0.9; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "easy" ][2] 		= 0.8; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "easy" ][3] 		= 0.7; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "normal" ][0] 		= 1.0; // one player		
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "normal" ][1] 		= 0.9; // two players
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "normal" ][2] 		= 0.8; // three players
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "normal" ][3] 		= 0.7; // four players
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "hardened" ][0] 	= 1.00; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "hardened" ][1] 	= 0.9; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "hardened" ][2] 	= 0.8;
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "hardened" ][3] 	= 0.7; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "veteran" ][0] 		= 1.0; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "veteran" ][1] 		= 0.9; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "veteran" ][2] 		= 0.8; 
		level.difficultySettings[ "coopPlayer_deathInvulnerableTime" ][ "veteran" ][3] 		= 0.7; 

		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "easy" ][0] = 1.00; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "easy" ][1] = 0.95; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "easy" ][2] = 0.8; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "easy" ][3] = 0.75; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "normal" ][0] = 1.00; // one player		
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "normal" ][1] = 0.9; // two players
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "normal" ][2] = 0.8; // three players
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "normal" ][3] = 0.7; // four players
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "hardened" ][0] = 1.00; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "hardened" ][1] = 0.85; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "hardened" ][2] = 0.7;
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "hardened" ][3] = 0.65; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "veteran" ][0] = 1.00; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "veteran" ][1] = 0.8; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "veteran" ][2] = 0.6; 
		level.difficultySettings[ "coopPlayerDifficultyHealth" ][ "veteran" ][3] = 0.5; 
	
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "easy" ][0] = 1; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "easy" ][1] = 1.1; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "easy" ][2] = 1.2; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "easy" ][3] = 1.3;
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "normal" ][0] = 1; // one player		
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "normal" ][1] = 1.1; // two players
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "normal" ][2] = 1.3; // three players
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "normal" ][3] = 1.5; // four players
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "hardened" ][0] = 1.0; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "hardened" ][1] = 1.2; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "hardened" ][2] = 1.4; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "hardened" ][3] = 1.6; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "veteran" ][0] = 1;
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "veteran" ][1] = 1.3; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "veteran" ][2] = 1.6; 
		level.difficultySettings[ "coopEnemyAccuracyScalar" ][ "veteran" ][3] = 2; 

		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "easy" ][0] = 1; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "easy" ][1] = 0.9; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "easy" ][2] = 0.8; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "easy" ][3] = 0.7;
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "normal" ][0] = 1; // one player		
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "normal" ][1] = 0.8; // two players
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "normal" ][2] = 0.7; // three players
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "normal" ][3] = 0.6; // four players
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "hardened" ][0] = 1; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "hardened" ][1] = 0.7; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "hardened" ][2] = 0.5; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "hardened" ][3] = 0.5; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "veteran" ][0] = 1;
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "veteran" ][1] = 0.7; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "veteran" ][2] = 0.5; 
		level.difficultySettings[ "coopFriendlyAccuracyScalar" ][ "veteran" ][3] = 0.4; 

		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "easy" ][0] = 1; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "easy" ][1] = 1.1; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "easy" ][2] = 1.2; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "easy" ][3] = 1.3;
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "normal" ][0] = 1; // one player		
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "normal" ][1] = 2; // two players
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "normal" ][2] = 3; // three players
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "normal" ][3] = 4; // four players
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "hardened" ][0] = 1.0; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "hardened" ][1] = 3; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "hardened" ][2] = 6; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "hardened" ][3] = 9; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "veteran" ][0] = 1;
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "veteran" ][1] = 10; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "veteran" ][2] = 20; 
		level.difficultySettings[ "coopFriendlyThreatBiasScalar" ][ "veteran" ][3] = 30; 



		 // lateral accuracy modifier
		level.difficultySettings[ "lateralAccuracyModifier" ][ "easy" ]     = 300;
		level.difficultySettings[ "lateralAccuracyModifier" ][ "normal" ]   = 700;
		level.difficultySettings[ "lateralAccuracyModifier" ][ "hardened" ] = 1000;
		level.difficultySettings[ "lateralAccuracyModifier" ][ "veteran" ]  = 2500;
		
	
	// in case there are no enties in the map. 
	level.lastPlayerSighted = 0;
	
	// only easy and normal do adjusting
	difficulty_starting_frac[ "easy" ] = 0.25;
	difficulty_starting_frac[ "normal" ] = 0.75;
	
	if ( level.gameskill <= 1 )
	{
//		if ( aa_should_start_fresh() )
		{
			// started over so reset difficulty evaluation
			dif_frac = difficulty_starting_frac[ get_skill_from_index( level.gameskill ) ];
			dif_frac = int( dif_frac * 100 );
			setdvar( "autodifficulty_frac", dif_frac );
		}

		set_difficulty_from_current_aa_frac();
	}
	else
	{
		set_difficulty_from_locked_settings();
	}

	setdvar( "autodifficulty_original_setting", level.gameskill );
	setsaveddvar( "player_meleeDamageMultiplier", 100 / 250 );
	
	// Sets lateral accuracy so AI can hit you more as you move around
	//setdvar( "ai_accu_player_lateral_speed", int(getRatio( "lateralAccuracyModifier", level.gameskill, level.gameskill )) );
	
	// SCRIPTER_MOD: JesseS (6/4/2007): added coop enemy accuracy scalar
	thread coop_enemy_accuracy_scalar_watcher();
	thread coop_friendly_accuracy_scalar_watcher();

	// Makes the coop players get targeted more often	
	thread coop_player_threat_bias_adjuster();

	thread coop_spawner_count_adjuster();
	
	// CODER_MOD: Bryce (05/08/08): Useful output for debugging replay system
	/#
	if( getdebugdvar( "replay_debug" ) == "1" )
		println("File: _gameskill.gsc. Function: setSkill() - COMPLETE\n");
	#/
}

override_calculate_health()
{
	// After round 10, get exponentially harder
	if ( level.round_number >= 10 )
	{
		level.zombie_health += Int( level.zombie_health * level.zombie_vars["zombie_health_increase_percent"] );
        level notify( "zombie_health_calculated" ); // notify the level that the health has been calculated
		return;
	}

	if ( level.round_number > 1 )
	{
		level.zombie_health = Int( level.zombie_health + level.zombie_vars["zombie_health_increase"] ); 
	}
}