//King's Sandbox: by rockzehh.

#pragma semicolon 1

#include <ksb>
#include <geoip>
#undef REQUIRE_PLUGIN
#include <updater>

#pragma newdecls required

bool g_bLate;
bool g_bIsFlying[MAXPLAYERS + 1];
bool g_bNoKill[MAXPLAYERS + 1];
bool g_bPlayer[MAXPLAYERS + 1];

char g_sAuthID[MAXPLAYERS + 1][64];
char g_sBlacklistDB[PLATFORM_MAX_PATH];
char g_sDownloadPath[PLATFORM_MAX_PATH];
char g_sSpawnDB[PLATFORM_MAX_PATH];

ConVar g_cvCelLimit;
ConVar g_cvDownloadPath;
ConVar g_cvPropLimit;

Handle g_hOnPropSpawn;

int g_iBeam;
int g_iCelCount[MAXPLAYERS + 1];
int g_iCelLimit;
int g_iHalo;
int g_iPhys;
int g_iPropCount[MAXPLAYERS + 1];
int g_iPropLimit;

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	CreateNative("KSB_AddToBlacklist", Native_AddToBlacklist);
	CreateNative("KSB_AddToCelCount", Native_AddToCelCount);
	CreateNative("KSB_AddToPropCount", Native_AddToPropCount);
	CreateNative("KSB_ChangeBeam", Native_ChangeBeam);
	CreateNative("KSB_CheckBlacklistDB", Native_CheckBlacklistDB);
	CreateNative("KSB_CheckCelCount", Native_CheckCelCount);
	CreateNative("KSB_CheckPropCount", Native_CheckPropCount);
	CreateNative("KSB_CheckSpawnDB", Native_CheckSpawnDB);
	CreateNative("KSB_DownloadClientFiles", Native_DownloadClientFiles);
	CreateNative("KSB_GetAuthID", Native_GetAuthID);
	CreateNative("KSB_GetBeamMaterial", Native_GetBeamMaterial);
	CreateNative("KSB_GetCelCount", Native_GetCelCount);
	CreateNative("KSB_GetCelLimit", Native_GetCelLimit);
	CreateNative("KSB_GetClientAimTarget", Native_GetClientAimTarget);
	CreateNative("KSB_GetCombinedCount", Native_GetCombinedCount);
	CreateNative("KSB_GetCrosshairHitOrigin", Native_GetCrosshairHitOrigin);
	CreateNative("KSB_GetHaloMaterial", Native_GetHaloMaterial);
	CreateNative("KSB_GetNoKill", Native_GetNoKill);
	CreateNative("KSB_GetPhysicsMaterial", Native_GetPhysicsMaterial);
	CreateNative("KSB_GetPropCount", Native_GetPropCount);
	CreateNative("KSB_GetPropLimit", Native_GetPropLimit);
	CreateNative("KSB_IsPlayer", Native_IsPlayer);
	CreateNative("KSB_RemovalBeam", Native_RemovalBeam);
	CreateNative("KSB_RemoveFromBlacklist", Native_RemoveFromBlacklist);
	CreateNative("KSB_SetAuthID", Native_SetAuthID);
	CreateNative("KSB_SetCelCount", Native_SetCelCount);
	CreateNative("KSB_SetCelLimit", Native_SetCelLimit);
	CreateNative("KSB_SetNoKill", Native_SetNoKill);
	CreateNative("KSB_SetPlayer", Native_SetPlayer);
	CreateNative("KSB_SetPropCount", Native_SetPropCount);
	CreateNative("KSB_SetPropLimit", Native_SetPropLimit);
	CreateNative("KSB_SpawnProp", Native_SpawnProp);
	CreateNative("KSB_SubFromCelCount", Native_SubFromCelCount);
	CreateNative("KSB_SubFromPropCount", Native_SubFromPropCount);
	
	g_bLate = bLate;
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox (KSB)",
	author = KSB_AUTHOR,
	description = "A fully customized building experience with extra features to enhance the standard gameplay.",
	version = KSB_VERSION,
	url = KSB_URL
};

public void OnLibraryAdded(const char[] sName)
{
	if (StrEqual(sName, "updater"))
	{
		Updater_AddPlugin(UPDATE_URL);
	}
}

