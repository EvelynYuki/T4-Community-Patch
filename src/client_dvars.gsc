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

    self.client_dvar_seen = [];
    self thread client_dvar_changes();
    self thread client_dvar_initial_responses();

    // Subscribe before taking the snapshot. Send at most one setup command per frame.
    for ( i = 0; i < level.client_dvar_names.size; i++ )
    {
        self enableDvarChangedNotify( level.client_dvar_names[i] );
        wait 0.05;
    }

    // Retry only missing values, never poll an initialized dvar.
    for ( attempt = 0; attempt < 3; attempt++ )
    {
        missing = false;
        for ( i = 0; i < level.client_dvar_names.size; i++ )
        {
            name = level.client_dvar_names[i];
            if ( !IsDefined( self.client_dvar_seen[name] ) )
            {
                missing = true;
                self GetClientDvar( name );
                wait 0.05;
            }
        }
        if ( !missing )
        {
            return;
        }
        wait 0.5;
    }

    for ( i = 0; i < level.client_dvar_names.size; i++ )
    {
        name = level.client_dvar_names[i];
        if ( !IsDefined( self.client_dvar_seen[name] ) )
        {
            warn_players( self.playername, "Could not verify " + name );
        }
    }
}

client_dvar_changes()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    for ( ;; )
    {
        self waittill( "dvar_changed", name, value, old_value, being_registered, was_latched );
        name = ToLower( name );

        // A change can arrive before the first read establishes the FPS baseline.
        if ( name == "com_maxfps" && !IsDefined( self.client_dvar_seen[name] ) &&
             IsDefined( old_value ) && ( !IsDefined( being_registered ) || !being_registered ) && old_value != "" )
        {
            self dispatch_client_dvar( name, old_value );
        }
        self dispatch_client_dvar( name, value );
    }
}

client_dvar_initial_responses()
{
    self endon( "disconnect" );
    level endon( "intermission" );

    for ( ;; )
    {
        self waittill( "get_client_dvar_response", name, value );
        name = ToLower( name );
        // Never overwrite a newer change with a delayed snapshot or retry.
        if ( !IsDefined( self.client_dvar_seen[name] ) )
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

    self.client_dvar_seen[name] = true;
    callback = data.callback;
    if ( IsDefined( callback ) )
    {
        [[ callback ]]( self, name, value );
    }
}
