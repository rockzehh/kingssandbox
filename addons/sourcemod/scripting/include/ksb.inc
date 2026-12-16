#if defined _ksb_included
#endinput
#endif
#define _ksb_included

#include <sdkhooks>
#include <sdktools>
#include <morecolors>
#include <sourcemod>
#include <smlib>
#include <studio_hdr>

enum EntityCatagory
{
	ENTCATAGORY_BIT = 0,
	ENTCATAGORY_CEL = 1,
	ENTCATAGORY_PROP = 2,
	ENTCATAGORY_UNKNOWN = 3,
};

enum EntityType
{
	ENTTYPE_AMMO = 0,
	ENTTYPE_AMMOCRATE = 1,
	ENTTYPE_BIT = 2,
	ENTTYPE_CHARGER = 3,
	ENTTYPE_CYCLER = 4,
	ENTTYPE_DOOR = 5,
	ENTTYPE_DYNAMIC = 6,
	ENTTYPE_EFFECT = 7,
	ENTTYPE_INTERNET = 8,
	ENTTYPE_LADDER = 9,
	ENTTYPE_LIGHT = 10,
	ENTTYPE_LINK = 11,
	ENTTYPE_MUSIC = 12,
	ENTTYPE_PHYSICS = 13,
	ENTTYPE_SOUND = 14,
	ENTTYPE_TRIGGER = 15,
	ENTTYPE_WEAPONSPWNER = 16,
	ENTTYPE_UNKNOWN = 17,
};

enum EffectType
{
	EFFECT_CORE = 0,
	EFFECT_EXPLOSION = 1,
	EFFECT_FIRE = 2,
	EFFECT_SHAKE = 3,
	EFFECT_SMOKESTACK = 4,
	EFFECT_SPOTLIGHT = 5,
	EFFECT_STEAM = 6,
	EFFECT_UNKNOWN = 7,
};

enum WeaponBitType
{
	WEPBIT_GRAVGUN = 0,
	WEPBIT_STUNSTICK = 1,
	WEPBIT_CROWBAR = 2,
	WEPBIT_PISTOL = 3,
	WEPBIT_MAGNUM = 4,
	WEPBIT_SMG = 5,
	WEPBIT_AR2 = 6,
	WEPBIT_SHOTGUN = 7,
	WEPBIT_CROSSBOW = 8,
	WEPBIT_GRENADE = 9,
	WEPBIT_RPG = 10,
	WEPBIT_SLAM = 11,
	WEPBIT_UNKNOWN = 12,
};

enum AmmoBitType
{
	AMMOBIT_PISTOL = 0,
	AMMOBIT_MAGNUM = 1,
	AMMOBIT_SMG = 2,
	AMMOBIT_AR2 = 3,
	AMMOBIT_SHOTGUN = 4,
	AMMOBIT_CROSSBOW = 5,
	AMMOBIT_RPG = 6,
	AMMOBIT_UNKNOWN = 7,
};

enum AmmoCrateType
{
	AMMOCRATEBIT_SMG = 1,
	AMMOCRATEBIT_AR2 = 2,
	AMMOCRATEBIT_RPG = 3,
	AMMOCRATEBIT_GRENADE = 5,
	AMMOCRATEBIT_CBALL = 8,
	AMMOCRATEBIT_UNKNOWN = 9,
};

enum ChargerType
{
	CHARGERBIT_HEALTH = 0,
	CHARGERBIT_SUIT = 1,
	CHARGERBIT_UNKNOWN = 2,
};

enum ControlTriggerType
{
	TRIGGERTYPE_BUTTON = 0,
	TRIGGERTYPE_STEP = 1,
};

#define KSB_AUTHOR "rockzehh"
#define KSB_URL "https://github.com/rockzehh/kingssandbox"
#define KSB_VERSION "2.0.0.0"
#define UPDATE_URL ""