public void OnPluginStart()
{
	LoadTranslations("ksb.phrases");
	LoadTranslations("common.phrases");
	
	char sPath[PLATFORM_MAX_PATH];
	
	BuildPath(Path_SM, sPath, sizeof(sPath), "data/ksb");
	if (!DirExists(sPath))
	{
		CreateDirectory(sPath, 511);
	}
	BuildPath(Path_SM, sPath, sizeof(sPath), "data/ksb/users");
	if (!DirExists(sPath))
	{
		CreateDirectory(sPath, 511);
	}
	BuildPath(Path_SM, g_sSpawnDB, sizeof(g_sSpawnDB), "data/ksb/spawns.txt");
	if (!FileExists(g_sSpawnDB))
	{
		ThrowError("King's Sandbox: %t", "FileNotFound", g_sSpawnDB);
	}
	BuildPath(Path_SM, g_sBlacklistDB, sizeof(g_sBlacklistDB), "data/ksb/blacklist.txt");
	if (!FileExists(g_sBlacklistDB))
	{
		KSB_AddToBlacklist("traintrack01");
	}
	
	AddCommandListener(Handle_Spawn, "say");
	AddCommandListener(Handle_Spawn, "say_team");
	
	g_hOnPropSpawn = CreateGlobalForward("KSB_OnPropSpawn", ET_Hook, Param_Cell, Param_Cell, Param_Cell);
	
	HookEvent("player_connect", Event_Connect, EventHookMode_Pre);
	HookEvent("player_death", Event_Death, EventHookMode_Post);
	HookEvent("player_disconnect", Event_Disconnect, EventHookMode_Pre);
	HookEvent("player_spawn", Event_Spawn, EventHookMode_Post);
	
	RegConsoleCmd("dev_getpos", Dev_GetPos, "");
	
	RegAdminCmd("v_blacklist", Command_Blacklist, ADMFLAG_SLAY, "King's Sandbox: Adds/removes a prop from the spawn blacklist.");
	RegAdminCmd("v_setowner", Command_SetOwner, ADMFLAG_SLAY, "King's Sandbox: Sets the owner of the prop you are looking at.");
	
	RegConsoleCmd("v_axis", Command_Axis, "King's Sandbox: Creates a marker to the player showing every axis.");
	RegConsoleCmd("v_fly", Command_Fly, "King's Sandbox: Enables/disables noclip on the player.");
	RegConsoleCmd("v_mark", Command_Axis, "King's Sandbox: Creates a marker to the player showing every axis.");
	RegConsoleCmd("v_marker", Command_Axis, "King's Sandbox: Creates a marker to the player showing every axis.");
	RegConsoleCmd("v_nokill", Command_NoKill, "King's Sandbox: Enables/disables godmode on the player.");
	RegConsoleCmd("v_owner", Command_Owner, "King's Sandbox: Gets the owner of the entity you are looking at.");
	RegConsoleCmd("v_p", Command_Spawn, "King's Sandbox: Spawns a prop by name.");
	RegConsoleCmd("v_s", Command_Spawn, "King's Sandbox: Spawns a prop by name.");
	RegConsoleCmd("v_spawn", Command_Spawn, "King's Sandbox: Spawns a prop by name.");
	
	CreateConVar("kingssandbox", "1", "Notifies the server that the plugin is running.");
	g_cvCelLimit = CreateConVar("ksb_max_player_cels", "20", "Maxiumum number of cel entities a client is allowed.");
	g_cvDownloadPath = CreateConVar("ksb_download_list_path", "data/ksb/downloads.txt", "Path for the download list for clients.");
	g_cvPropLimit = CreateConVar("ksb_max_player_props", "160", "Maxiumum number of props a player is allowed to spawn.");
	CreateConVar("ksb_version", KSB_VERSION, "The version of the plugin the server is running.");
	
	g_cvCelLimit.AddChangeHook(CM_OnConVarChanged);
	g_cvDownloadPath.AddChangeHook(CM_OnConVarChanged);
	g_cvPropLimit.AddChangeHook(CM_OnConVarChanged);
	
	KSB_SetCelLimit(g_cvCelLimit.IntValue);
	g_cvDownloadPath.GetString(g_sDownloadPath, sizeof(g_sDownloadPath));
	KSB_SetPropLimit(g_cvPropLimit.IntValue);
	
	AutoExecConfig(true, "ksb.main");
	
	if (LibraryExists("updater"))
	{
		Updater_AddPlugin(UPDATE_URL);
	}
	
	if (g_bLate)
	{
		OnMapStart();
		
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsClientInGame(i) && IsClientAuthorized(i))
			{
				KSB_SetAuthID(i);
				
				OnClientPutInServer(i);
			}
		}
	}
}

public void OnClientAuthorized(int iClient, const char[] sAuthID)
{
	char sClient[128], sCountry[45], sIP[64];
	
	GetClientIP(iClient, sIP, sizeof(sIP), true);
	GetClientName(iClient, sClient, sizeof(sClient));
	GeoipCountry(sIP, sCountry, sizeof(sCountry));
	
	KSB_SetAuthID(iClient);
	
	CPrintToChatAll("{green}[+]{default} %t", "Connecting", sClient, sCountry);
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i))
		{
			PrecacheSound("npc/metropolice/vo/on1.wav");
			
			EmitSoundToClient(i, "npc/metropolice/vo/on1.wav", i, 2, 100, 0, 1.0, 100, -1, NULL_VECTOR, NULL_VECTOR, true, 0.0);
		}
	}
}

public void OnClientPutInServer(int iClient)
{
	char sAuthID[64], sPath[PLATFORM_MAX_PATH];
	
	KSB_ChooseHudColor(iClient);
	
	KSB_GetAuthID(iClient, sAuthID, sizeof(sAuthID));
	
	BuildPath(Path_SM, sPath, sizeof(sPath), "data/ksb/users/%s", sAuthID);
	if (!DirExists(sPath))
	{
		CreateDirectory(sPath, 511);
	}
	
	KSB_SetCelCount(iClient, 0);
	KSB_SetNoKill(iClient, false);
	KSB_SetPlayer(iClient, true);
	KSB_SetPropCount(iClient, 0);
	
	g_bIsFlying[iClient] = false;
	
	CreateTimer(0.5, Timer_WelcomeServer, GetClientUserId(iClient));
}

