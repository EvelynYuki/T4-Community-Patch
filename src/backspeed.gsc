set_backspeed()
{
    level endon( "intermission" );

    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        players[i] thread toggle_backspeed();
        wait 0.05;
    }
}

toggle_backspeed()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    if ( GetDvar( "fixed_backspeed" ) == "1" )
    {
        self SetClientDvar( "player_backSpeedScale", 1 );
        self SetClientDvar( "player_strafeSpeedScale", 1 );
        self IPrintLn( "^6Fixed Backspeed: ^2Enabled" );
    }
    else
    {
        self SetClientDvar( "player_backSpeedScale", 0.7 );
        self SetClientDvar( "player_strafeSpeedScale", 0.8 );
        self IPrintLn( "^6Fixed Backspeed: ^1Disabled" );
    }
}