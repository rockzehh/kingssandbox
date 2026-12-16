#pragma semicolon 1

#include <ksb>

#pragma newdecls required

bool g_bLate;

float g_fCrosshairOrigin[MAXPLAYERS + 1][3];

char g_sSaveOverrideName[MAXPLAYERS + 1][96];
int g_iSaveOverride[MAXPLAYERS + 1];

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	CreateNative("KSB_LoadBuild", Native_LoadBuild);
	CreateNative("KSB_SaveBuild", Native_SaveBuild);
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox: Build Saving System",
	author = KSB_AUTHOR,
	description = "Handles saving/loading of client buildings.",
	version = KSB_VERSION,
	url = KSB_URL
};

public void OnPluginStart()
{
	LoadTranslations("ksb.phrases");
	
	if (g_bLate)
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsClientInGame(i) && IsClientAuthorized(i))
			{
				OnClientPutInServer(i);
			}
		}
	}
	
	RegConsoleCmd("v_load", Command_LoadBuild, "King's Sandbox: Loads entities from a save file.");
	RegConsoleCmd("v_save", Command_SaveBuild, "King's Sandbox: Saves all server entities that are in your land.");
}

public void OnClientDisconnect(int iClient)
{
	g_iSaveOverride[iClient] = 0;
	g_sSaveOverrideName[iClient][0] = '\0';
}

public void OnClientPutInServer(int iClient)
{
	g_iSaveOverride[iClient] = 0;
	g_sSaveOverrideName[iClient][0] = '\0';
	
	char sAuthID[64], sPath[PLATFORM_MAX_PATH];
	
	KSB_ChooseHudColor(iClient);
	
	KSB_GetAuthID(iClient, sAuthID, sizeof(sAuthID));
	
	BuildPath(Path_SM, sPath, sizeof(sPath), "data/ksb/users/%s/saves", sAuthID);
	if (!DirExists(sPath))
	{
		CreateDirectory(sPath, 511);
	}
}

public Action Command_LoadBuild(int iClient, int iArgs)
{
	char sSaveName[64];
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_LoadBuild");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sSaveName, sizeof(sSaveName));
	
	KSB_LoadBuild(iClient, sSaveName);
	
	return Plugin_Handled;
}

public Action Command_SaveBuild(int iClient, int iArgs)
{
	char sSaveName[64];
	
	if (iArgs < 1)
	{
		KSB_ReplyToCommand(iClient, "%t", "CMD_SaveBuild");
		return Plugin_Handled;
	}
	
	GetCmdArg(1, sSaveName, sizeof(sSaveName));
	
	KSB_SaveBuild(iClient, sSaveName);
	
	return Plugin_Handled;
}

