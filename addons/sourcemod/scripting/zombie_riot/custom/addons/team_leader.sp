#pragma semicolon 1
#pragma newdecls required


#define TL_ITEM_NAME			"The Team Leader"
#define TL_MARKERS				12
#define TL_OUTLINES				3
#define TL_GHOSTS				3
#define TL_ROLE_ENTRIES			11
#define TL_TICK					0.1
#define TL_SLOW_TICKS			5
#define TL_SPRITE_PIXELS		512.0
#define TL_FLOOR_NORMAL			0.7
#define TL_WALL_STEP			24.0
#define TL_DROP_MAX				8192.0
#define TL_M2_REPEAT			0.75
#define TL_MENU_RESET			-1
#define TL_ANNOTATION_ENTITY	30000
#define TL_ANNOTATION_GROUND	33000
#define TL_SOUND_PING			"ui/hint.wav"
#define TL_SOUND_DENY			"playgamesound items/medshotno1.wav"
#define TL_PARTICLE				"soldierbuff_red_spikes"
#define TL_MATERIAL_BASE		"zombie_riot/team_leader/markerbase.vmt"
#define TL_MATERIAL_TEXT		"zombie_riot/team_leader/markertext_%s.vmt"

#define TL_PING_GROUND			0
#define TL_PING_ENEMY			1
#define TL_PING_ALLY			2
#define TL_PING_PLAYER			3
#define TL_PING_BUILDING		4

static const char TL_MarkerLabel[][] = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "☠", "⚠" };
static const char TL_MarkerFile[][] = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "skull", "warning" };

static const int TL_EntryRole[TL_ROLE_ENTRIES] = { ROLE_RANGED_DPS, ROLE_RANGED_DPS, ROLE_MELEE_DPS, ROLE_MELEE_DPS, ROLE_MAGE, ROLE_MAGE, ROLE_RANGED_TANK, ROLE_MELEE_TANK, ROLE_MAGE_TANK, ROLE_HEALER, ROLE_BUILDER };
static const int TL_EntrySub[TL_ROLE_ENTRIES] = { SUBROLE_SINGLE, SUBROLE_AOE, SUBROLE_SINGLE, SUBROLE_AOE, SUBROLE_SINGLE, SUBROLE_AOE, SUBROLE_NONE, SUBROLE_NONE, SUBROLE_NONE, SUBROLE_NONE, SUBROLE_NONE };

static float TL_BaseScale = 0.25;
static float TL_BaseLift = 2.0;
static int TL_BaseAlpha = 255;
static int TL_BaseMode = 2;
static float TL_TextScale = 0.25;
static float TL_TextHeight = 300.0;
static int TL_TextAlpha = 255;
static int TL_TextMode = 7;
static int TL_TextClamp = 1;
static float TL_GhostRise = 300.0;
static float TL_GhostTime = 1.5;
static float TL_GhostPause = 0.5;
static int TL_GhostAlpha = 160;
static int TL_GhostCount = 1;
static int TL_ParticleOn = 1;
static float TL_ParticleLift = 0.0;
static float TL_OutlineCone = 3.0;
static float TL_PingTime = 8.0;
static float TL_PingCooldown = 1.2;

static bool TL_MarkerUsed[MAXPLAYERS][TL_MARKERS];
static int TL_MarkerBase[MAXPLAYERS][TL_MARKERS];
static int TL_MarkerText[MAXPLAYERS][TL_MARKERS];
static int TL_MarkerParticle[MAXPLAYERS][TL_MARKERS];
static int TL_MarkerGhost[MAXPLAYERS][TL_MARKERS][TL_GHOSTS];
static float TL_MarkerPos[MAXPLAYERS][TL_MARKERS][3];
static float TL_MarkerNormal[MAXPLAYERS][TL_MARKERS][3];
static float TL_MarkerTime[MAXPLAYERS][TL_MARKERS];

static int TL_OutlineUser[MAXPLAYERS][TL_OUTLINES];
static int TL_OutlineProp[MAXPLAYERS][TL_OUTLINES];
static int TL_OutlineModel[MAXPLAYERS][TL_OUTLINES];
static int TL_PropLeader[MAXENTITIES];
static int TL_PropTarget[MAXENTITIES];
static bool TL_RoleOff[MAXPLAYERS][TL_ROLE_ENTRIES];
static bool TL_CanSee[MAXPLAYERS][MAXPLAYERS];

static float TL_NextPing[MAXPLAYERS];
static int TL_LastPing[MAXPLAYERS];
static int TL_PingGlow[MAXPLAYERS];
static bool TL_M2Held[MAXPLAYERS];
static float TL_M2Time[MAXPLAYERS];
static bool TL_MenuOpen[MAXPLAYERS];
static int TL_MenuMarkers[MAXPLAYERS];
static bool TL_MenuCanPlace[MAXPLAYERS];

