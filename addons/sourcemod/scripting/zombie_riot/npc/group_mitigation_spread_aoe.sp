#pragma semicolon 1
#pragma newdecls required

static bool AOEKIT_WANT_FILL = true;
static bool AOEKIT_WANT_ARROWS = true;

#define AOEKIT_LASERBEAM "materials/sprites/laserbeam.vmt"

static bool g_AoeKitFillCircleOk;
static bool g_GroupMitArrowOk;
static bool g_AoeKitWatchdogUp;
#if defined AOEKIT_DEV_COMMANDS
static bool g_AoeKitCmdReg;
#endif
static int g_AoeKitAttackAttr;

#define AOEKIT_ATTR_NONE 0

#define AOEKIT_FILL_SPRITE_CIRCLE "laststand/fill_circle_v2.vmt"
#define AOEKIT_FILL_SPRITE_SQUARE "laststand/fill_square_v2.vmt"
static char g_AoeKitFillMatCircle[PLATFORM_MAX_PATH] = AOEKIT_FILL_SPRITE_CIRCLE;
static char g_AoeKitFillMatSquare[PLATFORM_MAX_PATH] = AOEKIT_FILL_SPRITE_SQUARE;
static float AOEKIT_FILL_HU_PER_SCALE = 32.0;
static float AOEKIT_FILL_FLAT_PITCH = 90.0;

#define AOEKIT_FILL_MODEL_DISC "models/laststand/fill_disc.mdl"
#define AOEKIT_FILL_MODEL_SQUARE "models/laststand/fill_square.mdl"
static bool g_AoeKitFillUseModels;

static bool AOEKIT_FILL_DEBUG = false;
static float AOEKIT_FILL_ANCHOR_UP = 0.0;
static float AOEKIT_FILL_ANCHOR_RIGHT = 0.0;
static float AOEKIT_FILL_WORLD_OFF[3] = { -1.0, 3.0, 0.0 };

#define AOEKIT_FILLTYPE_SPREADAOE 0

#define AOEKIT_FILLTYPE_COUNT 1
static float AOEKIT_FILL_TYPE_OFF[AOEKIT_FILLTYPE_COUNT][3];

#define AOEKIT_FILL_SPRITE_CONE "laststand/fill_cone_v2.vmt"
static char g_AoeKitFillMatCone[PLATFORM_MAX_PATH] = AOEKIT_FILL_SPRITE_CONE;

#define AOEKIT_FILL_SPRITE_CIRCLE_BIG "laststand/fill_circle_big_v2.vmt"

static char g_AoeKitFillMatCircleBig[PLATFORM_MAX_PATH] = AOEKIT_FILL_SPRITE_CIRCLE_BIG;

static bool g_AoeKitFillCircleBigOk;

static float AOEKIT_FILL_SCALE_MAX = 64.0;
static float AOEKIT_FILL_BIG_HU_PER_SCALE = 63.0;
static bool g_AoeKitFillScaleWarned;

#define AOEKIT_FILL_REG 128
static int g_AoeKitFillRegRef[AOEKIT_FILL_REG];
static int g_AoeKitFillRegType[AOEKIT_FILL_REG];
static char g_AoeKitFillRegMat[AOEKIT_FILL_REG][PLATFORM_MAX_PATH];
static bool g_AoeKitFillRegLogged[AOEKIT_FILL_REG];
static float g_AoeKitFillRegPos[AOEKIT_FILL_REG][3];
static float g_AoeKitFillRegHalf[AOEKIT_FILL_REG];
static float g_AoeKitFillRegAng[AOEKIT_FILL_REG][3];
static bool g_AoeKitFillDbgTimer;

static int g_AoeKitLaser;

static const char g_GroupMitSound[] = "mvm/mvm_cpoint_klaxon.wav";
static const float g_GroupMitSoundLoop = 1.16;

static const char g_SpreadAOESound[] = "ambient/alarms/doomsday_lift_alarm.wav";
static const float g_SpreadAOESoundLoop = 1.0;

static const char g_SpreadAOESharedSounds[][] = {
	"ambient/hallow04.wav",
	"ambient/hallow05.wav",
	"ambient/hallow06.wav",
	"ambient/hallow07.wav"
};

static const char g_GroupMit_TetherArrowMat[] = "zombie_riot/laststand/tether_arrow_v2.vmt";

static const char g_SpreadAOE_SkullIconText[] = "☠";

#define SPREADAOE_POOL (MAXPLAYERS * 2 + 8)
#define GROUPMIT_POOL 24

#define AOEKIT_RESULT_ACTIVE 0
#define AOEKIT_RESULT_DETONATED 1
#define AOEKIT_RESULT_CANCELLED 2

static int g_GroupMitTestSlot = -1;
static Handle g_GroupMitTestTimer = null;

static stock bool AoeKit_GateMaterial(const char[] vmtRel)
{
	char path[PLATFORM_MAX_PATH];
	FormatEx(path, sizeof(path), "materials/%s", vmtRel);
	return FileExists(path, true);
}

static void AoeKit_LoopEmit(int caster, const char[] sample)
{
	StopSound(caster, SNDCHAN_STATIC, sample);
	EmitSoundToAll(sample, caster, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL);
}

static void AoeKit_LoopStop(int caster, const char[] sample)
{
	if(!sample[0] || caster <= 0)
		return;

	for(int i; i < 3; i++)
		StopSound(caster, SNDCHAN_STATIC, sample);
}

stock bool AoeKit_ValidTarget(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red && dieingstate[client] == 0 && TeutonType[client] == 0;
}

static float f_SpreadAOE_SharedSoundGuard[MAXENTITIES];

stock void SpreadAOE_SharedCatchSound(int owner)
{
	float now = GetGameTime();
	if(f_SpreadAOE_SharedSoundGuard[owner] == now)
		return;

	f_SpreadAOE_SharedSoundGuard[owner] = now;
	EmitSoundToAll(g_SpreadAOESharedSounds[GetRandomInt(0, sizeof(g_SpreadAOESharedSounds) - 1)], owner, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL);
}

stock void AoeKit_RemoveTextRef(int &ref)
{
	if(ref)
	{
		int text = EntRefToEntIndex(ref);
		if(text > 0 && IsValidEntity(text))
			RemoveEntity(text);
	}
	ref = 0;
}

#define AOEKIT_FILL_ALPHA 77

static stock int AoeKit_FillRegFind(int ref)
{
	for(int i; i < AOEKIT_FILL_REG; i++)
	{
		if(g_AoeKitFillRegRef[i] == ref)
			return i;
	}
	return -1;
}

static stock void AoeKit_FillRegStore(int ref, const float pos[3], float halfSize, const float ang[3], int fillType, const char[] mat = "")
{
	int slot = AoeKit_FillRegFind(ref);
	if(slot == -1)
		slot = AoeKit_FillRegFind(0);
	if(slot == -1)
		return;

	g_AoeKitFillRegRef[slot] = ref;
	g_AoeKitFillRegType[slot] = fillType;
	g_AoeKitFillRegLogged[slot] = false;
	strcopy(g_AoeKitFillRegMat[slot], PLATFORM_MAX_PATH, mat);
	g_AoeKitFillRegHalf[slot] = halfSize;
	for(int ax; ax < 3; ax++)
	{
		g_AoeKitFillRegPos[slot][ax] = pos[ax];
		g_AoeKitFillRegAng[slot][ax] = ang[ax];
	}
}

static stock void AoeKit_FillCompPos(const float pos[3], float halfSize, const float ang[3], int fillType, float out[3])
{
	float fwd[3], right[3], up[3], angMut[3];
	for(int ax; ax < 3; ax++)
		angMut[ax] = ang[ax];
	GetAngleVectors(angMut, fwd, right, up);

	float typeUp, typeRight, typeZ;
	if(fillType >= 0 && fillType < AOEKIT_FILLTYPE_COUNT)
	{
		typeUp = AOEKIT_FILL_TYPE_OFF[fillType][0];
		typeRight = -AOEKIT_FILL_TYPE_OFF[fillType][1];
		typeZ = AOEKIT_FILL_TYPE_OFF[fillType][2];
	}

	for(int ax; ax < 3; ax++)
		out[ax] = pos[ax] + AOEKIT_FILL_WORLD_OFF[ax]
			+ (((right[ax] * AOEKIT_FILL_ANCHOR_RIGHT) + (up[ax] * AOEKIT_FILL_ANCHOR_UP)) * halfSize)
			+ (up[ax] * typeUp) + (right[ax] * typeRight);
	out[2] += 4.0 + typeZ;
}

