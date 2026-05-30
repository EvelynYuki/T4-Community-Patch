set_anticheat_dvars()
{
    SetDvar( "cg_drawIdentifier", "1" );
    SetDvar( "cg_flashScriptHashes", "1" );
    SetDvar( "cg_drawFPS", "1" );

    // watch this one to make sure they're not changing it to hide the identifier
    enableDvarChangedNotify( "cg_debugInfoCornerOffset" );

    // some people like to make their cg_draw* dvars conflict
    // with the identifier, so we'll need to fix that
    reset_debug_offset_if_needed();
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

// taken from pluto t5 scripts
// - less than 20 fps will start to affect the reset time
// - over 250 has a lot of weird movement changes
watch_player_maxfps()
{
    self endon( "disconnect" );

    for ( ;; )
    {
        wait 1.5;

        max_fps = self GetReportedMaxFPS();
        if ( max_fps < 20 || max_fps > 250 )
        {
            SetCheatState();
        }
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