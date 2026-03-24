namespace Prevent
{
    bool fPlayerFirstPressJump;
    bool fOnGround;

    const float BUNNYJUMP_MAX_SPEED_FACTOR = 1.2f;

    CCVar@ g_PreventSpeed = null;

    void Init_PreventBunnyJump()
    {
        g_localHooks::AddHook_PlayerPreThink(@Prevent::Hook_PreventBunnyJump_Pre);
        g_localHooks::AddHook_PlayerPostThink(@Prevent::Hook_PreventBunnyJump_Post);

        @g_PreventSpeed = CCVar( "bhop_prevent_speed", 320.0f, "Max speed player can jump.");
    }

    HookReturnCode Hook_PreventBunnyJump_Pre(CBasePlayer@ pPlayer)
    {
        float flSpeed, flFraction;
        float flMaxScaledSpeed;

        ShowPlayerSpeed(pPlayer);

        fPlayerFirstPressJump = false;
        fOnGround = ((pPlayer.pev.flags & FL_ONGROUND) != 0);

        if (!pPlayer.IsAlive())
            return HOOK_CONTINUE;
        
        if ((pPlayer.pev.button & IN_JUMP) == 0)
            return HOOK_CONTINUE;
        
        if (pPlayer.pev.teleport_time > 0.0f || pPlayer.pev.waterlevel >= 2)
            return HOOK_CONTINUE;
        
        if ((pPlayer.pev.oldbuttons & IN_JUMP) != 0)
            return HOOK_CONTINUE;

        fPlayerFirstPressJump = true;

        return HOOK_CONTINUE;
    }

    HookReturnCode Hook_PreventBunnyJump_Post(CBasePlayer@ pPlayer)
    {
        float flSpeed, flFraction;
        float flMaxScaledSpeed;

        if (!fPlayerFirstPressJump)
            return HOOK_CONTINUE;
        
        if (!fOnGround)
            return HOOK_CONTINUE;
        
        if ((pPlayer.m_afButtonPressed & IN_DUCK) == 0 && (pPlayer.pev.bInDuck != 0 || (pPlayer.m_afPhysicsFlags & PFLAG_DUCKING) != 0))
            return HOOK_CONTINUE;

        if (g_PreventSpeed !is null)
            flMaxScaledSpeed = g_PreventSpeed.GetFloat() * BUNNYJUMP_MAX_SPEED_FACTOR;
        else
            flMaxScaledSpeed = 320.0 * BUNNYJUMP_MAX_SPEED_FACTOR;
        
        if (flMaxScaledSpeed <= 0.0f)
        {
            return HOOK_CONTINUE;
        }
        
        flSpeed = pPlayer.pev.velocity.Make2D().Length();

        if (flSpeed <= flMaxScaledSpeed)
        {
            return HOOK_CONTINUE;
        }

        flFraction = (flMaxScaledSpeed / flSpeed) * 0.8f;

        Vector vecOld = pPlayer.pev.velocity;

        pPlayer.pev.velocity.x = pPlayer.pev.velocity.x * flFraction;
        pPlayer.pev.velocity.y = pPlayer.pev.velocity.y * flFraction;
        //pPlayer.pev.velocity.z = pPlayer.pev.velocity.z * flFraction;
        
        string szOutput(pPlayer.pev.netname);
        g_EngineFuncs.ServerPrint("[Prevent]: Player #" + formatInt(g_EngineFuncs.IndexOfEdict(pPlayer.edict())) + "(*" + szOutput + ") tried to bunnyjump, but was being prevented.\n");

        return HOOK_CONTINUE;
    }

    void ShowPlayerSpeed( CBasePlayer@ pPlayer )
	{
		HUDNumDisplayParams NumDisplayParams;
		NumDisplayParams.channel = 0;
		NumDisplayParams.flags = HUD_ELEM_SCR_CENTER_X | HUD_ELEM_SCR_CENTER_Y | HUD_ELEM_DYNAMIC_ALPHA | HUD_ELEM_EFFECT_ONCE;
		NumDisplayParams.x = 0;
		NumDisplayParams.y = 0.3;
		NumDisplayParams.spritename = "";
		NumDisplayParams.defdigits = 0;
		NumDisplayParams.maxdigits = 5;
		NumDisplayParams.left = 0; // Offset
		NumDisplayParams.top = 0; // Offset
		NumDisplayParams.width = 0; // 0: auto; use total width of the sprite
		NumDisplayParams.height = 0; // 0: auto; use total height of the sprite
		NumDisplayParams.color1 = RGBA_GREEN;
		NumDisplayParams.color2 = RGBA_SVENCOOP; // Default Sven HUD colors
		NumDisplayParams.fxTime = 0.5f;
		NumDisplayParams.effect = HUD_EFFECT_NONE;
	    NumDisplayParams.value = int( pPlayer.pev.velocity.Make2D().Length() );
		g_PlayerFuncs.HudNumDisplay( pPlayer, NumDisplayParams );
	}
}