public Action AoeKit_FillDebugTimer(Handle timer)
{
	if(!AOEKIT_FILL_DEBUG)
	{
		g_AoeKitFillDbgTimer = false;
		return Plugin_Stop;
	}

	for(int i; i < AOEKIT_FILL_REG; i++)
	{
		if(!g_AoeKitFillRegRef[i])
			continue;

		int spr = EntRefToEntIndex(g_AoeKitFillRegRef[i]);
		if(spr <= MaxClients || !IsValidEntity(spr))
		{
			g_AoeKitFillRegRef[i] = 0;
			continue;
		}

		spawnRing_Vectors(g_AoeKitFillRegPos[i], 40.0, 0.0, 0.0, 6.0, AOEKIT_LASERBEAM, 0, 255, 0, 255, 1, 0.55, 4.0, 0.1, 3);
		spawnRing_Vectors(g_AoeKitFillRegPos[i], 68.0, 0.0, 0.0, 6.0, AOEKIT_LASERBEAM, 0, 255, 0, 255, 1, 0.55, 4.0, 0.1, 3);

		float at[3];
		GetEntPropVector(spr, Prop_Data, "m_vecAbsOrigin", at);
		spawnRing_Vectors(at, 24.0, 0.0, 0.0, 6.0, AOEKIT_LASERBEAM, 255, 0, 255, 255, 1, 0.55, 4.0, 0.1, 3);

		int mCol[4];
		mCol[0] = 255;
		mCol[1] = 0;
		mCol[2] = 255;
		mCol[3] = 255;
		float top[3];
		top = at;
		top[2] += 140.0;
		TE_SetupBeamPoints(at, top, g_AoeKitLaser, -1, 0, 0, 0.55, 3.0, 3.0, 0, 0.0, mCol, 0);
		TE_SendToAll();

		if(!g_AoeKitFillRegLogged[i])
		{
			g_AoeKitFillRegLogged[i] = true;
			float angNow[3];
			GetEntPropVector(spr, Prop_Data, "m_angRotation", angNow);
			LogMessage("fill dbg ref %d type %d mat \"%s\": want (%.0f %.0f %.0f) half %.0f ang (%.0f %.0f %.0f) -> ent (%.0f %.0f %.0f) ang (%.0f %.0f %.0f) DELTA (%.0f %.0f %.0f)",
				g_AoeKitFillRegRef[i], g_AoeKitFillRegType[i], g_AoeKitFillRegMat[i],
				g_AoeKitFillRegPos[i][0], g_AoeKitFillRegPos[i][1], g_AoeKitFillRegPos[i][2],
				g_AoeKitFillRegHalf[i],
				g_AoeKitFillRegAng[i][0], g_AoeKitFillRegAng[i][1], g_AoeKitFillRegAng[i][2],
				at[0], at[1], at[2], angNow[0], angNow[1], angNow[2],
				at[0] - g_AoeKitFillRegPos[i][0], at[1] - g_AoeKitFillRegPos[i][1], at[2] - g_AoeKitFillRegPos[i][2]);
		}
	}
	return Plugin_Continue;
}

public Action AoeKit_FillDebugCmd(int client, int args)
{
	if(args >= 1)
		AOEKIT_FILL_DEBUG = (GetCmdArgInt(1) != 0);
	else
		AOEKIT_FILL_DEBUG = !AOEKIT_FILL_DEBUG;

	if(AOEKIT_FILL_DEBUG)
	{
		for(int i; i < AOEKIT_FILL_REG; i++)
			g_AoeKitFillRegLogged[i] = false;

		if(!g_AoeKitFillDbgTimer)
		{
			g_AoeKitFillDbgTimer = true;
			CreateTimer(0.5, AoeKit_FillDebugTimer, _, TIMER_REPEAT);
		}
	}

	ReplyToCommand(client, "[aoe kit] fill debug %s - green ring = intended, magenta = actual. Deltas and materials go to the server log.",
		AOEKIT_FILL_DEBUG ? "ON" : "off");
	return Plugin_Handled;
}

static stock void AoeKit_FillReapplyAll()
{
	for(int i; i < AOEKIT_FILL_REG; i++)
	{
		if(!g_AoeKitFillRegRef[i])
			continue;

		int spr = EntRefToEntIndex(g_AoeKitFillRegRef[i]);
		if(spr <= MaxClients || !IsValidEntity(spr))
		{
			g_AoeKitFillRegRef[i] = 0;
			continue;
		}

		float at[3], angNow[3];
		AoeKit_FillCompPos(g_AoeKitFillRegPos[i], g_AoeKitFillRegHalf[i], g_AoeKitFillRegAng[i], g_AoeKitFillRegType[i], at);
		for(int ax; ax < 3; ax++)
			angNow[ax] = g_AoeKitFillRegAng[i][ax];
		TeleportEntity(spr, at, angNow, NULL_VECTOR);
		AoeKit_FillForceTransmit(spr);
	}
}

public Action AoeKit_FillOffsetCmd(int client, int args)
{
	char buf[16];
	if(args >= 2)
	{
		GetCmdArg(1, buf, sizeof(buf));
		AOEKIT_FILL_WORLD_OFF[0] = StringToFloat(buf);
		GetCmdArg(2, buf, sizeof(buf));
		AOEKIT_FILL_WORLD_OFF[1] = StringToFloat(buf);
		if(args >= 3)
		{
			GetCmdArg(3, buf, sizeof(buf));
			AOEKIT_FILL_WORLD_OFF[2] = StringToFloat(buf);
		}
		if(args >= 5)
		{
			GetCmdArg(4, buf, sizeof(buf));
			AOEKIT_FILL_ANCHOR_UP = StringToFloat(buf);
			GetCmdArg(5, buf, sizeof(buf));
			AOEKIT_FILL_ANCHOR_RIGHT = StringToFloat(buf);
		}
		AoeKit_FillReapplyAll();
	}

	int live;
	for(int i; i < AOEKIT_FILL_REG; i++)
	{
		if(g_AoeKitFillRegRef[i])
			live++;
	}
	ReplyToCommand(client, "[fills] world (%.0f %.0f %.0f) | anchor up %.2f right %.2f | applied to %d live fills",
		AOEKIT_FILL_WORLD_OFF[0], AOEKIT_FILL_WORLD_OFF[1], AOEKIT_FILL_WORLD_OFF[2],
		AOEKIT_FILL_ANCHOR_UP, AOEKIT_FILL_ANCHOR_RIGHT, live);
	return Plugin_Handled;
}

static stock void AoeKit_FillForceTransmit(int ent)
{
	SetEdictFlags(ent, (GetEdictFlags(ent) & ~(FL_EDICT_DONTSEND | FL_EDICT_PVSCHECK)) | FL_EDICT_ALWAYS);
}

static stock int AoeKit_FillSpriteCreate(float pos[3], float halfSize, float yawDeg, int shape, int fillType, int r, int g, int b, int alpha, const char[] matOverride = "", float huPerScale = 0.0)
{
	float ang[3], at[3];
	ang[0] = AOEKIT_FILL_FLAT_PITCH;
	ang[1] = yawDeg;

	if(g_AoeKitFillUseModels && shape != 2 && !matOverride[0])
	{
		int prop = CreateEntityByName("prop_dynamic_override");
		if(prop <= MaxClients || !IsValidEntity(prop))
			return 0;

		char buffer[48];
		DispatchKeyValue(prop, "model", (shape == 1) ? AOEKIT_FILL_MODEL_SQUARE : AOEKIT_FILL_MODEL_DISC);
		DispatchKeyValue(prop, "solid", "0");
		DispatchKeyValue(prop, "disableshadows", "1");
		FormatEx(buffer, sizeof(buffer), "%.0f %.0f 0", ang[0], ang[1]);
		DispatchKeyValue(prop, "angles", buffer);
		DispatchSpawn(prop);

		SetEntPropFloat(prop, Prop_Send, "m_flModelScale", halfSize / 32.0);
		SetEntityRenderMode(prop, RENDER_TRANSCOLOR);
		SetEntityRenderColor(prop, r, g, b, alpha);

		AoeKit_FillCompPos(pos, halfSize, ang, fillType, at);
		TeleportEntity(prop, at, ang, NULL_VECTOR);
		AoeKit_FillForceTransmit(prop);

		int propRef = EntIndexToEntRef(prop);
		AoeKit_FillRegStore(propRef, pos, halfSize, ang, fillType, (shape == 1) ? AOEKIT_FILL_MODEL_SQUARE : AOEKIT_FILL_MODEL_DISC);
		if(AOEKIT_FILL_DEBUG && !g_AoeKitFillDbgTimer)
		{
			g_AoeKitFillDbgTimer = true;
			CreateTimer(0.5, AoeKit_FillDebugTimer, _, TIMER_REPEAT);
		}
		return propRef;
	}

	int spr = CreateEntityByName("env_sprite_oriented");
	if(spr <= MaxClients || !IsValidEntity(spr))
		return 0;

	char fillMat[PLATFORM_MAX_PATH];
	float huPer = (huPerScale > 0.0) ? huPerScale : AOEKIT_FILL_HU_PER_SCALE;
	if(matOverride[0])
		strcopy(fillMat, sizeof(fillMat), matOverride);
	else if(shape == 2)
		strcopy(fillMat, sizeof(fillMat), g_AoeKitFillMatCone);
	else if(shape == 1)
		strcopy(fillMat, sizeof(fillMat), g_AoeKitFillMatSquare);
	else if(g_AoeKitFillCircleBigOk && (halfSize / huPer) > AOEKIT_FILL_SCALE_MAX)
	{
		strcopy(fillMat, sizeof(fillMat), g_AoeKitFillMatCircleBig);
		huPer = AOEKIT_FILL_BIG_HU_PER_SCALE;
	}
	else
		strcopy(fillMat, sizeof(fillMat), g_AoeKitFillMatCircle);

	float sprScale = halfSize / huPer;
	if(sprScale > AOEKIT_FILL_SCALE_MAX && !g_AoeKitFillScaleWarned)
	{
		g_AoeKitFillScaleWarned = true;
		LogMessage("aoe kit: fill sprite %s at %.0f hu needs scale %.1f but env_sprite clamps at %.0f - it renders at ~%.0f hu (#131)", fillMat, halfSize, sprScale, AOEKIT_FILL_SCALE_MAX, AOEKIT_FILL_SCALE_MAX * huPer);
	}

	char buffer[24];
	DispatchKeyValue(spr, "model", fillMat);
	FormatEx(buffer, sizeof(buffer), "%.3f", sprScale);
	DispatchKeyValue(spr, "scale", buffer);
	DispatchKeyValue(spr, "rendermode", "1");
	FormatEx(buffer, sizeof(buffer), "%d %d %d", r, g, b);
	DispatchKeyValue(spr, "rendercolor", buffer);
	IntToString(alpha, buffer, sizeof(buffer));
	DispatchKeyValue(spr, "renderamt", buffer);
	DispatchKeyValue(spr, "spawnflags", "1");

	char angBuf[48];
	FormatEx(angBuf, sizeof(angBuf), "%.0f %.0f 0", ang[0], ang[1]);
	DispatchKeyValue(spr, "angles", angBuf);
	DispatchSpawn(spr);

	AoeKit_FillCompPos(pos, halfSize, ang, fillType, at);
	TeleportEntity(spr, at, ang, NULL_VECTOR);
	AoeKit_FillForceTransmit(spr);

	int ref = EntIndexToEntRef(spr);
	AoeKit_FillRegStore(ref, pos, halfSize, ang, fillType, fillMat);
	if(AOEKIT_FILL_DEBUG && !g_AoeKitFillDbgTimer)
	{
		g_AoeKitFillDbgTimer = true;
		CreateTimer(0.5, AoeKit_FillDebugTimer, _, TIMER_REPEAT);
	}
	return ref;
}