static Handle TL_Timer;
static int TL_TickCount;

public void TeamLeader_MapStart()
{
	char buffer[PLATFORM_MAX_PATH];
	PrecacheModel(TL_MATERIAL_BASE);
	for(int i; i < TL_MARKERS; i++)
	{
		FormatEx(buffer, sizeof(buffer), TL_MATERIAL_TEXT, TL_MarkerFile[i]);
		PrecacheModel(buffer);
	}
	PrecacheSound(TL_SOUND_PING);

	TL_Timer = null;
	for(int client; client < MAXPLAYERS; client++)
	{
		TeamLeader_ResetClient(client);
	}
}

public void TeamLeader_M1(int client, int weapon, bool &result, int slot)
{
	TL_MarkerMenu(client, 0);
}

public void TeamLeader_M2(int client, int weapon, bool &result, int slot)
{
	float now = GetGameTime();
	if(TL_M2Held[client] && now - TL_M2Time[client] < TL_M2_REPEAT)
	{
		TL_M2Time[client] = now;
		return;
	}
	TL_M2Held[client] = true;
	TL_M2Time[client] = now;

	if(GetClientButtons(client) & IN_DUCK)
	{
		TL_RoleMenu(client, 0);
		return;
	}

	int target = TL_AimPlayer(client);
	if(target < 1)
	{
		ClientCommand(client, TL_SOUND_DENY);
		return;
	}

	int userid = GetClientUserId(target);
	for(int i; i < TL_OUTLINES; i++)
	{
		if(TL_OutlineUser[client][i] == userid)
		{
			TL_OutlineClear(client, i);
			return;
		}
	}

	for(int i; i < TL_OUTLINES; i++)
	{
		if(TL_OutlineUser[client][i])
			continue;

		TL_OutlineUser[client][i] = userid;
		TL_UpdateSight(client);
		TL_OutlineMake(client, i, target);
		TL_StartTimer();
		return;
	}

	ClientCommand(client, TL_SOUND_DENY);
}

public void TeamLeader_RunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon, int &subtype, int &cmdnum, int &tickcount, int &seed, int mouse[2])
{
	if(!(buttons & IN_ATTACK2))
		TL_M2Held[client] = false;
}

public void TeamLeader_Holster(int client)
{
	if(TL_MenuOpen[client] && IsClientInGame(client))
	{
		CancelClientMenu(client);
		ResetStoreMenuLogic(client);
	}
	TL_MenuOpen[client] = false;
	TL_MenuMarkers[client] = 0;
}

public void TeamLeader_Unequip(int client)
{
	TeamLeader_Holster(client);
	TeamLeader_ResetClient(client);
}

void TeamLeader_ResetClient(int client)
{
	for(int i; i < TL_MARKERS; i++)
	{
		TL_MarkerRemove(client, i);
	}
	for(int i; i < TL_OUTLINES; i++)
	{
		TL_OutlineClear(client, i);
	}
	TL_KillRef(TL_PingGlow[client]);
	TL_LastPing[client] = 0;
	TL_NextPing[client] = 0.0;
	TL_M2Held[client] = false;
}

void TeamLeader_ClientDisconnect(int client)
{
	TeamLeader_ResetClient(client);
	TL_MenuOpen[client] = false;
	TL_MenuMarkers[client] = 0;
	for(int i; i < TL_ROLE_ENTRIES; i++)
	{
		TL_RoleOff[client][i] = false;
	}
}

