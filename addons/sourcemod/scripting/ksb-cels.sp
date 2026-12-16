#pragma semicolon 1

#include <ksb>

#pragma newdecls required

bool g_bLooping[MAXENTITIES + 1];
bool g_bMusicActive[MAXENTITIES + 1];

char g_sDefaultInternetURL[PLATFORM_MAX_PATH];
char g_sInternetURL[MAXENTITIES + 1][PLATFORM_MAX_PATH];
char g_sMusicDB[PLATFORM_MAX_PATH];
char g_sMusicPath[MAXENTITIES + 1][PLATFORM_MAX_PATH];
char g_sSoundPath[MAXENTITIES + 1][PLATFORM_MAX_PATH];

ConVar g_cvDefaultInternetURL;

float g_fLoop[MAXENTITIES + 1];
float g_fVolume[MAXENTITIES + 1];

Handle g_hOnCelSpawn;
Handle g_hMusicLoop[MAXENTITIES + 1];
Handle g_hResetMusic[MAXENTITIES + 1];

int g_iSpeed[MAXENTITIES + 1];

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	CreateNative("KSB_CheckMusicDB", Native_CheckMusicDB);
	CreateNative("KSB_CheckSoundDB", Native_CheckSoundDB);
	CreateNative("KSB_GetInternetURL", Native_GetInternetURL);
	CreateNative("KSB_GetMusicLoopTime", Native_GetMusicLoopTime);
	CreateNative("KSB_GetMusicPath", Native_GetMusicPath);
	CreateNative("KSB_GetMusicVolume", Native_GetMusicVolume);
	CreateNative("KSB_GetSoundPath", Native_GetSoundPath);
	CreateNative("KSB_GetSoundSpeed", Native_GetSoundSpeed);
	CreateNative("KSB_IsMusicActive", Native_IsMusicActive);
	CreateNative("KSB_IsMusicLooping", Native_IsMusicLooping);
	CreateNative("KSB_KillSound", Native_KillSound);
	CreateNative("KSB_SetInternetURL", Native_SetInternetURL);
	CreateNative("KSB_SpawnDoor", Native_SpawnDoor);
	CreateNative("KSB_SpawnInternet", Native_SpawnInternet);
	CreateNative("KSB_SpawnLadder", Native_SpawnLadder);
	CreateNative("KSB_SpawnLight", Native_SpawnLight);
	CreateNative("KSB_SpawnMusic", Native_SpawnMusic);
	CreateNative("KSB_SpawnSound", Native_SpawnSound);
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox: Cels",
	author = KSB_AUTHOR,
	description = "Handles anything having to do with cels.",
	version = KSB_VERSION,
	url = KSB_URL
};

public void OnPluginStart()
{
	LoadTranslations("ksb.phrases");
	
	BuildPath(Path_SM, g_sMusicDB, sizeof(g_sMusicDB), "data/ksb/sounds.txt");
	if (!FileExists(g_sMusicDB))
	{
		ThrowError("King's Sandbox: %t", "FileNotFound", g_sMusicDB);
	}
	
	g_hOnCelSpawn = CreateGlobalForward("KSB_OnCelSpawn", ET_Hook, Param_Cell, Param_Cell, Param_Cell);
	
	RegConsoleCmd("v_door", Command_Door, "King's Sandbox: Spawns a working door cel.");
	RegConsoleCmd("v_internet", Command_Internet, "King's Sandbox: Creates a working internet cel.");
	RegConsoleCmd("v_ladder", Command_Ladder, "King's Sandbox: Creates a working ladder cel.");
	RegConsoleCmd("v_light", Command_Light, "King's Sandbox: Creates a working light cel.");
	RegConsoleCmd("v_music", Command_Music, "King's Sandbox: Creates a working music cel.");
	RegConsoleCmd("v_seturl", Command_SetURL, "King's Sandbox: Sets the url of the internet cel you are looking at.");
	RegConsoleCmd("v_sound", Command_Sound, "King's Sandbox: Creates a working sound cel.");
	
	g_cvDefaultInternetURL = CreateConVar("ksb_default_internet_url", "https://delaware.rockzehh.net", "Default internet cel URL.");
	
	g_cvDefaultInternetURL.AddChangeHook(CMCels_OnConVarChanged);
	
	g_cvDefaultInternetURL.GetString(g_sDefaultInternetURL, sizeof(g_sDefaultInternetURL));
	
	AutoExecConfig(true, "ksb.cels");
}