stock int AoeKit_DiscCreate(float center[3], float radius, int r, int g, int b, int alpha = AOEKIT_FILL_ALPHA, int fillType = AOEKIT_FILLTYPE_SPREADAOE)
{
	if(!g_AoeKitFillCircleOk)
		return 0;

	return AoeKit_FillSpriteCreate(center, radius, 0.0, 0, fillType, r, g, b, alpha);
}

stock void AoeKit_DiscMove(int ref, float center[3])
{
	int spr = EntRefToEntIndex(ref);
	if(spr <= MaxClients || !IsValidEntity(spr))
		return;

	int slot = AoeKit_FillRegFind(ref);
	if(slot != -1)
	{
		for(int ax; ax < 3; ax++)
			g_AoeKitFillRegPos[slot][ax] = center[ax];

		float at[3];
		AoeKit_FillCompPos(center, g_AoeKitFillRegHalf[slot], g_AoeKitFillRegAng[slot], g_AoeKitFillRegType[slot], at);
		TeleportEntity(spr, at, NULL_VECTOR, NULL_VECTOR);
		return;
	}

	float pos[3];
	pos = center;
	pos[2] += 4.0;
	TeleportEntity(spr, pos, NULL_VECTOR, NULL_VECTOR);
}

stock void AoeKit_DiscRecolor(int ref, int r, int g, int b, int alpha = AOEKIT_FILL_ALPHA)
{
	int spr = EntRefToEntIndex(ref);
	if(spr <= MaxClients || !IsValidEntity(spr))
		return;

	SetEntityRenderColor(spr, r, g, b, alpha);
}

stock void AoeKit_DiscDestroy(int &ref)
{
	if(ref)
	{
		int slot = AoeKit_FillRegFind(ref);
		if(slot != -1)
			g_AoeKitFillRegRef[slot] = 0;

		int spr = EntRefToEntIndex(ref);
		if(spr > MaxClients && IsValidEntity(spr))
			RemoveEntity(spr);
	}
	ref = 0;
}

stock void AoeKit_DrawBigRing(const float center[3], float radius, float zOff, int r, int g, int b, int alpha, float width = 3.0, float life = 0.1)
{
	int color[4];
	color[0] = r;
	color[1] = g;
	color[2] = b;
	color[3] = alpha;

	float prev[3];
	for(int s; s <= 20; s++)
	{
		float ang = (FLOAT_PI * 2.0) * (float(s) / 20.0);
		float at[3];
		at[0] = center[0] + (Cosine(ang) * radius);
		at[1] = center[1] + (Sine(ang) * radius);
		at[2] = center[2] + zOff;

		if(s)
		{
			TE_SetupBeamPoints(prev, at, g_AoeKitLaser, -1, 0, 0, life, width, width, 0, 0.0, color, 0);
			TE_SendToAll();
		}
		prev = at;
	}
}

static float f_GroupMit_ArrowOff[3] = {0.0, 0.0, 0.0};
static float f_GroupMit_ArrowScale = 0.5;
static float f_GroupMit_ArrowYawOff = 0.0;
static bool g_GroupMitArrowDebug = false;

public Action GroupMitigation_ArrowOffsetCmd(int client, int args)
{
	if(args >= 2)
	{
		char buf[16];
		GetCmdArg(1, buf, sizeof(buf));
		f_GroupMit_ArrowOff[0] = StringToFloat(buf);
		GetCmdArg(2, buf, sizeof(buf));
		f_GroupMit_ArrowOff[1] = StringToFloat(buf);
		if(args >= 3)
		{
			GetCmdArg(3, buf, sizeof(buf));
			f_GroupMit_ArrowOff[2] = StringToFloat(buf);
		}
	}
	if(client > 0)
		PrintToChat(client, "[AOE] Arrow offset: %.1f %.1f %.1f",
			f_GroupMit_ArrowOff[0], f_GroupMit_ArrowOff[1], f_GroupMit_ArrowOff[2]);
	GroupMitigation_TetherArrowRespawnAll();
	return Plugin_Handled;
}

public Action GroupMitigation_ArrowScaleCmd(int client, int args)
{
	if(args >= 1)
	{
		char buf[16];
		GetCmdArg(1, buf, sizeof(buf));
		float parsed = StringToFloat(buf);
		if(parsed > 0.0)
			f_GroupMit_ArrowScale = parsed;
	}
	if(client > 0)
		PrintToChat(client, "[AOE] Arrow scale: %.3f", f_GroupMit_ArrowScale);
	GroupMitigation_TetherArrowRespawnAll();
	return Plugin_Handled;
}

public Action GroupMitigation_ArrowYawCmd(int client, int args)
{
	if(args >= 1)
	{
		char buf[16];
		GetCmdArg(1, buf, sizeof(buf));
		f_GroupMit_ArrowYawOff = StringToFloat(buf);
	}
	if(client > 0)
		PrintToChat(client, "[AOE] Arrow yaw offset: %.1f", f_GroupMit_ArrowYawOff);
	GroupMitigation_TetherArrowRespawnAll();
	return Plugin_Handled;
}

public Action GroupMitigation_ArrowDebugCmd(int client, int args)
{
	g_GroupMitArrowDebug = !g_GroupMitArrowDebug;
	if(client > 0)
		PrintToChat(client, "[AOE] Arrow debug %s", g_GroupMitArrowDebug ? "ON: green pin = intended arrow center, green line = intended direction" : "OFF");
	return Plugin_Handled;
}

static stock void GroupMitigation_TetherArrowApplyOff(float pos[3], float at[3])
{
	at[0] = pos[0] + f_GroupMit_ArrowOff[0];
	at[1] = pos[1] + f_GroupMit_ArrowOff[1];
	at[2] = pos[2] + f_GroupMit_ArrowOff[2];
}

