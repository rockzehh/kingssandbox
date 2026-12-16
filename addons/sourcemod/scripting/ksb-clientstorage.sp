#pragma semicolon 1

#include <ksb>

#pragma newdecls required

bool g_bLate;

char g_sClientSettings[MAXPLAYERS + 1][PLATFORM_MAX_PATH];

KeyValues g_kvClientSettings[MAXPLAYERS + 1];

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	CreateNative("KSB_CreateClientSettings", Native_CreateClientSettings);
	CreateNative("KSB_GetClientSettingFloat", Native_GetClientSettingFloat);
	CreateNative("KSB_GetClientSettingInt", Native_GetClientSettingInt);
	CreateNative("KSB_GetClientSettingString", Native_GetClientSettingString);
	CreateNative("KSB_SetClientSettingFloat", Native_SetClientSettingFloat);
	CreateNative("KSB_SetClientSettingInt", Native_SetClientSettingInt);
	CreateNative("KSB_SetClientSettingString", Native_SetClientSettingString);
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox: Client Storage",
	author = KSB_AUTHOR,
	description = "Handles all client storage, excluding save/loading.",
	version = KSB_VERSION,
	url = KSB_URL
};

public void OnPluginStart()
{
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
}

public void OnClientPutInServer(int iClient)
{
	char sAuthID[64];
	
	KSB_GetAuthID(iClient, sAuthID, sizeof(sAuthID));
	
	BuildPath(Path_SM, g_sClientSettings[iClient], sizeof(g_sClientSettings[]), "data/ksb/users/%s/settings.txt", sAuthID);
	if (!FileExists(g_sClientSettings[iClient]))
	{
		KSB_CreateClientSettings(iClient);
	}
}

public void OnClientDisconnect(int iClient)
{
	
}

//Natives:
public any Native_CheckClientSetting(Handle hPlugin, int iNumParams)
{
	char sSetting[64];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings");
	
	bool bHasSetting = view_as<bool>(g_kvClientSettings[iClient].GetNum(sSetting, 0));
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].Close();
	
	return bHasSetting;
}

public void Native_CreateClientSettings(Handle hPlugin, int iNumParams)
{
	int iClient = GetNativeCell(1);
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].ExportToFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].Close();
}

public any Native_GetClientSettingFloat(Handle hPlugin, int iNumParams)
{
	char sSetting[64];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	float fValue = g_kvClientSettings[iClient].GetFloat(sSetting, 0.0);
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].Close();
	
	return fValue;
}

public int Native_GetClientSettingInt(Handle hPlugin, int iNumParams)
{
	char sSetting[64];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	int iValue = g_kvClientSettings[iClient].GetNum(sSetting, -1);
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].Close();
	
	return iValue;
}

public void Native_GetClientSettingString(Handle hPlugin, int iNumParams)
{
	char sSetting[64], sValue[128];
	int iClient = GetNativeCell(1), iMaxLength = GetNativeCell(4);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	g_kvClientSettings[iClient].GetString(sSetting, sValue, iMaxLength, "none");
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].Close();
	
	SetNativeString(3, sValue, iMaxLength);
}

public void Native_SetClientSettingFloat(Handle hPlugin, int iNumParams)
{
	char sSetting[64];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	g_kvClientSettings[iClient].SetFloat(sSetting, GetNativeCell(3));
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].ExportToFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].Close();
}

public void Native_SetClientSettingInt(Handle hPlugin, int iNumParams)
{
	char sSetting[64];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	g_kvClientSettings[iClient].SetNum(sSetting, GetNativeCell(3));
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].ExportToFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].Close();
}

public void Native_SetClientSettingString(Handle hPlugin, int iNumParams)
{
	char sSetting[64], sValue[128];
	int iClient = GetNativeCell(1);
	
	GetNativeString(2, sSetting, sizeof(sSetting));
	GetNativeString(3, sValue, sizeof(sValue));
	
	g_kvClientSettings[iClient] = new KeyValues("Vault");
	
	g_kvClientSettings[iClient].ImportFromFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].JumpToKey("Settings", true);
	
	g_kvClientSettings[iClient].SetString(sSetting, sValue);
	
	g_kvClientSettings[iClient].Rewind();
	
	g_kvClientSettings[iClient].ExportToFile(g_sClientSettings[iClient]);
	
	g_kvClientSettings[iClient].Close();
}
