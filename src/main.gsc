#include maps\_utility; 
#include common_scripts\utility;

/*

    ########################################################################################################################
    ########################################################################################################################

                                                            ! NOTICE !

        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!
        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!
        DO NOT MODIFY THIS SCRIPT, PLUTONIUM HAS A WAY TO TELL IF IT IS, YOUR GAME WILL NOT BE LEGIT IF MODIFIED!

                                                            ! NOTICE !
    
    ########################################################################################################################
    ########################################################################################################################

*/

init()
{
    if ( is_strat_tester() || IsDedicated() )
    {
        return;
    }

    // replace certain functions per map
    level_init = get_level_init();
    if ( IsDefined( level_init ) )
    {
        [[ level_init ]]();
    }

    thread init_dvars();
    level thread on_connect();
}

on_connect()
{
    level endon( "intermission" );

    for ( ;; )
    {
        level waittill( "connected", player );
        player thread on_player_spawned();
    }
}

on_player_spawned()
{
    level endon( "intermission" );
    self endon( "disconnect" );

    if ( !self IsBot() )
    {
        self thread client_dvar_watcher();
        self thread client_dvar_response_watcher();
    }

    level thread init_hud();
    wait 1.5;
    self thread print_watermark_messages();
    
    // toggle flashing of checksums on certain rounds
    // custom maps flash a ton so don't do this that often
    if ( is_stock_map() )
    {
        level thread checksums_watcher();
    }
}