public Action GroupMitigation_TestCmd(int client, int args)
{
	if(client <= 0 || client > MaxClients || !IsClientInGame(client))
		return Plugin_Handled;

	if(g_GroupMitTestSlot >= 0)
	{
		int tcaster = GroupMitigationSlot_CasterIndex(g_GroupMitTestSlot);
		GroupMitigationSlot_Cancel(g_GroupMitTestSlot);
		g_GroupMitTestSlot = -1;
		GroupMitigation_StopLoopFor(tcaster);
		if(g_GroupMitTestTimer != null)
		{
			delete g_GroupMitTestTimer;
			g_GroupMitTestTimer = null;
		}
		PrintToChat(client, "[AOE] Test group mitigation marker cancelled.");
		return Plugin_Handled;
	}

	float testRadius = 200.0;
	if(args >= 1)
	{
		char buf[16];
		GetCmdArg(1, buf, sizeof(buf));
		float parsed = StringToFloat(buf);
		if(parsed > 0.0)
			testRadius = parsed;
	}

	float pos[3];
	GetClientAbsOrigin(client, pos);

	int slot = GroupMitigationSlot_Create(client, client, testRadius, 0.0, 999.0);
	if(slot < 0)
	{
		PrintToChat(client, "[AOE] Failed to create test group mitigation marker (pool full).");
		return Plugin_Handled;
	}

	GroupMitigationSlot_SetFixedCenter(slot, pos);
	g_GroupMitTestSlot = slot;

	g_GroupMitTestTimer = CreateTimer(0.05, GroupMitigation_TestThink, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

	PrintToChat(client, "[AOE] Test group mitigation marker at %.0f %.0f %.0f  radius %.0f.  Walk away to see tether arrows.  Run again to cancel.",
		pos[0], pos[1], pos[2], testRadius);
	return Plugin_Handled;
}

public Action GroupMitigation_TestThink(Handle timer)
{
	if(g_GroupMitTestSlot < 0)
	{
		g_GroupMitTestTimer = null;
		return Plugin_Stop;
	}

	int result = GroupMitigationSlot_Think(g_GroupMitTestSlot);
	if(result != AOEKIT_RESULT_ACTIVE)
	{
		GroupMitigation_StopLoopFor(GroupMitigationSlot_CasterIndex(g_GroupMitTestSlot));
		g_GroupMitTestSlot = -1;
		g_GroupMitTestTimer = null;
		return Plugin_Stop;
	}

	return Plugin_Continue;
}

static stock int GroupMitigation_TetherArrowCreate(float pos[3], float yawDeg, int r, int g, int b, int alpha)
{
	if(!g_GroupMitArrowOk)
		return 0;

	int spr = CreateEntityByName("env_sprite_oriented");
	if(spr <= MaxClients || !IsValidEntity(spr))
		return 0;

	char buffer[48];
	DispatchKeyValue(spr, "model", g_GroupMit_TetherArrowMat);
	FormatEx(buffer, sizeof(buffer), "%.3f", f_GroupMit_ArrowScale);
	DispatchKeyValue(spr, "scale", buffer);
	DispatchKeyValue(spr, "rendermode", "5");
	FormatEx(buffer, sizeof(buffer), "%d %d %d", r, g, b);
	DispatchKeyValue(spr, "rendercolor", buffer);
	IntToString(alpha, buffer, sizeof(buffer));
	DispatchKeyValue(spr, "renderamt", buffer);
	DispatchKeyValue(spr, "spawnflags", "1");

	float ang[3];
	ang[0] = AOEKIT_FILL_FLAT_PITCH;
	ang[1] = yawDeg + f_GroupMit_ArrowYawOff;

	FormatEx(buffer, sizeof(buffer), "%.0f %.0f 0", ang[0], ang[1]);
	DispatchKeyValue(spr, "angles", buffer);
	DispatchSpawn(spr);
	ActivateEntity(spr);

	float at[3];
	GroupMitigation_TetherArrowApplyOff(pos, at);
	TeleportEntity(spr, at, ang, NULL_VECTOR);
	AoeKit_FillForceTransmit(spr);

	return EntIndexToEntRef(spr);
}

static stock void GroupMitigation_TetherArrowUpdate(int &ref, float pos[3], float yawDeg, int r, int g, int b, int alpha)
{
	int spr = EntRefToEntIndex(ref);
	if(spr <= MaxClients || !IsValidEntity(spr))
	{
		ref = 0;
		return;
	}

	float ang[3];
	ang[0] = AOEKIT_FILL_FLAT_PITCH;
	ang[1] = yawDeg + f_GroupMit_ArrowYawOff;

	float at[3];
	GroupMitigation_TetherArrowApplyOff(pos, at);
	TeleportEntity(spr, at, ang, NULL_VECTOR);
	SetEntityRenderColor(spr, r, g, b, alpha);

	SetEntPropFloat(spr, Prop_Data, "m_flSpriteScale", f_GroupMit_ArrowScale);
}

static stock void GroupMitigation_TetherArrowDestroy(int &ref)
{
	if(ref)
	{
		int spr = EntRefToEntIndex(ref);
		if(spr > MaxClients && IsValidEntity(spr))
			RemoveEntity(spr);
	}
	ref = 0;
}

static stock void GroupMitigation_DrawArrow(float center[3], const float dir[3], float tipDist, float size, int alpha, float zOff = 0.0, int cr = 255, int cg = 220, int cb = 40)
{
	float perp[3];
	perp[0] = -dir[1];
	perp[1] = dir[0];
	perp[2] = 0.0;

	int color[4];
	color[0] = cr;
	color[1] = cg;
	color[2] = cb;
	color[3] = alpha;

	for(int k; k < 2; k++)
	{
		float tip[3], base[3], left[3], right[3];
		float dist = tipDist + (float(k) * size * 0.3);
		for(int i; i < 3; i++)
		{
			tip[i] = center[i] + (dir[i] * dist);
			base[i] = tip[i] + (dir[i] * size * 0.4);
			left[i] = base[i] + (perp[i] * size * 0.3);
			right[i] = base[i] - (perp[i] * size * 0.3);
		}
		tip[2] = center[2] + 5.0 + zOff;
		left[2] = tip[2];
		right[2] = tip[2];

		TE_SetupBeamPoints(left, tip, g_AoeKitLaser, -1, 0, 0, 0.1, 3.0, 3.0, 0, 0.0, color, 0);
		TE_SendToAll();
		TE_SetupBeamPoints(right, tip, g_AoeKitLaser, -1, 0, 0, 0.1, 3.0, 3.0, 0, 0.0, color, 0);
		TE_SendToAll();
	}
}

static bool b_GroupMit_Active[GROUPMIT_POOL];
static int i_GroupMit_Caster[GROUPMIT_POOL];
static int i_GroupMit_TargetUserId[GROUPMIT_POOL];
static float f_GroupMit_EndTime[GROUPMIT_POOL];
static float f_GroupMit_Radius[GROUPMIT_POOL];
static float f_GroupMit_Damage[GROUPMIT_POOL];
static float f_GroupMit_NextDraw[GROUPMIT_POOL];
static float f_GroupMit_NextSound[MAXENTITIES];

static int i_GroupMit_TetherArrowRef[GROUPMIT_POOL][MAXPLAYERS + 1];

static stock void GroupMitigation_TetherArrowRespawnAll()
{
	for(int slot; slot < GROUPMIT_POOL; slot++)
	{
		for(int cl = 1; cl <= MaxClients; cl++)
		{
			if(i_GroupMit_TetherArrowRef[slot][cl])
				GroupMitigation_TetherArrowDestroy(i_GroupMit_TetherArrowRef[slot][cl]);
		}
	}
}

static bool b_GroupMit_FixedCenter[GROUPMIT_POOL];
static float f_GroupMit_FixedPos[GROUPMIT_POOL][3];

static float f_GroupMit_HollowRadius[GROUPMIT_POOL];
static bool GROUPMIT_HOLLOW_TOTAL_ALL = false;
static int GROUPMIT_HOLLOW_COL[4] = { 255, 220, 40, 90 };

static int   i_GroupMit_MultiLeft[GROUPMIT_POOL];
static float f_GroupMit_MultiGap[GROUPMIT_POOL];
static float f_GroupMit_MultiGapGrowth[GROUPMIT_POOL];
static int   i_GroupMit_CountRef[GROUPMIT_POOL];
static float f_GroupMit_CountZOff[GROUPMIT_POOL];
static bool  b_GroupMit_Friendly[GROUPMIT_POOL];
static bool  b_GroupMit_CallInsideHook[GROUPMIT_POOL];
static int   i_GroupMit_OutsideVuln[GROUPMIT_POOL];
static float f_GroupMit_OutsideVulnDur[GROUPMIT_POOL];
static int   i_GroupMit_AttackAttr[GROUPMIT_POOL];
static int   i_GroupMit_FullCol[GROUPMIT_POOL][3];
static float f_GroupMit_MaxReduction[GROUPMIT_POOL];
static float f_GroupMit_IgniteDur[GROUPMIT_POOL];

stock int GroupMitigationSlot_Create(int caster, int target, float radius, float damage, float castTime)
{
	if(!AoeKit_ValidTarget(target))
		return -1;

	for(int slot; slot < GROUPMIT_POOL; slot++)
	{
		if(b_GroupMit_Active[slot])
			continue;

		b_GroupMit_Active[slot] = true;
		i_GroupMit_Caster[slot] = EntIndexToEntRef(caster);
		i_GroupMit_TargetUserId[slot] = GetClientUserId(target);
		f_GroupMit_EndTime[slot] = GetGameTime() + castTime;
		f_GroupMit_Radius[slot] = radius;
		f_GroupMit_Damage[slot] = damage;
		f_GroupMit_NextDraw[slot] = 0.0;
		b_GroupMit_FixedCenter[slot] = false;
		f_GroupMit_HollowRadius[slot] = 0.0;
		i_GroupMit_MultiLeft[slot] = 0;
		f_GroupMit_MultiGap[slot] = 0.0;
		f_GroupMit_MultiGapGrowth[slot] = 0.0;
		i_GroupMit_CountRef[slot] = 0;
		f_GroupMit_CountZOff[slot] = 300.0;
		b_GroupMit_Friendly[slot] = false;
		b_GroupMit_CallInsideHook[slot] = false;
		i_GroupMit_OutsideVuln[slot] = 0;
		f_GroupMit_OutsideVulnDur[slot] = 60.0;
		i_GroupMit_AttackAttr[slot] = AOEKIT_ATTR_NONE;
		i_GroupMit_FullCol[slot][0] = 40;
		i_GroupMit_FullCol[slot][1] = 255;
		i_GroupMit_FullCol[slot][2] = 40;
		f_GroupMit_MaxReduction[slot] = 1.0;
		f_GroupMit_IgniteDur[slot] = 0.0;
		for(int cl = 1; cl <= MaxClients; cl++)
			i_GroupMit_TetherArrowRef[slot][cl] = 0;
		return slot;
	}
	return -1;
}

stock void GroupMitigationSlot_SetHollowRadius(int slot, float radius)
{
	if(slot >= 0 && slot < GROUPMIT_POOL)
		f_GroupMit_HollowRadius[slot] = (radius < 0.0) ? 0.0 : radius;
}

static stock bool GroupMitigation_InHollow(int slot, const float center[3], const float pos[3])
{
	float hollow = f_GroupMit_HollowRadius[slot];
	if(hollow <= 0.0)
		return true;
	float dx = pos[0] - center[0];
	float dy = pos[1] - center[1];
	return ((dx * dx) + (dy * dy)) <= (hollow * hollow);
}

stock void GroupMitigationSlot_SetFixedCenter(int slot, float pos[3])
{
	if(slot >= 0 && slot < GROUPMIT_POOL)
	{
		b_GroupMit_FixedCenter[slot] = true;
		f_GroupMit_FixedPos[slot][0] = pos[0];
		f_GroupMit_FixedPos[slot][1] = pos[1];
		f_GroupMit_FixedPos[slot][2] = pos[2] + 5.0;
	}
}

stock void GroupMitigationSlot_SetMultiDetonate(int slot, int extraDetonations, float gap, float gapGrowth = 0.0)
{
	if(slot < 0 || slot >= GROUPMIT_POOL || !b_GroupMit_Active[slot])
		return;

	i_GroupMit_MultiLeft[slot] = (extraDetonations > 0) ? extraDetonations : 0;
	f_GroupMit_MultiGap[slot] = gap;
	f_GroupMit_MultiGapGrowth[slot] = gapGrowth;
	GroupMitigation_CountTextUpdate(slot);
}

stock void GroupMitigationSlot_SetFriendly(int slot, bool callInsideHook, int outsideVuln, float vulnDur = 60.0)
{
	if(slot < 0 || slot >= GROUPMIT_POOL || !b_GroupMit_Active[slot])
		return;

	b_GroupMit_Friendly[slot] = true;
	b_GroupMit_CallInsideHook[slot] = callInsideHook;
	i_GroupMit_OutsideVuln[slot] = (outsideVuln > 0) ? outsideVuln : 0;
	f_GroupMit_OutsideVulnDur[slot] = vulnDur;
}

stock void GroupMitigationSlot_SetAttackAttr(int slot, int attr)
{
	if(slot >= 0 && slot < GROUPMIT_POOL && b_GroupMit_Active[slot])
		i_GroupMit_AttackAttr[slot] = attr;
}

stock void GroupMitigationSlot_SetFullColor(int slot, int r, int g, int b)
{
	if(slot < 0 || slot >= GROUPMIT_POOL || !b_GroupMit_Active[slot])
		return;
	i_GroupMit_FullCol[slot][0] = r;
	i_GroupMit_FullCol[slot][1] = g;
	i_GroupMit_FullCol[slot][2] = b;
}

stock void GroupMitigationSlot_SetCountOffset(int slot, float zOffset)
{
	if(slot >= 0 && slot < GROUPMIT_POOL && b_GroupMit_Active[slot])
		f_GroupMit_CountZOff[slot] = zOffset;
}

stock void GroupMitigationSlot_SetMaxReduction(int slot, float frac)
{
	if(slot >= 0 && slot < GROUPMIT_POOL && b_GroupMit_Active[slot])
		f_GroupMit_MaxReduction[slot] = (frac < 0.0) ? 0.0 : ((frac > 1.0) ? 1.0 : frac);
}

stock void GroupMitigationSlot_SetIgnite(int slot, float duration)
{
	if(slot >= 0 && slot < GROUPMIT_POOL && b_GroupMit_Active[slot])
		f_GroupMit_IgniteDur[slot] = (duration < 0.0) ? 0.0 : duration;
}

static stock void GroupMitigation_CountTextUpdate(int slot)
{
	int shown = i_GroupMit_MultiLeft[slot] + 1;
	if(shown <= 0 || !b_GroupMit_Active[slot])
		return;

	char buffer[8];
	IntToString(shown, buffer, sizeof(buffer));

	int text = i_GroupMit_CountRef[slot] ? EntRefToEntIndex(i_GroupMit_CountRef[slot]) : INVALID_ENT_REFERENCE;
	if(text > 0 && IsValidEntity(text))
	{
		DispatchKeyValue(text, "message", buffer);
		return;
	}

	int caster = EntRefToEntIndex(i_GroupMit_Caster[slot]);
	if(caster <= 0 || !IsValidEntity(caster))
		return;

	float off[3];
	text = SpawnFormattedWorldText(buffer, off, 160, {255, 255, 255, 255}, caster);
	if(IsValidEntity(text))
	{
		AcceptEntityInput(text, "ClearParent");
		i_GroupMit_CountRef[slot] = EntIndexToEntRef(text);
	}
}

stock void GroupMitigationSlot_Cancel(int slot)
{
	if(slot >= 0 && slot < GROUPMIT_POOL)
	{
		for(int cl = 1; cl <= MaxClients; cl++)
			GroupMitigation_TetherArrowDestroy(i_GroupMit_TetherArrowRef[slot][cl]);
		AoeKit_RemoveTextRef(i_GroupMit_CountRef[slot]);
		b_GroupMit_Active[slot] = false;
	}
}

static int GroupMitigationSlot_CasterIndex(int slot)
{
	if(slot < 0 || slot >= GROUPMIT_POOL)
		return -1;
	return EntRefToEntIndex(i_GroupMit_Caster[slot]);
}

static void GroupMitigation_StopLoopFor(int caster)
{
	if(caster > 0 && f_GroupMit_NextSound[caster] != 0.0)
	{
		f_GroupMit_NextSound[caster] = 0.0;
		AoeKit_LoopStop(caster, g_GroupMitSound);
	}
}

stock int GroupMitigationSlot_Think(int slot)
{
	if(slot < 0 || slot >= GROUPMIT_POOL || !b_GroupMit_Active[slot])
		return AOEKIT_RESULT_CANCELLED;

	int caster = EntRefToEntIndex(i_GroupMit_Caster[slot]);
	if(caster <= 0 || !IsValidEntity(caster))
	{
		GroupMitigationSlot_Cancel(slot);
		return AOEKIT_RESULT_CANCELLED;
	}

	int target = GetClientOfUserId(i_GroupMit_TargetUserId[slot]);
	if(!AoeKit_ValidTarget(target))
	{
		if(b_GroupMit_FixedCenter[slot])
		{
			for(int cl = 1; cl <= MaxClients; cl++)
			{
				if(AoeKit_ValidTarget(cl))
				{
					i_GroupMit_TargetUserId[slot] = GetClientUserId(cl);
					target = cl;
					break;
				}
			}
		}
		if(!AoeKit_ValidTarget(target))
		{
			GroupMitigationSlot_Cancel(slot);
			return AOEKIT_RESULT_CANCELLED;
		}
	}

	float now = GetGameTime();
	float center[3];
	if(b_GroupMit_FixedCenter[slot])
	{
		center[0] = f_GroupMit_FixedPos[slot][0];
		center[1] = f_GroupMit_FixedPos[slot][1];
		center[2] = f_GroupMit_FixedPos[slot][2];
	}
	else
	{
		GetClientAbsOrigin(target, center);
		center[2] += 5.0;
	}

	if(f_GroupMit_NextDraw[slot] <= now)
	{
		f_GroupMit_NextDraw[slot] = now + 0.05;
		GroupMitigation_Draw(slot, target, center);
	}

	if(g_GroupMitSound[0] && f_GroupMit_NextSound[caster] <= now)
	{
		f_GroupMit_NextSound[caster] = now + g_GroupMitSoundLoop;
		AoeKit_LoopEmit(caster, g_GroupMitSound);
	}

	if(f_GroupMit_EndTime[slot] > now)
		return AOEKIT_RESULT_ACTIVE;

	GroupMitigation_Detonate(slot, caster, center);
	if(i_GroupMit_MultiLeft[slot] > 0)
	{
		i_GroupMit_MultiLeft[slot]--;
		f_GroupMit_EndTime[slot] = now + f_GroupMit_MultiGap[slot];
		f_GroupMit_MultiGap[slot] += f_GroupMit_MultiGapGrowth[slot];
		GroupMitigation_CountTextUpdate(slot);
		return AOEKIT_RESULT_ACTIVE;
	}
	GroupMitigationSlot_Cancel(slot);
	return AOEKIT_RESULT_DETONATED;
}

stock int GroupMitigation_ThinkAll(int caster)
{
	int ref = EntIndexToEntRef(caster);
	int active;
	for(int slot; slot < GROUPMIT_POOL; slot++)
	{
		if(b_GroupMit_Active[slot] && i_GroupMit_Caster[slot] == ref && GroupMitigationSlot_Think(slot) == AOEKIT_RESULT_ACTIVE)
			active++;
	}

	if(!active && f_GroupMit_NextSound[caster] != 0.0)
	{
		f_GroupMit_NextSound[caster] = 0.0;
		AoeKit_LoopStop(caster, g_GroupMitSound);
	}

	return active;
}

stock void GroupMitigation_CancelAll(int caster)
{
	if(f_GroupMit_NextSound[caster] != 0.0)
	{
		f_GroupMit_NextSound[caster] = 0.0;
		AoeKit_LoopStop(caster, g_GroupMitSound);
	}

	int ref = EntIndexToEntRef(caster);
	for(int slot; slot < GROUPMIT_POOL; slot++)
	{
		if(b_GroupMit_Active[slot] && i_GroupMit_Caster[slot] == ref)
			GroupMitigationSlot_Cancel(slot);
	}
}

static stock void GroupMitigation_Draw(int slot, int target, float center[3])
{
	float radius = f_GroupMit_Radius[slot];
	float now = GetGameTime();

	int gmTotal, gmInside;
	for(int cl = 1; cl <= MaxClients; cl++)
	{
		if(!AoeKit_ValidTarget(cl))
			continue;
		float pp[3];
		GetClientAbsOrigin(cl, pp);
		if(!GROUPMIT_HOLLOW_TOTAL_ALL && !GroupMitigation_InHollow(slot, center, pp))
			continue;
		gmTotal++;
		float ddx = pp[0] - center[0];
		float ddy = pp[1] - center[1];
		if((ddx * ddx + ddy * ddy) <= (radius * radius))
			gmInside++;
	}
	float fillFrac = (gmTotal > 0) ? (float(gmInside) / float(gmTotal)) : 0.0;

	int cr, cg, cb;
	if(fillFrac < 0.5)
	{
		float ft = fillFrac / 0.5;
		cr = 255;
		cg = RoundToNearest(40.0 + (110.0 * ft));
		cb = 40;
	}
	else if(fillFrac < 0.75)
	{
		float ft = (fillFrac - 0.5) / 0.25;
		cr = 255;
		cg = RoundToNearest(150.0 + (70.0 * ft));
		cb = 40;
	}
	else
	{
		float ft = (fillFrac - 0.75) / 0.25;
		cr = RoundToNearest(255.0 + ((float(i_GroupMit_FullCol[slot][0]) - 255.0) * ft));
		cg = RoundToNearest(220.0 + ((float(i_GroupMit_FullCol[slot][1]) - 220.0) * ft));
		cb = RoundToNearest(40.0 + ((float(i_GroupMit_FullCol[slot][2]) - 40.0) * ft));
	}

	if(i_GroupMit_CountRef[slot])
	{
		int countText = EntRefToEntIndex(i_GroupMit_CountRef[slot]);
		if(countText > 0 && IsValidEntity(countText))
		{
			float textPos[3];
			textPos = center;
			textPos[2] += f_GroupMit_CountZOff[slot];
			TeleportEntity(countText, textPos, NULL_VECTOR, NULL_VECTOR);
		}
		else
		{
			i_GroupMit_CountRef[slot] = 0;
		}
	}

	spawnRing_Vectors(center, radius * 2.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, cr, cg, cb, 130, 1, 0.1, 3.0, 0.1, 3);

	if(f_GroupMit_HollowRadius[slot] > 0.0)
	{
		if(f_GroupMit_HollowRadius[slot] > 2000.0)
			AoeKit_DrawBigRing(center, f_GroupMit_HollowRadius[slot], 6.0, GROUPMIT_HOLLOW_COL[0], GROUPMIT_HOLLOW_COL[1], GROUPMIT_HOLLOW_COL[2], GROUPMIT_HOLLOW_COL[3], 3.0, 0.1);
		else
			spawnRing_Vectors(center, f_GroupMit_HollowRadius[slot] * 2.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, GROUPMIT_HOLLOW_COL[0], GROUPMIT_HOLLOW_COL[1], GROUPMIT_HOLLOW_COL[2], GROUPMIT_HOLLOW_COL[3], 1, 0.1, 3.0, 0.1, 3);
	}

	float cycle = 1.0;
	float t = now - (float(RoundToFloor(now / cycle)) * cycle);
	int fallAlpha = RoundToNearest(255.0 * (1.0 - t));
	if(fallAlpha >= 8)
	{
		for(int k; k < 3; k++)
			spawnRing_Vectors(center, radius * 2.0, 0.0, 0.0, (50.0 * float(k + 1)) - (50.0 * t), AOEKIT_LASERBEAM, cr, cg, cb, fallAlpha, 1, 0.06, 2.0, 0.1, 3);
	}

	int inAlpha = RoundToNearest(255.0 * t);
	if(inAlpha >= 8)
	{
		float tipDist = radius + (50.0 * (1.0 - t));
		float size = radius * 1.05;
		if(size > 180.0) size = 180.0;
		for(int lvl; lvl < 3; lvl++)
		{
			for(int c; c < 4; c++)
			{
				float dir[3];
				dir[0] = (c == 0) ? 0.0 : ((c == 1) ? 1.0 : ((c == 2) ? 0.0 : -1.0));
				dir[1] = (c == 0) ? 1.0 : ((c == 1) ? 0.0 : ((c == 2) ? -1.0 : 0.0));
				GroupMitigation_DrawArrow(center, dir, tipDist, size, inAlpha, 50.0 * float(lvl), cr, cg, cb);
			}
		}
	}

	bool outsideThisTick[MAXPLAYERS + 1];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!AoeKit_ValidTarget(client))
			continue;
		if(client == target && !b_GroupMit_FixedCenter[slot])
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		float dx = pos[0] - center[0];
		float dy = pos[1] - center[1];
		float dist = SquareRoot((dx * dx) + (dy * dy));
		if(dist <= radius)
			continue;
		if(!GroupMitigation_InHollow(slot, center, pos))
			continue;

		outsideThisTick[client] = true;

		int color[4];
		color[0] = cr;
		color[1] = cg;
		color[2] = cb;
		color[3] = 160;

		float a[3], b2[3];
		WorldSpaceCenter(client, a);
		if(b_GroupMit_FixedCenter[slot])
		{
			b2[0] = center[0];
			b2[1] = center[1];
			b2[2] = center[2] + 36.0;
		}
		else
		{
			WorldSpaceCenter(target, b2);
		}
		TE_SetupBeamPoints(a, b2, g_AoeKitLaser, -1, 0, 0, 0.1, 2.0, 2.0, 0, 0.0, color, 0);
		TE_SendToAll();

		float arrowPos[3];
		arrowPos[0] = pos[0] - (dx / dist) * 50.0;
		arrowPos[1] = pos[1] - (dy / dist) * 50.0;
		arrowPos[2] = pos[2] + 5.0;

		float yaw = ArcTangent2(-dy, -dx) * (180.0 / 3.14159265);

		if(g_GroupMitArrowDebug)
		{
			static const int dbgGreen[4] = {0, 255, 0, 255};
			float pinTop[3], dirEnd[3];
			pinTop[0] = arrowPos[0];
			pinTop[1] = arrowPos[1];
			pinTop[2] = arrowPos[2] + 60.0;
			dirEnd[0] = arrowPos[0] - (dx / dist) * 80.0;
			dirEnd[1] = arrowPos[1] - (dy / dist) * 80.0;
			dirEnd[2] = arrowPos[2];
			TE_SetupBeamPoints(arrowPos, pinTop, g_AoeKitLaser, -1, 0, 0, 0.1, 3.0, 3.0, 0, 0.0, dbgGreen, 0);
			TE_SendToAll();
			TE_SetupBeamPoints(arrowPos, dirEnd, g_AoeKitLaser, -1, 0, 0, 0.1, 3.0, 3.0, 0, 0.0, dbgGreen, 0);
			TE_SendToAll();
		}

		if(!i_GroupMit_TetherArrowRef[slot][client])
			i_GroupMit_TetherArrowRef[slot][client] = GroupMitigation_TetherArrowCreate(arrowPos, yaw, cr, cg, cb, 160);
		else
			GroupMitigation_TetherArrowUpdate(i_GroupMit_TetherArrowRef[slot][client], arrowPos, yaw, cr, cg, cb, 160);
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!outsideThisTick[client] && i_GroupMit_TetherArrowRef[slot][client])
			GroupMitigation_TetherArrowDestroy(i_GroupMit_TetherArrowRef[slot][client]);
	}
}