#define MAXENTITIES 2048
#define PLAYER_CROWBAR_ATTACK_RADIUS 2.0
#define PLAYER_USE_RADIUS 80.0

float g_fDown[3] = { 90.0, 0.0, 0.0 };
float g_fUp[3] = { -90.0, 0.0, 0.0 };
float g_fZero[3] = { 0.0, 0.0, 0.0 };

//Colors:
int g_iBlue[4] =  { 0, 0, 255, 175 };
int g_iGray[4] =  { 255, 255, 255, 300 };
int g_iGreen[4] =  { 0, 255, 0, 175 };
int g_iOrange[4] =  { 255, 128, 0, 175 };
int g_iRed[4] =  { 255, 0, 0, 175 };
int g_iWhite[4] =  { 255, 255, 255, 175 };

//Forwards:
forward void KSB_OnCelSpawn(int iCel, int iOwner, EntityType etEntityType);
forward void KSB_OnEffectSpawn(int iEffect, int iOwner, EffectType etEffectType);
forward void KSB_OnEntityRemove(int iEntity, int iOwner, EntityCatagory ecEntityCatagory, EntityType etEntityType);
forward void KSB_OnPropSpawn(int iProp, int iOwner, EntityType etEntityType);

//Natives:
// ksb.sp
native void KSB_AddToBlacklist(char[] sAlias);
native void KSB_AddToCelCount(int iClient);
native void KSB_AddToPropCount(int iClient);
native void KSB_ChangeBeam(int iClient, int iEntity);
native bool KSB_CheckBlacklistDB(const char[] sAlias);
native bool KSB_CheckCelCount(int iClient);
native bool KSB_CheckPropCount(int iClient);
native bool KSB_CheckSpawnDB(const char[] sAlias, char[] sSpawnString, int iMaxLength);
native void KSB_DownloadClientFiles();
native char KSB_GetAuthID(int iClient, char[] sAuthID, int iMaxLength);
native int KSB_GetBeamMaterial();
native int KSB_GetCelCount(int iClient);
native int KSB_GetCelLimit();
native int KSB_GetClientAimTarget(int iClient);
native int KSB_GetCombinedCount(int iClient);
native float KSB_GetCrosshairHitOrigin(int iClient, float fCrosshairOrigin[3]);
native int KSB_GetHaloMaterial();
native int KSB_GetNoKill(int iClient);
native int KSB_GetPhysicsMaterial();
native int KSB_GetPropCount(int iClient);
native int KSB_GetPropLimit();
native bool KSB_IsPlayer(int iClient);
native void KSB_RemovalBeam(int iClient, int iEntity);
native void KSB_RemoveFromBlacklist(char[] sAlias);
native void KSB_SetAuthID(int iClient);
native void KSB_SetCelCount(int iClient, int iCount);
native void KSB_SetCelLimit(int iLimit);
native void KSB_SetNoKill(int iClient, bool bNoKill);
native void KSB_SetPlayer(int iClient, bool bPlayer);
native void KSB_SetPropCount(int iClient, int iCount);
native void KSB_SetPropLimit(int iLimit);
native int KSB_SpawnProp(int iClient, const char[] sAlias, const char[] sEntityType, const char[] sModel, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native void KSB_SubFromCelCount(int iClient);
native void KSB_SubFromPropCount(int iClient);

// ksb-bits.sp
native AmmoBitType KSB_GetAmmoType(int iEntity);
native AmmoBitType KSB_GetAmmoTypeFromName(char[] sAmmo);
native void KSB_GetAmmoTypeName(AmmoBitType abtType, const char[] sName, int iMaxLength);
native AmmoCrateType KSB_GetAmmoCrateType(int iEntity);
native AmmoCrateType KSB_GetAmmoCrateTypeFromName(char[] sAmmoCrate);
native void KSB_GetAmmoCrateTypeName(AmmoCrateType actType, const char[] sName, int iMaxLength);
native ChargerType KSB_GetChargerType(int iEntity);
native ChargerType KSB_GetChargerTypeFromName(char[] sCharger);
native void KSB_GetChargerTypeName(ChargerType ctType, const char[] sName, int iMaxLength);
native int KSB_GetTriggerType(iEntity);
native WeaponBitType KSB_GetWeaponType(int iEntity);
native WeaponBitType KSB_GetWeaponTypeFromName(char[] sWeapon);
native void KSB_GetWeaponTypeName(WeaponBitType wbtType, const char[] sName, int iMaxLength);
native bool KSB_IsTrigger(iEntity);
native int KSB_SpawnAmmoBit(int iClient, AmmoBitType abtType, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnAmmoCrate(int iClient, AmmoCrateType actType, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnButton(iClient, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnCharger(int iClient, ChargerType ctType, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnWeaponBit(int iClient, WeaponBitType wbtType, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native void KSB_TriggerEntity(int iClient, int iEntity);

// ksb-buildsaving.sp
native void KSB_LoadBuild(int iClient, const char[] sSaveName);
native void KSB_SaveBuild(int iClient, const char[] sSaveName);

// ksb-cels.sp
native bool KSB_CheckMusicDB(const char[] sMusic, char[] sMusicString, int iMaxLength);
native bool KSB_CheckSoundDB(const char[] sSound, char[] sSoundString, int iMaxLength);
native char KSB_GetInternetURL(int iEntity, const char[] sURL, int iMaxLength);
native float KSB_GetMusicLoopTime(int iEntity);
native void KSB_GetMusicPath(int iEntity, char[] sMusicPath, int iMaxLength);
native float KSB_GetMusicVolume(int iEntity);
native void KSB_GetSoundPath(int iEntity, char[] sSoundPath, int iMaxLength);
native int KSB_GetSoundSpeed(int iEntity);
native bool KSB_IsMusicActive(int iEntity);
native bool KSB_IsMusicLooping(int iEntity);
native void KSB_KillSound(int iEntity);
native void KSB_SetInternetURL(int iEntity, const char[] sURL);
native int KSB_SpawnDoor(int iClient, int iSkin, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnInternet(int iClient, const char[] sURL, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnLadder(int iClient, const char[] sModel, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnLight(int iClient, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnMusic(int iClient, const char[] sMusicPath, bool bLoop = false, float fLoopTime = 0.0, bool bStart = true, float fVolume, int iSpeed, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);
native int KSB_SpawnSound(int iClient, const char[] sSoundPath, int iSpeed, float fAngles[3], float fOrigin[3], int iR, int iG, int iB, int iA);

// ksb-chat.sp
native bool KSB_IsCelCommand(char sCommandString[MAX_MESSAGE_LENGTH]);
native void KSB_NotLooking(int iClient);
native void KSB_NotYours(int iClient, int iEntity);
native void KSB_PlayChatMessageSound(int iClient);
native void KSB_PrintToChat(int iClient, const char[] sMessage, any ...);
native void KSB_PrintToChatAll(const char[] sMessage, any ...);
native void KSB_ReplyToCommand(int iClient, const char[] sMessage, any ...);
native void KSB_ReplyToCommandEntity(int iClient, int iEntity, const char[] sMessage, any ...);

// ksb-clientstorage.sp
native void KSB_CreateClientSettings(int iClient);
native float KSB_GetClientSettingFloat(int iClient, char[] sSetting);
native int KSB_GetClientSettingInt(int iClient, char[] sSetting);
native void KSB_GetClientSettingString(int iClient, char[] sSetting, char[] sValue, int iMaxLength);
native void KSB_SetClientSettingFloat(int iClient, char[] sSetting, float fValue);
native void KSB_SetClientSettingInt(int iClient, char[] sSetting, int iValue);
native void KSB_SetClientSettingString(int iClient, char[] sSetting, char[] sValue);

// ksb-effects.sp
native bool KSB_CheckEffectType(const int iEffect, const char[] sType);
native int KSB_GetEffectAttachment(int iEffect);
native EffectType KSB_GetEffectType(int iEffect);
native EffectType KSB_GetEffectTypeFromName(const char[] sEffectName);
native char KSB_GetEffectTypeName(EffectType etEffectType, char[] sEffectType, int iMaxLength);
native bool KSB_IsEffectActive(int iEffect);
native void KSB_SetEffectActive(int iEffect, bool bActive);
native void KSB_SetEffectAttachment(int iEffect, int iAttachment);
native void KSB_SetEffectType(int iEffect, EffectType etEffectType);
native int KSB_SpawnEffect(const int iClient, const float fOrigin[3], const EffectType etEffect, bool bActivate, const int iR, const int iG, const int iB, const int iA);

// ksb-entity.sp
native void KSB_ChangePositionRelativeToOrigin(int iEntity, const float fAddOrigin[3]);
native bool KSB_CheckColorDB(const char[] sColor, char[] sColorString, int iMaxLength);
native bool KSB_CheckEntityCatagory(int iEntity, EntityCatagory ecEntityCatagory);
native bool KSB_CheckEntityType(int iEntity, const char[] sTypeCheck);
native bool KSB_CheckOwner(int iClient, int iEntity);
native bool KSB_CheckRenderFX(const int iEntity, const char[] sType);
native void KSB_CopyProp(int iClient, int iProp);
native void KSB_DissolveEntity(int iEntity);
native void KSB_DropEntityToFloor(int iEntity);
native int KSB_GetColor(int iEntity, int iColor[4]);
native EntityCatagory KSB_GetEntityCatagory(int iEntity);
native char KSB_GetEntityCatagoryName(int iEntity, char[] sEntityCatagory, int iMaxLength);
native EntityType KSB_GetEntityType(int iEntity);
native EntityType KSB_GetEntityTypeFromName(const char[] sEntityType);
native char KSB_GetEntityTypeName(EntityType etEntityType, char[] sEntityType, int iMaxLength);
native void KSB_GetFadeColor(int iEntity, iFadeFrom[3], iFadeTo[3]);
native bool KSB_GetMotion(int iEntity);
native int KSB_GetOwner(int iEntity);
native char KSB_GetPropName(int iEntity, const char[] sPropName, int iMaxLength);
native RenderFx KSB_GetRenderFX(int iEntity);
native RenderFx KSB_GetRenderFXFromName(const char[] sRenderFXName);
native char KSB_GetRenderFXName(RenderFx rfRenderFX, char[] sRenderFX, int iMaxLength);
native bool KSB_IsBreakable(int iEntity);
native bool KSB_IsDeleting(int iEntity);
native bool KSB_IsEntity(int iEntity);
native bool KSB_IsFading(int iEntity);
native bool KSB_IsLocked(int iEntity);
native bool KSB_IsRainbow(int iEntity);
native bool KSB_IsSolid(int iEntity);
native void KSB_LockEntity(int iEntity, bool bLocked);
native int KSB_PasteProp(int iClient, float fAngles[3], float fOrigin[3]);
native void KSB_SetBreakable(int iEntity, bool bBreakable);
native void KSB_SetColor(int iEntity, int iR, int iG, int iB, int iA);
native void KSB_SetColorFade(int iEntity, bool bFade, int iR1, int iG1, int iB1, int iR2, int iG2, int iB2);
native void KSB_SetEntity(int iEntity, bool bEntity);
native void KSB_SetMotion(int iEntity, bool bMotion);
native void KSB_SetOwner(int iClient, int iEntity);
native void KSB_SetPropName(int iEntity, const char[] sPropName);
native void KSB_SetRainbow(int iEntity, bool bRainbow);
native void KSB_SetRenderFX(int iEntity, RenderFx rfRenderFX);
native void KSB_SetSolid(int iEntity, bool bSolid);
native void KSB_TeleportInfrontOfClient(int iClient, int iEntity, float fAdd = 0.0);

// ksb-help.sp
native char KSB_CheckInputURL(const char[] sInput, char[] sOutput, int iMaxLength);
native bool KSB_ExportColorList(bool bHTML);
native bool KSB_ExportCommandList(bool bHTML);
native bool KSB_ExportPropList(bool bHTML);
native void KSB_OpenMOTDOnClient(int iClient, bool bShow, const char[] sTitle, const char[] sDestination, int iType = MOTDPANEL_TYPE_URL);

// ksb-hud.sp
native void KSB_ChooseHudColor(int iClient);
native int KSB_GetHudColor(int iClient, int iColor[4]);
native void KSB_SendHudMessage(int iClient, int iChannel, float fX, float fY, int iR, int iG, int iB, int iA, int iEffect, float fFadeIn, float fFadeOut, float fHoldTime, float fFxTime, char[] sMessage);
native void KSB_SetHudColor(int iClient, int iR, int iG, int iB, int iA);

// ksb-land.sp
native void KSB_ClearLand(int iClient);
native int KSB_CreateLand(int iClient, float fMin[3], float fMax[3]);
native void KSB_DrawLandBorders(float fFrom[3], float fTo[3], float fLife, int iColor[4], bool bFlat=true);
native int KSB_GetCurrentLandEntity(int iClient);
native int KSB_GetCurrentLandOwner(int iClient);
native int KSB_GetLandEntity(float fBottomCorner[3], float fTopCorner[3]);
native float KSB_GetLandGravity(int iLandOwner);
native int KSB_GetLandOwner(float fBottomCorner[3], float fTopCorner[3]);
native int KSB_GetLandOwnerFromEntity(int iEntity);
native int KSB_GetLandOwnerFromPosition(float fOrigin[3]);
native float KSB_GetLandPositions(int iClient, int iPosition=1, float fPosition[3]);
native void KSB_GetMiddleOfABox(float fMin[3], float fMax[3], float fBuffer[3]);
native bool KSB_IsClientCrosshairInLand(int iClient);
native bool KSB_IsClientInLand(int iClient);
native bool KSB_IsEntityInLand(int iEntity);
native bool KSB_IsLandCreated(int iClient);
native bool KSB_IsPositionInBox(float fPos[3], float fBottomCorner[3], float fTopCorner[3]);
native void KSB_SetLandGravity(int iLandOwner, float fGravity);
native int KSB_SetCurrentLandEntity(int iClient, int iLandEntity);
native int KSB_SetCurrentLandOwner(int iClient, int iLandOwner);

//Stocks:
stock void KSB_ActivateEffect(int iEntity)
{
	switch(KSB_GetEffectType(iEntity))
	{
		case EFFECT_CORE:
		{
			SetVariantFloat(0.0);
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), KSB_IsEffectActive(iEntity) ? "StartCharge" : "StartDischarge");
		}
		case EFFECT_EXPLOSION:
		{
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), "Explode");
		}
		case EFFECT_FIRE:
		{
			SetVariantFloat(0.0);
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), KSB_IsEffectActive(iEntity) ? "StartFire" : "ExtinguishTemporary");
		}
		case EFFECT_SHAKE:
		{
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), "StartShake");
		}
		case EFFECT_SMOKESTACK:
		{
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), KSB_IsEffectActive(iEntity) ? "TurnOn" : "TurnOff");
		}
		case EFFECT_SPOTLIGHT:
		{
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), KSB_IsEffectActive(iEntity) ? "LightOn" : "LightOff");
		}
		case EFFECT_STEAM:
		{
			AcceptEntityInput(KSB_GetEffectAttachment(iEntity), KSB_IsEffectActive(iEntity) ? "TurnOn" : "TurnOff");
		}
	}
	
	KSB_SetEffectActive(iEntity, !KSB_IsEffectActive(iEntity));
}