public void OnClientDisconnect(int iClient)
{
	char sClient[128];
	
	GetClientName(iClient, sClient, sizeof(sClient));
	
	KSB_SetCelCount(iClient, 0);
	
	if (IsClientInGame(iClient))
	{
		KSB_SetNoKill(iClient, false);
	}
	
	KSB_SetPlayer(iClient, false);
	KSB_SetPropCount(iClient, 0);
	
	g_bIsFlying[iClient] = false;
	
	CPrintToChatAll("{red}[-]{default} %t", "Disconnecting", sClient);
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i))
		{
			PrecacheSound("npc/metropolice/vo/off1.wav");
			
			EmitSoundToClient(i, "npc/metropolice/vo/off1.wav", i, 2, 100, 0, 1.0, 100, -1, NULL_VECTOR, NULL_VECTOR, true, 0.0);
		}
	}
}

public void OnMapStart()
{
	g_iBeam = PrecacheModel("materials/sprites/laserbeam.vmt", true);
	g_iHalo = PrecacheModel("materials/sprites/halo01.vmt", true);
	g_iPhys = PrecacheModel("materials/sprites/physbeam.vmt", true);
	
	KSB_DownloadClientFiles();
}

public void OnMapEnd()
{
	g_iBeam = -1;
	g_iHalo = -1;
	g_iPhys = -1;
}

public void CM_OnConVarChanged(ConVar cvConVar, const char[] sOldValue, const char[] sNewValue)
{
	if (cvConVar == g_cvCelLimit)
	{
		KSB_SetCelLimit(StringToInt(sNewValue));
		PrintToServer("King's Sandbox: Cel limit updated to %i.", StringToInt(sNewValue));
	} else if (cvConVar == g_cvDownloadPath)
	{
		g_cvDownloadPath.GetString(g_sDownloadPath, sizeof(g_sDownloadPath));
		PrintToServer("King's Sandbox: Download list path updated to %s.", sNewValue);
	} else if (cvConVar == g_cvPropLimit) {
		KSB_SetPropLimit(StringToInt(sNewValue));
		PrintToServer("King's Sandbox: Prop limit updated to %i.", StringToInt(sNewValue));
	}
}

public void OnEntityDestroyed(int iEntity)
{
	KSB_IsEntity()
}

//Commands:
public Action Dev_GetPos(int iClient, int iArgs)
{
	float fAng[3], fPos[3];
	
	GetClientAbsAngles(iClient, fAng);
	GetClientAbsOrigin(iClient, fPos);
	
	PrintToChat(iClient, "ANG: %.2f %.2f %.2f\nPOS: %.2f %.2f %.2f", fAng[0], fAng[1], fAng[2], fPos[0], fPos[1], fPos[2]);
	
	return Plugin_Handled;
}

public Action Command_Axis(int iClient, int iArgs)
{
	float fClientOrigin[4][3];
	
	GetClientAbsOrigin(iClient, fClientOrigin[0]);
	GetClientAbsOrigin(iClient, fClientOrigin[1]);
	GetClientAbsOrigin(iClient, fClientOrigin[2]);
	GetClientAbsOrigin(iClient, fClientOrigin[3]);
	
	fClientOrigin[1][0] += 50;
	fClientOrigin[2][1] += 50;
	fClientOrigin[3][2] += 50;
	
	TE_SetupBeamPoints(fClientOrigin[0], fClientOrigin[1], KSB_GetBeamMaterial(), KSB_GetHaloMaterial(), 0, 15, 60.0, 3.0, 3.0, 1, 0.0, g_iRed, 10); TE_SendToClient(iClient);
	TE_SetupBeamPoints(fClientOrigin[0], fClientOrigin[2], KSB_GetBeamMaterial(), KSB_GetHaloMaterial(), 0, 15, 60.0, 3.0, 3.0, 1, 0.0, g_iGreen, 10); TE_SendToClient(iClient);
	TE_SetupBeamPoints(fClientOrigin[0], fClientOrigin[3], KSB_GetBeamMaterial(), KSB_GetHaloMaterial(), 0, 15, 60.0, 3.0, 3.0, 1, 0.0, g_iBlue, 10); TE_SendToClient(iClient);
	
	KSB_ReplyToCommand(iClient, "%t", "CreateAxis");
	
	return Plugin_Handled;
}

public Action Command_Blacklist(int iClient, int iArgs)
{
	char sOption[64], sProp[64];
	
	if(iArgs < 2)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Blacklist");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sOption, sizeof(sOption));
	GetCmdArg(2, sProp, sizeof(sProp));
	
	if(StrEqual(sOption, "#add", false))
	{
		if(KSB_CheckBlacklistDB(sProp))
		{
			KSB_ReplyToCommand(iClient, "%t", "PropInBlacklist", sProp);
			return Plugin_Handled;
		}
		
		KSB_AddToBlacklist(sProp);
		
		KSB_ReplyToCommand(iClient, "%t", "AddToBlacklist", sProp);
		
		return Plugin_Handled;
	}else if(StrEqual(sOption, "#remove", false))
	{
		if(!KSB_CheckBlacklistDB(sProp))
		{
			KSB_ReplyToCommand(iClient, "%t", "PropNotInBlacklist", sProp);
			return Plugin_Handled;
		}
		
		KSB_RemoveFromBlacklist(sProp);
		
		KSB_ReplyToCommand(iClient, "%t", "RemoveFromBlacklist", sProp);
		
		return Plugin_Handled;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Blacklist");
		return Plugin_Handled;
	}
}

