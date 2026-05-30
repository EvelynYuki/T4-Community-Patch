init_dvars()
{
    level endon( "intermission" );

    // automatically flash at the start of each game
    set_anticheat_dvars();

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
    init_dvar( "game_timer_r",                                  255 );
    init_dvar( "game_timer_g",                                  255 );
    init_dvar( "game_timer_b",                                  255 );
    init_dvar( "game_timer_font",                         "default" );
    init_dvar( "game_timer_font_scale",                         8.0 );
    init_dvar( "game_timer_vertical_anchor",                  "top" );
    init_dvar( "game_timer_horizontal_anchor",               "left" );

    // round timer commands
    init_dvar( "round_timer_x",                                   5 );
    init_dvar( "round_timer_y",                                  40 );
    init_dvar( "round_timer_r",                                 255 );
    init_dvar( "round_timer_g",                                 255 );
    init_dvar( "round_timer_b",                                 255 );
    init_dvar( "round_timer_font",                        "default" );
    init_dvar( "round_timer_font_scale",                        8.0 );
    init_dvar( "round_timer_vertical_anchor",                 "top" );
    init_dvar( "round_timer_horizontal_anchor",              "left" );

    init_dvar( "disable_timers", 0 );

    // look for specific dvar changes
    level thread dvar_watcher();
}

init_dvar( name, value )
{
    if ( GetDvar( name ) == "" )
    {
        SetDvar( name, value );
    }

    EnableDvarChangedNotify( name );
}

watch_dvar( dvar_name, change_func )
{
    data =                  SpawnStruct();
    data.dvar_name =        dvar_name;
    data.change_func =      change_func;
    return data;
}

get_watched_dvar_data( dvar_name )
{
    // dvar_name, expected_value, reset_value, change_func
    dvar_data = [];
    
    // fixed waffe feature
    if ( is_map( "factory" ) )
    {
        dvar_data[ dvar_data.size ] = watch_dvar( "fixed_waffe",                      ::fixed_waffe_changed );
    }
    else
    {
        // force off fixed waffe on other maps, its not needed
        dvar_data[ dvar_data.size ] = watch_dvar( "g_fix_tesla_bug",                  undefined );
        dvar_data[ dvar_data.size ] = watch_dvar( "fixed_waffe",                      undefined );
    }

    dvar_data[ dvar_data.size ] = watch_dvar( "cg_debugInfoCornerOffset",             ::reset_debug_offset_if_needed );

    // quick dvar for toggling backspeed
    dvar_data[ dvar_data.size ] = watch_dvar( "fixed_backspeed",                      ::set_backspeed );

    // dvar that people can use to remove hud to save vars later on in a game
    dvar_data[ dvar_data.size ] = watch_dvar( "disable_timers",                       ::disable_timers );
    
    // game timer watchers
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_x",                         ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_y",                         ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_r",                         ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_g",                         ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_b",                         ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_font",                      ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_font_scale",                ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_vertical_anchor",           ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "game_timer_horizontal_anchor",         ::update_timers );

    // round timer watchers
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_x",                        ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_y",                        ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_r",                        ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_g",                        ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_b",                        ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_font",                     ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_font_scale",               ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_vertical_anchor",          ::update_timers );
    dvar_data[ dvar_data.size ] = watch_dvar( "round_timer_horizontal_anchor",        ::update_timers );

    for ( i = 0; i < dvar_data.size; i++ )
    {
        data = dvar_data[i];

        if ( ToLower( data.dvar_name ) == ToLower( dvar_name ) )
        {
            return data;
        }
    }

    return undefined;
}

dvar_watcher()
{
    level endon( "intermission" );

    for ( ;; )
    {
        level waittill( "dvar_changed", dvar_name, new_value, old_value, being_registered, was_latched );
        //printf( "Dvar changed: " + dvar_name + " New Value: " + new_value + " Old Value: " + old_value );

        dvar_data = get_watched_dvar_data( dvar_name );
        if ( !IsDefined( dvar_data ) )
        {
            //printf( "No watcher for this dvar: " + dvar_name );
            continue;
        }

        // change the behavior of the waffe fix so they can't change it mid game
        if ( dvar_name == "fixed_waffe" && IsDefined( level.round_number ) && level.round_number > 1 )
        {
            continue;
        }

        change_func = dvar_data.change_func;

        // call the change function once
        if ( IsDefined( change_func ) )
        {
            //printf( "Calling change function for dvar: " + dvar_name );
            [[ change_func ]]();
        }
    }
}