static stock void GroupMitigation_Detonate(int slot, int caster, float center[3])
{
	float radius = f_GroupMit_Radius[slot];
	float base = f_GroupMit_Damage[slot];

	int total;
	int inside;
	bool isInside[MAXPLAYERS + 1];
	bool outOfRange[MAXPLAYERS + 1];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!AoeKit_ValidTarget(client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		if(!GroupMitigation_InHollow(slot, center, pos))
		{
			outOfRange[client] = true;
			if(!GROUPMIT_HOLLOW_TOTAL_ALL)
				continue;
		}
		total++;
		float dx = pos[0] - center[0];
		float dy = pos[1] - center[1];
		float dz = pos[2] - center[2];
		if(((dx * dx) + (dy * dy)) <= (radius * radius) && dz <= 120.0 && dz >= -120.0)
		{
			inside++;
			isInside[client] = true;
		}
	}

	int pr = 255, pg = 40, pb = 40;
	if(total > 0)
	{
		float ratio = float(inside) / float(total);
		if(ratio <= 0.5)
		{
			float t = ratio / 0.5;
			pr = 255;
			pg = RoundToFloor(40.0 + (150.0 - 40.0) * t);
			pb = 40;
		}
		else if(ratio <= 0.75)
		{
			float t = (ratio - 0.5) / 0.25;
			pr = 255;
			pg = RoundToFloor(150.0 + (220.0 - 150.0) * t);
			pb = 40;
		}
		else
		{
			float t = (ratio - 0.75) / 0.25;
			pr = RoundToFloor(255.0 + (float(i_GroupMit_FullCol[slot][0]) - 255.0) * t);
			pg = RoundToFloor(220.0 + (float(i_GroupMit_FullCol[slot][1]) - 220.0) * t);
			pb = RoundToFloor(40.0 + (float(i_GroupMit_FullCol[slot][2]) - 40.0) * t);
		}
	}

	float pulse[3];
	pulse = center;
	for(int seq = 1; seq <= 4; seq++)
	{
		spawnRing_Vectors(pulse, 1.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, pr, pg, pb, 140, 1, 0.33, 6.0, 0.4, 1, (radius * 4.0) / float(seq));
		pulse[2] += 60.0;
	}
	DataPack pack = new DataPack();
	pack.WriteFloat(center[0]);
	pack.WriteFloat(center[1]);
	pack.WriteFloat(center[2]);
	pack.WriteCell(1);
	RequestFrame(MakeExplosionFrameLater, pack);
	CreateEarthquake(center, 1.0, radius * 2.5, 16.0, 255.0);
	KillFeed_SetKillIcon(caster, "tf_projectile_rocket");

	if(!total)
		return;

	if(b_GroupMit_Friendly[slot])
	{
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!AoeKit_ValidTarget(client) || outOfRange[client])
				continue;

			if(isInside[client])
			{
				if(b_GroupMit_CallInsideHook[slot])
					GroupMitigation_OnFriendlyInside(caster, client);
			}
			else if(i_GroupMit_OutsideVuln[slot] > 0)
			{
				VulnerabilityStack_Apply(caster, client, f_GroupMit_OutsideVulnDur[slot], i_GroupMit_OutsideVuln[slot]);
			}
		}
		return;
	}

	float dmgInside = base * (1.0 - (f_GroupMit_MaxReduction[slot] * (float(inside) / float(total))));
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!AoeKit_ValidTarget(client) || outOfRange[client])
			continue;

		if(isInside[client] && f_GroupMit_IgniteDur[slot] > 0.0)
			GroupMitigation_OnIgnite(caster, client, f_GroupMit_IgniteDur[slot]);

		float dmg = isInside[client] ? dmgInside : base;
		if(dmg > 0.5)
		{
			if(isInside[client] && i_GroupMit_AttackAttr[slot] != AOEKIT_ATTR_NONE)
			{
				AoeKit_SetAttackAttr(i_GroupMit_AttackAttr[slot]);
				SDKHooks_TakeDamage(client, caster, caster, dmg, DMG_BLAST, -1, _, center);
				AoeKit_SetAttackAttr(AOEKIT_ATTR_NONE);
			}
			else
			{
				SDKHooks_TakeDamage(client, caster, caster, dmg, DMG_BLAST, -1, _, center);
			}
		}
	}
}