public void CMCels_OnConVarChanged(ConVar cvConVar, const char[] sOldValue, const char[] sNewValue)
{
	if (cvConVar == g_cvDefaultInternetURL)
	{
		g_cvDefaultInternetURL.GetString(g_sDefaultInternetURL, sizeof(g_sDefaultInternetURL));
		PrintToServer("King's Sandbox: Default internet cel url updated to %s.", sNewValue);
	}
}

//Commands:
public Action Command_Door(int iClient, int iArgs)
{
	char sSkin[32];
	float fAngles[3], fOrigin[3];
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Door");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sSkin, sizeof(sSkin));
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	GetClientAbsAngles(iClient, fAngles);
	KSB_GetCrosshairHitOrigin(iClient, fOrigin);
	
	int iDoor = KSB_SpawnDoor(iClient, StringToInt(sSkin), fAngles, fOrigin, 255, 255, 255, 255);
	
	Call_StartForward(g_hOnCelSpawn);
	
	Call_PushCell(iDoor);
	Call_PushCell(iClient);
	Call_PushCell(ENTTYPE_DOOR);
	
	Call_Finish();
	
	KSB_ReplyToCommand(iClient, "%t", "DoorSpawn");
	
	return Plugin_Handled;
}

public Action Command_Internet(int iClient, int iArgs)
{
	float fAngles[3], fOrigin[3];
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	GetClientAbsAngles(iClient, fAngles);
	KSB_GetCrosshairHitOrigin(iClient, fOrigin);
	
	int iInternet = KSB_SpawnInternet(iClient, g_sDefaultInternetURL, fAngles, fOrigin, 255, 255, 255, 255);
	
	KSB_TeleportInfrontOfClient(iClient, iInternet, 25.0);
	
	Call_StartForward(g_hOnCelSpawn);
	
	Call_PushCell(iInternet);
	Call_PushCell(iClient);
	Call_PushCell(ENTTYPE_INTERNET);
	
	Call_Finish();
	
	KSB_ReplyToCommand(iClient, "%t", "InternetSpawn");
	
	return Plugin_Handled;
}

public Action Command_Ladder(int iClient, int iArgs)
{
	char sModel[64], sOption[32];
	float fAngles[3], fOrigin[3];
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Ladder");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sOption, sizeof(sOption));
	
	if(!(StringToInt(sOption) == 1 || StringToInt(sOption) == 2))
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Ladder");
		return Plugin_Handled;
	}
	
	GetClientAbsAngles(iClient, fAngles);
	KSB_GetCrosshairHitOrigin(iClient, fOrigin);
	
	switch(StringToInt(sOption))
	{
		case 1: Format(sModel, sizeof(sModel), "models/props_c17/metalladder001.mdl");
		case 2: Format(sModel, sizeof(sModel), "models/props_c17/metalladder002.mdl");
	}
	
	int iLadder = KSB_SpawnLadder(iClient, sModel, fAngles, fOrigin, 255, 255, 255, 255);
	
	Call_StartForward(g_hOnCelSpawn);
	
	Call_PushCell(iLadder);
	Call_PushCell(iClient);
	Call_PushCell(ENTTYPE_LADDER);
	
	Call_Finish();
	
	KSB_ReplyToCommand(iClient, "%t", "LadderSpawn");
	
	return Plugin_Handled;
}

public Action Command_Light(int iClient, int iArgs)
{
	float fAngles[3], fOrigin[3];
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	GetClientAbsAngles(iClient, fAngles);
	KSB_GetCrosshairHitOrigin(iClient, fOrigin);
	
	int iLight = KSB_SpawnLight(iClient, fAngles, fOrigin, 255, 255, 255, 128);
	
	KSB_TeleportInfrontOfClient(iClient, iLight, 25.0);
	
	Call_StartForward(g_hOnCelSpawn);
	
	Call_PushCell(iLight);
	Call_PushCell(iClient);
	Call_PushCell(ENTTYPE_LIGHT);
	
	Call_Finish();
	
	KSB_ReplyToCommand(iClient, "%t", "LightSpawn");
	
	return Plugin_Handled;
}

