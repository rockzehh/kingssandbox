#pragma semicolon 1

#include <ksb>

#pragma newdecls required

ArrayList g_alCommands;

bool g_bHudEnable;
bool g_bHudLeft[MAXPLAYERS + 1];

ConVar g_cvHudEnable;

Handle g_hCommandTimer;
Handle g_hHudTimer;

int g_iClientColor[MAXPLAYERS + 1][4];

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	CreateNative("KSB_ChooseHudColor", Native_ChooseHudColor);
	CreateNative("KSB_GetHudColor", Native_GetHudColor);
	CreateNative("KSB_SendHudMessage", Native_SendHudMessage);
	CreateNative("KSB_SetHudColor", Native_SetHudColor);
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox: Player HUD",
	author = KSB_AUTHOR,
	description = "Creates and controls the custom player hud.",
	version = KSB_VERSION,
	url = KSB_URL
};

public void OnPluginStart()
{
	LoadTranslations("ksb.phrases");
	
	g_cvHudEnable = CreateConVar("ksb_show_hud", "1", "Shows/hides the hud for all players.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	
	g_cvHudEnable.AddChangeHook(CMHud_OnConVarChanged);
	
	g_bHudEnable = view_as<bool>(g_cvHudEnable.IntValue);
	
	AutoExecConfig(true, "ksb.hud");
	
	AddCommandListener(Handle_Chat, "say");
	AddCommandListener(Handle_Chat, "say_team");
	
	RegConsoleCmd("v_switch", Command_Switch, "King's Sandbox: Switches the side the hud is on the screen.");
}

public void OnMapStart()
{
	g_hCommandTimer = CreateTimer(0.1, Timer_CommandHUD, _, TIMER_REPEAT);
	g_hHudTimer = CreateTimer(0.1, Timer_HUD, _, TIMER_REPEAT);
	
	g_alCommands = new ArrayList(6);
}

public void OnMapEnd()
{
	CloseHandle(g_hCommandTimer);
	CloseHandle(g_hHudTimer);
	
	g_alCommands.Clear();
	
	g_alCommands.Close();
}

public void OnClientPutInServer(int iClient)
{
	if(KSB_GetClientSettingInt(iClient, "hud-pos-left") != -1)
	{
		g_bHudLeft[iClient] = view_as<bool>(KSB_GetClientSettingInt(iClient, "hud-pos-left"));
	}else{
		KSB_SetClientSettingInt(iClient, "hud-pos-left", 0);
	}
}

public void OnClientDisconnect(int iClient)
{
	KSB_SetClientSettingInt(iClient, "hud-pos-left", view_as<int>(g_bHudLeft[iClient]));
}

public void CMHud_OnConVarChanged(ConVar cvConVar, const char[] sOldValue, const char[] sNewValue)
{
	if (cvConVar == g_cvHudEnable)
	{
		g_bHudEnable = view_as<bool>(g_cvHudEnable.IntValue);
	}
}

public Action Handle_Chat(int iClient, char[] sCommand, int iArgs)
{
	char sRealCommand[MAX_MESSAGE_LENGTH];
	
	GetCmdArgString(sRealCommand, sizeof(sRealCommand));
	
	StripQuotes(sRealCommand);
	
	if (sRealCommand[0] == '!')
	{
		g_alCommands.PushString(sRealCommand);
		
		if(g_alCommands.Length >= 6)
		{
			g_alCommands.Erase(0);
		}
		
		return Plugin_Handled;
	}
	
	return Plugin_Continue;
}

public Action Command_Switch(int iClient, int iArgs)
{
	g_bHudLeft[iClient] = !g_bHudLeft[iClient];
	
	KSB_SetClientSettingInt(iClient, "hud-pos-left", view_as<int>(g_bHudLeft[iClient]));
	
	KSB_ReplyToCommand(iClient, "%t", "SwitchedHUD", g_bHudLeft[iClient] ? "left" : "right");
	
	return Plugin_Handled;
}

//Natives:
public int Native_ChooseHudColor(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	switch (GetRandomInt(0, 6))
	{
		case 0:
		{
			KSB_SetHudColor(iClient, 255, 0, 0, 255);
		}
		case 1:
		{
			KSB_SetHudColor(iClient, 255, 128, 0, 255);
		}
		case 2:
		{
			KSB_SetHudColor(iClient, 255, 255, 0, 255);
		}
		case 3:
		{
			KSB_SetHudColor(iClient, 0, 255, 0, 255);
		}
		case 4:
		{
			KSB_SetHudColor(iClient, 0, 0, 255, 255);
		}
		case 5:
		{
			KSB_SetHudColor(iClient, 255, 0, 255, 255);
		}
		case 6:
		{
			KSB_SetHudColor(iClient, 128, 0, 255, 255);
		}
	}
	
	return true;
}

public int Native_GetHudColor(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	SetNativeArray(2, g_iClientColor[iClient], 4);
	
	return true;
}

public int Native_SendHudMessage(Handle hPlugin, int iNumParams)
{
	char sMessage[MAX_MESSAGE_LENGTH];
	float fFadeIn = view_as<float>(GetNativeCell(10)), fFadeOut = view_as<float>(GetNativeCell(11)), fFxTime = view_as<float>(GetNativeCell(13)),
	fHoldTime = view_as<float>(GetNativeCell(12)), fX = view_as<float>(GetNativeCell(3)), fY = view_as<float>(GetNativeCell(4));
	int iA = GetNativeCell(8), iB = GetNativeCell(7), iChannel = GetNativeCell(2), iClient = GetNativeCell(1),
	iEffect = GetNativeCell(9), iG = GetNativeCell(6), iR = GetNativeCell(5);
	
	GetNativeString(14, sMessage, sizeof(sMessage));
	
	Handle hHudMessage = (iClient != -1) ? StartMessageOne("HudMsg", iClient) : StartMessageAll("HudMsg");
	
	if (hHudMessage != INVALID_HANDLE)
	{
		BfWriteByte(hHudMessage, iChannel);
		
		BfWriteFloat(hHudMessage, fX);
		BfWriteFloat(hHudMessage, fY);
		
		BfWriteByte(hHudMessage, iR);
		BfWriteByte(hHudMessage, iG);
		BfWriteByte(hHudMessage, iB);
		BfWriteByte(hHudMessage, iA);
		BfWriteByte(hHudMessage, iR);
		BfWriteByte(hHudMessage, iG);
		BfWriteByte(hHudMessage, iB);
		BfWriteByte(hHudMessage, iA);
		BfWriteByte(hHudMessage, iEffect);
		
		BfWriteFloat(hHudMessage, fFadeIn);
		BfWriteFloat(hHudMessage, fFadeOut);
		BfWriteFloat(hHudMessage, fHoldTime);
		BfWriteFloat(hHudMessage, fFxTime);
		
		BfWriteString(hHudMessage, sMessage);
		
		EndMessage();
	}
	
	return true;
}

public int Native_SetHudColor(Handle hPlugin, int iNumParams)
{
	int iA = GetNativeCell(5), iB = GetNativeCell(4), iClient = GetNativeCell(1), iG = GetNativeCell(3), iR = GetNativeCell(2);
	
	g_iClientColor[iClient][0] = iR;
	g_iClientColor[iClient][1] = iG;
	g_iClientColor[iClient][2] = iB;
	g_iClientColor[iClient][3] = iA;
	
	return true;
}

//Timers:
public Action Timer_CommandHUD(Handle hTimer)
{
	char sCommands[5][MAX_MESSAGE_LENGTH], sMessage[MAX_MESSAGE_LENGTH];
	
	if (g_bHudEnable)
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (KSB_IsPlayer(i))
			{
				if(g_alCommands.Length >= 1) g_alCommands.GetString(0, sCommands[0], sizeof(sCommands[]));
				if(g_alCommands.Length >= 2) g_alCommands.GetString(1, sCommands[1], sizeof(sCommands[]));
				if(g_alCommands.Length >= 3) g_alCommands.GetString(2, sCommands[2], sizeof(sCommands[]));
				if(g_alCommands.Length >= 4) g_alCommands.GetString(3, sCommands[3], sizeof(sCommands[]));
				if(g_alCommands.Length >= 5) g_alCommands.GetString(4, sCommands[4], sizeof(sCommands[]));
				
				Format(sMessage, sizeof(sMessage), "%s\n%s\n%s\n%s\n%s", sCommands[0], sCommands[1], sCommands[2], sCommands[3], sCommands[4]);
				
				KSB_SendHudMessage(i, 3, 3.010, 0.0, 255, 128, 0, 255, 0, 0.6, 0.01, 0.2, 0.01, sMessage);
			}
		}
	}
	
	return Plugin_Continue;
}