static bool b_SpreadAOE_Active[SPREADAOE_POOL];
static int i_SpreadAOE_Caster[SPREADAOE_POOL];
static int i_SpreadAOE_TargetUserId[SPREADAOE_POOL];
static float f_SpreadAOE_StartTime[SPREADAOE_POOL];
static float f_SpreadAOE_EndTime[SPREADAOE_POOL];
static float f_SpreadAOE_Radius[SPREADAOE_POOL];
static float f_SpreadAOE_Damage[SPREADAOE_POOL];
static float f_SpreadAOE_VulnDur[SPREADAOE_POOL];
static int i_SpreadAOE_VulnStacks[SPREADAOE_POOL];
static float f_SpreadAOE_SharedCatchDur[SPREADAOE_POOL];
static int i_SpreadAOE_SkullRef[SPREADAOE_POOL];
static int i_SpreadAOE_DiscRef[SPREADAOE_POOL];
static int i_SpreadAOE_ColorState[SPREADAOE_POOL];
static float f_SpreadAOE_NextDraw[SPREADAOE_POOL];
static float f_SpreadAOE_NextSound[MAXENTITIES];

static int i_SpreadAOE_AttackAttr[SPREADAOE_POOL];

stock int SpreadAOESlot_Create(int caster, int target, float radius, float damage, float castTime, int vulnStacks = 2, float vulnDur = 60.0, bool skullIcon = false, float sharedCatchDur = 0.0)
{
	if(!AoeKit_ValidTarget(target))
		return -1;

	for(int slot; slot < SPREADAOE_POOL; slot++)
	{
		if(b_SpreadAOE_Active[slot])
			continue;

		b_SpreadAOE_Active[slot] = true;
		i_SpreadAOE_Caster[slot] = EntIndexToEntRef(caster);
		i_SpreadAOE_TargetUserId[slot] = GetClientUserId(target);
		f_SpreadAOE_StartTime[slot] = GetGameTime();
		f_SpreadAOE_EndTime[slot] = GetGameTime() + castTime;
		f_SpreadAOE_Radius[slot] = radius;
		f_SpreadAOE_Damage[slot] = damage;
		f_SpreadAOE_VulnDur[slot] = vulnDur;
		i_SpreadAOE_VulnStacks[slot] = vulnStacks;
		f_SpreadAOE_SharedCatchDur[slot] = sharedCatchDur;
		i_SpreadAOE_SkullRef[slot] = 0;
		f_SpreadAOE_NextDraw[slot] = 0.0;
		i_SpreadAOE_AttackAttr[slot] = AOEKIT_ATTR_NONE;
		i_SpreadAOE_ColorState[slot] = -1;
		float discAt[3];
		GetClientAbsOrigin(target, discAt);
		i_SpreadAOE_DiscRef[slot] = AoeKit_DiscCreate(discAt, radius, 255, 160, 40);

		if(skullIcon)
		{
			float off[3];
			off[2] = 20.0;
			int text = SpawnFormattedWorldText(g_SpreadAOE_SkullIconText, off, 12, {160, 40, 220, 255}, target);
			if(IsValidEntity(text))
				i_SpreadAOE_SkullRef[slot] = EntIndexToEntRef(text);
		}
		return slot;
	}
	return -1;
}