public Action Command_Music(int iClient, int iArgs)
{
	bool bLoop = false;
	char sAlias[64], sLoop[64], sMusicBuffer[2][128], sMusicString[256], sSpeed[64], sVolume[64];
	float fAngles[3], fOrigin[3], fVolume = 0.9;
	int iSpeed = 100;
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Music");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sAlias, sizeof(sAlias));
	GetCmdArg(2, sLoop, sizeof(sLoop));
	GetCmdArg(3, sVolume, sizeof(sVolume));
	GetCmdArg(4, sSpeed, sizeof(sSpeed));
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	if(StrEqual(sLoop, "1", false))
	{
		bLoop = true;
	}else if(StrEqual(sLoop, "0", false))
	{
		bLoop = false;
	}else if(StrEqual(sLoop, "", false))
	{
		bLoop = false;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Music");
		return Plugin_Handled;
	}
	
	if(StringToInt(sVolume) < 50 || StringToInt(sVolume) > 90)
	{
		fVolume = 0.9;
	}else if(StringToInt(sVolume) > 50 || StringToInt(sVolume) < 90)
	{
		fVolume = float(StringToInt(sVolume)) / 100.0;
	}else if(StrEqual(sVolume, "", false))
	{
		fVolume = 0.9;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Music");
		return Plugin_Handled;
	}
	
	if(StringToInt(sSpeed) < 10 || StringToInt(sSpeed) > 250)
	{
		iSpeed = 100;
	}else if(StringToInt(sSpeed) > 10 || StringToInt(sSpeed) < 250)
	{
		iSpeed = StringToInt(sSpeed);
	}else if(StrEqual(sSpeed, "", false))
	{
		iSpeed = 100;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Music");
		return Plugin_Handled;
	}
	
	if (KSB_CheckMusicDB(sAlias, sMusicString, sizeof(sMusicString)))
	{
		ExplodeString(sMusicString, "|", sMusicBuffer, 2, sizeof(sMusicBuffer[]));
		
		GetClientAbsAngles(iClient, fAngles);
		KSB_GetCrosshairHitOrigin(iClient, fOrigin);
		
		PrecacheSound(sMusicBuffer[0]);
		
		int iMusic = KSB_SpawnMusic(iClient, sMusicBuffer[0], bLoop, StringToFloat(sMusicBuffer[1]), false, fVolume, iSpeed, fAngles, fOrigin, 64, 255, 0, 255);
		
		KSB_TeleportInfrontOfClient(iClient, iMusic, 25.0);
		
		Call_StartForward(g_hOnCelSpawn);
		
		Call_PushCell(iMusic);
		Call_PushCell(iClient);
		Call_PushCell(ENTTYPE_MUSIC);
		
		Call_Finish();
		
		KSB_ReplyToCommand(iClient, "%t", "SpawnMusic", sAlias);
	} else {
		KSB_ReplyToCommand(iClient, "%t", "MusicNotFound", sAlias);
		return Plugin_Handled;
	}
	
	return Plugin_Handled;
}

public Action Command_SetURL(int iClient, int iArgs)
{
	char sURL[PLATFORM_MAX_PATH];
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_SetURL");
		return Plugin_Handled;
	}
	
	GetCmdArgString(sURL, sizeof(sURL));
	
	if (KSB_GetClientAimTarget(iClient) == -1)
	{
		KSB_NotLooking(iClient);
		return Plugin_Handled;
	}
	
	int iProp = KSB_GetClientAimTarget(iClient);
	
	if (KSB_CheckOwner(iClient, iProp))
	{
		if (KSB_CheckEntityType(iProp, "internet"))
		{
			KSB_SetInternetURL(iProp, sURL);
			
			KSB_ChangeBeam(iClient, iProp);
			
			KSB_ReplyToCommand(iClient, "%t", "SetURL");
			
			return Plugin_Handled;
		} else {
			KSB_ReplyToCommand(iClient, "%t", "OnlyOnInternetCels");
			return Plugin_Handled;
		}
	} else {
		KSB_NotYours(iClient, iProp);
		return Plugin_Handled;
	}
}