public Action Timer_HUD(Handle hTimer)
{
	char sCelBuffer[64], sCelBufferArray[2][64], sHUDMessage[MAX_MESSAGE_LENGTH], sPropName[64];
	float fCrosshairOrigin[3];
	int iEntity, iHUDColor[4], iLandOwner;
	
	if (g_bHudEnable)
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (KSB_IsPlayer(i))
			{
				iEntity = KSB_GetClientAimTarget(i);
				
				if (iEntity != -1)
				{
					if (KSB_CheckEntityCatagory(iEntity, ENTCATAGORY_BIT)) {
						if(KSB_GetEntityType(iEntity) == ENTTYPE_AMMO)
						{
							KSB_GetAmmoTypeName(KSB_GetAmmoType(iEntity), sCelBuffer, sizeof(sCelBuffer));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Ammo: %s", sCelBuffer);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nAmmo: %s", KSB_GetOwner(iEntity), sCelBuffer);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}else if(KSB_GetEntityType(iEntity) == ENTTYPE_AMMOCRATE)
						{
							KSB_GetAmmoCrateTypeName(KSB_GetAmmoCrateType(iEntity), sCelBuffer, sizeof(sCelBuffer));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Ammocrate: %s", sCelBuffer);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nAmmocrate: %s", KSB_GetOwner(iEntity), sCelBuffer);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}else if(KSB_GetEntityType(iEntity) == ENTTYPE_CHARGER)
						{
							KSB_GetChargerTypeName(KSB_GetChargerType(iEntity), sCelBuffer, sizeof(sCelBuffer));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Charger: %s", sCelBuffer);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCharger: %s", KSB_GetOwner(iEntity), sCelBuffer);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}else if(KSB_GetEntityType(iEntity) == ENTTYPE_TRIGGER)
						{
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Cel: %s", "trigger");
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCel: %s", KSB_GetOwner(iEntity), "trigger");
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}else if(KSB_GetEntityType(iEntity) == ENTTYPE_WEAPONSPWNER)
						{
							KSB_GetWeaponTypeName(KSB_GetWeaponType(iEntity), sCelBuffer, sizeof(sCelBuffer));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Weapon: %s", sCelBuffer);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nWeapon: %s", KSB_GetOwner(iEntity), sCelBuffer);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}else{
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Cel: %s", "bit");
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCel: %s", KSB_GetOwner(iEntity), "bit");
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}
					}else if (KSB_CheckEntityCatagory(iEntity, ENTCATAGORY_PROP))
					{
						KSB_GetPropName(iEntity, sPropName, sizeof(sPropName));
						
						if (KSB_CheckOwner(i, iEntity))
						{
							Format(sHUDMessage, sizeof(sHUDMessage), "Prop: %s", sPropName);
							
							KSB_GetHudColor(i, iHUDColor);
						} else {
							Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nProp: %s", KSB_GetOwner(iEntity), sPropName);
							
							KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
						}
					} else if (KSB_CheckEntityCatagory(iEntity, ENTCATAGORY_CEL)) {
						if (KSB_GetEntityType(iEntity) == ENTTYPE_EFFECT)
						{
							KSB_GetEffectTypeName(KSB_GetEffectType(iEntity), sPropName, sizeof(sPropName));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Effect: %s", sPropName);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nEffect: %s", KSB_GetOwner(iEntity), sPropName);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						} else if (KSB_GetEntityType(iEntity) == ENTTYPE_INTERNET)
						{
							KSB_GetInternetURL(iEntity, sPropName, sizeof(sPropName));
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Cel: Internet\nURL: '%s'", sPropName);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCel: Internet\nURL: '%s'", KSB_GetOwner(iEntity), sPropName);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						} else {
							KSB_GetEntityTypeName(KSB_GetEntityType(iEntity), sCelBuffer, sizeof(sCelBuffer));
							
							ExplodeString(sCelBuffer, " ", sCelBufferArray, 2, 128, true);
							
							strcopy(sPropName, sizeof(sPropName), sCelBufferArray[0]);
							
							if (KSB_CheckOwner(i, iEntity))
							{
								Format(sHUDMessage, sizeof(sHUDMessage), "Cel: %s", sPropName);
								
								KSB_GetHudColor(i, iHUDColor);
							} else {
								Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCel: %s", KSB_GetOwner(iEntity), sPropName);
								
								KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
							}
						}
						
					} else if (KSB_CheckEntityCatagory(iEntity, ENTCATAGORY_UNKNOWN)) {
						if (KSB_CheckOwner(i, iEntity))
						{
							Format(sHUDMessage, sizeof(sHUDMessage), "Cel: %s", "???");
							
							KSB_GetHudColor(i, iHUDColor);
						} else {
							Format(sHUDMessage, sizeof(sHUDMessage), "Owner: %N\nCel: %s", KSB_GetOwner(iEntity), "???");
							
							KSB_GetHudColor(KSB_GetOwner(iEntity), iHUDColor);
						}
					}else if (KSB_IsPlayer(iEntity)) {
						Format(sHUDMessage, sizeof(sHUDMessage), "%N\nSpawned: %d", iEntity, KSB_GetCombinedCount(iEntity));
						
						KSB_GetHudColor(iEntity, iHUDColor);
					}
				} else if(KSB_IsClientCrosshairInLand(i)){
					KSB_GetCrosshairHitOrigin(i, fCrosshairOrigin);
					
					iLandOwner = KSB_GetLandOwnerFromPosition(fCrosshairOrigin);
					
					if(iLandOwner != -1 && iLandOwner != i)
					{
						Format(sHUDMessage, sizeof(sHUDMessage), "Land: %N", iLandOwner);
						
						KSB_GetHudColor(iLandOwner, iHUDColor);
					}else{
						Format(sHUDMessage, sizeof(sHUDMessage), "Spawned: %d", KSB_GetCombinedCount(i));
						
						KSB_GetHudColor(i, iHUDColor);
					}
				}else{
					Format(sHUDMessage, sizeof(sHUDMessage), "Spawned: %d", KSB_GetCombinedCount(i));
					
					KSB_GetHudColor(i, iHUDColor);
				}
				
				KSB_SendHudMessage(i, 1, g_bHudLeft[i] ? -2.010 : 2.010, (g_bHudLeft[i] && FindConVar("mp_teamplay").BoolValue) ? -0.170 : -0.110, iHUDColor[0], iHUDColor[1], iHUDColor[2], iHUDColor[3], 0, 0.6, 0.01, 0.2, 0.01, sHUDMessage);
			}
		}
	}
	
	return Plugin_Continue;
}
