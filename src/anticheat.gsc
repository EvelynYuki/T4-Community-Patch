init_anticheat()
{
    set_required_dvars();
    
    if ( !is_campaign() )
    {
        level thread end_game_checksums();
    }

    replaceBuiltinFunction( "SetDvar", ::set_dvar_hook );
    replaceBuiltinFunction( "SetClientDvar", ::set_client_dvar_hook );
}

set_required_dvars()
{
    SetDvar( "cg_drawIdentifier", "1" );
    SetDvar( "cg_flashScriptHashes", "1" );
    SetDvar( "cg_drawFPS", "1" );

    if ( is_campaign() )
    {
        SetDvar( "cg_drawVelocity", "1" );
    }
}

set_dvar_hook( name, value )
{
    if ( name == "sv_cheats" )
    {
        return;
    }

    invokeBuiltin( "SetDvar", name, value );
}

set_client_dvar_hook( name, value )
{
    if ( name == "sv_cheats" )
    {
        return;
    }

    invokeBuiltin( "SetClientDvar", name, value );
}

checksums_watcher()
{
    next_checksum_round = 99; // round 99 for 100sr games

    // for the rest of the game, display checksums at the start of certain rounds
    while ( true )
    {
        level waittill( "end_of_round" );

        is_early = is_early_round();
        if ( is_early || level.round_number == next_checksum_round )
        {
            CmdExec( "flashScriptHashes" );
            
            if ( !is_early )
            {
                next_checksum_round += 50;
            }
        }
    }
}

end_game_checksums()
{
    level waittill( "intermission" );
    CmdExec( "flashScriptHashes" );
}

warn_players( name, reason )
{
    printf( name + ": " + reason );
    iPrintLnBold( name + ": " + reason );
}

check_max_fps( player, name, value )
{
    maxfps = Int( value );

    if ( !IsDefined( level.player_dvar_states[ player.playername ][ "init_com_maxfps" ] ) )
    {
        level.player_dvar_states[ player.playername ][ "init_com_maxfps" ] = maxfps;
    }
    else
    {
        initial_max_fps = Int( level.player_dvar_states[ player.playername ][ "init_com_maxfps" ] );

        if ( maxfps != initial_max_fps )
        {
            warn_players( player.playername, "com_maxfps must remain the same for the entire game" );
        }
    }

    if ( maxfps < 20 || maxfps > 250 )
    {
        warn_players( player.playername, name + " must be between 20-250" );
    }
}

check_fov( player, name, value )
{
    fov = parse_dvar_float( value );
    
    if ( name == "cg_fov" )
    {
        level.player_dvar_states[ player.playername ][ name ] = fov;

        if ( fov > 120.0 )
        {
            warn_players( player.playername, name + " must be a value between 65-120" );
        }
    }

    if ( name == "cg_fovscale" )
    {
        level.player_dvar_states[ player.playername ][ name ] = fov;

        if ( fov > 1.8 )
        {
            warn_players( player.playername, name + " must be a value between 1.0-1.8" );
        }

        cg_fov = level.player_dvar_states[ player.playername ][ "cg_fov" ];
        result = cg_fov * fov;

        if ( result > 120.0 )
        {
            warn_players( player.playername, "cg_fov or cg_fovscale must be set lower" );
        }
    }

    // cg_fov * cg_fovscale will override cg_fovmin if it is lower
    player_cg_fov = level.player_dvar_states[ player.playername ][ "cg_fov" ];
    player_cg_fovscale = level.player_dvar_states[ player.playername ][ "cg_fovscale" ];

    if ( name == "cg_fovmin" && ( player_cg_fov * player_cg_fovscale ) < fov )
    {
        // they might set this higher
        if ( fov > 120.0 )
        {
            warn_players( player.playername, name + " must be a value between 65-120" );
        }
    }
}

check_debug_offset( player, name, value )
{
    debug_offset = parse_dvar_vec( value );
    x = debug_offset[0];
    y = debug_offset[1];

    is_default = x == 0 && y == 0;
    conflicts_with_identifier = y < 16;

    if ( is_default || conflicts_with_identifier )
    {
        warn_players( player.playername, "cg_debugInfoCornerOffset must be \"0 16\" or higher" );
    }
}