public Action Command_Fly(int iClient, int iArgs)
{
	g_bIsFlying[iClient] = !g_bIsFlying[iClient];
	
	SetEntityMoveType(iClient, g_bIsFlying[iClient] ? MOVETYPE_NOCLIP : MOVETYPE_WALK);
	
	KSB_ReplyToCommand(iClient, "%t", "Flying", g_bIsFlying[iClient] ? "enabled" : "disabled");
	
	return Plugin_Handled;
}

public Action Command_NoKill(int iClient, int iArgs)
{
	KSB_SetNoKill(iClient, !KSB_GetNoKill(iClient));
	
	KSB_ReplyToCommand(iClient, "%t", "NoKill", KSB_GetNoKill(iClient) ? "on" : "off");
	
	return Plugin_Handled;
}

public Action Command_Owner(int iClient, int iArgs)
{
	if (KSB_GetClientAimTarget(iClient) == -1)
	{
		KSB_NotLooking(iClient);
		return Plugin_Handled;
	}
	
	int iProp = KSB_GetClientAimTarget(iClient);
	
	if(KSB_IsEntity(iProp))
	{
		if(KSB_CheckOwner(iClient, iProp))
		{
			KSB_ReplyToCommandEntity(iClient, iProp, "%t", "IsOwner");
		}else{
			KSB_ReplyToCommandEntity(iClient, iProp, "%t", "EntityOwner");
		}
	}
	
	return Plugin_Handled;
}

public Action Command_SetOwner(int iClient, int iArgs)
{
	char sNames[2][PLATFORM_MAX_PATH], sTarget[PLATFORM_MAX_PATH];
	
	if (KSB_GetClientAimTarget(iClient) == -1)
	{
		KSB_NotLooking(iClient);
		return Plugin_Handled;
	}
	
	int iProp = KSB_GetClientAimTarget(iClient);
	
	GetCmdArg(1, sTarget, sizeof(sTarget));
	
	GetClientName(iClient, sNames[0], sizeof(sNames[]));
	
	if (StrEqual(sTarget, ""))
	{
		KSB_SetOwner(iClient, iProp);
		
		KSB_ChangeBeam(iClient, iProp);
		
		KSB_ReplyToCommandEntity(iClient, iProp, "%t", "SetOwnerClient", sNames[0]);
		
		return Plugin_Handled;
	}
	
	int iTarget = FindTarget(iClient, sTarget, true, false);
	
	if (iTarget == -1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CantFindTarget");
		return Plugin_Handled;
	}
	
	GetClientName(iTarget, sNames[1], sizeof(sNames[]));
	
	int iOldOwner = KSB_GetOwner(iProp);
	
	if (KSB_IsPlayer(iOldOwner))
	{
		(KSB_CheckEntityCatagory(iProp, ENTCATAGORY_PROP)) ? KSB_SubFromPropCount(iOldOwner) : KSB_SubFromCelCount(iOldOwner);
	}
	
	KSB_SetOwner(iTarget, iProp);
	
	(KSB_CheckEntityCatagory(iProp, ENTCATAGORY_PROP)) ? KSB_AddToPropCount(iTarget) : KSB_AddToCelCount(iTarget);
	
	KSB_ChangeBeam(iClient, iProp);
	
	KSB_ReplyToCommandEntity(iClient, iProp, "%t", "SetOwnerClient", sNames[1]);
	KSB_ReplyToCommandEntity(iTarget, iProp,  "%t", "SetOwnerTarget", sNames[0], sNames[1]);
	
	return Plugin_Handled;
}

public Action Command_Spawn(int iClient, int iArgs)
{
	char sAlias[64], sOption[64], sSpawnBuffer[2][128], sSpawnString[256];
	float fAngles[3], fOrigin[3];
	int iOption = 0;
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Spawn");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sAlias, sizeof(sAlias));
	GetCmdArg(2, sOption, sizeof(sOption));
	
	if (!KSB_CheckPropCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxPropLimit", KSB_GetPropCount(iClient));
		return Plugin_Handled;
	}
	
	if(KSB_CheckBlacklistDB(sAlias))
	{
		KSB_ReplyToCommand(iClient, "%t", "PropNotFound", sAlias);
		return Plugin_Handled;
	}
	
	if(StrEqual(sOption, "drop", false))
	{
		iOption = 1;
	}else if(StrEqual(sOption, "unfrozen", false))
	{
		iOption = 2;
	}else if(StrEqual(sOption, "nogod", false))
	{
		iOption = 3;
	}else if(StrEqual(sOption, "", false))
	{
		iOption = 0;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Spawn");
		return Plugin_Handled;
	}
	
	if (KSB_CheckSpawnDB(sAlias, sSpawnString, sizeof(sSpawnString)))
	{
		ExplodeString(sSpawnString, "|", sSpawnBuffer, 2, sizeof(sSpawnBuffer[]));
		
		GetClientAbsAngles(iClient, fAngles);
		KSB_GetCrosshairHitOrigin(iClient, fOrigin);
		
		int iProp = KSB_SpawnProp(iClient, sAlias, sSpawnBuffer[0], sSpawnBuffer[1], fAngles, fOrigin, 255, 255, 255, 255);
		
		if (iProp == -1)
		{
			KSB_ReplyToCommand(iClient, "%t", "PropNotFound", sAlias);
			
			return Plugin_Handled;
		}
		
		KSB_FixSpawnPosition(iProp, fOrigin);
		
		switch(iOption)
		{
			case 1:
			{
				KSB_DropEntityToFloor(iProp);
			}
			case 2:
			{
				KSB_SetMotion(iProp, true);
			}
			case 3:
			{
				KSB_SetBreakable(iProp, true);
			}
		}
		
		Call_StartForward(g_hOnPropSpawn);
		
		Call_PushCell(iProp);
		Call_PushCell(iClient);
		Call_PushCell(KSB_GetEntityType(iProp));
		
		Call_Finish();
		
		KSB_ReplyToCommand(iClient, "%t", "SpawnProp", sAlias);
	} else {
		KSB_ReplyToCommand(iClient, "%t", "PropNotFound", sAlias);
		return Plugin_Handled;
	}
	
	return Plugin_Handled;
}

