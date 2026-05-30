#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;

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
    // startup checks:
    // - don't run on campaign missions, its meant for zombies only
    // - don't run on strat tester, since it kills the mod's notifies
    if ( is_campaign() || is_strat_tester() )
    {
        return;
    }

    // replace certain functions per map
    level_init = get_level_init();
    if ( IsDefined( level_init ) )
    {
        [[ level_init ]]();
    }

    // setup custom dvars
    thread init_dvars();

    // wait til players have spawned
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

    // watch for banned fps changes
    // keep the IsBot check though
    if ( !self IsBot() )
    {
        self thread watch_player_maxfps();
    }

    // total timer and round timer
    level thread init_hud();

    wait 1.5;
    self thread print_watermark_messages();
    
    // toggle flashing of checksums on certain rounds
    // only do this on stock maps
    if ( is_stock_map() )
    {
        level thread checksums_watcher();
    }

    // fixed waffe is only on der riese at the moment
    // maybe expand to other maps?
    if ( is_map( "factory" ) )
    {
        flag_init( "fixed_waffe_set" );
        self thread fixed_waffe_watcher();
    }
}