get_level_init()
{
    switch ( level.script )
    {
        // stock
        case "nazi_zombie_prototype":
            return ::prototype_init;

        case "nazi_zombie_asylum":
            return ::asylum_init;

        case "nazi_zombie_sumpf":
            return ::sumpf_init;

        case "nazi_zombie_factory":
            return ::factory_init;

        // customs
        case "nazi_zombie_lockdown":
            return ::lockdown_init;

        default:
            return undefined;
    }
}

prototype_init()
{
    round_think_func = getFunction( "maps/_zombiemode_prototype", "round_think" );
    replaceFunc( round_think_func, ::prototype_round_think );
}

asylum_init()
{
    round_think_func = getFunction( "maps/_zombiemode_asylum", "round_think" );
    replaceFunc( round_think_func, ::asylum_round_think );
}

sumpf_init()
{
    round_think_func = getFunction( "maps/_zombiemode", "round_think" );
    replaceFunc( round_think_func, ::sumpf_round_think );
}

factory_init()
{
    round_think_func = getFunction( "maps/_zombiemode", "round_think" );
    replaceFunc( round_think_func, ::factory_round_think );
}

prototype_round_think()
{
    ai_calculate_health = getFunction( "maps/_zombiemode_prototype", "ai_calculate_health" );
    chalk_one_up = getFunction( "maps/_zombiemode_prototype", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode_prototype", "award_grenades_for_survivors" );
    round_spawning = getFunction( "maps/_zombiemode_prototype", "round_spawning" );
    round_wait = getFunction( "maps/_zombiemode_prototype", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode_prototype", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode_prototype", "chalk_round_hint" );

    maps\_music::setmusicstate( "WAVE_1" );

    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"];

        [[ ai_calculate_health ]]();
        maps\_zombiemode_utility::add_later_round_spawners();
        [[ chalk_one_up ]]();
        maps\_zombiemode_powerups::powerup_round_start();

        players = get_players();
        array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

        level thread [[ award_grenades_for_survivors ]]();
        level thread [[ round_spawning ]]();
        
        level notify( "start_of_round" );
        
        [[ round_wait ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ spectators_respawn ]]();
        level thread [[ chalk_round_hint ]]();

        wait( level.zombie_vars["zombie_between_round_time"] ); 

        // here's the difficulty increase over time area
        timer = level.zombie_vars["zombie_spawn_delay"];
        if ( timer < 0.08 )
        {
            timer = 0.08; 
        }   

        level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;

        // Increase the zombie move speed
        level.zombie_move_speed = level.round_number * 8;
        level.round_number++; 

        level notify( "between_round_over" );
    }
}

asylum_round_think()
{
    ai_calculate_health = getFunction( "maps/_zombiemode_asylum", "ai_calculate_health" );
    chalk_one_up = getFunction( "maps/_zombiemode_asylum", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode_asylum", "award_grenades_for_survivors" );
    round_spawning = getFunction( "maps/_zombiemode_asylum", "round_spawning" );
    round_wait = getFunction( "maps/_zombiemode_asylum", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode_asylum", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode_asylum", "chalk_round_hint" );

    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 

        [[ ai_calculate_health ]](); 
        maps\_zombiemode_utility::add_later_round_spawners();
        [[ chalk_one_up ]]();
        maps\_zombiemode_powerups::powerup_round_start();

        players = get_players();
        array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

        level thread [[ award_grenades_for_survivors ]]();
        level thread [[ round_spawning ]]();
        
        level notify( "start_of_round" );
        
        [[ round_wait ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ spectators_respawn ]]();
        level thread [[ chalk_round_hint ]]();

        wait( level.zombie_vars["zombie_between_round_time"] ); 

        // here's the difficulty increase over time area
        if ( !flag( "dog_round" ) )
        {
            timer = level.zombie_vars["zombie_spawn_delay"];
        }
        else
        {
            timer = level.zombie_vars["zombie_spawn_dog_delay"];
        }

        if ( timer < 0.08 )
        {
            timer = 0.08; 
        }   

        // keep scaling dog and human delays, but dog delay has a second at least so they dont clump as much
        level.zombie_vars["zombie_spawn_dog_delay"] = timer * 0.95;
        level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;

        // Increase the zombie move speed
        level.zombie_move_speed = level.round_number * 8;
        level.round_number++; 

        level notify( "between_round_over" );
    }
}

sumpf_round_think()
{
    chalk_one_up = getFunction( "maps/_zombiemode", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode", "award_grenades_for_survivors" );
    round_wait = getFunction( "maps/_zombiemode", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode", "chalk_round_hint" );

    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 
        
        maps\_zombiemode_utility::add_later_round_spawners();
        [[ chalk_one_up ]]();
        maps\_zombiemode_powerups::powerup_round_start();

        players = get_players();
        array_thread( players, maps\_zombiemode_blockers::rebuild_barrier_reward_reset );

        level thread [[ award_grenades_for_survivors ]]();
        level.round_start_time = getTime();
        level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );

        [[ round_wait ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ spectators_respawn ]]();
        level thread [[ chalk_round_hint ]]();

        wait( level.zombie_vars["zombie_between_round_time"] ); 

        // here's the difficulty increase over time area
        timer = level.zombie_vars["zombie_spawn_delay"];
        if ( timer < 0.08 )
        {
            timer = 0.08; 
        }   

        level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
        level.zombie_move_speed = level.round_number * 8;
        level.round_number++;

        level notify( "between_round_over" );
    }
}

factory_round_think()
{
    chalk_one_up = getFunction( "maps/_zombiemode", "chalk_one_up" );
    award_grenades_for_survivors = getFunction( "maps/_zombiemode", "award_grenades_for_survivors" );
    round_wait = getFunction( "maps/_zombiemode", "round_wait" );
    spectators_respawn = getFunction( "maps/_zombiemode", "spectators_respawn" );
    chalk_round_hint = getFunction( "maps/_zombiemode", "chalk_round_hint" );
    rebuild_barrier_reward_reset = getFunction( "maps/_zombiemode_blockers_new", "rebuild_barrier_reward_reset" );

    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 

        maps\_zombiemode_utility::add_later_round_spawners();
        [[ chalk_one_up ]]();
        maps\_zombiemode_powerups::powerup_round_start();

        players = get_players();
        array_thread( players, rebuild_barrier_reward_reset );
        level thread [[ award_grenades_for_survivors ]]();

        bbPrint( "zombie_rounds: round %d player_count %d", level.round_number, players.size );

        level.round_start_time = getTime();
        level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );

        [[ round_wait ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ spectators_respawn ]]();
        level thread [[ chalk_round_hint ]]();

        wait( level.zombie_vars["zombie_between_round_time"] ); 

        // here's the difficulty increase over time area
        timer = level.zombie_vars["zombie_spawn_delay"];
        if ( timer < 0.08 )
        {
            timer = 0.08; 
        }   

        level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
        level.zombie_move_speed = level.round_number * 8;
        level.round_number++;

        level notify( "between_round_over" );
    }
}

lockdown_init()
{
    allow_cheats = getFunction( "maps/nazi_zombie_lockdown", "allow_cheats" );
    if ( IsDefined( allow_cheats ) )
    {
        replaceFunc( allow_cheats, ::noop );
    }
}