public Action Handle_Spawn(int iClient, char[] sCommand, int iArgs)
{
	char sMessage[192], sOption[64], sPropAlias[64], sSpawnBuffer[2][128], sSpawnString[256];
	float fAngles[3], fOrigin[3];
	int iOption = 0;
	
	GetCmdArgString(sMessage, sizeof(sMessage));
	StripQuotes(sMessage);
	TrimString(sMessage);
	
	if (sMessage[0] != '!' && sMessage[0] != '/')
	{
		return Plugin_Continue;
	}
	
	int iBreak = BreakString(sMessage[1], sPropAlias, sizeof(sPropAlias));
	
	if (iBreak != -1)
	{
		BreakString(sMessage[1 + iBreak], sOption, sizeof(sOption));
	}
	
	if (KSB_CheckSpawnDB(sPropAlias, sSpawnString, sizeof(sSpawnString)))
	{
		if(StrEqual(sOption, "drop", false))
		{
			iOption = 1;
		}else if(StrEqual(sOption, "unfrozen", false))
		{
			iOption = 2;
		}else if(StrEqual(sOption, "nogod", false))
		{
			iOption = 3;
		}else if(StrEqual(sOption, "", false))
		{
			iOption = 0;
		}else{
			iOption = 0;
		}
		
		if (!KSB_CheckPropCount(iClient))
		{
			KSB_ReplyToCommand(iClient, "%t", "MaxPropLimit", KSB_GetPropCount(iClient));
			return Plugin_Handled;
		}
		
		if(KSB_CheckBlacklistDB(sPropAlias))
		{
			return Plugin_Continue;
		}
		
		ExplodeString(sSpawnString, "|", sSpawnBuffer, 2, sizeof(sSpawnBuffer[]));
		
		GetClientAbsAngles(iClient, fAngles);
		KSB_GetCrosshairHitOrigin(iClient, fOrigin);
		
		int iProp = KSB_SpawnProp(iClient, sPropAlias, sSpawnBuffer[0], sSpawnBuffer[1], fAngles, fOrigin, 255, 255, 255, 255);
		
		if (iProp == -1)
		{
			return Plugin_Handled;
		}
		
		KSB_FixSpawnPosition(iProp, fOrigin);
		
		switch(iOption)
		{
			case 1:
			{
				KSB_DropEntityToFloor(iProp);
			}
			case 2:
			{
				KSB_SetMotion(iProp, true);
			}
			case 3:
			{
				KSB_SetBreakable(iProp, true);
			}
		}
		
		Call_StartForward(g_hOnPropSpawn);
		
		Call_PushCell(iProp);
		Call_PushCell(iClient);
		Call_PushCell(KSB_GetEntityType(iProp));
		
		Call_Finish();
		
		KSB_ReplyToCommand(iClient, "%t", "SpawnProp", sPropAlias);
		
		return Plugin_Handled;
	}
	
	return Plugin_Continue;
}

//Events:
public Action Event_Connect(Event eEvent, const char[] sName, bool bDontBroadcast)
{
	if (!bDontBroadcast)
	{
		char sClientName[33], sNetworkID[22], sAddress[32];
		
		eEvent.GetString("name", sClientName, sizeof(sClientName));
		eEvent.GetString("networkid", sNetworkID, sizeof(sNetworkID));
		eEvent.GetString("address", sAddress, sizeof(sAddress));
		
		Event eNewEvent = CreateEvent("player_connect", true);
		eNewEvent.SetString("name", sClientName);
		
		eNewEvent.SetInt("index", GetEventInt(eEvent, "index"));
		eNewEvent.SetInt("userid", GetEventInt(eEvent, "userid"));
		
		eNewEvent.SetString("networkid", sNetworkID);
		eNewEvent.SetString("address", sAddress);
		
		eNewEvent.Fire(true);
		
		return Plugin_Handled;
	}
	
	return Plugin_Handled;
}

public Action Event_Death(Event eEvent, const char[] sName, bool bDontBroadcast)
{
	int iClient = GetClientOfUserId(eEvent.GetInt("userid"));
	
	if(KSB_IsPlayer(iClient))
	{
		int iRagdoll = GetEntPropEnt(iClient, Prop_Send, "m_hRagdoll");
		
		IgniteEntity(iRagdoll, 3.0);
		
		CreateTimer(2.0, Timer_DisRemove, EntIndexToEntRef(iRagdoll));
	}
	
	return Plugin_Handled;
}