public bool KSB_FilterPlayer(int iEntity, int iContentsMask, any aData)
{
	return (iEntity != aData && iEntity > MaxClients);
}

stock void KSB_FixSpawnPosition(int iEntity, float fOrigin[3])
{
	fOrigin[2] = fOrigin[2] += 300;
	
	TeleportEntity(iEntity, fOrigin, NULL_VECTOR, NULL_VECTOR);
	
	KSB_DropEntityToFloor(iEntity);
}

stock void HSVtoRGB(float fH, float fS, float fV, int iRGB[3])
{
	fH -= 360.0 * RoundToFloor(fH / 360.0);
	
	int iSeg = RoundToFloor(fH / 60.0) % 6;
	float fFrac = (fH / 60.0) - iSeg;
	
	float fP = fV * (1.0 - fS);
	float fQ = fV * (1.0 - fFrac * fS);
	float fT = fV * (1.0 - (1.0 - fFrac) * fS);
	
	float fR, fG, fB;
	
	switch (iSeg)
	{
		case 0: { fR = fV; fG = fT; fB = fP; }
		case 1: { fR = fQ; fG = fV; fB = fP; }
		case 2: { fR = fP; fG = fV; fB = fT; }
		case 3: { fR = fP; fG = fQ; fB = fV; }
		case 4: { fR = fT; fG = fP; fB = fV; }
		default:{ fR = fV; fG = fP; fB = fQ; }
	}
	
	iRGB[0] = RoundToFloor(fR * 255.0);
	iRGB[1] = RoundToFloor(fG * 255.0);
	iRGB[2] = RoundToFloor(fB * 255.0);
}

