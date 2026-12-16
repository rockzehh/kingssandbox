#pragma semicolon 1

#include <ksb>

#pragma newdecls required

bool g_bLate;

public APLRes AskPluginLoad2(Handle hMyself, bool bLate, char[] sError, int iErr_max)
{
	//CreateNative("KSB_", Native_);
	
	g_bLate = bLate;
	
	return APLRes_Success;
}

public Plugin myinfo =
{
	name = "King's Sandbox: ",
	author = KSB_AUTHOR,
	description = "",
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
	
}

public void OnClientDisconnect(int iClient)
{
	
}