stock void SpreadAOESlot_SetTarget(int slot, int client)
{
	if(slot < 0 || slot >= SPREADAOE_POOL || !b_SpreadAOE_Active[slot])
		return;
	if(!AoeKit_ValidTarget(client))
		return;

	i_SpreadAOE_TargetUserId[slot] = GetClientUserId(client);

	if(i_SpreadAOE_SkullRef[slot])
	{
		AoeKit_RemoveTextRef(i_SpreadAOE_SkullRef[slot]);
		float off[3];
		off[2] = 20.0;
		int text = SpawnFormattedWorldText(g_SpreadAOE_SkullIconText, off, 12, {160, 40, 220, 255}, client);
		if(IsValidEntity(text))
			i_SpreadAOE_SkullRef[slot] = EntIndexToEntRef(text);
	}
}

stock void SpreadAOESlot_SetAttackAttr(int slot, int attr)
{
	if(slot >= 0 && slot < SPREADAOE_POOL && b_SpreadAOE_Active[slot])
		i_SpreadAOE_AttackAttr[slot] = attr;
}

stock int SpreadAOESlot_TargetUserId(int slot)
{
	if(slot < 0 || slot >= SPREADAOE_POOL || !b_SpreadAOE_Active[slot])
		return 0;
	return i_SpreadAOE_TargetUserId[slot];
}

stock void SpreadAOESlot_Cancel(int slot)
{
	if(slot < 0 || slot >= SPREADAOE_POOL)
		return;

	AoeKit_RemoveTextRef(i_SpreadAOE_SkullRef[slot]);
	AoeKit_DiscDestroy(i_SpreadAOE_DiscRef[slot]);
	b_SpreadAOE_Active[slot] = false;
}

stock int SpreadAOESlot_Think(int slot)
{
	if(slot < 0 || slot >= SPREADAOE_POOL || !b_SpreadAOE_Active[slot])
		return AOEKIT_RESULT_CANCELLED;

	int caster = EntRefToEntIndex(i_SpreadAOE_Caster[slot]);
	if(caster <= 0 || !IsValidEntity(caster))
	{
		SpreadAOESlot_Cancel(slot);
		return AOEKIT_RESULT_CANCELLED;
	}

	int target = GetClientOfUserId(i_SpreadAOE_TargetUserId[slot]);
	if(!AoeKit_ValidTarget(target))
	{
		SpreadAOESlot_Cancel(slot);
		return AOEKIT_RESULT_CANCELLED;
	}

	float now = GetGameTime();
	float center[3];
	GetClientAbsOrigin(target, center);
	center[2] += 5.0;

	AoeKit_DiscMove(i_SpreadAOE_DiscRef[slot], center);

	if(f_SpreadAOE_NextDraw[slot] <= now)
	{
		f_SpreadAOE_NextDraw[slot] = now + 0.05;
		float frac = (f_SpreadAOE_EndTime[slot] - now) / (f_SpreadAOE_EndTime[slot] - f_SpreadAOE_StartTime[slot]);
		if(frac < 0.0) frac = 0.0;

		int occupants;
		float radius = f_SpreadAOE_Radius[slot];
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!AoeKit_ValidTarget(client))
				continue;

			float pos[3];
			GetClientAbsOrigin(client, pos);
			float dx = pos[0] - center[0];
			float dy = pos[1] - center[1];
			float dz = pos[2] - center[2];
			if(((dx * dx) + (dy * dy)) <= (radius * radius) && dz <= 120.0 && dz >= -120.0)
				occupants++;
		}

		int state = (occupants >= 2) ? 1 : 0;
		if(state != i_SpreadAOE_ColorState[slot])
		{
			i_SpreadAOE_ColorState[slot] = state;
			if(state)
				AoeKit_DiscRecolor(i_SpreadAOE_DiscRef[slot], 255, 40, 40);
			else
				AoeKit_DiscRecolor(i_SpreadAOE_DiscRef[slot], 255, 160, 40);
		}
		int ringG = state ? 40 : 160;

		spawnRing_Vectors(center, f_SpreadAOE_Radius[slot] * 2.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, 255, ringG, 40, 140, 1, 0.1, 3.0, 0.1, 3);
		if(frac > 0.02)
			spawnRing_Vectors(center, f_SpreadAOE_Radius[slot] * frac * 2.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, 255, ringG, 40, 120, 1, 0.1, 4.0, 0.1, 3);
	}

	if(g_SpreadAOESound[0] && f_SpreadAOE_NextSound[caster] <= now)
	{
		f_SpreadAOE_NextSound[caster] = now + g_SpreadAOESoundLoop;
		AoeKit_LoopEmit(caster, g_SpreadAOESound);
	}

	if(f_SpreadAOE_EndTime[slot] > now)
		return AOEKIT_RESULT_ACTIVE;

	SpreadAOE_Detonate(slot, caster, target, center);
	SpreadAOESlot_Cancel(slot);
	return AOEKIT_RESULT_DETONATED;
}

static stock void SpreadAOE_Detonate(int slot, int caster, int target, float center[3])
{
	float radius = f_SpreadAOE_Radius[slot];

	float pulse[3];
	pulse = center;
	for(int seq = 1; seq <= 4; seq++)
	{
		spawnRing_Vectors(pulse, 1.0, 0.0, 0.0, 0.0, AOEKIT_LASERBEAM, 255, 40, 40, 140, 1, 0.33, 6.0, 0.4, 1, (radius * 4.0) / float(seq));
		pulse[2] += 60.0;
	}
	DataPack pack = new DataPack();
	pack.WriteFloat(center[0]);
	pack.WriteFloat(center[1]);
	pack.WriteFloat(center[2]);
	pack.WriteCell(1);
	RequestFrame(MakeExplosionFrameLater, pack);
	CreateEarthquake(center, 1.0, radius * 2.5, 16.0, 255.0);
	KillFeed_SetKillIcon(caster, "tf_projectile_rocket");

	bool isInside[MAXPLAYERS + 1];
	int inside;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!AoeKit_ValidTarget(client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		float dx = pos[0] - center[0];
		float dy = pos[1] - center[1];
		float dz = pos[2] - center[2];
		if(((dx * dx) + (dy * dy)) > (radius * radius) || dz > 120.0 || dz < -120.0)
			continue;

		isInside[client] = true;
		inside++;
	}

	bool sharedCatch = (f_SpreadAOE_SharedCatchDur[slot] > 0.0 && inside >= 2);
	AoeKit_SetAttackAttr(i_SpreadAOE_AttackAttr[slot]);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!isInside[client])
			continue;

		SDKHooks_TakeDamage(client, caster, caster, f_SpreadAOE_Damage[slot], DMG_BLAST, -1, _, center);
		if(!AoeKit_ValidTarget(client))
			continue;

		if(sharedCatch)
		{
			SpreadAOE_OnSharedCatch(caster, client, f_SpreadAOE_SharedCatchDur[slot]);
		}
		else if(f_SpreadAOE_SharedCatchDur[slot] <= 0.0 && client != target)
		{
			VulnerabilityStack_Apply(caster, client, f_SpreadAOE_VulnDur[slot], i_SpreadAOE_VulnStacks[slot]);
		}
	}
	AoeKit_SetAttackAttr(AOEKIT_ATTR_NONE);

	if(sharedCatch)
		SpreadAOE_SharedCatchSound(caster);
}