public Action Command_Sound(int iClient, int iArgs)
{
	char sAlias[64], sMusicString[256], sSpeed[64];
	float fAngles[3], fOrigin[3];
	int iSpeed = 100;
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Sound");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sAlias, sizeof(sAlias));
	GetCmdArg(2, sSpeed, sizeof(sSpeed));
	
	if (!KSB_CheckCelCount(iClient))
	{
		KSB_ReplyToCommand(iClient, "%t", "MaxCelLimit", KSB_GetCelCount(iClient));
		return Plugin_Handled;
	}
	
	if(StringToInt(sSpeed) < 10 || StringToInt(sSpeed) > 250)
	{
		iSpeed = 100;
	}else if(StringToInt(sSpeed) > 10 || StringToInt(sSpeed) < 250)
	{
		iSpeed = StringToInt(sSpeed);
	}else if(StrEqual(sSpeed, "", false))
	{
		iSpeed = 100;
	}else{
		KSB_ReplyToCommand(iClient, "%t", "CMD_Sound");
		return Plugin_Handled;
	}
	
	if (KSB_CheckSoundDB(sAlias, sMusicString, sizeof(sMusicString)))
	{
		GetClientAbsAngles(iClient, fAngles);
		KSB_GetCrosshairHitOrigin(iClient, fOrigin);
		
		PrecacheSound(sMusicString);
		
		int iSound = KSB_SpawnSound(iClient, sMusicString, iSpeed, fAngles, fOrigin, 255, 200, 0, 255);
		
		KSB_TeleportInfrontOfClient(iClient, iSound, 30.0);
		
		Call_StartForward(g_hOnCelSpawn);
		
		Call_PushCell(iSound);
		Call_PushCell(iClient);
		Call_PushCell(ENTTYPE_SOUND);
		
		Call_Finish();
		
		KSB_ReplyToCommand(iClient, "%t", "SpawnSound", sAlias);
	} else {
		KSB_ReplyToCommand(iClient, "%t", "SoundNotFound", sAlias);
		return Plugin_Handled;
	}
	
	return Plugin_Handled;
}

//Natives:
public int Native_CheckMusicDB(Handle hPlugin, int iNumParams)
{
	int iMaxLength = GetNativeCell(3);
	
	char sAlias[64], sMusicString[128];
	
	GetNativeString(1, sAlias, sizeof(sAlias));
	
	KeyValues kvMusic = new KeyValues("Sounds");
	
	kvMusic.ImportFromFile(g_sMusicDB);
	
	kvMusic.JumpToKey("Music", false);
	
	kvMusic.GetString(sAlias, sMusicString, iMaxLength, "null");
	
	kvMusic.Rewind();
	
	delete kvMusic;
	
	SetNativeString(2, sMusicString, iMaxLength);
	
	return (StrEqual(sMusicString, "null")) ? false : true;
}

public int Native_CheckSoundDB(Handle hPlugin, int iNumParams)
{
	int iMaxLength = GetNativeCell(3);
	
	char sAlias[64], sMusicString[128];
	
	GetNativeString(1, sAlias, sizeof(sAlias));
	
	KeyValues kvMusic = new KeyValues("Sounds");
	
	kvMusic.ImportFromFile(g_sMusicDB);
	
	kvMusic.JumpToKey("Sounds", false);
	
	kvMusic.GetString(sAlias, sMusicString, iMaxLength, "null");
	
	kvMusic.Rewind();
	
	delete kvMusic;
	
	SetNativeString(2, sMusicString, iMaxLength);
	
	return (StrEqual(sMusicString, "null")) ? false : true;
}

public int Native_GetInternetURL(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1), iMaxLength = GetNativeCell(3);
	
	SetNativeString(2, g_sInternetURL[iEntity], iMaxLength);
	
	return true;
}

public int Native_GetMusicLoopTime(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	return view_as<int>(g_fLoop[iEntity]);
}

public int Native_GetMusicPath(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1), iMaxLength = GetNativeCell(3);
	
	SetNativeString(2, g_sMusicPath[iEntity], iMaxLength);
	
	return true;
}

public int Native_GetMusicVolume(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	return view_as<int>(g_fVolume[iEntity]);
}

