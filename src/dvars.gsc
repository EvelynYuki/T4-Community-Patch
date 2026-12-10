init_dvars()
{
    init_anticheat();
    register_dvar_tables();

    // fixed waffe toggle (requires fast_restart)
    if ( !is_campaign() )
    {
        SetDvar( "g_fix_tesla_bug", GetDvar( "fixed_waffe" ) == "1" );
    }

    // look for specific dvar changes
    level thread feature_dvar_watcher();
}

register_dvar_tables()
{
    level.feature_dvar_watchers = [];
    level.client_dvar_watchers = [];
    level.client_dvar_names = [];
    level.player_dvar_states = [];

    if ( !is_campaign() )
    {
        register_feature_dvar( "fixed_waffe",                       "0",        undefined );
        register_feature_dvar( "fixed_backspeed",                   "1",        ::set_backspeed );
        register_feature_dvar( "display_instas",                    "1",        undefined );
        register_feature_dvar( "display_instas_start",              163,        undefined ); 
        register_feature_dvar( "disable_timers",                    0,          ::disable_timers );
        //register_feature_dvar( "print_initial_cycles",              0,          undefined );
    }

    register_feature_dvar( "game_timer_x",                          5,          ::update_timers );
    register_feature_dvar( "game_timer_y",                          25,         ::update_timers );
    register_feature_dvar( "game_timer_r",                          255,        ::update_timers );
    register_feature_dvar( "game_timer_g",                          255,        ::update_timers );
    register_feature_dvar( "game_timer_b",                          255,        ::update_timers );
    register_feature_dvar( "game_timer_font",                       "default",  ::update_timers );
    register_feature_dvar( "game_timer_font_scale",                 8.0,        ::update_timers );
    register_feature_dvar( "game_timer_vertical_anchor",            "top",      ::update_timers );
    register_feature_dvar( "game_timer_horizontal_anchor",          "left",     ::update_timers );

    if ( !is_campaign() )
    {
        register_feature_dvar( "round_timer_x",                     5,          ::update_timers );
        register_feature_dvar( "round_timer_y",                     40,         ::update_timers );
        register_feature_dvar( "round_timer_r",                     255,        ::update_timers );
        register_feature_dvar( "round_timer_g",                     255,        ::update_timers );
        register_feature_dvar( "round_timer_b",                     255,        ::update_timers );
        register_feature_dvar( "round_timer_font",                  "default",  ::update_timers );
        register_feature_dvar( "round_timer_font_scale",            8.0,        ::update_timers );
        register_feature_dvar( "round_timer_vertical_anchor",       "top",      ::update_timers );
        register_feature_dvar( "round_timer_horizontal_anchor",     "left",     ::update_timers );
    }

    // client specific watchers
    register_client_dvar( "com_maxfps",                             ::check_max_fps );
    register_client_dvar( "cg_fov",                                 ::check_fov );
    register_client_dvar( "cg_fovscale",                            ::check_fov );
    register_client_dvar( "cg_fovmin",                              ::check_fov );
    register_client_dvar( "cg_debuginfocorneroffset",               ::check_debug_offset );
}

init_dvar( name, value )
{
    if ( GetDvar( name ) == "" )
    {
        SetDvar( name, value );
    }

    enableDvarChangedNotify( name );
}

register_feature_dvar( name, value, callback )
{
    init_dvar( name, value );

    data = SpawnStruct();
    data.callback = callback;

    level.feature_dvar_watchers[ ToLower( name ) ] = data;
}

register_client_dvar( name, callback )
{
    data = SpawnStruct();
    data.callback = callback;

    level.client_dvar_watchers[ ToLower( name ) ] = data;
    level.client_dvar_names[ level.client_dvar_names.size ] = name;
}