stock void RGBtoHSV(int iR8, int iG8, int iB8, float &fH, float &fS, float &fV)
{
	float fR = iR8 / 255.0;
	float fG = iG8 / 255.0;
	float fB = iB8 / 255.0;
	
	float fCMax = fR;
	if (fG > fCMax) fCMax = fG;
	if (fB > fCMax) fCMax = fB;
	
	float fCMin = fR;
	if (fG < fCMin) fCMin = fG;
	if (fB < fCMin) fCMin = fB;
	
	float fDelta = fCMax - fCMin;
	
	if (fDelta == 0.0)
	{
		fH = 0.0;
	}
	else if (fCMax == fR)
	{
		fH = 60.0 * ((fG - fB) / fDelta);
		if (fH < 0.0) fH += 360.0;
	}
	else if (fCMax == fG)
	{
		fH = 60.0 * (((fB - fR) / fDelta) + 2.0);
	}
	else
	{
		fH = 60.0 * (((fR - fG) / fDelta) + 4.0);
	}
	
	fS = (fCMax == 0.0) ? 0.0 : (fDelta / fCMax);
	fV = fCMax;
}

//Hooks:
public void Hook_EffectUse(int iEntity, int iActivator, int iCaller, UseType utType, float fValue)
{
	if(!KSB_IsLocked(iEntity))
	{
		KSB_ActivateEffect(iEntity);
	}
}

public void Hook_InternetUse(int iEntity, int iActivator, int iCaller, UseType utType, float fValue)
{
	char sURL[PLATFORM_MAX_PATH];
	
	KSB_GetInternetURL(iEntity, sURL, sizeof(sURL));
	
	if(!KSB_IsLocked(iEntity))
	{
		KSB_OpenMOTDOnClient(iActivator, true, "King's Web Viewer", sURL, MOTDPANEL_TYPE_URL);
	}
}

//Timers:
public Action Timer_DelayRemove(Handle hTimer, any iRef)
{
	int iEntity = EntRefToEntIndex(iRef);
	
	AcceptEntityInput(iEntity, "kill");
	
	return Plugin_Continue;
}

public Action Timer_DisRemove(Handle hTimer, any iRef)
{
	int iEntity = EntRefToEntIndex(iRef);
	
	KSB_DissolveEntity(iEntity);
	
	return Plugin_Continue;
}