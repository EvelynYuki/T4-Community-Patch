create_fixed_waffe_hud()
{
    level endon( "intermission" );

    // prevent any duplicates
    if ( IsDefined( level.fixed_waffe_hud ) )
    {
        return;
    }

    level.fixed_waffe_hud =             maps\_zombiemode_utility::create_simple_hud();
    level.fixed_waffe_hud.y =           15;
    level.fixed_waffe_hud.alignX =      "center";
    level.fixed_waffe_hud.alignY =      "top";
    level.fixed_waffe_hud.horzAlign =   "center";
    level.fixed_waffe_hud.vertAlign =   "top";
    level.fixed_waffe_hud.label =       "Fixed Waffe";
    level.fixed_waffe_hud.color =       ( 1, 1, 1 );
    level.fixed_waffe_hud.alpha =       0.35;
    level.fixed_waffe_hud.fontScale =   8;
    level.fixed_waffe_hud.font =        "default";
    level.fixed_waffe_hud.foreground =  true;
}

fixed_waffe_changed()
{
    level endon( "intermission" );

    if ( flag( "fixed_waffe_set" ) )
    {
        return;
    }

    value = GetDvar( "fixed_waffe" );

    if ( !validate_fixed_waffe() )
    {
        value = "0";
    }

    SetDvar( "g_fix_tesla_bug", value );

    // prevent duplicate hud elements from appearing
    destroy_fixed_waffe_hud();

    // if we're disabling it then don't create the hud again
    if ( value == "0" )
    {
        return;
    }

    create_fixed_waffe_hud();
}

destroy_fixed_waffe_hud()
{
    level endon( "intermission" );
    
    if ( IsDefined( level.fixed_waffe_hud ) )
    {
        level.fixed_waffe_hud maps\_zombiemode_utility::destroy_hud();
        level.fixed_waffe_hud = undefined;
    }
}

fixed_waffe_watcher()
{
    self endon( "disconnect" );

    // lock fixed waffe value at the end of round 1
    while ( true )
    {
        level waittill( "end_of_round" );
        lock_fixed_waffe();
        break;
    }
}

lock_fixed_waffe()
{
    flag_set( "fixed_waffe_set" );
    destroy_fixed_waffe_hud();
    self IPrintLn( "^6Fixed Waffe: ^1Locked" );
}

fixed_waffe_matches_internal()
{
    return GetDvar( "g_fix_tesla_bug" ) == GetDvar( "fixed_waffe" );
}

validate_fixed_waffe()
{
    value = GetDvar( "fixed_waffe" );
    return value == "0" || value == "1";
}

is_fixed_waffe_enabled()
{
    return GetDvar( "g_fix_tesla_bug" ) == "1" || GetDvar( "fixed_waffe" ) == "1";
}