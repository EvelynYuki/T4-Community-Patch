get_level_init()
{
    switch ( level.script )
    {
        case "nazi_zombie_prototype":
            return ::prototype_init;

        case "nazi_zombie_asylum":
            return ::asylum_init;

        case "nazi_zombie_sumpf":
            return ::sumpf_init;

        case "nazi_zombie_factory":
            return ::factory_init;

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

    dog_rounds_func = getFunction( "maps/_zombiemode_dogs", "dog_round_tracker" );
    replaceFunc( dog_rounds_func, ::sumpf_dog_round_tracker );
}

factory_init()
{
    round_think_func = getFunction( "maps/_zombiemode", "round_think" );
    replaceFunc( round_think_func, ::factory_round_think );
}

prototype_round_think()
{
    [[ getFunction( "maps/_music", "WAVE_1" ) ]]();

    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"];

        [[ getFunction( "maps/_zombiemode_prototype", "ai_calculate_health" ) ]]();
        [[ getFunction( "maps/_zombiemode_utility", "add_later_round_spawners" ) ]]();
        [[ getFunction( "maps/_zombiemode_prototype", "chalk_one_up" ) ]]();
        [[ getFunction( "maps/_zombiemode_powerups", "powerup_round_start" ) ]]();

        players = get_players();
        array_thread( players, getFunction( "maps/_zombiemode_blockers", "rebuild_barrier_reward_reset" ) );

        level thread [[ getFunction( "maps/_zombiemode_prototype", "award_grenades_for_survivors" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode_prototype", "round_spawning" ) ]]();
        
        level notify( "start_of_round" );
        [[ getFunction( "maps/_zombiemode_prototype", "round_wait" ) ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ getFunction( "maps/_zombiemode_prototype", "spectators_respawn" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode_prototype", "chalk_round_hint" ) ]]();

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
    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 

        [[ getFunction( "maps/_zombiemode_asylum", "ai_calculate_health" ) ]](); 
        [[ getFunction( "maps/_zombiemode_utility", "add_later_round_spawners" ) ]]();
        [[ getFunction( "maps/_zombiemode_asylum", "chalk_one_up" ) ]]();
        [[ getFunction( "maps/_zombiemode_powerups", "powerup_round_start" ) ]]();

        players = get_players();
        array_thread( players, getFunction( "maps/_zombiemode_blockers", "rebuild_barrier_reward_reset" ) );

        level thread [[ getFunction( "maps/_zombiemode_asylum", "award_grenades_for_survivors" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode_asylum", "round_spawning" ) ]]();
        
        level notify( "start_of_round" );
        [[ getFunction( "maps/_zombiemode_asylum", "round_wait" ) ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ getFunction( "maps/_zombiemode_asylum", "spectators_respawn" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode_asylum", "chalk_round_hint" ) ]]();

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
    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 
        
        [[ getFunction( "maps/_zombiemode_utility", "add_later_round_spawners" ) ]]();
        [[ getFunction( "maps/_zombiemode", "chalk_one_up" ) ]]();
        [[ getFunction( "maps/_zombiemode_powerups", "powerup_round_start" ) ]]();

        players = get_players();
        array_thread( players, getFunction( "maps/_zombiemode_blockers", "rebuild_barrier_reward_reset" ) );

        level thread [[ getFunction( "maps/_zombiemode", "award_grenades_for_survivors" ) ]]();
        level.round_start_time = getTime();
        level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );
        [[ getFunction( "maps/_zombiemode", "round_wait" ) ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ getFunction( "maps/_zombiemode", "spectators_respawn" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode", "chalk_round_hint" ) ]]();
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

// sumpf's next_dog_round variable is local only, so we have to turn it into a level variable
sumpf_dog_round_tracker()
{
	level.dog_round_count = 1;
	level._next_dog_round = RandomIntRange( 5, 8 );	
	sav_func = level.round_spawn_func;

	while ( 1 )
	{
		level waittill ( "between_round_over" );

		if ( level.round_number == level._next_dog_round )
		{
			sav_func = level.round_spawn_func;
            [[ getFunction( "maps/_zombiemode_dogs", "dog_round_start" ) ]]();
			level.round_spawn_func = getFunction( "maps/_zombiemode_dogs", "dog_round_spawning" );
			level._next_dog_round = level.round_number + RandomIntRange( 4, 6 );
		}
		else if ( flag( "dog_round" ) )
		{
            [[ getFunction( "maps/_zombiemode_dogs", "dog_round_stop" ) ]]();
			level.round_spawn_func = sav_func;
			level.dog_round_count += 1;
		}			
	}	
}

factory_round_think()
{
    for ( ;; )
    {
        maxreward = 50 * level.round_number;
        if ( maxreward > 500 )
        {
            maxreward = 500;
        }
        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.round_timer = level.zombie_vars["zombie_round_time"]; 

        [[ getFunction( "maps/_zombiemode_utility", "add_later_round_spawners" ) ]]();
        [[ getFunction( "maps/_zombiemode", "chalk_one_up" ) ]]();
        [[ getFunction( "maps/_zombiemode_powerups", "powerup_round_start" ) ]]();

        players = get_players();
        array_thread( players, getFunction( "maps/_zombiemode_blockers_new", "rebuild_barrier_reward_reset" ) );

        level thread [[ getFunction( "maps/_zombiemode", "award_grenades_for_survivors" ) ]]();
        bbPrint( "zombie_rounds: round %d player_count %d", level.round_number, players.size );

        level.round_start_time = getTime();
        level thread [[ level.round_spawn_func ]]();

        level notify( "start_of_round" );
        [[ getFunction( "maps/_zombiemode", "round_wait" ) ]](); 
        level.first_round = false;
        level notify( "end_of_round" );

        level thread [[ getFunction( "maps/_zombiemode", "spectators_respawn" ) ]]();
        level thread [[ getFunction( "maps/_zombiemode", "chalk_round_hint" ) ]]();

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