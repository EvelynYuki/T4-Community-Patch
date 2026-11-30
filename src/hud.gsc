init_hud()
{
    create_game_timer_hud();
    create_round_timer_hud();
    update_timers(); // populate timer dvars

    // notify users to update Plutonium because:
    // - new "dvar_changed" notify is necessary (r5278+)
    // - new client dvar builtins (r5334+)
    if ( get_plutonium_version() < 5334 )
    {
        create_outdated_hud();
    }

    // insta rounds indicator, only on nacht and verruckt
    if ( is_map( "prototype" ) || is_map( "asylum" ) )
    {
        level thread insta_round_indicator();
    }
}

print_watermark_messages()
{
    self endon( "disconnect" );
    
    messages = [];
    
    // current version, use this to cross ref the checksum
    patch_version = "2.9 (DEBUG)";
    messages[ messages.size ] = "^6WAW Community Patch ^2" + patch_version;
    messages[ messages.size ] = "backspeed_message";

    if ( is_map( "factory" ) )
    {
        if ( GetDvar( "g_fix_tesla_bug" ) == "1" )
        {
            messages[ messages.size ] = "^6Fixed Waffe: ^2Enabled";
        }
        else
        {
            messages[ messages.size ] = "^6Fixed Waffe: ^1Disabled";
        }
    }

    if ( GetDvar( "print_initial_cycles" ) )
    {
        messages[ messages.size ] = "^6First Drop Cycle: ^2" + formatted_powerup_cycle();

        dog_round = level.next_dog_round;

        if ( !IsDefined( dog_round ) )
        {
            dog_round = level._next_dog_round;
        }

        if ( !IsDefined( dog_round ) )
        {
            messages[ messages.size ] = "^6First Dog Round: ^1N/A";
        }
        else
        {
            messages[ messages.size ] = "^6First Dog Round: ^2" + dog_round;
        }
    }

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
    make_timers_visible();
}

create_outdated_hud()
{
    // prevent any duplicates
    if ( IsDefined( level.outdated_hud ) )
    {
        return;
    }

    level.outdated_hud =                [[ getFunction( "maps/_zombiemode_utility", "create_simple_hud" ) ]]();
    level.outdated_hud.y =              50;
    level.outdated_hud.alignX =         "center";
    level.outdated_hud.alignY =         "top";
    level.outdated_hud.horzAlign =      "center";
    level.outdated_hud.vertAlign =      "top";
    level.outdated_hud.label =          "^1Your version of Plutonium is outdated.";
    level.outdated_hud.fontScale =      8;
    level.outdated_hud.font =           "default";
    level.outdated_hud.foreground =     true;

    level.outdated_hud_2 =              [[ getFunction( "maps/_zombiemode_utility", "create_simple_hud" ) ]]();
    level.outdated_hud_2.y =            75;
    level.outdated_hud_2.alignX =       "center";
    level.outdated_hud_2.alignY =       "top";
    level.outdated_hud_2.horzAlign =    "center";
    level.outdated_hud_2.vertAlign =    "top";
    level.outdated_hud_2.label =        "^1Please update to the latest version to continue using the WAW Community Patch.";
    level.outdated_hud_2.fontScale =    8;
    level.outdated_hud_2.font =         "default";
    level.outdated_hud_2.foreground =   true;
}

create_game_timer_hud()
{
    // prevent duplicate timers
    if ( IsDefined( level.game_timer_hud ) )
    {
        return;
    }

    level.game_timer_hud =        [[ getFunction( "maps/_zombiemode_utility", "create_simple_hud" ) ]]();
    level.game_timer_hud.alpha =  0;
    level.game_timer_hud          SetTimerUp( 0 );
}

create_round_timer_hud()
{
    // prevent duplicate timers
    if ( IsDefined( level.round_timer_hud ) )
    {
        return;
    }
    
    level.round_timer_hud =       [[ getFunction( "maps/_zombiemode_utility", "create_simple_hud" ) ]]();
    level.round_timer_hud.alpha = 0;
    level.round_timer_hud         SetTextUnlimited( "0:00" );

    // start the loop for the round timer
    // custom maps are very different and don't always work with the new timer logic
    if ( !is_stock_map() )
    {
        level thread legacy_round_timer_think();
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

legacy_round_timer_think()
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

update_timers()
{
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
    if ( !IsDefined( level.game_timer_hud ) || !IsDefined( level.round_timer_hud ) )
    {
        SetDvar( "disable_timers", "0" );
        return;
    }

    if ( GetDvar( "disable_timers" ) == "1" )
    {
        level.game_timer_hud    [[ getFunction( "maps/_zombiemode_utility", "destroy_hud" ) ]]();
        level.game_timer_hud =  undefined;

        level.round_timer_hud   [[ getFunction( "maps/_zombiemode_utility", "destroy_hud" ) ]]();
        level.round_timer_hud = undefined;

        level notify( "timers_destroyed" );

        SetDvar( "disable_timers", "0" );
    }
}

insta_round_indicator()
{
    level endon( "intermission" );

    last_health = 0;

    while ( true )
    {
        wait 0.05;

        if ( !IsDefined( level.zombie_health ) || !IsDefined( level.round_number ) )
        {
            continue;
        }

        // watch for level.zombie_health to change
        if ( level.zombie_health == last_health )
        {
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
    }
}

pause_timer( time )
{
    level endon( "intermission" );
    level endon( "timers_destroyed" );
    level endon( "start_of_round" );

    while ( true )
    {
        self SetTimer( time );
        wait 0.05;
    }
}

make_timers_visible()
{
    if ( !IsDefined( level.game_timer_hud ) || !IsDefined( level.round_timer_hud ) )
    {
        return;
    }

    level.game_timer_hud.alpha = 1;
    level.round_timer_hud.alpha = 1;
}