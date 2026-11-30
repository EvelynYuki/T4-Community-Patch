get_feature_dvar_data( name )
{
    return level.feature_dvar_watchers[ ToLower( name ) ];
}

feature_dvar_watcher()
{
    level endon( "intermission" );

    for ( ;; )
    {
        level waittill( "dvar_changed", dvar_name, new_value, old_value, being_registered, was_latched );

        data = get_feature_dvar_data( dvar_name );
        if ( !IsDefined( data ) )
        {
            continue;
        }

        callback = data.callback;
        if ( IsDefined( callback ) )
        {
            [[ callback ]]();
        }
    }
}