bool TeamLeader_M3(int client)
{
	if(!TL_Holding(client))
		return false;

	float now = GetGameTime();
	if(TL_NextPing[client] > now)
		return true;

	float eye[3], ang[3], hit[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);

	Handle trace = TR_TraceRayFilterEx(eye, ang, MASK_SOLID, RayType_Infinite, TeamLeader_TracePing, client);
	bool valid = TR_DidHit(trace) && !(TR_GetSurfaceFlags(trace) & SURF_SKY);
	int target = TR_GetEntityIndex(trace);
	TR_GetEndPosition(hit, trace);
	delete trace;
	if(!valid)
	{
		ClientCommand(client, TL_SOUND_DENY);
		return true;
	}

	int kind = TL_PING_GROUND;
	if(target > 0 && target <= MaxClients)
	{
		kind = TL_PING_PLAYER;
	}
	else if(target > MaxClients && target < MAXENTITIES)
	{
		if(i_TraceToInstead[target] > 0)
			target = i_TraceToInstead[target];

		if(i_IsABuilding[target])
		{
			kind = TL_PING_BUILDING;
		}
		else if(!b_NpcHasDied[target])
		{
			kind = (GetTeam(target) == TFTeam_Red) ? TL_PING_ALLY : TL_PING_ENEMY;
		}
	}

	int id, follow;
	float pos[3];
	if(kind == TL_PING_GROUND)
	{
		id = TL_ANNOTATION_GROUND + client;
		TL_Copy(hit, pos);
	}
	else
	{
		id = TL_ANNOTATION_ENTITY + target;
		follow = target;
		WorldSpaceCenter(target, pos);
	}

	if(TL_LastPing[client] && TL_LastPing[client] != id)
		TL_HideAnnotation(TL_LastPing[client]);

	TL_LastPing[client] = id;
	TL_KillRef(TL_PingGlow[client]);

	char name[128], text[192];
	for(int viewer = 1; viewer <= MaxClients; viewer++)
	{
		if(!IsClientInGame(viewer) || IsFakeClient(viewer))
			continue;

		switch(kind)
		{
			case TL_PING_ENEMY:
			{
				FormatEx(text, sizeof(text), "%T", "Team Leader Ping Enemy", viewer);
			}
			case TL_PING_ALLY:
			{
				TL_EntityName(target, viewer, name, sizeof(name));
				FormatEx(text, sizeof(text), "%T", "Team Leader Ping Ally", viewer, name);
			}
			case TL_PING_PLAYER:
			{
				FormatEx(text, sizeof(text), "%T", "Team Leader Ping Player", viewer);
			}
			case TL_PING_BUILDING:
			{
				TL_EntityName(target, viewer, name, sizeof(name));
				FormatEx(text, sizeof(text), "%T", "Team Leader Ping Building", viewer, name);
			}
			default:
			{
				FormatEx(text, sizeof(text), "%T", "Team Leader Ping Ground", viewer);
			}
		}
		TL_ShowAnnotation(viewer, id, pos, follow, text);
	}

	if(kind != TL_PING_GROUND && !AtEdictLimit(EDICT_EFFECT))
	{
		int glow = TF2_CreateGlow(target);
		if(IsValidEntity(glow))
		{
			SetVariantColor(view_as<int>({255, 255, 255, 255}));
			AcceptEntityInput(glow, "SetGlowColor");
			TL_PingGlow[client] = EntIndexToEntRef(glow);
			CreateTimer(TL_PingTime, Timer_RemoveEntity, EntIndexToEntRef(glow), TIMER_FLAG_NO_MAPCHANGE);
		}
	}

	TL_NextPing[client] = now + TL_PingCooldown;
	return true;
}

static int TL_Ent(int ref)
{
	if(ref == 0 || ref == -1)
		return -1;

	int entity = EntRefToEntIndex(ref);
	if(entity <= MaxClients)
		return -1;

	return entity;
}

static void TL_KillRef(int &ref)
{
	int entity = TL_Ent(ref);
	if(entity != -1)
		RemoveEntity(entity);

	ref = -1;
}

static void TL_Copy(const float from[3], float to[3])
{
	to[0] = from[0];
	to[1] = from[1];
	to[2] = from[2];
}

static bool TL_Holding(int client)
{
	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	return (weapon > MaxClients && weapon < MAXENTITIES && EntityFuncAttack2[weapon] == TeamLeader_M2);
}

static bool TL_CanPlace()
{
	if(Waves_InSetup() || Waves_FireSale())
		return true;

	return IsValidEntity(EntRefToEntIndex(RaidBossActive));
}

static bool TL_ValidTarget(int target)
{
	return (IsClientInGame(target) && IsPlayerAlive(target) && GetTeam(target) == TFTeam_Red && TeutonType[target] == TEUTON_NONE);
}

public bool TeamLeader_TraceWorld(int entity, int contentsMask, any data)
{
	if(entity <= 0)
		return true;

	if(entity <= MaxClients)
		return false;

	if(entity >= MAXENTITIES)
		return true;

	if(!b_NpcHasDied[entity] || i_IsABuilding[entity] || b_ThisEntityIgnored[entity])
		return false;

	return true;
}

public bool TeamLeader_TracePlayers(int entity, int contentsMask, any data)
{
	if(entity == data)
		return false;

	if(entity > 0 && entity <= MaxClients)
		return TL_ValidTarget(entity);

	return TeamLeader_TraceWorld(entity, contentsMask, data);
}