public int Native_GetSoundPath(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1), iMaxLength = GetNativeCell(3);
	
	SetNativeString(2, g_sSoundPath[iEntity], iMaxLength);
	
	return true;
}

public int Native_GetSoundSpeed(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	return g_iSpeed[iEntity];
}

public int Native_IsMusicActive(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	return g_bMusicActive[iEntity];
}

public int Native_IsMusicLooping(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	return g_bLooping[iEntity];
}

public int Native_KillSound(Handle hPlugin, int iNumParams)
{
	int iEntity = GetNativeCell(1);
	
	if(KSB_GetEntityType(iEntity) == ENTTYPE_MUSIC)
	{
		StopSound(iEntity, SNDCHAN_AUTO, g_sMusicPath[iEntity]);
		
		if(KSB_IsMusicLooping(iEntity))
		{
			g_hMusicLoop[iEntity].Close();
		}else{
			g_hResetMusic[iEntity].Close();
		}
	}else if(KSB_GetEntityType(iEntity) == ENTTYPE_SOUND)
	{
		StopSound(iEntity, SNDCHAN_AUTO, g_sSoundPath[iEntity]);
	}
	
	return true;
}

public int Native_SetInternetURL(Handle hPlugin, int iNumParams)
{
	char sURL[PLATFORM_MAX_PATH];
	
	int iEntity = GetNativeCell(1);
	
	GetNativeString(2, sURL, sizeof(sURL));
	
	KSB_CheckInputURL(sURL, g_sInternetURL[iEntity], sizeof(g_sInternetURL[]));
	
	return true;
}

public int Native_SpawnDoor(Handle hPlugin, int iNumParams)
{
	char sAngles[16], sSkin[16];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4];
	
	IntToString(GetNativeCell(2), sSkin, sizeof(sSkin));
	
	GetNativeArray(3, fAngles, 3);
	GetNativeArray(4, fOrigin, 3);
	
	iColor[0] = GetNativeCell(5);
	iColor[1] = GetNativeCell(6);
	iColor[2] = GetNativeCell(7);
	iColor[3] = GetNativeCell(8);
	
	Format(sAngles, sizeof(sAngles), "%f %f %f", fAngles[0], fAngles[1], fAngles[2]);
	
	int iDoor = CreateEntityByName("prop_door_rotating");
	
	if (iDoor == -1)
	return -1;
	
	PrecacheModel("models/props_c17/door01_left.mdl");
	
	DispatchKeyValue(iDoor, "angles", sAngles);
	DispatchKeyValue(iDoor, "model", "models/props_c17/door01_left.mdl");
	DispatchKeyValue(iDoor, "classname", "cel_door");
	DispatchKeyValue(iDoor, "skin", sSkin);
	DispatchKeyValue(iDoor, "distance", "90");
	DispatchKeyValue(iDoor, "speed", "100");
	DispatchKeyValue(iDoor, "returndelay", "-1");
	DispatchKeyValue(iDoor, "dmg", "-20");
	DispatchKeyValue(iDoor, "opendir", "0");
	DispatchKeyValue(iDoor, "spawnflags", "8192");
	DispatchKeyValue(iDoor, "OnFullyOpen", "!caller,Close,,3,-1");
	DispatchKeyValue(iDoor, "hardware", "1");
	
	fOrigin[2] += 54;
	
	TeleportEntity(iDoor, fOrigin, NULL_VECTOR, NULL_VECTOR);
	
	DispatchSpawn(iDoor);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iDoor, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iDoor, false);
	
	KSB_SetEntity(iDoor, true);
	
	KSB_SetMotion(iDoor, false);
	
	KSB_SetOwner(iClient, iDoor);
	
	KSB_SetSolid(iDoor, true);
	
	KSB_LockEntity(iDoor, false);
	
	KSB_SetRenderFX(iDoor, RENDERFX_NONE);
	
	return iDoor;
}