public Action Event_Disconnect(Event eEvent, const char[] sName, bool bDontBroadcast)
{
	if (!bDontBroadcast)
	{
		char sClientName[33], sNetworkID[22], sReason[65];
		
		eEvent.GetString("name", sClientName, sizeof(sClientName));
		eEvent.GetString("networkid", sNetworkID, sizeof(sNetworkID));
		eEvent.GetString("reason", sReason, sizeof(sReason));
		
		Event eNewEvent = CreateEvent("player_disconnect", true);
		eNewEvent.SetInt("userid", GetEventInt(eEvent, "userid"));
		eNewEvent.SetString("reason", sReason);
		eNewEvent.SetString("name", sClientName);
		eNewEvent.SetString("networkid", sNetworkID);
		
		eNewEvent.Fire(true);
		
		return Plugin_Handled;
	}
	
	int iClient = GetClientOfUserId(eEvent.GetInt("userid"));
	
	if (iClient < 1)
	{
		return Plugin_Handled;
	}
	
	for (int i = 0; i < GetMaxEntities(); i++)
	{
		if (KSB_CheckOwner(iClient, i) && IsValidEntity(i))
		{
			if (KSB_CheckEntityType(i, "effect"))
			{
				KSB_SetRainbow(KSB_GetEffectAttachment(i), false);
				KSB_SetColorFade(KSB_GetEffectAttachment(i), false, 0, 0, 0, 0, 0, 0);
				
				AcceptEntityInput(KSB_GetEffectAttachment(i), "TurnOff");
				AcceptEntityInput(KSB_GetEffectAttachment(i), "kill");
			}
			
			AcceptEntityInput(i, "kill");
		}
	}
	
	return Plugin_Handled;
}

public Action Event_Spawn(Event eEvent, const char[] sName, bool bDontBroadcast)
{
	int iClient = GetClientOfUserId(eEvent.GetInt("userid"));
	
	KSB_SetNoKill(iClient, view_as<bool>(KSB_GetNoKill(iClient)));
	
	return Plugin_Continue;
}

//Natives:
public int Native_AddToBlacklist(Handle hPlugin, int iNumParams)
{
	char sProp[64];
	
	GetNativeString(1, sProp, sizeof(sProp));
	
	KeyValues kvBlacklist = new KeyValues("Vault");
	
	kvBlacklist.ImportFromFile(g_sBlacklistDB);
	
	kvBlacklist.JumpToKey("Blacklist", true);
	
	kvBlacklist.SetString(sProp, "blacklist");
	
	kvBlacklist.Rewind();
	
	kvBlacklist.ExportToFile(g_sBlacklistDB);
	
	kvBlacklist.Close();
	
	return true;
}

public int Native_AddToCelCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	int iFinalCount = (g_iCelCount[iClient] += 1);
	
	KSB_SetCelCount(iClient, iFinalCount);
	
	return true;
}

public int Native_AddToPropCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	int iFinalCount = (g_iPropCount[iClient] += 1);
	
	KSB_SetPropCount(iClient, iFinalCount);
	
	return true;
}

public int Native_ChangeBeam(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	int iEntity = GetNativeCell(2);
	
	char sSound[96];
	
	float fClientOrigin[3], fHitOrigin[3];
	
	GetClientAbsOrigin(iClient, fClientOrigin);
	
	KSB_GetCrosshairHitOrigin(iClient, fHitOrigin);
	
	TE_SetupBeamPoints(fClientOrigin, fHitOrigin, KSB_GetPhysicsMaterial(), KSB_GetHaloMaterial(), 0, 15, 0.25, 5.0, 5.0, 1, 0.0, g_iWhite, 10); TE_SendToAll();
	TE_SetupSparks(fHitOrigin, NULL_VECTOR, 2, 5); TE_SendToAll();
	
	Format(sSound, sizeof(sSound), "weapons/airboat/airboat_gun_lastshot%i.wav", GetRandomInt(1, 2));
	
	PrecacheSound(sSound);
	
	EmitSoundToAll(sSound, iEntity, 2, 100, 0, 1.0, 100, -1, NULL_VECTOR, NULL_VECTOR, true, 0.0);
	
	return true;
}

public int Native_CheckBlacklistDB(Handle hPlugin, int iNumParams)
{
	char sAlias[64], sSpawnString[128];
	
	GetNativeString(1, sAlias, sizeof(sAlias));
	
	KeyValues kvBlacklist = new KeyValues("Vault");
	
	kvBlacklist.ImportFromFile(g_sBlacklistDB);
	
	kvBlacklist.JumpToKey("Blacklist", false);
	
	kvBlacklist.GetString(sAlias, sSpawnString, sizeof(sSpawnString), "null");
	
	kvBlacklist.Rewind();
	
	delete kvBlacklist;
	
	return (StrEqual(sSpawnString, "null")) ? false : true;
}

public int Native_CheckCelCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return (KSB_GetCelCount(iClient) >= KSB_GetCelLimit()) ? false : true;
}

public int Native_CheckPropCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return (KSB_GetPropCount(iClient) >= KSB_GetPropLimit()) ? false : true;
}

public int Native_CheckSpawnDB(Handle hPlugin, int iNumParams)
{
	int iMaxLength = GetNativeCell(3);
	
	char sAlias[64], sSpawnString[256];
	
	if (iMaxLength > sizeof(sSpawnString))
	{
		iMaxLength = sizeof(sSpawnString);
	}
	
	GetNativeString(1, sAlias, sizeof(sAlias));
	
	KeyValues kvProps = new KeyValues("Props");
	
	kvProps.ImportFromFile(g_sSpawnDB);
	
	kvProps.JumpToKey("Models", false);
	
	kvProps.GetString(sAlias, sSpawnString, iMaxLength, "null");
	
	kvProps.Rewind();
	
	delete kvProps;
	
	SetNativeString(2, sSpawnString, iMaxLength);
	
	return (StrEqual(sSpawnString, "null")) ? false : true;
}

