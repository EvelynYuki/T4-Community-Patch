client_dvar_watcher()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    // Keep the original FPS baseline across reconnects, but refresh both FOV inputs.
    if ( !IsDefined( level.player_dvar_states[ self.playername ] ) )
    {
        level.player_dvar_states[ self.playername ] = [];
    }
    level.player_dvar_states[ self.playername ][ "cg_fov" ] = 0.0;
    level.player_dvar_states[ self.playername ][ "cg_fovscale" ] = 0.0;

    self.maxfps_seen = false;
    self thread client_dvar_responses();
    self thread maxfps_changes();
    self enableDvarChangedNotify( "com_maxfps" );
    wait 0.05;
    self thread read_initial_maxfps();

    for ( ;; )
    {
        for ( i = 0; i < level.client_dvar_names.size; i++ )
        {
            name = level.client_dvar_names[i];
            if ( name != "com_maxfps" )
            {
                // Spread requests across frames, including the first pass.
                wait 0.05;
                self GetClientDvar( name );
            }
        }
        wait 15;
    }
}

read_initial_maxfps()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    for ( attempt = 0; attempt < 3 && !self.maxfps_seen; attempt++ )
    {
        self GetClientDvar( "com_maxfps" );
        wait 0.5;
    }
    if ( !self.maxfps_seen )
    {
        warn_players( self.playername, "Could not verify com_maxfps" );
    }
}

maxfps_changes()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    for ( ;; )
    {
        self waittill( "dvar_changed", name, value, old_value, being_registered, was_latched );
        name = ToLower( name );

        if ( name != "com_maxfps" )
        {
            continue;
        }

        // A change can arrive before the first read establishes the FPS baseline.
        if ( !self.maxfps_seen &&
             IsDefined( old_value ) && ( !IsDefined( being_registered ) || !being_registered ) && old_value != "" )
        {
            self dispatch_client_dvar( name, old_value );
        }
        self dispatch_client_dvar( name, value );
    }
}

client_dvar_responses()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    for ( ;; )
    {
        self waittill( "get_client_dvar_response", name, value );
        name = ToLower( name );
        // Never overwrite a newer change with a delayed snapshot or retry.
        if ( name != "com_maxfps" || !self.maxfps_seen )
        {
            self dispatch_client_dvar( name, value );
        }
    }
}

dispatch_client_dvar( name, value )
{
    data = level.client_dvar_watchers[name];
    if ( !IsDefined( data ) || !IsDefined( value ) )
    {
        return;
    }

    if ( name == "com_maxfps" )
    {
        self.maxfps_seen = true;
    }

    callback = data.callback;
    if ( IsDefined( callback ) )
    {
        [[ callback ]]( self, name, value );
    }
}