public bool TeamLeader_TracePing(int entity, int contentsMask, any data)
{
	if(entity == data)
		return false;

	if(entity <= 0 || entity >= MAXENTITIES)
		return true;

	if(entity <= MaxClients)
		return TL_ValidTarget(entity);

	if(i_TraceToInstead[entity] > 0 && i_TraceToInstead[entity] < MAXENTITIES)
		entity = i_TraceToInstead[entity];

	return !b_ThisEntityIgnored[entity];
}

static int TL_AimPlayer(int client)
{
	float eye[3], ang[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);

	Handle trace = TR_TraceRayFilterEx(eye, ang, MASK_SOLID, RayType_Infinite, TeamLeader_TracePlayers, client);
	int hit = TR_DidHit(trace) ? TR_GetEntityIndex(trace) : -1;
	delete trace;
	if(hit > 0 && hit <= MaxClients)
		return hit;

	if(TL_OutlineCone <= 0.0)
		return -1;

	float dir[3], pos[3], to[3];
	GetAngleVectors(ang, dir, NULL_VECTOR, NULL_VECTOR);
	float best = Cosine(DegToRad(TL_OutlineCone));
	int found = -1;
	for(int target = 1; target <= MaxClients; target++)
	{
		if(target == client || !TL_ValidTarget(target))
			continue;

		WorldSpaceCenter(target, pos);
		SubtractVectors(pos, eye, to);
		NormalizeVector(to, to);
		float dot = GetVectorDotProduct(dir, to);
		if(dot < best)
			continue;

		trace = TR_TraceRayFilterEx(eye, pos, MASK_SOLID, RayType_EndPoint, TeamLeader_TraceWorld, client);
		bool blocked = TR_DidHit(trace);
		delete trace;
		if(blocked)
			continue;

		best = dot;
		found = target;
	}
	return found;
}

static int TL_Sprite(const char[] classname, const char[] material, float scale, int mode, int alpha, const float pos[3], const float ang[3])
{
	int entity = CreateEntityByName(classname);
	if(entity == -1)
		return -1;

	char buffer[16];
	DispatchKeyValue(entity, "model", material);
	DispatchKeyValueFloat(entity, "scale", scale);
	IntToString(mode, buffer, sizeof(buffer));
	DispatchKeyValue(entity, "rendermode", buffer);
	DispatchKeyValue(entity, "rendercolor", "255 255 255");
	IntToString(alpha, buffer, sizeof(buffer));
	DispatchKeyValue(entity, "renderamt", buffer);
	DispatchSpawn(entity);
	ActivateEntity(entity);
	AcceptEntityInput(entity, "ShowSprite");
	TeleportEntity(entity, pos, ang, NULL_VECTOR);
	return entity;
}

static bool TL_MarkerBuild(int client, int marker)
{
	TL_MarkerKill(client, marker);

	float ground[3], normal[3], pos[3], ang[3];
	TL_Copy(TL_MarkerPos[client][marker], ground);
	TL_Copy(TL_MarkerNormal[client][marker], normal);

	GetVectorAngles(normal, ang);
	pos[0] = ground[0] + normal[0] * TL_BaseLift;
	pos[1] = ground[1] + normal[1] * TL_BaseLift;
	pos[2] = ground[2] + normal[2] * TL_BaseLift;

	int entity = TL_Sprite("env_sprite_oriented", TL_MATERIAL_BASE, TL_BaseScale, TL_BaseMode, TL_BaseAlpha, pos, ang);
	if(entity == -1)
		return false;

	TL_MarkerBase[client][marker] = EntIndexToEntRef(entity);

	int count = TL_GhostCount;
	if(count > TL_GHOSTS)
		count = TL_GHOSTS;

	for(int g; g < count; g++)
	{
		entity = TL_Sprite("env_sprite_oriented", TL_MATERIAL_BASE, TL_BaseScale, TL_BaseMode, 255, pos, ang);
		if(entity == -1)
			break;

		SetEntPropFloat(entity, Prop_Send, "m_flBrightnessTime", TL_TICK);
		SetEntProp(entity, Prop_Send, "m_nBrightness", 0);
		TL_MarkerGhost[client][marker][g] = EntIndexToEntRef(entity);
	}

	float half = TL_SPRITE_PIXELS * TL_TextScale * 0.5;
	TL_Copy(ground, pos);
	pos[2] += TL_TextHeight;
	if(TL_TextClamp)
	{
		float from[3], to[3], hit[3];
		TL_Copy(ground, from);
		from[2] += 8.0;
		TL_Copy(pos, to);
		to[2] += half;
		Handle trace = TR_TraceRayFilterEx(from, to, MASK_SOLID, RayType_EndPoint, TeamLeader_TraceWorld, client);
		if(TR_DidHit(trace))
		{
			TR_GetEndPosition(hit, trace);
			pos[2] = hit[2] - half - 4.0;
			if(pos[2] < ground[2] + half)
				pos[2] = ground[2] + half;
		}
		delete trace;
	}

	char buffer[PLATFORM_MAX_PATH];
	FormatEx(buffer, sizeof(buffer), TL_MATERIAL_TEXT, TL_MarkerFile[marker]);
	entity = TL_Sprite("env_sprite", buffer, TL_TextScale, TL_TextMode, TL_TextAlpha, pos, NULL_VECTOR);
	if(entity != -1)
		TL_MarkerText[client][marker] = EntIndexToEntRef(entity);


	if(TL_ParticleOn)
	{
		TL_Copy(ground, pos);
		pos[2] += TL_ParticleLift;
		entity = ParticleEffectAt(pos, TL_PARTICLE, 0.0);
		if(entity != -1)
			TL_MarkerParticle[client][marker] = EntIndexToEntRef(entity);
	}
	return true;
}