public int Native_DownloadClientFiles(Handle hPlugin, int iNumParams)
{
	char sPath[PLATFORM_MAX_PATH];
	
	BuildPath(Path_SM, sPath, sizeof(sPath), g_sDownloadPath);
	
	if(!FileExists(sPath))
	{
		PrintToServer("King's Sandbox: Cannot download client files. (No download txt file exists at data/ksb/downloads.txt)");
	}else{
		File fDownloadFiles = OpenFile(sPath, "r");
		
		char sBuffer[256];
		
		while (fDownloadFiles.ReadLine(sBuffer, sizeof(sBuffer)))
		{
			int iLen = strlen(sBuffer);
			
			if (sBuffer[iLen-1] == '\n')
			{
				sBuffer[--iLen] = '\0';
			}
			
			if (FileExists(sBuffer))
			{
				AddFileToDownloadsTable(sBuffer);
			}
			
			if(StrContains(sBuffer, ".mdl", false) != -1)
			{
				PrecacheModel(sBuffer, true);
			}
			
			if (fDownloadFiles.EndOfFile())
			{
				fDownloadFiles.Close();
				break;
			}
		}
	}
	
	return true;
}

public int Native_GetAuthID(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1), iMaxLength = GetNativeCell(3);
	
	SetNativeString(2, g_sAuthID[iClient], iMaxLength);
	
	return true;
}

public int Native_GetBeamMaterial(Handle hPlugin, int iNumParams)
{
	return g_iBeam;
}

public int Native_GetCelCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return g_iCelCount[iClient];
}

public int Native_GetCelLimit(Handle hPlugin, int iNumParams)
{
	return g_iCelLimit;
}

public int Native_GetClientAimTarget(Handle hPlugin, int iNumParams)
{
	float fEyeAngles[3], fEyeOrigin[3], fHitPoint[3];
	int iClient = GetNativeCell(1), iTarget = -1;
	
	GetClientEyeAngles(iClient, fEyeAngles);
	GetClientEyePosition(iClient, fEyeOrigin);
	
	Handle hTraceRay = TR_TraceRayFilterEx(fEyeOrigin, fEyeAngles, (MASK_SHOT_HULL|MASK_SHOT), RayType_Infinite, KSB_FilterPlayer, iClient);
	
	if (TR_DidHit(hTraceRay))
	{
		iTarget = TR_GetEntityIndex(hTraceRay);
		
		if(iTarget == 0) iTarget = -1;
		
		if(iTarget == -1)
		{
			TR_GetEndPosition(fHitPoint, hTraceRay);
			
			TR_GetPointContents(fHitPoint, iTarget);
			
			TR_GetPlaneNormal(hTraceRay, fHitPoint);
			TR_GetPointContents(fHitPoint, iTarget);
		}
	}
	
	delete hTraceRay;
	
	return (KSB_IsEntity(iTarget) && !KSB_IsDeleting(iTarget)) ? iTarget : -1;
}

public int Native_GetCombinedCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return (g_iPropCount[iClient] + g_iCelCount[iClient]);
}

public int Native_GetCrosshairHitOrigin(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	float fCrosshairOrigin[3], fEyeAngles[3], fEyeOrigin[3];
	
	GetClientEyeAngles(iClient, fEyeAngles);
	GetClientEyePosition(iClient, fEyeOrigin);
	
	Handle hTraceRay = TR_TraceRayFilterEx(fEyeOrigin, fEyeAngles, (MASK_SHOT_HULL|MASK_SHOT), RayType_Infinite, KSB_FilterPlayer, iClient);
	
	if (TR_DidHit(hTraceRay))
	{
		TR_GetEndPosition(fCrosshairOrigin, hTraceRay);
	} else {
		for (int i = 0; i < 3; i++)
		{
			fCrosshairOrigin[i] = fEyeOrigin[i];
		}
	}
	
	delete hTraceRay;
	
	SetNativeArray(2, fCrosshairOrigin, 3);
	
	return true;
}

public int Native_GetHaloMaterial(Handle hPlugin, int iNumParams)
{
	return g_iHalo;
}

public int Native_GetNoKill(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return g_bNoKill[iClient];
}

public int Native_GetPhysicsMaterial(Handle hPlugin, int iNumParams)
{
	return g_iPhys;
}

public int Native_GetPropCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return g_iPropCount[iClient];
}

public int Native_GetPropLimit(Handle hPlugin, int iNumParams)
{
	return g_iPropLimit;
}

public int Native_IsPlayer(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	return g_bPlayer[iClient];
}

public int Native_RemovalBeam(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	int iEntity = GetNativeCell(2);
	
	char sSound[96];
	
	float fClientOrigin[3], fEntityOrigin[3];
	
	GetClientAbsOrigin(iClient, fClientOrigin);
	
	Entity_GetAbsOrigin(iEntity, fEntityOrigin);
	
	TE_SetupBeamPoints(fClientOrigin, fEntityOrigin, KSB_GetBeamMaterial(), KSB_GetHaloMaterial(), 0, 15, 0.25, 5.0, 5.0, 1, 0.0, g_iGray, 10); TE_SendToAll();
	
	TE_SetupBeamRingPoint(fEntityOrigin, 0.0, 15.0, KSB_GetBeamMaterial(), KSB_GetHaloMaterial(), 0, 15, 0.5, 5.0, 0.0, g_iGray, 10, 0); TE_SendToAll();
	
	Format(sSound, sizeof(sSound), "ambient/levels/citadel/weapon_disintegrate%i.wav", GetRandomInt(1, 4));
	
	PrecacheSound(sSound);
	
	EmitAmbientSound(sSound, fEntityOrigin, iEntity, 100, 0, 1.0, 100, 0.0);
	
	return true;
}