stock int SpreadAOE_ThinkAll(int caster)
{
	int ref = EntIndexToEntRef(caster);
	int active;
	for(int slot; slot < SPREADAOE_POOL; slot++)
	{
		if(b_SpreadAOE_Active[slot] && i_SpreadAOE_Caster[slot] == ref && SpreadAOESlot_Think(slot) == AOEKIT_RESULT_ACTIVE)
			active++;
	}

	if(!active && f_SpreadAOE_NextSound[caster] != 0.0)
	{
		f_SpreadAOE_NextSound[caster] = 0.0;
		AoeKit_LoopStop(caster, g_SpreadAOESound);
	}

	return active;
}

stock void SpreadAOE_CancelAll(int caster)
{
	if(f_SpreadAOE_NextSound[caster] != 0.0)
	{
		f_SpreadAOE_NextSound[caster] = 0.0;
		AoeKit_LoopStop(caster, g_SpreadAOESound);
	}

	int ref = EntIndexToEntRef(caster);
	for(int slot; slot < SPREADAOE_POOL; slot++)
	{
		if(b_SpreadAOE_Active[slot] && i_SpreadAOE_Caster[slot] == ref)
			SpreadAOESlot_Cancel(slot);
	}
}

public Action AoeKit_WatchdogThink(Handle timer)
{
	for(int slot; slot < GROUPMIT_POOL; slot++)
	{
		if(b_GroupMit_Active[slot] && EntRefToEntIndex(i_GroupMit_Caster[slot]) <= 0)
			GroupMitigationSlot_Cancel(slot);
	}
	for(int slot; slot < SPREADAOE_POOL; slot++)
	{
		if(b_SpreadAOE_Active[slot] && EntRefToEntIndex(i_SpreadAOE_Caster[slot]) <= 0)
			SpreadAOESlot_Cancel(slot);
	}

	for(int i = 1; i < MAXENTITIES; i++)
	{
		bool present = (i <= MaxClients) ? IsClientInGame(i) : IsValidEntity(i);
		if(present)
			continue;

		if(f_GroupMit_NextSound[i] != 0.0)
		{
			f_GroupMit_NextSound[i] = 0.0;
			AoeKit_LoopStop(i, g_GroupMitSound);
		}
		if(f_SpreadAOE_NextSound[i] != 0.0)
		{
			f_SpreadAOE_NextSound[i] = 0.0;
			AoeKit_LoopStop(i, g_SpreadAOESound);
		}
	}

	for(int r; r < AOEKIT_FILL_REG; r++)
	{
		if(g_AoeKitFillRegRef[r] && EntRefToEntIndex(g_AoeKitFillRegRef[r]) <= 0)
			g_AoeKitFillRegRef[r] = 0;
	}

	return Plugin_Continue;
}

stock void AoeKit_SetAttackAttr(int attr)
{
	g_AoeKitAttackAttr = attr;
}

stock int AoeKit_GetAttackAttr()
{
	return g_AoeKitAttackAttr;
}

stock void GroupMitigation_OnFriendlyInside(int caster, int client)
{
	#pragma unused caster
	#pragma unused client
}

stock void GroupMitigation_OnIgnite(int caster, int client, float duration)
{
	#pragma unused caster
	#pragma unused client
	#pragma unused duration
}

stock void SpreadAOE_OnSharedCatch(int caster, int client, float duration)
{
	#pragma unused caster
	#pragma unused client
	#pragma unused duration
}

void AoeKit_MapStart()
{
	g_AoeKitLaser = PrecacheModel(AOEKIT_LASERBEAM);

	if(g_GroupMitSound[0])
		PrecacheSound(g_GroupMitSound);
	if(g_SpreadAOESound[0])
		PrecacheSound(g_SpreadAOESound);
	PrecacheSoundArray(g_SpreadAOESharedSounds);

	if(!AOEKIT_FILL_DEBUG)
		g_AoeKitFillDbgTimer = false;
	g_AoeKitFillScaleWarned = false;

	g_AoeKitFillCircleOk = AOEKIT_WANT_FILL && AoeKit_GateMaterial(AOEKIT_FILL_SPRITE_CIRCLE);
	g_AoeKitFillCircleBigOk = g_AoeKitFillCircleOk && AoeKit_GateMaterial(AOEKIT_FILL_SPRITE_CIRCLE_BIG);
	if(g_AoeKitFillCircleOk)
		PrecacheModel(g_AoeKitFillMatCircle);
	else if(AOEKIT_WANT_FILL)
		LogMessage("aoe kit: fill sheet missing at materials/%s - spread AOE circles draw without a fill", AOEKIT_FILL_SPRITE_CIRCLE);
	if(g_AoeKitFillCircleBigOk)
		PrecacheModel(g_AoeKitFillMatCircleBig);

	g_GroupMitArrowOk = AOEKIT_WANT_ARROWS && AoeKit_GateMaterial(g_GroupMit_TetherArrowMat);
	if(g_GroupMitArrowOk)
		PrecacheModel(g_GroupMit_TetherArrowMat);
	else if(AOEKIT_WANT_ARROWS)
		LogMessage("aoe kit: arrow sheet missing at materials/%s - group mitigation tethers draw without ground arrows", g_GroupMit_TetherArrowMat);

	Vulnerability_Setup();

	if(!g_AoeKitWatchdogUp)
	{
		g_AoeKitWatchdogUp = true;
		CreateTimer(0.5, AoeKit_WatchdogThink, _, TIMER_REPEAT);
	}

#if defined AOEKIT_DEV_COMMANDS
	if(!g_AoeKitCmdReg)
	{
		g_AoeKitCmdReg = true;
		RegAdminCmd("sm_groupmit_test", GroupMitigation_TestCmd, ADMFLAG_ROOT, "spawn/cancel a test group mitigation marker: sm_groupmit_test [radius]");
		RegAdminCmd("sm_groupmit_arrowoffset", GroupMitigation_ArrowOffsetCmd, ADMFLAG_ROOT, "live-tune tether arrow offset: sm_groupmit_arrowoffset x y [z]");
		RegAdminCmd("sm_groupmit_arrowscale", GroupMitigation_ArrowScaleCmd, ADMFLAG_ROOT, "live-tune tether arrow scale: sm_groupmit_arrowscale <value>");
		RegAdminCmd("sm_groupmit_arrowyaw", GroupMitigation_ArrowYawCmd, ADMFLAG_ROOT, "live-tune tether arrow in-plane rotation: sm_groupmit_arrowyaw <degrees>");
		RegAdminCmd("sm_groupmit_arrowdebug", GroupMitigation_ArrowDebugCmd, ADMFLAG_ROOT, "toggle tether arrow debug beams (intended center pin + direction line)");
		RegAdminCmd("sm_aoekit_filloffset", AoeKit_FillOffsetCmd, ADMFLAG_ROOT, "live-tune GLOBAL fill offsets: sm_aoekit_filloffset x y [z] [upFrac rightFrac]");
		RegAdminCmd("sm_aoekit_filldebug", AoeKit_FillDebugCmd, ADMFLAG_ROOT, "show every fill's intended vs actual position: <0|1>");
	}
#endif
}

#define SPREADAOE_VULN_AMPLIFIES

#define VULNERABILITY_BUFF "Vulnerability"
#define VULNERABILITY_MAX 10

static int i_VulnStacks[MAXPLAYERS + 1];

static void Vulnerability_Setup()
{
	StatusEffect data;
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), VULNERABILITY_BUFF);
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "!");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	data.Positive = false;
	data.ShouldScaleWithPlayerCount = false;
#if defined SPREADAOE_VULN_AMPLIFIES
	data.DamageTakenMulti = 0.0;
	data.OnTakeDamage_TakenFunc = Vulnerability_TakenFunc;
#endif
	data.HudDisplay_Func = Vulnerability_Hud;
	StatusEffect_AddGlobal(data);
}

#if defined SPREADAOE_VULN_AMPLIFIES
static float Vulnerability_TakenFunc(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int damagetype, float basedamage, float DamageBuffExtraScaling)
{
	if(victim < 1 || victim > MaxClients)
		return 0.0;

	return basedamage * (float(i_VulnStacks[victim]) * 0.1) * DamageBuffExtraScaling;
}
#endif

static void Vulnerability_Hud(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	if(victim < 1 || victim > MaxClients)
		return;

	Format(HudToDisplay, SizeOfChar, "VULN[%d/%d]", i_VulnStacks[victim], VULNERABILITY_MAX);
}

stock void VulnerabilityStack_Apply(int owner, int victim, float duration, int stacks = 1)
{
	if(victim <= 0 || victim > MaxClients || !IsClientInGame(victim))
		return;

	float left;
	if(!HasSpecificBuff(victim, VULNERABILITY_BUFF, _, _, left))
	{
		left = 0.0;
		i_VulnStacks[victim] = 0;
	}

	if(i_VulnStacks[victim] + stacks > VULNERABILITY_MAX)
	{
		i_VulnStacks[victim] = 0;
		RemoveSpecificBuff(victim, VULNERABILITY_BUFF);
		if(IsPlayerAlive(victim))
			ForcePlayerSuicide(victim);

		return;
	}

	i_VulnStacks[victim] += stacks;
	ApplyStatusEffect(owner, victim, VULNERABILITY_BUFF, left + duration);
}