static void TL_MarkerKill(int client, int marker)
{
	TL_KillRef(TL_MarkerBase[client][marker]);
	TL_KillRef(TL_MarkerText[client][marker]);
	TL_KillRef(TL_MarkerParticle[client][marker]);
	for(int g; g < TL_GHOSTS; g++)
	{
		TL_KillRef(TL_MarkerGhost[client][marker][g]);
	}
}

static void TL_MarkerRemove(int client, int marker)
{
	TL_MarkerKill(client, marker);
	TL_MarkerUsed[client][marker] = false;
}

static bool TL_MarkerPlace(int client, int marker)
{
	if(!IsPlayerAlive(client) || TeutonType[client] != TEUTON_NONE)
		return false;

	if(!TL_CanPlace())
	{
		return false;
	}

	float eye[3], ang[3], hit[3], normal[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, ang);

	Handle trace = TR_TraceRayFilterEx(eye, ang, MASK_SOLID, RayType_Infinite, TeamLeader_TraceWorld, client);
	bool valid = TR_DidHit(trace) && !(TR_GetSurfaceFlags(trace) & SURF_SKY);
	TR_GetEndPosition(hit, trace);
	TR_GetPlaneNormal(trace, normal);
	delete trace;
	if(!valid)
		return false;

	if(normal[2] < TL_FLOOR_NORMAL)
	{
		float from[3], to[3];
		from[0] = hit[0] + normal[0] * TL_WALL_STEP;
		from[1] = hit[1] + normal[1] * TL_WALL_STEP;
		from[2] = hit[2] + normal[2] * TL_WALL_STEP;
		TL_Copy(from, to);
		to[2] -= TL_DROP_MAX;

		trace = TR_TraceRayFilterEx(from, to, MASK_SOLID, RayType_EndPoint, TeamLeader_TraceWorld, client);
		valid = TR_DidHit(trace) && !(TR_GetSurfaceFlags(trace) & SURF_SKY);
		TR_GetEndPosition(hit, trace);
		TR_GetPlaneNormal(trace, normal);
		delete trace;
		if(!valid)
			return false;

		if(normal[2] <= 0.0)
		{
			normal[0] = 0.0;
			normal[1] = 0.0;
			normal[2] = 1.0;
		}
	}

	if(AtEdictLimit(EDICT_PLAYER))
		return false;

	TL_Copy(hit, TL_MarkerPos[client][marker]);
	TL_Copy(normal, TL_MarkerNormal[client][marker]);
	TL_MarkerTime[client][marker] = GetGameTime();
	TL_MarkerUsed[client][marker] = true;
	if(!TL_MarkerBuild(client, marker))
	{
		TL_MarkerRemove(client, marker);
		return false;
	}

	TL_StartTimer();
	return true;
}

static void TL_MarkerAnimate(int client, int marker, float now)
{
	int count = TL_GhostCount;
	if(count > TL_GHOSTS)
		count = TL_GHOSTS;

	if(count < 1)
		return;

	float pause = TL_GhostPause;
	if(pause < 0.2)
		pause = 0.2;

	float cycle = TL_GhostTime + pause;
	float pos[3];
	for(int g; g < count; g++)
	{
		int ghost = TL_Ent(TL_MarkerGhost[client][marker][g]);
		if(ghost == -1)
			continue;

		float t = now - TL_MarkerTime[client][marker] - cycle * float(g) / float(count);
		if(t < 0.0)
			continue;

		t -= cycle * float(RoundToFloor(t / cycle));
		float part = (TL_GhostTime > 0.0) ? (t / TL_GhostTime) : 1.0;
		int alpha;
		if(part >= 1.0)
		{
			part = 0.0;
		}
		else
		{
			alpha = RoundToFloor(float(TL_GhostAlpha) * (1.0 - part));
		}

		pos[0] = TL_MarkerPos[client][marker][0] + TL_MarkerNormal[client][marker][0] * TL_BaseLift;
		pos[1] = TL_MarkerPos[client][marker][1] + TL_MarkerNormal[client][marker][1] * TL_BaseLift;
		pos[2] = TL_MarkerPos[client][marker][2] + TL_MarkerNormal[client][marker][2] * TL_BaseLift + TL_GhostRise * part;
		SDKCall_SetLocalOrigin(ghost, pos);
		SetEntProp(ghost, Prop_Send, "m_nBrightness", alpha);
	}
}