public int Native_SpawnInternet(Handle hPlugin, int iNumParams)
{
	char sURL[PLATFORM_MAX_PATH];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4];
	
	GetNativeString(2, sURL, sizeof(sURL));
	
	GetNativeArray(3, fAngles, 3);
	GetNativeArray(4, fOrigin, 3);
	
	iColor[0] = GetNativeCell(5);
	iColor[1] = GetNativeCell(6);
	iColor[2] = GetNativeCell(7);
	iColor[3] = GetNativeCell(8);
	
	int iInternet = CreateEntityByName("prop_physics_override");
	
	if (iInternet == -1)
	return -1;
	
	PrecacheModel("models/props_lab/monitor02.mdl");
	
	DispatchKeyValue(iInternet, "model", "models/props_lab/monitor02.mdl");
	DispatchKeyValue(iInternet, "classname", "cel_internet");
	DispatchKeyValue(iInternet, "skin", "1");
	DispatchKeyValue(iInternet, "spawnflags", "256");
	
	TeleportEntity(iInternet, fOrigin, fAngles, NULL_VECTOR);
	
	DispatchSpawn(iInternet);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iInternet, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iInternet, false);
	
	KSB_SetEntity(iInternet, true);
	
	KSB_SetMotion(iInternet, false);
	
	KSB_SetInternetURL(iInternet, sURL);
	
	KSB_SetOwner(iClient, iInternet);
	
	KSB_SetSolid(iInternet, true);
	
	KSB_SetRenderFX(iInternet, RENDERFX_NONE);
	
	SDKHook(iInternet, SDKHook_Use, Hook_InternetUse);
	
	return iInternet;
}

public int Native_SpawnLadder(Handle hPlugin, int iNumParams)
{
	char sModel[64];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4];
	
	GetNativeString(2, sModel, sizeof(sModel));
	
	GetNativeArray(3, fAngles, 3);
	GetNativeArray(4, fOrigin, 3);
	
	iColor[0] = GetNativeCell(5);
	iColor[1] = GetNativeCell(6);
	iColor[2] = GetNativeCell(7);
	iColor[3] = GetNativeCell(8);
	
	int iProp = CreateEntityByName("prop_physics_override");
	
	if (iProp == -1)
	return -1;
	
	PrecacheModel(sModel);
	
	DispatchKeyValue(iProp, "model", sModel);
	DispatchKeyValue(iProp, "classname", "cel_ladder");
	DispatchKeyValue(iProp, "physdamagescale", "0.0");
	DispatchKeyValue(iProp, "spawnflags", "8");
	
	DispatchSpawn(iProp);
	
	int iLadder = CreateEntityByName("func_useableladder");
	
	DispatchKeyValue(iLadder, "point0", "30 0 0");
	DispatchKeyValue(iLadder, "point1", "30 0 128");
	DispatchKeyValue(iLadder, "StartDisabled", "0");
	
	DispatchSpawn(iLadder);
	
	SetVariantString("!activator");
	
	AcceptEntityInput(iLadder, "setparent", iProp);
	
	TeleportEntity(iProp, fOrigin, fAngles, NULL_VECTOR);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iProp, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iProp, false);
	
	KSB_SetEntity(iProp, true);
	
	KSB_SetMotion(iProp, false);
	
	KSB_SetOwner(iClient, iProp);
	
	KSB_SetSolid(iProp, true);
	
	KSB_SetRenderFX(iProp, RENDERFX_NONE);
	
	return iProp;
}

