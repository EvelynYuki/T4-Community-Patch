is_campaign()
{
    return !IsDefined( level.zombiemode ) && !level.zombiemode;
}

is_strat_tester()
{
    fs_game = GetDvar( "fs_game" );
    return IsSubStr( fs_game, "Strat Tester" );
}

is_stock_map()
{
    return is_map( "prototype" ) || is_map( "asylum" ) || is_map( "sumpf" ) || is_map( "factory" );
}

is_map( map_name )
{
    return level.script == "nazi_zombie_" + map_name;
}

// round 5sr, 10sr, 30sr, 50sr, 70sr
is_early_round()
{
    return level.round_number == 4 || level.round_number == 9 || level.round_number == 29 || level.round_number == 49 || level.round_number == 69;
}

get_plutonium_version()
{
    short_ver = GetDvar( "shortversion" );
    parsed = GetSubStr( short_ver, 1 );
    return Int( parsed );
}

parse_dvar_vec( value )
{
    tokens = StrTok( value, " " );

    if ( !IsDefined( tokens ) || tokens.size < 2 )
    {
        return array( 0, 0 );
    }

    x = Int( tokens[0] );
    y = Int( tokens[1] );

    return array( x, y );
}

// float( value ) does not exist
parse_dvar_float( str )
{
    parts = StrTok( str, "." );
    whole = Int( parts[0] );

    if ( parts.size > 1 )
    {
        frac_str = parts[1];
        frac = Int( frac_str );

        divisor = 1;
        for ( i = 0; i < frac_str.size; i++ )
        {
            divisor *= 10;
        }

        return whole + ( frac / divisor );
    }

    return whole;
}

validate_color( value )
{
    if ( value > 1.0 )
    {
        value = 1.0;
    }

    if ( value < 0 )
    {
        value = 1.0;
    }

    return value;
}

simulate_round_health( rounds )
{
    health = level.zombie_health;

    for ( i = 0; i < rounds; i++ ) {
        health += Int( health * level.zombie_vars["zombie_health_increase_percent"] );
    }

    return health;
}

is_round_over()
{
    if ( GetAiSpeciesArray( "axis", "all" ).size > 0 )
    {
        return false;
    }

    if ( level.zombie_total > 0 )
    {
        return false;
    }

    return true;
}

array( a, b, c, d, e, f, g, h, i, j, k, l, m, n )
{
    array = [];
    if ( IsDefined( a ) ) array[ 0] = a; else return array;
    if ( IsDefined( b ) ) array[ 1] = b; else return array;
    if ( IsDefined( c ) ) array[ 2] = c; else return array;
    if ( IsDefined( d ) ) array[ 3] = d; else return array;
    if ( IsDefined( e ) ) array[ 4] = e; else return array;
    if ( IsDefined( f ) ) array[ 5] = f; else return array;
    if ( IsDefined( g ) ) array[ 6] = g; else return array;
    if ( IsDefined( h ) ) array[ 7] = h; else return array;
    if ( IsDefined( i ) ) array[ 8] = i; else return array;
    if ( IsDefined( j ) ) array[ 9] = j; else return array;
    if ( IsDefined( k ) ) array[10] = k; else return array;
    if ( IsDefined( l ) ) array[11] = l; else return array;
    if ( IsDefined( m ) ) array[12] = m; else return array;
    if ( IsDefined( n ) ) array[13] = n;
    return array;
}

noop()
{
}

formatted_powerup_cycle()
{
    cycle = level.zombie_powerup_array;
    print = "";

    for ( i = 0; i < cycle.size; i++ )
    {
        print += cycle[i];

        if ( i != cycle.size - 1 )
        {
            print += ", ";
        }
    }

    return print;
}

is_oldstable()
{
    version = GetDvar( "version" );
    return IsSubStr( version, "-oldstable" );
}