static void TL_OutlineMake(int client, int i, int target)
{
	if(AtEdictLimit(EDICT_PLAYER))
		return;

	int modelIndex = TL_BodyModel(target);
	char model[PLATFORM_MAX_PATH];
	ModelIndexToString(modelIndex, model, sizeof(model));
	if(!model[0])
		return;

	int prop = TF2_CreateGlow_White(model, target, GetEntPropFloat(target, Prop_Send, "m_flModelScale"));
	if(!IsValidEntity(prop))
		return;

	SetEntityRenderMode(prop, RENDER_TRANSCOLOR);
	SetEntityRenderColor(prop, 255, 255, 255, 1);
	TL_PropLeader[prop] = client;
	TL_PropTarget[prop] = target;
	SDKHook(prop, SDKHook_SetTransmit, TeamLeader_OutlineTransmit);
	TL_OutlineProp[client][i] = EntIndexToEntRef(prop);
	TL_OutlineModel[client][i] = modelIndex;
}

static int TL_BodyModel(int target)
{
	int body = EntRefToEntIndex(i_Viewmodel_PlayerModel[target]);
	if(body > MaxClients && IsValidEntity(body))
		return GetEntProp(body, Prop_Send, "m_nModelIndex");

	return GetEntProp(target, Prop_Send, "m_nModelIndex");
}

static void TL_OutlineClear(int client, int i)
{
	TL_KillRef(TL_OutlineProp[client][i]);
	TL_OutlineUser[client][i] = 0;
	TL_OutlineModel[client][i] = 0;
}

public Action TeamLeader_OutlineTransmit(int entity, int client)
{
	if(client < 1 || client > MaxClients)
		return Plugin_Continue;

	int leader = TL_PropLeader[entity];
	if(client == leader)
		return Plugin_Continue;

	if(client == TL_PropTarget[entity])
		return Plugin_Handled;

	if(leader > 0 && leader <= MaxClients && TL_CanSee[leader][client])
		return Plugin_Continue;

	return Plugin_Handled;
}

static void TL_UpdateSight(int client)
{
	bool all = true;
	for(int i; i < TL_ROLE_ENTRIES; i++)
	{
		if(TL_RoleOff[client][i])
		{
			all = false;
			break;
		}
	}

	for(int viewer = 1; viewer <= MaxClients; viewer++)
	{
		bool see = all;
		if(!see && IsClientInGame(viewer))
		{
			int sub;
			int role = Store_RoleAndSubOf(viewer, sub);
			if(role > 0)
			{
				for(int i; i < TL_ROLE_ENTRIES; i++)
				{
					if(TL_RoleOff[client][i] || TL_EntryRole[i] != role)
						continue;

					if(TL_EntrySub[i] == SUBROLE_NONE || sub == SUBROLE_NONE || TL_EntrySub[i] == sub)
					{
						see = true;
						break;
					}
				}
			}
		}
		TL_CanSee[client][viewer] = see;
	}
}

static bool TL_OutlineCheck(int client)
{
	bool active;
	for(int i; i < TL_OUTLINES; i++)
	{
		if(!TL_OutlineUser[client][i])
			continue;

		int target = GetClientOfUserId(TL_OutlineUser[client][i]);
		if(target < 1 || !IsClientInGame(target))
		{
			TL_OutlineClear(client, i);
			continue;
		}

		active = true;
		int prop = TL_Ent(TL_OutlineProp[client][i]);
		if(!TL_ValidTarget(target))
		{
			TL_KillRef(TL_OutlineProp[client][i]);
			continue;
		}

		if(prop == -1 || TL_BodyModel(target) != TL_OutlineModel[client][i])
		{
			TL_KillRef(TL_OutlineProp[client][i]);
			TL_OutlineMake(client, i, target);
		}
	}

	if(active)
		TL_UpdateSight(client);

	return active;
}