public int Native_SpawnLight(Handle hPlugin, int iNumParams)
{
	char sLightName[32], sLightOutput[32], sLightColor[32], sLightAlpha[32];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4];
	
	GetNativeArray(2, fAngles, 3);
	GetNativeArray(3, fOrigin, 3);
	
	iColor[0] = GetNativeCell(4);
	iColor[1] = GetNativeCell(5);
	iColor[2] = GetNativeCell(6);
	iColor[3] = GetNativeCell(7);
	
	Format(sLightColor, sizeof(sLightColor), "%d %d %d", iColor[0], iColor[1], iColor[2]);
	IntToString(iColor[3], sLightAlpha, sizeof(sLightAlpha));
	
	int iProp = CreateEntityByName("prop_physics_override");
	
	if (iProp == -1)
	return -1;
	
	PrecacheModel("models/roller_spikes.mdl");
	
	DispatchKeyValue(iProp, "model", "models/roller_spikes.mdl");
	DispatchKeyValue(iProp, "physdamagescale", "1.0");
	DispatchKeyValue(iProp, "classname", "cel_light");
	DispatchKeyValue(iProp, "spawnflags", "256");
	DispatchKeyValue(iProp, "rendermode", "1");
	DispatchKeyValue(iProp, "renderamt", sLightAlpha);
	
	DispatchSpawn(iProp);
	
	int iLight = CreateEntityByName("light_dynamic");
	
	DispatchKeyValue(iLight, "rendercolor", sLightColor);
	DispatchKeyValue(iLight, "classname", "cel_light");
	DispatchKeyValue(iLight, "inner_cone", "300");
	DispatchKeyValue(iLight, "cone", "500");
	DispatchKeyValue(iLight, "spotlight_radius", "500");
	DispatchKeyValue(iLight, "brightness", "0.5");
	
	DispatchSpawn(iLight);
	
	SetVariantString("!activator");
	
	AcceptEntityInput(iLight, "setparent", iProp);
	
	int iRandom = iClient + GetRandomInt(1, 1000);
	
	Format(sLightName, 32, "light_%d", iRandom);
	Format(sLightOutput, 32, "%s,toggle,,0,-1", sLightName);
	
	DispatchKeyValue(iLight, "targetname", sLightName);
	DispatchKeyValue(iProp, "OnPlayerUse", sLightOutput);
	
	SetVariantInt(500);
	
	AcceptEntityInput(iLight, "distance");
	AcceptEntityInput(iProp, "disableshadow");
	AcceptEntityInput(iLight, "TurnOn");
	
	TeleportEntity(iProp, fOrigin, fAngles, NULL_VECTOR);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iProp, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iProp, false);
	
	KSB_SetEntity(iProp, true);
	
	KSB_SetMotion(iProp, false);
	
	KSB_SetOwner(iClient, iProp);
	
	KSB_SetSolid(iProp, true);
	
	KSB_SetRenderFX(iProp, RENDERFX_NONE);
	
	return iProp;
}

public int Native_SpawnMusic(Handle hPlugin, int iNumParams)
{
	bool bLoop = view_as<bool>(GetNativeCell(3)), bStart = view_as<bool>(GetNativeCell(5));
	char sMusicPath[PLATFORM_MAX_PATH];
	float fAngles[3], fLoopTime = view_as<float>(GetNativeCell(4)), fOrigin[3], fVolume = view_as<float>(GetNativeCell(6));
	int iClient = GetNativeCell(1), iColor[4], iSpeed = GetNativeCell(7);
	
	GetNativeString(2, sMusicPath, sizeof(sMusicPath));
	
	GetNativeArray(8, fAngles, 3);
	GetNativeArray(9, fOrigin, 3);
	
	iColor[0] = GetNativeCell(10);
	iColor[1] = GetNativeCell(11);
	iColor[2] = GetNativeCell(12);
	iColor[3] = GetNativeCell(13);
	
	int iMusic = CreateEntityByName("prop_physics_override");
	
	if (iMusic == -1)
	return -1;
	
	PrecacheModel("models/props_lab/citizenradio.mdl");
	
	DispatchKeyValue(iMusic, "model", "models/props_lab/citizenradio.mdl");
	DispatchKeyValue(iMusic, "classname", "cel_music");
	DispatchKeyValue(iMusic, "spawnflags", "256");
	
	fAngles[1] += 180;
	
	TeleportEntity(iMusic, fOrigin, fAngles, NULL_VECTOR);
	
	DispatchSpawn(iMusic);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iMusic, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iMusic, false);
	
	KSB_SetEntity(iMusic, true);
	
	KSB_SetMotion(iMusic, false);
	
	g_bMusicActive[iMusic] = false;
	
	g_bLooping[iMusic] = bLoop;
	
	g_fLoop[iMusic] = fLoopTime;
	
	g_iSpeed[iMusic] = iSpeed;
	
	g_fVolume[iMusic] = fVolume;
	
	strcopy(g_sMusicPath[iMusic], sizeof(g_sMusicPath[]), sMusicPath);
	
	KSB_SetOwner(iClient, iMusic);
	
	KSB_SetSolid(iMusic, true);
	
	KSB_SetRenderFX(iMusic, RENDERFX_NONE);
	
	SDKHook(iMusic, SDKHook_Use, Hook_MusicUse);
	
	if(bStart)
	{
		AcceptEntityInput(iMusic, "Use", iClient);
	}
	
	return iMusic;
}