public int Native_RemoveFromBlacklist(Handle hPlugin, int iNumParams)
{
	char sProp[64];
	
	GetNativeString(1, sProp, sizeof(sProp));
	
	KeyValues kvBlacklist = new KeyValues("Vault");
	
	kvBlacklist.ImportFromFile(g_sBlacklistDB);
	
	kvBlacklist.JumpToKey("Blacklist", true);
	
	kvBlacklist.DeleteKey(sProp);
	
	kvBlacklist.Rewind();
	
	kvBlacklist.ExportToFile(g_sBlacklistDB);
	
	kvBlacklist.Close();
	
	return true;
}

public int Native_SetAuthID(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	GetClientAuthId(iClient, AuthId_SteamID64, g_sAuthID[iClient], sizeof(g_sAuthID[]));
	
	return true;
}

public int Native_SetCelCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	int iCount = GetNativeCell(2);
	
	g_iCelCount[iClient] = iCount;
	
	return true;
}

public int Native_SetCelLimit(Handle hPlugin, int iNumParams)
{
	int iLimit = GetNativeCell(1);
	
	g_iCelLimit = iLimit;
	
	return true;
}

public int Native_SetNoKill(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	bool bNoKill = view_as<bool>(GetNativeCell(2));
	
	bNoKill ? SetEntProp(iClient, Prop_Data, "m_takedamage", 0, 1) : SetEntProp(iClient, Prop_Data, "m_takedamage", 2, 1);
	
	g_bNoKill[iClient] = bNoKill;
	
	return true;
}

public int Native_SetPlayer(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	g_bPlayer[iClient] = view_as<bool>(GetNativeCell(2));
	
	return true;
}

public int Native_SetPropCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	int iCount = GetNativeCell(2);
	
	g_iPropCount[iClient] = iCount;
	
	return true;
}

public int Native_SetPropLimit(Handle hPlugin, int iNumParams)
{
	int iLimit = GetNativeCell(1);
	
	g_iPropLimit = iLimit;
	
	return true;
}

public int Native_SpawnProp(Handle hPlugin, int iNumParams)
{
	char sAlias[64], sModel[64], sEntityType[64];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4];
	
	GetNativeString(2, sAlias, sizeof(sAlias));
	GetNativeString(3, sEntityType, sizeof(sEntityType));
	GetNativeString(4, sModel, sizeof(sModel));
	
	GetNativeArray(5, fAngles, 3);
	GetNativeArray(6, fOrigin, 3);
	
	iColor[0] = GetNativeCell(7);
	iColor[1] = GetNativeCell(8);
	iColor[2] = GetNativeCell(9);
	iColor[3] = GetNativeCell(10);
	
	int iProp = CreateEntityByName(sEntityType);
	
	if (iProp == -1)
	return -1;
	
	PrecacheModel(sModel);
	
	DispatchKeyValue(iProp, "model", sModel);
	DispatchKeyValue(iProp, "classname", "cel_physics");
	
	Entity_SetSolidType(iProp, SOLID_VPHYSICS);
	Entity_SetCollisionGroup(iProp, COLLISION_GROUP_NONE);
	
	if (StrEqual(sEntityType, "cycler"))
	{
		DispatchKeyValue(iProp, "classname", "cel_doll");
		DispatchKeyValue(iProp, "DefaultAnim", "ragdoll");
	}
	
	TeleportEntity(iProp, fOrigin, fAngles, NULL_VECTOR);
	
	DispatchSpawn(iProp);
	
	KSB_AddToPropCount(iClient);
	
	KSB_SetColor(iProp, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iProp, false);
	
	KSB_SetEntity(iProp, true);
	
	KSB_SetMotion(iProp, false);
	
	KSB_SetOwner(iClient, iProp);
	
	KSB_SetPropName(iProp, sAlias);
	
	KSB_SetRenderFX(iProp, RENDERFX_NONE);
	
	KSB_SetSolid(iProp, true);
	
	KSB_SetBreakable(iProp, false);
	
	return iProp;
}

public int Native_SubFromCelCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	int iFinalCount = (g_iCelCount[iClient] > 0) ? (g_iCelCount[iClient] -= 1) : 0;
	
	KSB_SetCelCount(iClient, iFinalCount);
	
	return true;
}

public int Native_SubFromPropCount(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	int iFinalCount = (g_iPropCount[iClient] > 0) ? (g_iPropCount[iClient] -= 1) : 0;
	
	KSB_SetPropCount(iClient, iFinalCount);
	
	return true;
}

//Timers:
public Action Timer_WelcomeServer(Handle hTimer, any iUserID)
{
	int iClient = GetClientOfUserId(iUserID);
	
	if (iClient < 1 || !IsClientInGame(iClient))
	{
		return Plugin_Stop;
	}
	
	CPrintToChat(iClient, "%t", "WelcomeServer");
	return Plugin_Continue;
}