static void TL_StartTimer()
{
	if(TL_Timer == null)
		TL_Timer = CreateTimer(TL_TICK, TeamLeader_Timer, _, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
}

public Action TeamLeader_Timer(Handle timer)
{
	if(timer != TL_Timer)
		return Plugin_Stop;

	bool active;
	bool slow = (++TL_TickCount % TL_SLOW_TICKS) == 0;
	bool canPlace = slow && TL_CanPlace();
	float now = GetGameTime();
	for(int client = 1; client <= MaxClients; client++)
	{
		bool inGame = IsClientInGame(client);
		for(int i; i < TL_MARKERS; i++)
		{
			if(!TL_MarkerUsed[client][i])
				continue;

			if(!inGame || TL_Ent(TL_MarkerBase[client][i]) == -1)
			{
				TL_MarkerRemove(client, i);
				continue;
			}

			active = true;
			TL_MarkerAnimate(client, i, now);
		}

		if(!inGame)
		{
			for(int i; i < TL_OUTLINES; i++)
			{
				TL_OutlineClear(client, i);
			}
			TL_MenuMarkers[client] = 0;
			continue;
		}

		if(TL_MenuMarkers[client])
		{
			active = true;
			if(slow && TL_MenuCanPlace[client] != canPlace)
			{
				if(TL_Holding(client))
					TL_MarkerMenu(client, TL_MenuMarkers[client] - 1);
				else
					TeamLeader_Holster(client);
			}
		}

		if(slow)
		{
			if(TL_OutlineCheck(client))
				active = true;
		}
		else
		{
			for(int i; i < TL_OUTLINES; i++)
			{
				if(TL_OutlineUser[client][i])
					active = true;
			}
		}
	}

	if(!active)
	{
		TL_Timer = null;
		return Plugin_Stop;
	}
	return Plugin_Continue;
}

static void TL_ShowAnnotation(int viewer, int id, const float pos[3], int follow, const char[] text)
{
	Event event = CreateEvent("show_annotation", true);
	if(event == null)
		return;

	event.SetFloat("worldPosX", pos[0]);
	event.SetFloat("worldPosY", pos[1]);
	event.SetFloat("worldPosZ", pos[2]);
	event.SetFloat("lifetime", TL_PingTime);
	event.SetInt("id", id);
	event.SetInt("follow_entindex", follow);
	event.SetString("text", text);
	event.SetString("play_sound", TL_SOUND_PING);
	event.FireToClient(viewer);
	event.Cancel();
}

static void TL_HideAnnotation(int id)
{
	Event event = CreateEvent("hide_annotation", true);
	if(event == null)
		return;

	event.SetInt("id", id);
	event.Fire();
}

static void TL_EntityName(int entity, int viewer, char[] buffer, int length)
{
	if(Citizen_IsIt(entity))
	{
		if(TranslationPhraseExists("Rebel"))
		{
			FormatEx(buffer, length, "%T", "Rebel", viewer);
		}
		else
		{
			strcopy(buffer, length, "Rebel");
		}
		return;
	}

	if(c_NpcName[entity][0] && !b_NameNoTranslation[entity] && TranslationPhraseExists(c_NpcName[entity]))
	{
		FormatEx(buffer, length, "%T", c_NpcName[entity], viewer);
	}
	else
	{
		strcopy(buffer, length, c_NpcName[entity]);
	}
}

static void TL_MarkerMenu(int client, int first)
{
	CancelClientMenu(client);
	SetStoreMenuLogic(client, false);

	Menu menu = new Menu(TeamLeader_MarkerMenuH);
	AnyMenuOpen[client] = 1;
	TL_MenuOpen[client] = true;
	bool canPlace = TL_CanPlace();
	TL_MenuMarkers[client] = first + 1;
	TL_MenuCanPlace[client] = canPlace;

	char buffer[96], info[4];
	TranslateItemName(client, TL_ITEM_NAME, "", buffer, sizeof(buffer));
	menu.SetTitle("%s\n ", buffer);
	FormatEx(buffer, sizeof(buffer), "%T", "Team Leader Reset Markers", client);
	IntToString(TL_MENU_RESET, info, sizeof(info));
	menu.AddItem(info, buffer);
	for(int i; i < TL_MARKERS; i++)
	{
		FormatEx(buffer, sizeof(buffer), "%T", "Team Leader Marker", client, TL_MarkerLabel[i]);
		IntToString(i, info, sizeof(info));
		menu.AddItem(info, buffer, canPlace ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
	}
	menu.ExitButton = true;
	menu.DisplayAt(client, first, MENU_TIME_FOREVER);
	TL_StartTimer();
}

public int TeamLeader_MarkerMenuH(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			TL_MenuOpen[client] = false;
			TL_MenuMarkers[client] = 0;
			if(choice != MenuCancel_Interrupted)
				ResetStoreMenuLogic(client);
		}
		case MenuAction_Select:
		{
			char info[4];
			menu.GetItem(choice, info, sizeof(info));
			int marker = StringToInt(info);
			if(!TL_Holding(client))
			{
				TL_MenuOpen[client] = false;
				TL_MenuMarkers[client] = 0;
				ResetStoreMenuLogic(client);
				return 0;
			}

			if(marker == TL_MENU_RESET)
			{
				for(int i; i < TL_MARKERS; i++)
				{
					TL_MarkerRemove(client, i);
				}
			}
			else if(marker >= 0 && marker < TL_MARKERS && !TL_MarkerPlace(client, marker))
			{
				ClientCommand(client, TL_SOUND_DENY);
			}

			TL_MarkerMenu(client, GetMenuSelectionPosition());
		}
	}
	return 0;
}

