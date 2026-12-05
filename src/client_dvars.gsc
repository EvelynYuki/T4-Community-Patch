get_client_dvar_data( name )
{
    return level.client_dvar_watchers[ ToLower( name ) ];
}

client_dvar_watcher()
{
    self endon( "disconnect" );

    for ( ;; )
    {
        wait 0.05;

        for ( i = 0; i < level.client_dvar_names.size; i++ )
        {
            self GetClientDvar( level.client_dvar_names[i] );
        }
    }
}

client_dvar_response_watcher()
{
    self endon( "disconnect" );

    for ( ;; )
    {
        self waittill( "get_client_dvar_response", name, value );

        if ( !IsDefined( level.player_dvar_states[ self.playername ] ) )
        {
            init_dvar_state_table( self.playername );
        }
        
        data = get_client_dvar_data( name );
        if ( !IsDefined( data ) )
        {
            printf( "No watcher for this client dvar: " + name );
            continue;
        }

        callback = data.callback;
        if ( IsDefined( callback ) )
        {
            [[ callback ]]( self, name, value );
        }
    }
}

init_dvar_state_table( playername )
{
    level.player_dvar_states[ playername ] = [];
    level.player_dvar_states[ playername ][ "cg_fov" ] =           0.0;
    level.player_dvar_states[ playername ][ "cg_fovscale" ] =      0.0;
    level.player_dvar_states[ playername ][ "com_maxfps" ] =       0; // explicitly an int in the engine
}