public int Native_SpawnSound(Handle hPlugin, int iNumParams)
{
	char sSound[PLATFORM_MAX_PATH];
	float fAngles[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4], iSpeed = GetNativeCell(3);
	
	GetNativeString(2, sSound, sizeof(sSound));
	
	GetNativeArray(4, fAngles, 3);
	GetNativeArray(5, fOrigin, 3);
	
	iColor[0] = GetNativeCell(6);
	iColor[1] = GetNativeCell(7);
	iColor[2] = GetNativeCell(8);
	iColor[3] = GetNativeCell(9);
	
	int iSound = CreateEntityByName("prop_physics_override");
	
	if (iSound == -1)
	return -1;
	
	PrecacheModel("models/props_junk/popcan01a.mdl");
	
	DispatchKeyValue(iSound, "model", "models/props_junk/popcan01a.mdl");
	DispatchKeyValue(iSound, "classname", "cel_sound");
	DispatchKeyValue(iSound, "spawnflags", "256");
	
	TeleportEntity(iSound, fOrigin, fAngles, NULL_VECTOR);
	
	DispatchSpawn(iSound);
	
	KSB_AddToCelCount(iClient);
	
	KSB_SetColor(iSound, iColor[0], iColor[1], iColor[2], iColor[3]);
	
	KSB_SetRainbow(iSound, false);
	
	KSB_SetEntity(iSound, true);
	
	KSB_SetMotion(iSound, false);
	
	strcopy(g_sSoundPath[iSound], sizeof(g_sSoundPath[]), sSound);
	
	g_iSpeed[iSound] = iSpeed;
	
	KSB_SetOwner(iClient, iSound);
	
	KSB_SetSolid(iSound, true);
	
	KSB_SetRenderFX(iSound, RENDERFX_NONE);
	
	SDKHook(iSound, SDKHook_Use, Hook_SoundUse);
	
	return iSound;
}

//Hooks:
public void Hook_MusicUse(int iEntity, int iActivator, int iCaller, UseType utType, float fValue)
{
	if(g_bMusicActive[iEntity])
	{
		StopSound(iEntity, SNDCHAN_AUTO, g_sMusicPath[iEntity]);
		
		if(g_bLooping[iEntity])
		{
			g_hMusicLoop[iEntity].Close();
		}else{
			g_hResetMusic[iEntity].Close();
		}
		
		g_bMusicActive[iEntity] = false;
	}else{
		EmitSoundToAll(g_sMusicPath[iEntity], iEntity, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, g_fVolume[iEntity], KSB_GetSoundSpeed(iEntity));
		
		if(g_bLooping[iEntity])
		{
			g_hMusicLoop[iEntity] = CreateTimer(KSB_GetMusicLoopTime(iEntity), Timer_LoopMusic, iEntity, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
		}else{
			g_hResetMusic[iEntity] = CreateTimer(KSB_GetMusicLoopTime(iEntity) + 0.2, Timer_ResetMusic, iEntity, TIMER_FLAG_NO_MAPCHANGE);
		}
		
		g_bMusicActive[iEntity] = true;
	}
}

public void Hook_SoundUse(int iEntity, int iActivator, int iCaller, UseType utType, float fValue)
{
	EmitSoundToAll(g_sSoundPath[iEntity], iEntity, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, 0.9, KSB_GetSoundSpeed(iEntity));
}

//Timers:
public Action Timer_LoopMusic(Handle hTimer, any iEntity)
{
	if(g_bMusicActive[iEntity] && g_bLooping[iEntity])
	{
		StopSound(iEntity, SNDCHAN_AUTO, g_sMusicPath[iEntity]);
		
		EmitSoundToAll(g_sMusicPath[iEntity], iEntity, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, g_fVolume[iEntity], KSB_GetSoundSpeed(iEntity));
	}
	
	return Plugin_Continue;
}

public Action Timer_ResetMusic(Handle hTimer, any iEntity)
{
	g_bMusicActive[iEntity] = false;
	
	return Plugin_Continue;
}