static void TL_RoleName(int client, int entry, char[] buffer, int length)
{
	char group[48], sub[48];
	switch(TL_EntryRole[entry])
	{
		case ROLE_RANGED_DPS:
		{
			FormatEx(group, sizeof(group), "%T", "Store Role Name Ranged", client);
		}
		case ROLE_MELEE_DPS:
		{
			FormatEx(group, sizeof(group), "%T", "Store Role Name Melee", client);
		}
		case ROLE_MAGE:
		{
			FormatEx(group, sizeof(group), "%T", "Store Role Name Mage", client);
		}
		case ROLE_RANGED_TANK:
		{
			FormatEx(buffer, length, "%T", "Store Role Ranged Tank", client);
			return;
		}
		case ROLE_MELEE_TANK:
		{
			FormatEx(buffer, length, "%T", "Store Role Melee Tank", client);
			return;
		}
		case ROLE_MAGE_TANK:
		{
			FormatEx(buffer, length, "%T", "Store Role Mage Tank", client);
			return;
		}
		case ROLE_HEALER:
		{
			FormatEx(buffer, length, "%T", "Store Role Name Healer", client);
			return;
		}
		default:
		{
			FormatEx(buffer, length, "%T", "Store Role Name Builder", client);
			return;
		}
	}

	if(TL_EntrySub[entry] == SUBROLE_AOE)
	{
		FormatEx(sub, sizeof(sub), "%T", "Store Role AOE", client);
	}
	else
	{
		FormatEx(sub, sizeof(sub), "%T", "Store Role Single Target", client);
	}
	FormatEx(buffer, length, "%T", "Store Role Line", client, group, sub);
}

static void TL_RoleMenu(int client, int first)
{
	CancelClientMenu(client);
	SetStoreMenuLogic(client, false);

	Menu menu = new Menu(TeamLeader_RoleMenuH);
	AnyMenuOpen[client] = 1;
	TL_MenuOpen[client] = true;
	TL_MenuMarkers[client] = 0;

	char name[96], buffer[128], info[4];
	TranslateItemName(client, TL_ITEM_NAME, "", buffer, sizeof(buffer));
	menu.SetTitle("%s\n ", buffer);
	for(int i; i < TL_ROLE_ENTRIES; i++)
	{
		TL_RoleName(client, i, name, sizeof(name));
		FormatEx(buffer, sizeof(buffer), "%s %s", name, TL_RoleOff[client][i] ? "( )" : "(X)");
		IntToString(i, info, sizeof(info));
		menu.AddItem(info, buffer);
	}
	menu.ExitButton = true;
	menu.DisplayAt(client, first, MENU_TIME_FOREVER);
}

public int TeamLeader_RoleMenuH(Menu menu, MenuAction action, int client, int choice)
{
	switch(action)
	{
		case MenuAction_End:
		{
			delete menu;
		}
		case MenuAction_Cancel:
		{
			TL_MenuOpen[client] = false;
			if(choice != MenuCancel_Interrupted)
				ResetStoreMenuLogic(client);
		}
		case MenuAction_Select:
		{
			char info[4];
			menu.GetItem(choice, info, sizeof(info));
			int entry = StringToInt(info);
			if(entry >= 0 && entry < TL_ROLE_ENTRIES)
			{
				TL_RoleOff[client][entry] = !TL_RoleOff[client][entry];
				TL_UpdateSight(client);
			}

			if(!TL_Holding(client))
			{
				TL_MenuOpen[client] = false;
				ResetStoreMenuLogic(client);
				return 0;
			}

			TL_RoleMenu(client, GetMenuSelectionPosition());
		}
	}
	return 0;
}
