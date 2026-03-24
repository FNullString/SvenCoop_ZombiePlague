#include "Hooks"
#include "Prevent"

void PluginInit()
{
    g_Module.ScriptInfo.SetAuthor("nn");
	g_Module.ScriptInfo.SetContactInfo("TEAM AST");

    g_localHooks::WhenPluginInit();

    Prevent::Init_PreventBunnyJump();
}

void MapInit()
{
    //
}

void MapActivate()
{
    //
}