public int Native_LoadBuild(Handle hPlugin, int iNumParams)
{
	char sAuthID[64], sBuffer[3][PLATFORM_MAX_PATH], sFile[PLATFORM_MAX_PATH], sPropName[64], sRelPath[PLATFORM_MAX_PATH], sSaveName[96], sTemp[256];
	float fEnt[2][3], fOrigin[3];
	
	int iClient = GetNativeCell(1), iProp = -1;
	
	GetNativeString(2, sSaveName, sizeof(sSaveName));
	
	if (!KSB_IsValidSaveName(sSaveName))
	{
		KSB_ReplyToCommand(iClient, "%t", "InvalidSaveName");
		
		return false;
	}
	
	KSB_GetAuthID(iClient, sAuthID, sizeof(sAuthID));
	
	KSB_GetCrosshairHitOrigin(iClient, g_fCrosshairOrigin[iClient]);
	
	Format(sRelPath, sizeof(sRelPath), "data/ksb/users/%s/saves/%s.txt", sAuthID, sSaveName);
	
	BuildPath(Path_SM, sFile, sizeof(sFile), "%s", sRelPath);
	
	KeyValues kvLoadBuild = new KeyValues("Vault");
	
	if(kvLoadBuild.ImportFromFile(sFile))
	{
		if (kvLoadBuild.GotoFirstSubKey())
		{
			do
			{
				iProp = -1;
				
				fEnt[0][0] = kvLoadBuild.GetFloat("a1");
				fEnt[0][1] = kvLoadBuild.GetFloat("a2");
				fEnt[0][2] = kvLoadBuild.GetFloat("a3");
				
				fEnt[1][0] = kvLoadBuild.GetFloat("o1");
				fEnt[1][1] = kvLoadBuild.GetFloat("o2");
				fEnt[1][2] = kvLoadBuild.GetFloat("o3");
				
				fOrigin[0] = fEnt[1][0] + g_fCrosshairOrigin[iClient][0];
				fOrigin[1] = fEnt[1][1] + g_fCrosshairOrigin[iClient][1];
				fOrigin[2] = fEnt[1][2] + g_fCrosshairOrigin[iClient][2];
				
				kvLoadBuild.GetString("classname", sBuffer[0], sizeof(sBuffer[]));
				kvLoadBuild.GetString("targetname", sBuffer[1], sizeof(sBuffer[]));
				kvLoadBuild.GetString("model", sBuffer[2], sizeof(sBuffer[]));
				
				EntityType etType = view_as<EntityType>(kvLoadBuild.GetNum("entitytype"));
				
				switch(etType)
				{
					case ENTTYPE_CYCLER:
					{
						kvLoadBuild.GetString("propname", sPropName, sizeof(sPropName));
						
						iProp = KSB_SpawnProp(iClient, sPropName, "cycler", sBuffer[2], fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
						
						Entity_SetAnimSequence(iProp, kvLoadBuild.GetNum("animsequence"));
					}
					case ENTTYPE_DOOR:
					{
						iProp = KSB_SpawnDoor(iClient, 1, fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_DYNAMIC:
					{
						kvLoadBuild.GetString("propname", sPropName, sizeof(sPropName));
						
						iProp = KSB_SpawnProp(iClient, sPropName, "prop_physics_override", sBuffer[2], fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_EFFECT:
					{
						iProp = KSB_SpawnEffect(iClient, fOrigin, view_as<EffectType>(kvLoadBuild.GetNum("effecttype")), view_as<bool>(kvLoadBuild.GetNum("effectenabled")), kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_INTERNET:
					{
						char sURL[PLATFORM_MAX_PATH];
						
						kvLoadBuild.GetString("interneturl", sURL, sizeof(sURL));
						
						iProp = KSB_SpawnInternet(iClient, sURL, fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_LADDER:
					{
						iProp = KSB_SpawnLadder(iClient, sBuffer[2], fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_LIGHT:
					{
						iProp = KSB_SpawnLight(iClient, fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_PHYSICS:
					{
						kvLoadBuild.GetString("propname", sPropName, sizeof(sPropName));
						
						iProp = KSB_SpawnProp(iClient, sPropName, "prop_physics_override", sBuffer[2], fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
						
						KSB_SetBreakable(iProp, view_as<bool>(kvLoadBuild.GetNum("breakable")));
					}
					case ENTTYPE_AMMO:
					{
						iProp = KSB_SpawnAmmoBit(iClient, view_as<AmmoBitType>(kvLoadBuild.GetNum("ammobittype")), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_AMMOCRATE:
					{
						iProp = KSB_SpawnAmmoCrate(iClient, view_as<AmmoCrateType>(kvLoadBuild.GetNum("ammocratetype")), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_CHARGER:
					{
						iProp = KSB_SpawnCharger(iClient, view_as<ChargerType>(kvLoadBuild.GetNum("chargertype")), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_WEAPONSPWNER:
					{
						iProp = KSB_SpawnWeaponBit(iClient, view_as<WeaponBitType>(kvLoadBuild.GetNum("weaponbittype")), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_MUSIC:
					{
						kvLoadBuild.GetString("musicpath", sTemp, sizeof(sTemp));
						iProp = KSB_SpawnMusic(iClient, sTemp, view_as<bool>(kvLoadBuild.GetNum("loop")), kvLoadBuild.GetFloat("looptime"), view_as<bool>(kvLoadBuild.GetNum("start")), kvLoadBuild.GetFloat("volume"), kvLoadBuild.GetNum("speed"), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_SOUND:
					{
						kvLoadBuild.GetString("soundpath", sTemp, sizeof(sTemp));
						iProp = KSB_SpawnSound(iClient, sTemp, kvLoadBuild.GetNum("speed"), fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_TRIGGER:
					{
						iProp = KSB_SpawnButton(iClient, fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
					case ENTTYPE_UNKNOWN:
					{
						kvLoadBuild.GetString("propname", sPropName, sizeof(sPropName));
						
						iProp = KSB_SpawnProp(iClient, sPropName, "prop_physics_override", sBuffer[2], fEnt[0], fOrigin, kvLoadBuild.GetNum("c1"), kvLoadBuild.GetNum("c2"), kvLoadBuild.GetNum("c3"), kvLoadBuild.GetNum("c4"));
					}
				}
				
				if (iProp == -1)
				{
					continue;
				}
				
				Entity_SetName(iProp, sBuffer[1]);
				KSB_SetEntity(iProp, true);
				Entity_SetSpawnFlags(iProp, kvLoadBuild.GetNum("spawnflags"));
				Entity_SetSkin(iProp, kvLoadBuild.GetNum("skin"));
				KSB_SetMotion(iProp, view_as<bool>(kvLoadBuild.GetNum("motion")));
				KSB_SetSolid(iProp, view_as<bool>(kvLoadBuild.GetNum("solid")));
				KSB_SetRenderFX(iProp, view_as<RenderFx>(kvLoadBuild.GetNum("renderfx")));
				KSB_SetOwner(iClient, iProp);
				
				KSB_SetColorFade(iProp, view_as<bool>(kvLoadBuild.GetNum("colorfading")), kvLoadBuild.GetNum("fc1-1"), kvLoadBuild.GetNum("fc1-2"), kvLoadBuild.GetNum("fc1-3"), kvLoadBuild.GetNum("fc2-1"), kvLoadBuild.GetNum("fc2-2"), kvLoadBuild.GetNum("fc2-3"));
				KSB_SetRainbow(iProp, view_as<bool>(kvLoadBuild.GetNum("colorrainbow")));
			}
			
			while (kvLoadBuild.GotoNextKey());
		}
		
		if(!kvLoadBuild.GotoNextKey())
		{
			kvLoadBuild.Close();	
		}
		
		iProp = -1;
		
		KSB_ReplyToCommand(iClient, "%t", "LoadedBuild", sSaveName);
		
		return true;
	}else{
		kvLoadBuild.Close();
		
		KSB_ReplyToCommand(iClient, "%t", "SaveDoesntExist", sSaveName);
		
		return false;
	}
}

//Natives:
public int Native_SaveBuild(Handle hPlugin, int iNumParams)
{
	bool bPropOutside = false;
	char sAuthID[64], sBuffer[3][PLATFORM_MAX_PATH], sFile[2][PLATFORM_MAX_PATH], sPropName[64], sRelPath[PLATFORM_MAX_PATH], sSaveName[96], sCount[32];
	float fEnt[2][3], fLandPos[2][3], fMiddle[3], fOrigin[3];
	int iClient = GetNativeCell(1), iColor[4], iCount = 0, iFadeColor[2][3], iLand;
	
	GetNativeString(2, sSaveName, sizeof(sSaveName));
	
	if (!KSB_IsValidSaveName(sSaveName))
	{
		KSB_ReplyToCommand(iClient, "%t", "InvalidSaveName");
		
		return false;
	}
	
	KSB_GetLandPositions(iClient, 1, fLandPos[0]);
	KSB_GetLandPositions(iClient, 4, fLandPos[1]);
	
	if(fLandPos[0][0] == 0.0 && fLandPos[0][1] == 0.0 && fLandPos[0][2] == 0.0 && fLandPos[1][0] == 0.0 && fLandPos[1][1] == 0.0 && fLandPos[1][2] == 0.0)
	{
		KSB_ReplyToCommand(iClient, "%t", "PropsWontSave");
		KSB_ReplyToCommand(iClient, "%t", "SetUpLandArea");
		
		return false;
	}
	
	KSB_GetAuthID(iClient, sAuthID, sizeof(sAuthID));
	
	Format(sRelPath, sizeof(sRelPath), "data/ksb/users/%s/saves/%s.txt", sAuthID, sSaveName);
	
	BuildPath(Path_SM, sFile[0], sizeof(sFile[]), "%s", sRelPath);
	
	if (FileExists(sFile[0]))
	{
		if (g_iSaveOverride[iClient] == 1 && !StrEqual(g_sSaveOverrideName[iClient], sSaveName))
		{
			g_iSaveOverride[iClient] = 0;
		}
		
		switch(g_iSaveOverride[iClient])
		{
			case 0:
			{
				KSB_ReplyToCommand(iClient, "%t", "SaveOverriteWarning", sSaveName);
				KSB_ReplyToCommand(iClient, "%t", "SaveOverriteConfirm", sSaveName);
				
				g_iSaveOverride[iClient] = 1;
				strcopy(g_sSaveOverrideName[iClient], sizeof(g_sSaveOverrideName[]), sSaveName);
				
				return false;
			}
			
			case 1:
			{
				DeleteFile(sFile[0]);
				
				BuildPath(Path_SM, sFile[0], sizeof(sFile[]), "%s", sRelPath);
				
				g_iSaveOverride[iClient] = 0;
			}
		}
	}
	
	KSB_GetMiddleOfABox(fLandPos[0], fLandPos[1], fMiddle);
	
	fMiddle[2] = (fLandPos[0][2]);
	
	KeyValues kvSaveBuild = new KeyValues("Vault");
	
	kvSaveBuild.ImportFromFile(sFile[0]);
	
	for (int i = 0; i < GetMaxEntities(); i++)
	{
		if (KSB_CheckOwner(iClient, i))
		{
			if(KSB_IsEntityInLand(i))
			{
				iLand = KSB_GetLandOwnerFromEntity(i);
				
				if(iLand == iClient)
				{
					iCount++;
					
					IntToString(iCount, sCount, sizeof(sCount));
					
					Entity_GetRenderColor(i, iColor);
					KSB_GetFadeColor(i, iFadeColor[0], iFadeColor[1]);
					
					Entity_GetClassName(i, sBuffer[0], sizeof(sBuffer[]));
					Entity_GetName(i, sBuffer[1], sizeof(sBuffer[]));
					Entity_GetModel(i, sBuffer[2], sizeof(sBuffer[]));
					
					Entity_GetAbsAngles(i, fEnt[0]);
					
					Entity_GetAbsOrigin(i, fEnt[1]);
					
					fOrigin[0] = fEnt[1][0] - fMiddle[0];
					fOrigin[1] = fEnt[1][1] - fMiddle[1];
					fOrigin[2] = fEnt[1][2] - fMiddle[2];
					
					kvSaveBuild.JumpToKey(sCount, true);
					
					kvSaveBuild.SetNum("entitytype", view_as<int>(KSB_GetEntityType(i)));
					
					kvSaveBuild.SetString("classname", sBuffer[0]);
					kvSaveBuild.SetString("targetname", sBuffer[1]);
					kvSaveBuild.SetString("model", sBuffer[2]);
					
					kvSaveBuild.SetNum("spawnflags", Entity_GetSpawnFlags(i));
					kvSaveBuild.SetNum("skin", Entity_GetSkin(i));
					kvSaveBuild.SetNum("motion", view_as<int>(KSB_GetMotion(i)));
					kvSaveBuild.SetNum("renderfx", view_as<int>(KSB_GetRenderFX(i)));
					kvSaveBuild.SetNum("solid", view_as<int>(KSB_IsSolid(i)));
					
					kvSaveBuild.SetNum("c1", iColor[0]);
					kvSaveBuild.SetNum("c2", iColor[1]);
					kvSaveBuild.SetNum("c3", iColor[2]);
					kvSaveBuild.SetNum("c4", iColor[3]);
					
					kvSaveBuild.SetFloat("a1", fEnt[0][0]);
					kvSaveBuild.SetFloat("a2", fEnt[0][1]);
					kvSaveBuild.SetFloat("a3", fEnt[0][2]);
					
					kvSaveBuild.SetFloat("o1", fOrigin[0]);
					kvSaveBuild.SetFloat("o2", fOrigin[1]);
					kvSaveBuild.SetFloat("o3", fOrigin[2]);
					
					kvSaveBuild.SetNum("fc1-1", iFadeColor[0][0]);
					kvSaveBuild.SetNum("fc1-2", iFadeColor[0][1]);
					kvSaveBuild.SetNum("fc1-3", iFadeColor[0][2]);
					kvSaveBuild.SetNum("fc2-1", iFadeColor[1][0]);
					kvSaveBuild.SetNum("fc2-2", iFadeColor[1][1]);
					kvSaveBuild.SetNum("fc2-3", iFadeColor[1][2]);
					
					kvSaveBuild.SetNum("colorfading", view_as<int>(KSB_IsFading(i)));
					kvSaveBuild.SetNum("colorrainbow", view_as<int>(KSB_IsRainbow(i)));
					
					switch(KSB_GetEntityType(i))
					{
						case ENTTYPE_CYCLER:
						{
							KSB_GetPropName(i, sPropName, sizeof(sPropName));
							
							kvSaveBuild.SetString("propname", sPropName);
							
							kvSaveBuild.SetNum("animsequence", Entity_GetAnimSequence(i));
						}
						case ENTTYPE_DOOR:
						{
							fOrigin[2] -= 54;
							
							kvSaveBuild.SetFloat("o3", fOrigin[2]);
						}
						case ENTTYPE_DYNAMIC:
						{
							KSB_GetPropName(i, sPropName, sizeof(sPropName));
							
							kvSaveBuild.SetString("propname", sPropName);
						}
						case ENTTYPE_EFFECT:
						{
							kvSaveBuild.SetNum("effecttype", view_as<int>(KSB_GetEffectType(i)));
							kvSaveBuild.SetNum("effectenabled", view_as<int>(KSB_IsEffectActive(i)));
						}
						case ENTTYPE_INTERNET:
						{
							char sURL[PLATFORM_MAX_PATH];
							
							KSB_GetInternetURL(i, sURL, sizeof(sURL));
							
							kvSaveBuild.SetString("interneturl", sURL);
						}
						case ENTTYPE_PHYSICS:
						{
							KSB_GetPropName(i, sPropName, sizeof(sPropName));
							
							kvSaveBuild.SetString("propname", sPropName);
							kvSaveBuild.SetNum("breakable", view_as<int>(KSB_IsBreakable(i)));
						}
						case ENTTYPE_AMMO:
						{
							fEnt[0][1] -= 90;
							
							kvSaveBuild.SetFloat("a2", fEnt[0][1]);
							
							kvSaveBuild.SetNum("ammobittype", KSB_GetAmmoType(i));
						}
						case ENTTYPE_AMMOCRATE:
						{
							fEnt[0][1] -= 180;
							
							kvSaveBuild.SetFloat("a2", fEnt[0][1]);
							
							kvSaveBuild.SetNum("ammocratetype", KSB_GetAmmoCrateType(i));
						}
						case ENTTYPE_CHARGER:
						{
							fEnt[0][1] -= 180;
							
							kvSaveBuild.SetFloat("a2", fEnt[0][1]);
							
							kvSaveBuild.SetNum("chargertype", KSB_GetChargerType(i));
						}
						case ENTTYPE_WEAPONSPWNER:
						{
							fEnt[0][1] -= 90;
							
							kvSaveBuild.SetFloat("a2", fEnt[0][1]);
							
							kvSaveBuild.SetNum("weaponbittype", KSB_GetWeaponType(i));
						}
						case ENTTYPE_MUSIC:
						{
							char sMusicPath[PLATFORM_MAX_PATH];
							
							KSB_GetMusicPath(i, sMusicPath, sizeof(sMusicPath));
							
							fEnt[0][1] -= 180;
							
							kvSaveBuild.SetString("musicpath", sMusicPath);
							
							kvSaveBuild.SetNum("loop", view_as<int>(KSB_IsMusicLooping(i)));
							kvSaveBuild.SetNum("start", view_as<int>(KSB_IsMusicActive(i)));
							
							kvSaveBuild.SetFloat("looptime", KSB_GetMusicLoopTime(i));
							kvSaveBuild.SetFloat("volume", KSB_GetMusicVolume(i));
							
							kvSaveBuild.SetNum("speed", KSB_GetSoundSpeed(i));
						}
						case ENTTYPE_SOUND:
						{
							char sSoundPath[PLATFORM_MAX_PATH];
							
							KSB_GetMusicPath(i, sSoundPath, sizeof(sSoundPath));
							
							kvSaveBuild.SetString("soundpath", sSoundPath);
							
							kvSaveBuild.SetNum("speed", KSB_GetSoundSpeed(i));
						}
					}
					
					kvSaveBuild.Rewind();
				}
			}else{
				bPropOutside = true;
			}
		}
	}
	
	kvSaveBuild.ExportToFile(sFile[0]);
	
	kvSaveBuild.Close();
	
	g_iSaveOverride[iClient] = 0;
	
	if (bPropOutside)
	KSB_ReplyToCommand(iClient, "%t", "PropOutsideLand");
	
	KSB_ReplyToCommand(iClient, "%t", "SavedBuild", sSaveName);
	
	return true;
}

//Stocks:
bool KSB_IsValidSaveName(const char[] sSaveName)
{
	if (sSaveName[0] == '\0')
	{
		return false;
	}
	
	return (StrContains(sSaveName, "/") == -1 && StrContains(sSaveName, "\\") == -1 && StrContains(sSaveName, "%") == -1 && StrContains(sSaveName, ":") == -1 && StrContains(sSaveName, "..") == -1);
}
