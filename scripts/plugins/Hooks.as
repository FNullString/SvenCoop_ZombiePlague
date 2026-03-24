namespace g_localHooks
{
    //Hook PlayerPostThink
    array<FuncPlayerPostThink@> FuncsPlayerPostThink;
    funcdef HookReturnCode FuncPlayerPostThink( CBasePlayer@ );
    void AddHook_PlayerPostThink( FuncPlayerPostThink@ _pFuncPlayerPostThink )
    {
        FuncsPlayerPostThink.insertLast( _pFuncPlayerPostThink );
    }
    HookReturnCode Hook_PlayerPostThink( CBasePlayer@ pPlayer )
    {
        uint Len = FuncsPlayerPostThink.length();
        for ( uint i = 0; i < Len; i++ )
        {
            FuncsPlayerPostThink[i]( pPlayer );
        }
        return HOOK_CONTINUE;
    }

    //Hook PlayerPreThink
    array<FuncPlayerPreThink@> FuncsPlayerPreThink;
    funcdef HookReturnCode FuncPlayerPreThink( CBasePlayer@ );
    void AddHook_PlayerPreThink( FuncPlayerPreThink@ _pFuncPlayerPreThink )
    {
        FuncsPlayerPreThink.insertLast( _pFuncPlayerPreThink );
    }
    HookReturnCode Hook_PlayerPreThink( CBasePlayer@ pPlayer , uint& out)
    {
        uint Len = FuncsPlayerPreThink.length();
        for ( uint i = 0; i < Len; i++ )
        {
            FuncsPlayerPreThink[i]( pPlayer );
        }
        return HOOK_CONTINUE;
    }

    //Hook PlayerKilled
    array<FuncPlayerKilled@> FuncsPlayerKilled;
    funcdef HookReturnCode FuncPlayerKilled( CBasePlayer@, CBaseEntity@, int );
    void AddHook_PlayerKilled( FuncPlayerKilled@ _pFuncPlayerKilled )
    {
        FuncsPlayerKilled.insertLast( _pFuncPlayerKilled );
    }
    HookReturnCode Hook_PlayerKilled( CBasePlayer@ pPlayer, CBaseEntity@ pAttacker, int Flag )
    {
        uint Len = FuncsPlayerKilled.length();
        for ( uint i = 0; i < Len; i++ )
        {
            FuncsPlayerKilled[i]( pPlayer, pAttacker, Flag );
        }
        return HOOK_CONTINUE;
    }

    void Remove()
    {
        FuncsPlayerPostThink.removeRange( 0, FuncsPlayerPostThink.length() );
        FuncsPlayerKilled.removeRange( 0, FuncsPlayerKilled.length() );
    }
    void WhenPluginInit()
    {
        g_Hooks.RegisterHook( Hooks::Player::PlayerPostThink, @g_localHooks::Hook_PlayerPostThink );
        g_Hooks.RegisterHook( Hooks::Player::PlayerKilled, @g_localHooks::Hook_PlayerKilled );
        g_Hooks.RegisterHook( Hooks::Player::PlayerPreThink, @g_localHooks::Hook_PlayerPreThink );
    }
    void WhenMapInit()
    {
        Remove();
    }
}