#pragma semicolon 1
#pragma newdecls required


static int FT_ReflectRef[MAXENTITIES];
static int FT_ReflectIcon[MAXENTITIES];
static int FT_ReflectColor[MAXENTITIES][5];
#define FT_PARRY_LENGTH	3.0
#define FT_PARRY_NAME	"Parry"
#define FT_PARRY_BAR_HEAD	82.0
#define FT_PARRY_BAR_GAP	20.0
static int FT_ParryRef[MAXENTITIES];
static float FT_ParryFrom[MAXENTITIES];
static float FT_ParryTo[MAXENTITIES];
static int FT_BurnImmuneRef[MAXENTITIES];
static int FT_EnmityExemptRef[MAXENTITIES];
static int FT_JumpRef[MAXENTITIES];
static float FT_JumpUntil[MAXENTITIES];
static int FT_ChargeRef[MAXENTITIES];
static float FT_ChargeHit[MAXENTITIES];
static int FT_DdtBoostedRef[MAXENTITIES];
static float FT_RocketForce[MAXENTITIES];
#define FT_COPY_INERT		0
#define FT_COPY_ARMOR		1
#define FT_COPY_PERK		2
static int FT_CopyNPCId;
static Handle FT_Timer;
static int FT_HitRef[MAXENTITIES];
static float FT_HitTime[MAXENTITIES];
static int FT_CopyRef[MAXENTITIES];
static int FT_CopyKind[MAXENTITIES];
static int FT_ArmourRef[MAXENTITIES];
static int FT_PerkRef[MAXENTITIES];
static int FT_Perk[MAXENTITIES];
static float FT_TeslarReady[MAXENTITIES];
static char FT_PendingModel[PLATFORM_MAX_PATH];
static char FT_PendingScale[16];
static float FT_PendingDims[3];
#define FT_SWORD_CORE			3
#define FT_SWORD_EXTRA			12
#define FT_SWORD_MAX			15
#define FT_SWORD_DELAY			5.0
#define FT_SWORD_SOLO_LOCK		1.5
#define FT_SWORD_PULSE			0.5
#define FT_SWORD_HP_SHARE		0.1
#define FT_SWORD_TAUNT			4000.0
#define FT_SWORD_VULNERABLE		1.0
#define FT_SWORD_BLAST_RADIUS	1000.0
#define FT_SWORD_BLAST_DAMAGE	99999.0
#define FT_SWORD_TICK			0.1
static const int FT_SwordCount[DIFF_TIER_MAX] = {0, 0, 0, 1, 3};
static const float FT_SwordAt[DIFF_TIER_MAX][FT_SWORD_CORE] =
{
	{0.0, 0.0, 0.0},
	{0.0, 0.0, 0.0},
	{0.0, 0.0, 0.0},
	{0.5, 0.0, 0.0},
	{0.75, 0.5, 0.25}
};
static int FT_SwordBoss = INVALID_ENT_REFERENCE;
static bool FT_SwordOver;
static int FT_SwordFired;
static int FT_SwordRef[FT_SWORD_MAX] = {INVALID_ENT_REFERENCE, ...};
static int FT_SwordTargetUser[FT_SWORD_MAX];
static float FT_SwordBoomAt[FT_SWORD_MAX];
static float FT_SwordPos[FT_SWORD_MAX][3];
static bool FT_SwordLocked[FT_SWORD_MAX];
static float FT_SwordPulseAt[FT_SWORD_MAX];
static float FT_SwordHp[FT_SWORD_MAX];
#define FT_LS_CAST_NAME			"Limit Ascension: True Fusion Warrior"
#define FT_LS_BREAK_NAME		"Limit Ascension: Black Stars Over Irln"
#define FT_LS_ANIM				"layer_taunt_flag_medic"
#define FT_LS_ANIM_PLAIN		"taunt_flag_medic"
#define FT_LS_HEALTH_PART		10
#define FT_LS_FLAG_MODEL		"models/workshop/player/items/all_class/taunt_flag/taunt_flag.mdl"
#define FT_LS_SWORD_SHARE		3
#define FT_LS_SWORD_HP			0.05
#define FT_LS_GM_TIME			15.0
#define FT_LS_GM_RADIUS			250.0
#define FT_LS_GM_DAMAGE			500.0
#define FT_LS_SPREAD_TIME		3.0
#define FT_LS_SPREAD_RADIUS		150.0
#define FT_LS_SPREAD_DAMAGE		100.0
#define FT_LS_BREAK_TIME		10.0
static const int FT_SwordCountThird[DIFF_TIER_MAX] = {0, 0, 0, 0, 1};
#define FT_WALDCH_AT				0.8
#define FT_WALDCH_DELAY				3.0
#define FT_WALDCH_HP_SHARE			0.5
#define FT_WALDCH_DAMAGE			0.8
#define FT_WALDCH_FURY_DAMAGE		1.5
#define FT_WALDCH_FURY_SPEED		1.5
#define FT_WALDCH_SOUND				"ambient_mp3/rottenburg/rottenburg_belltower.mp3"
static int FT_WaldchState;
static float FT_WaldchAt;
static int FT_WaldchRef = INVALID_ENT_REFERENCE;
static int FT_SwordHeld[MAXPLAYERS + 1];
static float FT_BlastAt;
static int FT_BlastCount;
static float FT_BlastPos[FT_SWORD_MAX][3];
static Handle FT_SwordTimer;

static bool FT_IsLivePlayer(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red && dieingstate[client] == 0 && TeutonType[client] == 0;
}

bool FT_IsBehind(int attacker, int victim)
{
	if(victim < 1 || victim > MaxClients || !IsClientInGame(victim))
		return false;

	float eye[3], fwd[3], a[3], v[3], toAttacker[3];
	GetClientEyeAngles(victim, eye);
	eye[0] = 0.0;
	GetAngleVectors(eye, fwd, NULL_VECTOR, NULL_VECTOR);
	WorldSpaceCenter(attacker, a);
	WorldSpaceCenter(victim, v);
	SubtractVectors(a, v, toAttacker);
	toAttacker[2] = 0.0;
	NormalizeVector(toAttacker, toAttacker);
	return GetVectorDotProduct(fwd, toAttacker) < 0.0;
}

float FT_StabMulti(int attacker, int victim, float multi)
{
	if(multi <= 1.0 || !FT_IsBehind(attacker, victim))
		return 1.0;

	return multi;
}

void FT_ReflectThink(int entity, bool active)
{
	bool on = (FT_ReflectRef[entity] == EntIndexToEntRef(entity));
	if(active && !on)
		FT_ReflectStart(entity);
	else if(!active && on)
		FT_ReflectStop(entity);
}

static void FT_ReflectStart(int entity)
{
	FT_ReflectRef[entity] = EntIndexToEntRef(entity);
	int r, g, b, a;
	GetEntityRenderColor(entity, r, g, b, a);
	FT_ReflectColor[entity][0] = r;
	FT_ReflectColor[entity][1] = g;
	FT_ReflectColor[entity][2] = b;
	FT_ReflectColor[entity][3] = a;
	FT_ReflectColor[entity][4] = view_as<int>(GetEntityRenderMode(entity));
	SetEntityRenderMode(entity, RENDER_TRANSCOLOR);
	SetEntityRenderColor(entity, 0, 255, 0, 125);

	float pos[3];
	WorldSpaceCenter(entity, pos);
	pos[2] += 90.0;
	int icon = ParticleEffectAt(pos, "powerup_icon_reflect", -1.0);
	if(IsValidEntity(icon))
	{
		SetParent(entity, icon);
		FT_ReflectIcon[entity] = EntIndexToEntRef(icon);
	}
	else
	{
		FT_ReflectIcon[entity] = INVALID_ENT_REFERENCE;
	}
}

void FT_ReflectStop(int entity)
{
	FT_ParryBarStop(entity);
	if(FT_ReflectRef[entity] != EntIndexToEntRef(entity))
		return;

	FT_ReflectRef[entity] = INVALID_ENT_REFERENCE;
	SetEntityRenderMode(entity, view_as<RenderMode>(FT_ReflectColor[entity][4]));
	SetEntityRenderColor(entity, FT_ReflectColor[entity][0], FT_ReflectColor[entity][1], FT_ReflectColor[entity][2], FT_ReflectColor[entity][3]);
	int icon = EntRefToEntIndex(FT_ReflectIcon[entity]);
	if(icon > MaxClients && IsValidEntity(icon))
		RemoveEntity(icon);

	FT_ReflectIcon[entity] = INVALID_ENT_REFERENCE;
}

float FT_ParryTime(float seconds)
{
	if(FusionTier() >= DIFF_TIER_ULTIMATE)
		return seconds * FT_PARRY_LENGTH;

	return seconds;
}

void FT_ParryBarThink(int entity, float nextAt)
{
	if(FusionTier() < DIFF_TIER_ULTIMATE)
		return;

	int ref = EntIndexToEntRef(entity);
	if(FT_ReflectRef[entity] == ref)
	{
		FT_ParryBarStop(entity);
		return;
	}

	float now = GetGameTime(entity);
	if(FT_ParryRef[entity] != ref || !CastBar_IsActive(entity))
	{
		FT_ParryRef[entity] = ref;
		FT_ParryFrom[entity] = now;
		FT_ParryTo[entity] = nextAt;
		CastBar_StartManual(entity, FT_PARRY_NAME, FT_PARRY_BAR_HEAD * GetEntPropFloat(entity, Prop_Send, "m_flModelScale") + FT_PARRY_BAR_GAP);
	}
	else if(nextAt != FT_ParryTo[entity])
	{
		if(nextAt > FT_ParryTo[entity])
			FT_ParryFrom[entity] = now;

		FT_ParryTo[entity] = nextAt;
	}

	float span = FT_ParryTo[entity] - FT_ParryFrom[entity];
	CastBar_SetProgress(entity, span > 0.0 ? (now - FT_ParryFrom[entity]) / span : 1.0);
}

static void FT_ParryBarStop(int entity)
{
	if(FT_ParryRef[entity] != EntIndexToEntRef(entity))
		return;

	FT_ParryRef[entity] = INVALID_ENT_REFERENCE;
	CastBar_Stop(entity);
}

void FT_ReflectDamage(int victim, int attacker, int inflictor, int damagetype, float playerDamage, float buildingDamage)
{
	if(FT_ReflectRef[victim] != EntIndexToEntRef(victim))
		return;

	if(damagetype & DMG_CLUB)
		return;

	if(i_HexCustomDamageTypes[victim] & (ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED | ZR_DAMAGE_REFLECT_LOGIC))
		return;

	int target = -1;
	float damage;
	int building = -1;
	if(attacker > MaxClients && attacker < MAXENTITIES && i_IsABuilding[attacker])
		building = attacker;
	else if(inflictor > MaxClients && inflictor < MAXENTITIES && i_IsABuilding[inflictor])
		building = inflictor;

	if(building != -1)
	{
		if(buildingDamage <= 0.0)
			return;

		target = building;
		damage = buildingDamage;
	}
	else if(attacker > 0 && attacker <= MaxClients)
	{
		target = attacker;
		damage = playerDamage;
	}

	if(target == -1)
		return;

	float pos[3];
	WorldSpaceCenter(target, pos);
	DataPack pack = new DataPack();
	pack.WriteCell(EntIndexToEntRef(target));
	pack.WriteCell(EntIndexToEntRef(victim));
	pack.WriteCell(EntIndexToEntRef(victim));
	pack.WriteFloat(damage);
	pack.WriteCell(DMG_BULLET);
	pack.WriteCell(-1);
	pack.WriteFloat(0.0);
	pack.WriteFloat(0.0);
	pack.WriteFloat(0.0);
	pack.WriteFloat(pos[0]);
	pack.WriteFloat(pos[1]);
	pack.WriteFloat(pos[2]);
	pack.WriteCell(ZR_DAMAGE_REFLECT_LOGIC);
	RequestFrame(CauseDamageLaterSDKHooks_Takedamage, pack);
}

void FT_SetBurnImmune(int entity)
{
	FT_BurnImmuneRef[entity] = EntIndexToEntRef(entity);
}

bool FT_IsBurnImmune(int entity)
{
	return entity > 0 && entity < MAXENTITIES && FT_BurnImmuneRef[entity] == EntIndexToEntRef(entity);
}

bool FT_EnmityExempt(int entity)
{
	return entity > 0 && entity < MAXENTITIES && FT_EnmityExemptRef[entity] == EntIndexToEntRef(entity);
}

int FT_EngineerTarget(int entity)
{
	if(FusionTier() >= DIFF_TIER_ULTIMATE)
	{
		FT_EnmityExemptRef[entity] = EntIndexToEntRef(entity);
		int building = GetClosestTarget(entity, .IgnorePlayers = true);
		if(building > 0)
			return building;

		FT_EnmityExemptRef[entity] = INVALID_ENT_REFERENCE;
	}
	return GetClosestTarget(entity);
}

void FT_JumpStart(int entity)
{
	FT_JumpRef[entity] = EntIndexToEntRef(entity);
	FT_JumpUntil[entity] = GetGameTime() + 1.0;
}

void FT_JumpSlow(int entity, int target, float duration)
{
	if(FT_JumpRef[entity] != EntIndexToEntRef(entity) || FT_JumpUntil[entity] < GetGameTime())
		return;

	if(!FT_IsLivePlayer(target))
		return;

	float a[3], b[3];
	WorldSpaceCenter(entity, a);
	WorldSpaceCenter(target, b);
	if(GetVectorDistance(a, b, true) > 4900.0)
		return;

	FT_JumpUntil[entity] = 0.0;
	TF2_StunPlayer(target, duration, 0.2, TF_STUNFLAG_SLOWDOWN);
}

void FT_ChargeContact(int entity, float damage, float knock, float chargeEnd)
{
	if(FT_ChargeRef[entity] == EntIndexToEntRef(entity) && FT_ChargeHit[entity] == chargeEnd)
		return;

	float me[3], pos[3];
	WorldSpaceCenter(entity, me);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		WorldSpaceCenter(client, pos);
		if(GetVectorDistance(me, pos, true) > 4900.0)
			continue;

		FT_ChargeRef[entity] = EntIndexToEntRef(entity);
		FT_ChargeHit[entity] = chargeEnd;
		SDKHooks_TakeDamage(client, entity, entity, damage, DMG_CLUB);
		if(knock > 0.0)
			Custom_Knockback(entity, client, knock);

		return;
	}
}

void FT_KnockAway(int attacker, const float center[3], float radius, float force, float pitch, bool alliesToo)
{
	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red)
			FT_KnockOne(attacker, client, center, radius, force, pitch);
	}

	if(!alliesToo)
		return;

	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int ally = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(ally > MaxClients && IsValidEntity(ally) && !b_NpcHasDied[ally] && GetTeam(ally) == TFTeam_Red)
			FT_KnockOne(attacker, ally, center, radius, force, pitch);
	}
}

static void FT_KnockOne(int attacker, int target, const float center[3], float radius, float force, float pitch)
{
	float pos[3], dir[3], ang[3];
	GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", pos);
	if(GetVectorDistance(center, pos, true) > radius * radius)
		return;

	MakeVectorFromPoints(center, pos, dir);
	dir[2] = 0.0;
	GetVectorAngles(dir, ang);
	ang[0] = pitch;
	Custom_Knockback(attacker, target, force, _, _, _, _, _, _, ang);
}

void FT_RocketKnockback(int rocket, float force)
{
	if(rocket <= MaxClients || force <= 0.0)
		return;

	FT_RocketForce[rocket] = force;
	SDKHook(rocket, SDKHook_StartTouch, FT_RocketTouch);
}

static Action FT_RocketTouch(int entity, int other)
{
	if(other > 0 && other <= MaxClients && IsClientInGame(other) && GetTeam(other) == TFTeam_Red)
	{
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(owner > MaxClients && IsValidEntity(owner))
			Custom_Knockback(owner, other, FT_RocketForce[entity]);
	}
	return Plugin_Continue;
}

int FT_OtherPlayer(int entity, int exclude, float range)
{
	float me[3], pos[3];
	WorldSpaceCenter(entity, me);
	int best = -1;
	float bestDist = range * range;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(client == exclude || !FT_IsLivePlayer(client))
			continue;

		WorldSpaceCenter(client, pos);
		float dist = GetVectorDistance(me, pos, true);
		if(dist < bestDist)
		{
			best = client;
			bestDist = dist;
		}
	}
	return best;
}

void FT_DdtBoost(int ddt)
{
	float me[3], pos[3];
	WorldSpaceCenter(ddt, me);
	int team = GetTeam(ddt);
	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(other == ddt || other <= MaxClients || !IsValidEntity(other) || b_NpcHasDied[other] || GetTeam(other) != team)
			continue;

		if(i_NpcInternalId[other] == i_NpcInternalId[ddt] || FT_DdtBoostedRef[other] == EntIndexToEntRef(other))
			continue;

		WorldSpaceCenter(other, pos);
		if(GetVectorDistance(me, pos, true) > NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
			continue;

		FT_DdtBoostedRef[other] = EntIndexToEntRef(other);
		float speed = view_as<CClotBody>(other).m_flSpeed;
		if(speed > 0.0 && speed < 330.0)
		{
			float boosted = speed + 100.0;
			if(boosted > 330.0)
				boosted = 330.0;

			fl_Extra_Speed[other] *= boosted / speed;
		}
		view_as<CClotBody>(ddt).AddGesture("ACT_MELEE_ATTACK_SWING_GESTURE");
	}
}

void FT_HealAround(int healer, float radius, float fraction)
{
	float me[3], pos[3];
	WorldSpaceCenter(healer, me);
	int team = GetTeam(healer);
	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(other == healer || other <= MaxClients || !IsValidEntity(other) || b_NpcHasDied[other] || GetTeam(other) != team)
			continue;

		WorldSpaceCenter(other, pos);
		if(GetVectorDistance(me, pos, true) > radius * radius)
			continue;

		HealEntityGlobal(healer, other, float(ReturnEntityMaxHealth(other)) * fraction, 1.0, 0.0, HEAL_PASSIVE_NO_NOTIF);
	}
}

void FT_BurnAround(int attacker, float radius, float duration, const char[] particle)
{
	float me[3], pos[3];
	GetEntPropVector(attacker, Prop_Data, "m_vecAbsOrigin", me);
	ParticleEffectAt(me, particle, 1.0);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetTeam(client) != TFTeam_Red)
			continue;

		GetClientAbsOrigin(client, pos);
		if(GetVectorDistance(me, pos, true) <= radius * radius)
			NPC_Ignite(client, attacker, duration, -1);
	}
}

void FT_SwapTankAndDps(int boss)
{
	float bossPos[3], pos[3];
	GetEntPropVector(boss, Prop_Data, "m_vecAbsOrigin", bossPos);
	int tank = -1, dps = -1;
	float tankDist, dpsDist;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		GetClientAbsOrigin(client, pos);
		float dist = GetVectorDistance(bossPos, pos, true);
		switch(Store_EnmityRole(client))
		{
			case ROLE_MELEE_TANK, ROLE_RANGED_TANK, ROLE_MAGE_TANK:
			{
				if(tank == -1 || dist < tankDist)
				{
					tank = client;
					tankDist = dist;
				}
			}
			case ROLE_RANGED_DPS, ROLE_MELEE_DPS, ROLE_MAGE:
			{
				if(dps == -1 || dist > dpsDist)
				{
					dps = client;
					dpsDist = dist;
				}
			}
		}
	}

	if(tank == -1 || dps == -1)
		return;

	float tankPos[3], dpsPos[3];
	GetClientAbsOrigin(tank, tankPos);
	GetClientAbsOrigin(dps, dpsPos);
	TeleportEntity(tank, dpsPos, NULL_VECTOR, {0.0, 0.0, 0.0});
	TeleportEntity(dps, tankPos, NULL_VECTOR, {0.0, 0.0, 0.0});
}

void FT_CopyMapStart()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barricade");
	strcopy(data.Plugin, sizeof(data.Plugin), "obj_fusion_copy");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = FT_CopySummon;
	FT_CopyNPCId = NPC_Add(data);
	PrecacheSound("ambient/explosions/explode_9.wav", true);
	PrecacheSound(FT_WALDCH_SOUND, true);
	PrecacheModel(FT_LS_FLAG_MODEL);

	if(!FT_Timer)
		FT_Timer = CreateTimer(0.25, FT_Tick, _, TIMER_REPEAT);
}

static any FT_CopySummon(int client, float vecPos[3], float vecAng[3])
{
	ObjectGeneric obj = ObjectGeneric(-1, vecPos, vecAng, FT_PendingModel, FT_PendingScale, "50", FT_PendingDims, 0.0, false);
	obj.m_bNoOwnerRequired = true;
	return obj;
}

void FT_MarkEngineerHit(int target)
{
	if(target > MaxClients && target < MAXENTITIES && i_IsABuilding[target])
	{
		FT_HitRef[target] = EntIndexToEntRef(target);
		FT_HitTime[target] = GetGameTime();
	}
}

void FT_OnBuildingDestroyed(int entity)
{
	if(entity <= MaxClients || entity >= MAXENTITIES || FT_HitRef[entity] != EntIndexToEntRef(entity))
		return;

	FT_HitRef[entity] = INVALID_ENT_REFERENCE;
	if(FT_HitTime[entity] + 1.0 < GetGameTime() || GetTeam(entity) != TFTeam_Red || i_NpcInternalId[entity] == FT_CopyNPCId)
		return;

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));
	int kind = FT_COPY_INERT;
	if(StrEqual(plugin, "obj_armortable"))
		kind = FT_COPY_ARMOR;
	else if(StrEqual(plugin, "obj_perkmachine"))
		kind = FT_COPY_PERK;

	float pos[3], ang[3];
	GetAbsOrigin(entity, pos);
	GetEntPropVector(entity, Prop_Data, "m_angRotation", ang);
	char model[PLATFORM_MAX_PATH];
	GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));

	DataPack pack = new DataPack();
	for(int i; i < 3; i++)
	{
		pack.WriteFloat(pos[i]);
		pack.WriteFloat(ang[i]);
		pack.WriteFloat(f3_CustomMinMaxBoundingBox[entity][i]);
		pack.WriteFloat(f3_CustomMinMaxBoundingBoxMinExtra[entity][i]);
	}
	pack.WriteFloat(GetEntPropFloat(entity, Prop_Send, "m_flModelScale"));
	pack.WriteCell(GetEntProp(entity, Prop_Data, "m_iMaxHealth"));
	pack.WriteCell(kind);
	pack.WriteString(model);
	pack.WriteString(c_NpcName[entity]);
	pack.WriteCell(b_NameNoTranslation[entity]);
	RequestFrame(FT_CopyFrame, pack);
}

static void FT_CopyFrame(DataPack pack)
{
	pack.Reset();
	float pos[3], ang[3], maxs[3], mins[3];
	for(int i; i < 3; i++)
	{
		pos[i] = pack.ReadFloat();
		ang[i] = pack.ReadFloat();
		maxs[i] = pack.ReadFloat();
		mins[i] = pack.ReadFloat();
	}
	float scale = pack.ReadFloat();
	int maxhealth = pack.ReadCell();
	int kind = pack.ReadCell();
	char name[64];
	pack.ReadString(FT_PendingModel, sizeof(FT_PendingModel));
	pack.ReadString(name, sizeof(name));
	bool noTranslation = pack.ReadCell();
	delete pack;

	if(!FT_PendingModel[0])
		return;

	FloatToString(scale, FT_PendingScale, sizeof(FT_PendingScale));
	FT_PendingDims = maxs;
	int copy = NPC_CreateByName("obj_fusion_copy", -1, pos, ang, TFTeam_Blue);
	if(copy <= MaxClients)
		return;

	for(int i; i < 3; i++)
	{
		f3_CustomMinMaxBoundingBox[copy][i] = maxs[i];
		f3_CustomMinMaxBoundingBoxMinExtra[copy][i] = mins[i];
	}
	SetEntPropVector(copy, Prop_Data, "m_vecMaxs", maxs);
	SetEntPropVector(copy, Prop_Data, "m_vecMins", mins);
	if(maxhealth < 1)
		maxhealth = 1;

	SetEntProp(copy, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntProp(copy, Prop_Data, "m_iHealth", maxhealth);
	strcopy(c_NpcName[copy], sizeof(c_NpcName[]), name);
	b_NameNoTranslation[copy] = noTranslation;
	FT_CopyRef[copy] = EntIndexToEntRef(copy);
	FT_CopyKind[copy] = kind;
}

static Action FT_Tick(Handle timer)
{
	if(FusionTier() < DIFF_TIER_ULTIMATE)
		return Plugin_Continue;

	int entity = -1;
	while((entity = FindEntityByClassname(entity, "obj_building")) != -1)
	{
		if(FT_CopyRef[entity] == EntIndexToEntRef(entity) && FT_CopyKind[entity] != FT_COPY_INERT)
			FT_CopyTouch(entity);
	}

	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(npc > MaxClients && IsValidEntity(npc) && !b_NpcHasDied[npc] && FT_PerkRef[npc] == EntIndexToEntRef(npc) && FT_Perk[npc] == 1)
			HealEntityGlobal(npc, npc, float(ReturnEntityMaxHealth(npc)) * 0.00125, 1.0, 0.0, HEAL_SELFHEAL|HEAL_PASSIVE_NO_NOTIF);
	}
	return Plugin_Continue;
}

static void FT_CopyTouch(int copy)
{
	float c[3], p[3];
	GetAbsOrigin(copy, c);
	int team = GetTeam(copy);
	float rx = f3_CustomMinMaxBoundingBox[copy][0] + 24.0;
	float ry = f3_CustomMinMaxBoundingBox[copy][1] + 24.0;
	float rz = f3_CustomMinMaxBoundingBox[copy][2] + 40.0;
	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int npc = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(npc <= MaxClients || !IsValidEntity(npc) || b_NpcHasDied[npc] || GetTeam(npc) != team)
			continue;

		GetAbsOrigin(npc, p);
		if(FloatAbs(p[0] - c[0]) > rx || FloatAbs(p[1] - c[1]) > ry || p[2] < c[2] - 40.0 || p[2] > c[2] + rz)
			continue;

		if(FT_CopyKind[copy] == FT_COPY_ARMOR)
			FT_GiveArmour(npc);
		else
			FT_GivePerk(npc);
	}
}

static void FT_GiveArmour(int npc)
{
	int ref = EntIndexToEntRef(npc);
	if(FT_ArmourRef[npc] == ref)
		return;

	FT_ArmourRef[npc] = ref;
	float amount = 0.25 * float(ReturnEntityMaxHealth(npc));
	if(FT_PerkRef[npc] == ref && FT_Perk[npc] == 7)
		amount *= 1.5;

	GrantEntityArmor(npc, false, 1.0, 0.01, 0, amount);
}

static void FT_GivePerk(int npc)
{
	int ref = EntIndexToEntRef(npc);
	if(FT_PerkRef[npc] == ref)
		return;

	FT_PerkRef[npc] = ref;
	int perk = GetRandomInt(1, 8);
	FT_Perk[npc] = perk;
	switch(perk)
	{
		case 2:
		{
			fl_Extra_MeleeArmor[npc] *= 0.85;
			fl_Extra_RangedArmor[npc] *= 0.85;
			SetEntProp(npc, Prop_Data, "m_iMaxHealth", ReturnEntityMaxHealth(npc) + 100);
			SetEntProp(npc, Prop_Data, "m_iHealth", GetEntProp(npc, Prop_Data, "m_iHealth") + 100);
		}
		case 3:
		{
			f_AttackSpeedNpcIncrease[npc] *= 1.0 / 1.17;
		}
		case 4:
		{
			fl_Extra_Speed[npc] *= 1.15;
		}
		case 5:
		{
			fl_Extra_Damage[npc] *= 1.25;
		}
		case 6:
		{
			FT_TeslarReady[npc] = 0.0;
			SDKHook(npc, SDKHook_OnTakeDamage, FT_TeslarTakeDamage);
		}
		case 7:
		{
			GrantEntityArmor(npc, false, 1.0, 0.01, 0, 0.1 * float(ReturnEntityMaxHealth(npc)));
		}
		case 8:
		{
			f_AttackSpeedNpcIncrease[npc] *= 0.8;
		}
	}
}

static Action FT_TeslarTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
	if(FT_PerkRef[victim] != EntIndexToEntRef(victim) || FT_Perk[victim] != 6 || damage <= 0.0 || CheckInHud())
		return Plugin_Continue;

	if(FT_TeslarReady[victim] > GetGameTime())
		return Plugin_Continue;

	FT_TeslarReady[victim] = GetGameTime() + 10.0;
	damage *= 0.25;
	if(attacker > 0 && attacker <= MaxClients && IsClientInGame(attacker) && IsPlayerAlive(attacker))
		TF2_StunPlayer(attacker, 2.0, 0.5, TF_STUNFLAG_SLOWDOWN);

	return Plugin_Changed;
}


void FT_SwordBossThink(int boss)
{
	int tier = FusionTier();
	bool finalFight = (i_RaidGrantExtra[boss] >= 5);
	int count = finalFight ? FT_SwordCount[tier] : FT_SwordCountThird[tier];
	if(count < 1)
		return;

	int ref = EntIndexToEntRef(boss);
	if(FT_SwordBoss != ref)
	{
		FT_SwordClear();
		FT_SwordBoss = ref;
		FT_SwordOver = false;
		FT_SwordFired = 0;
		FT_WaldchState = 0;
	}

	if(FT_SwordOver)
		return;

	if(!FT_SwordTimer)
		FT_SwordTimer = CreateTimer(FT_SWORD_TICK, FT_SwordTick, _, TIMER_REPEAT);

	int maxhealth = ReturnEntityMaxHealth(boss);
	if(maxhealth < 1)
		return;

	float ratio = float(GetEntProp(boss, Prop_Data, "m_iHealth")) / float(maxhealth);
	int row = (count == 1) ? DIFF_TIER_SAVAGE : tier;
	while(FT_SwordFired < count && ratio <= FT_SwordAt[row][FT_SwordFired])
	{
		FT_SwordStart(boss, FT_SwordFired);
		FT_SwordFired++;
	}

	if(finalFight && tier == DIFF_TIER_ULTIMATE)
		FT_WaldchThink(boss, ratio);
}

void FT_SwordEnd(int boss)
{
	FT_LastStandOver(boss);
	CastBar_StopAll(boss);
	if(FT_SwordBoss != EntIndexToEntRef(boss))
		return;

	FT_SwordOver = true;
	FT_SwordClear();
}

float FT_SwordTaunt(int npc, int client)
{
	if(client < 1 || client > MaxClients || FT_SwordHeld[client] == 0 || dieingstate[client] != 0)
		return 0.0;

	if(npc > 0 && npc < MAXENTITIES && b_thisNpcIsARaid[npc])
		return 0.0;

	return FT_SWORD_TAUNT;
}

float FT_SwordVulnerability(int client)
{
	if(client < 1 || client > MaxClients || FT_SwordHeld[client] == 0 || dieingstate[client] != 0)
		return 0.0;

	return FT_SWORD_VULNERABLE;
}

static void FT_SwordClear()
{
	FT_WaldchDismiss(false);
	for(int slot; slot < FT_SWORD_MAX; slot++)
	{
		FT_SwordBoomAt[slot] = 0.0;
		FT_SwordTargetUser[slot] = 0;
		int sword = EntRefToEntIndex(FT_SwordRef[slot]);
		if(sword > MaxClients && IsValidEntity(sword) && !b_NpcHasDied[sword])
			RequestFrame(KillNpc, FT_SwordRef[slot]);

		FT_SwordRef[slot] = INVALID_ENT_REFERENCE;
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		if(FT_SwordHeld[client] != 0)
			FT_SwordRelease(client);
	}
}

static void FT_SwordRelease(int client)
{
	FT_SwordHeld[client] = 0;
	if(!IsClientInGame(client))
		return;

	if(TF2_IsPlayerInCondition(client, TFCond_Dazed))
		TF2_RemoveCondition(client, TFCond_Dazed);

	RemoveSpecificBuff(client, "Stunned");
}

static void FT_SwordFree(int slot)
{
	FT_SwordRef[slot] = INVALID_ENT_REFERENCE;
	int bit = (1 << slot);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!(FT_SwordHeld[client] & bit))
			continue;

		FT_SwordHeld[client] &= ~bit;
		if(FT_SwordHeld[client] == 0)
			FT_SwordRelease(client);
	}
}

static int FT_SwordLiveCount()
{
	int count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(FT_IsLivePlayer(client))
			count++;
	}
	return count;
}

static bool FT_SwordAimedAt(int client)
{
	int userid = GetClientUserId(client);
	for(int slot; slot < FT_SWORD_MAX; slot++)
	{
		if(FT_SwordBoomAt[slot] > 0.0 && FT_SwordTargetUser[slot] == userid)
			return true;
	}
	return false;
}

static int FT_SwordPickTarget(int boss, bool freeOnly)
{
	int first = 0;
	int second = 0;
	float firstValue, secondValue;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		if(freeOnly && (FT_SwordHeld[client] != 0 || FT_SwordAimedAt(client)))
			continue;

		float value = Enmity_TotalFor(boss, client);
		if(first == 0 || value > firstValue)
		{
			second = first;
			secondValue = firstValue;
			first = client;
			firstValue = value;
		}
		else if(second == 0 || value > secondValue)
		{
			second = client;
			secondValue = value;
		}
	}

	if(second != 0)
		return second;

	return first;
}

static void FT_SwordStart(int boss, int slot)
{
	int target = FT_SwordPickTarget(boss, true);
	if(target < 1)
		target = FT_SwordPickTarget(boss, false);

	if(target < 1)
		return;

	FT_SwordAim(slot, target, FT_SWORD_HP_SHARE);
	CastBar_Start(boss, "Blade of Hope [corrupted]", FT_SWORD_DELAY, TFW_BAR_Z, _, TFW_BAR_SWORD);
}

static Action FT_SwordTick(Handle timer)
{
	float now = GetGameTime();
	FT_SwordBlastRings(now);

	if(FT_SwordBoss == INVALID_ENT_REFERENCE || FT_SwordOver)
		return Plugin_Continue;

	int boss = EntRefToEntIndex(FT_SwordBoss);
	if(boss <= MaxClients || !IsValidEntity(boss) || b_NpcHasDied[boss])
	{
		FT_SwordOver = true;
		FT_SwordClear();
		return Plugin_Continue;
	}

	int alive;
	for(int slot; slot < FT_SWORD_MAX; slot++)
	{
		if(FT_SwordBoomAt[slot] > 0.0)
		{
			FT_SwordRing(slot, now);
			if(FT_SwordBoomAt[slot] <= now)
				FT_SwordLand(boss, slot);
		}

		if(FT_SwordRef[slot] != INVALID_ENT_REFERENCE)
		{
			int sword = EntRefToEntIndex(FT_SwordRef[slot]);
			if(sword <= MaxClients || !IsValidEntity(sword) || b_NpcHasDied[sword])
				FT_SwordFree(slot);
			else if(slot < FT_SWORD_CORE)
				alive++;
		}
	}

	if(alive >= FT_SWORD_CORE)
		FT_SwordBlast(boss);

	FT_SwordHoldPlayers();
	return Plugin_Continue;
}

static void FT_SwordRing(int slot, float now)
{
	int target = GetClientOfUserId(FT_SwordTargetUser[slot]);
	if(!FT_SwordLocked[slot])
	{
		if(target > 0 && FT_IsLivePlayer(target))
			GetClientAbsOrigin(target, FT_SwordPos[slot]);

		if(FT_SwordBoomAt[slot] - now <= FT_SWORD_SOLO_LOCK && FT_SwordLiveCount() <= 1)
		{
			FT_SwordLocked[slot] = true;
		}
	}

	float part = 1.0 - ((FT_SwordBoomAt[slot] - now) / FT_SWORD_DELAY);
	if(part < 0.0)
		part = 0.0;
	else if(part > 1.0)
		part = 1.0;

	float ringLeft = 1.0 - part;
	int ringRed = 255 - RoundToNearest(24.0 * ringLeft);
	int ringGreen = RoundToNearest(181.0 * ringLeft);
	int ringBlue = RoundToNearest(59.0 * ringLeft);
	int ringAlpha = 255 - RoundToNearest(130.0 * ringLeft);
	spawnRing_Vectors(FT_SwordPos[slot], NEARL_STUN_RANGE * 2.0, 0.0, 0.0, EMPOWER_HIGHT_OFFSET, EMPOWER_MATERIAL, ringRed, ringGreen, ringBlue, ringAlpha, 10, FT_SWORD_TICK + 0.01, EMPOWER_WIDTH, 6.0, 10);
	if(FT_SwordPulseAt[slot] <= now)
	{
		FT_SwordPulseAt[slot] = now + FT_SWORD_PULSE;
		spawnRing_Vectors(FT_SwordPos[slot], 0.0, 0.0, 0.0, EMPOWER_HIGHT_OFFSET, EMPOWER_MATERIAL, ringRed, ringGreen, ringBlue, ringAlpha, 1, FT_SWORD_PULSE + 0.01, EMPOWER_WIDTH, 6.1, 1, NEARL_STUN_RANGE * 2.0);
	}
}

static void FT_SwordLand(int boss, int slot)
{
	FT_SwordBoomAt[slot] = 0.0;
	FT_SwordTargetUser[slot] = 0;
	FT_SwordBarCheck(boss);

	float pos[3], ang[3];
	float down[3] = {90.0, 0.0, 0.0};
	pos[0] = FT_SwordPos[slot][0];
	pos[1] = FT_SwordPos[slot][1];
	pos[2] = FT_SwordPos[slot][2] + 20.0;
	Handle trace = TR_TraceRayFilterEx(pos, down, MASK_ALL, RayType_Infinite, HitOnlyWorld, 0);
	if(TR_DidHit(trace))
		TR_GetEndPosition(pos, trace);

	delete trace;
	pos[2] += 4.0;

	int sword = NPC_CreateByName("npc_nearl_sword", -1, pos, ang, GetTeam(boss));
	if(sword <= MaxClients)
		return;

	int health = RoundToCeil(float(ReturnEntityMaxHealth(boss)) * FT_SwordHp[slot]);
	if(health < 1)
		health = 1;

	SetEntProp(sword, Prop_Data, "m_iHealth", health);
	SetEntProp(sword, Prop_Data, "m_iMaxHealth", health);
	NpcAddedToZombiesLeftCurrently(sword, true);
	FT_SwordRef[slot] = EntIndexToEntRef(sword);

	float fx[3];
	fx[0] = pos[0];
	fx[1] = pos[1];
	fx[2] = pos[2] + 40.0;
	ParticleEffectAt(fx, "asplode_hoodoo_embers", 1.0);
	CClotBody body = view_as<CClotBody>(sword);
	body.m_iWearable4 = ParticleEffectAt(pos, "powerup_supernova_ready", 0.0);
	fx[2] = pos[2] + 50.0;
	body.m_iWearable5 = ParticleEffectAt(fx, "powerup_supernova_ready", 0.0);
	fx[2] = pos[2] + 3000.0;
	int trail = ParticleEffectAt(fx, "kartimpacttrail", 1.0);
	if(trail > MaxClients)
	{
		SetEdictFlags(trail, (GetEdictFlags(trail) | FL_EDICT_ALWAYS));
		CreateTimer(0.1, Nearl_Falling_Shot, EntIndexToEntRef(trail), TIMER_FLAG_NO_MAPCHANGE);
	}
	EmitSoundToAll(NEARL_ACTIVE_SOUND, sword, SNDCHAN_STATIC, 90, _, 0.6);

	float ppos[3];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		GetClientAbsOrigin(client, ppos);
		if(GetVectorDistance(pos, ppos, true) > NEARL_STUN_RANGE * NEARL_STUN_RANGE)
			continue;

		FT_SwordHeld[client] |= (1 << slot);
	}
}

static void FT_SwordHoldPlayers()
{
	for(int client = 1; client <= MaxClients; client++)
	{
		if(FT_SwordHeld[client] == 0)
			continue;

		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetTeam(client) != TFTeam_Red || TeutonType[client] != 0)
		{
			FT_SwordRelease(client);
			continue;
		}

		if(dieingstate[client] != 0)
		{
			if(TF2_IsPlayerInCondition(client, TFCond_Dazed))
				TF2_RemoveCondition(client, TFCond_Dazed);

			continue;
		}

		if(!TF2_IsPlayerInCondition(client, TFCond_Dazed))
			TF2_StunPlayer(client, 3600.0, 1.0, TF_STUNFLAGS_NORMALBONK);

		ApplyStatusEffect(client, client, "Stunned", 0.5);
	}
}

static void FT_SwordBlast(int boss)
{
	FT_BlastCount = 0;
	for(int slot; slot < FT_SWORD_CORE; slot++)
	{
		int sword = EntRefToEntIndex(FT_SwordRef[slot]);
		if(sword > MaxClients && IsValidEntity(sword))
		{
			GetEntPropVector(sword, Prop_Data, "m_vecAbsOrigin", FT_BlastPos[FT_BlastCount]);
			FT_BlastCount++;
			RequestFrame(KillNpc, FT_SwordRef[slot]);
		}
		FT_SwordFree(slot);
	}

	FT_BlastAt = GetGameTime();
	for(int i; i < FT_BlastCount; i++)
	{
		ParticleEffectAt(FT_BlastPos[i], "hightower_explosion", 1.0);
		EmitSoundToAll("ambient/explosions/explode_9.wav", 0, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, SNDVOL_NORMAL, SNDPITCH_NORMAL, -1, FT_BlastPos[i]);
	}

	float ppos[3];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		GetClientAbsOrigin(client, ppos);
		for(int i; i < FT_BlastCount; i++)
		{
			if(GetVectorDistance(FT_BlastPos[i], ppos, true) > FT_SWORD_BLAST_RADIUS * FT_SWORD_BLAST_RADIUS)
				continue;

			SDKHooks_TakeDamage(client, boss, boss, FT_SWORD_BLAST_DAMAGE, DMG_BLAST);
			break;
		}
	}
}

static void FT_SwordBlastRings(float now)
{
	if(FT_BlastCount < 1)
		return;

	float age = now - FT_BlastAt;
	if(age < 0.0 || age >= 2.0)
	{
		FT_BlastCount = 0;
		return;
	}

	int alpha = 255;
	if(age > 1.0)
		alpha = RoundToFloor(255.0 * (2.0 - age));

	for(int i; i < FT_BlastCount; i++)
		spawnRing_Vectors(FT_BlastPos[i], FT_SWORD_BLAST_RADIUS * 2.0, 0.0, 0.0, 10.0, "materials/sprites/laserbeam.vmt", 255, 0, 0, alpha, 1, FT_SWORD_TICK + 0.05, 20.0, 0.1, 1);
}


static void FT_WaldchThink(int boss, float ratio)
{
	if(FT_WaldchState == 0)
	{
		if(ratio > FT_WALDCH_AT)
			return;

		FT_WaldchState = 1;
		FT_WaldchAt = GetGameTime() + FT_WALDCH_DELAY;
		for(int client = 1; client <= MaxClients; client++)
		{
			if(IsClientInGame(client) && !IsFakeClient(client))
				ShowGameText(client, "item_armor", 1, "A vengeful soul drifts onto the battlefield...");
		}
		EmitSoundToAll(FT_WALDCH_SOUND, _, _, _, _, 1.0);
		return;
	}

	if(FT_WaldchState != 1 || FT_WaldchAt > GetGameTime())
		return;

	FT_WaldchState = 3;
	float pos[3], ang[3];
	GetEntPropVector(boss, Prop_Data, "m_vecAbsOrigin", pos);
	GetEntPropVector(boss, Prop_Data, "m_angRotation", ang);
	int waldch = NPC_CreateByName("npc_infected_goggles", -1, pos, ang, GetTeam(boss));
	if(waldch <= MaxClients)
		return;

	int health = RoundToCeil(float(ReturnEntityMaxHealth(boss)) * FT_WALDCH_HP_SHARE);
	if(health < 1)
		health = 1;

	SetEntProp(waldch, Prop_Data, "m_iHealth", health);
	SetEntProp(waldch, Prop_Data, "m_iMaxHealth", health);
	fl_Extra_Damage[waldch] *= FT_WALDCH_DAMAGE;
	NpcAddedToZombiesLeftCurrently(waldch, true);
	Goggles_SetSupport(waldch);
	float fx[3];
	WorldSpaceCenter(waldch, fx);
	ParticleEffectAt(fx, "teleported_blue", 0.5);
	FT_WaldchRef = EntIndexToEntRef(waldch);
	FT_WaldchState = 2;
}

int FT_WaldchPickTarget(int waldch, bool &healer)
{
	int bestHealer, bestAny;
	float healerValue, anyValue;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client) || !IsValidEnemy(waldch, client))
			continue;

		float value = Enmity_TotalFor(waldch, client);
		if(bestAny == 0 || value > anyValue)
		{
			bestAny = client;
			anyValue = value;
		}
		if(Store_EnmityRole(client) == ROLE_HEALER && (bestHealer == 0 || value > healerValue))
		{
			bestHealer = client;
			healerValue = value;
		}
	}

	healer = (bestHealer != 0);
	if(healer)
		return bestHealer;

	return bestAny;
}

void FT_WaldchKilled(int waldch)
{
	if(FT_WaldchState != 2 || EntRefToEntIndex(FT_WaldchRef) != waldch)
		return;

	FT_WaldchState = 3;
	FT_WaldchRef = INVALID_ENT_REFERENCE;
	int boss = EntRefToEntIndex(FT_SwordBoss);
	if(FT_SwordOver || boss <= MaxClients || !IsValidEntity(boss) || b_NpcHasDied[boss])
		return;

	fl_Extra_Damage[boss] *= FT_WALDCH_FURY_DAMAGE;
	f_AttackSpeedNpcIncrease[boss] /= FT_WALDCH_FURY_SPEED;
	CPrintToChatAll("{red}Seeing the image of his friend fade away, even in this state, drives him into a mad fury.");
}

static void FT_WaldchDismiss(bool cured)
{
	int waldch = EntRefToEntIndex(FT_WaldchRef);
	bool there = (FT_WaldchState == 2 && waldch > MaxClients && IsValidEntity(waldch) && !b_NpcHasDied[waldch]);
	FT_WaldchState = 3;
	FT_WaldchRef = INVALID_ENT_REFERENCE;
	if(!there)
		return;

	Goggles_SupportFade(waldch);
	if(cured)
		CPrintToChatAll("Seeing his friend come to his senses he realises his misunderstanding and fades away");
}

void FT_FightCured(int boss)
{
	FT_LastStandOver(boss);
	CastBar_StopAll(boss);
	if(FT_SwordBoss != EntIndexToEntRef(boss))
		return;

	FT_WaldchDismiss(true);
	FT_SwordEnd(boss);
}

static void FT_SwordAim(int slot, int target, float hpShare)
{
	FT_SwordTargetUser[slot] = GetClientUserId(target);
	FT_SwordBoomAt[slot] = GetGameTime() + FT_SWORD_DELAY;
	FT_SwordLocked[slot] = false;
	FT_SwordPulseAt[slot] = 0.0;
	FT_SwordHp[slot] = hpShare;
	GetClientAbsOrigin(target, FT_SwordPos[slot]);
}

static void FT_SwordBarCheck(int boss)
{
	for(int slot; slot < FT_SWORD_CORE; slot++)
	{
		if(FT_SwordBoomAt[slot] > 0.0)
			return;
	}
	CastBar_Stop(boss, TFW_BAR_SWORD);
}

static int FT_AggroOrder(int boss, int order[MAXPLAYERS + 1])
{
	float taunts[MAXPLAYERS + 1];
	int count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!FT_IsLivePlayer(client))
			continue;

		float taunt = Enmity_TotalFor(boss, client);
		int at = count;
		while(at > 0 && taunts[at - 1] < taunt)
		{
			taunts[at] = taunts[at - 1];
			order[at] = order[at - 1];
			at--;
		}
		taunts[at] = taunt;
		order[at] = client;
		count++;
	}
	return count;
}

static int FT_LsBoss = INVALID_ENT_REFERENCE;
static int FT_LsState;
static float FT_LsNext;
static bool FT_LsPosed;
static int FT_LsSeq = -1;
static float FT_LsAnimFrom;
static float FT_LsLoopStart = 0.55;
static float FT_LsLoopEnd = 0.98;
static float FT_LsFlagSpeed = 1.0;

int FT_CureLimit(int boss)
{
	return ReturnEntityMaxHealth(boss) / (FusionTier() >= DIFF_TIER_ULTIMATE ? FT_LS_HEALTH_PART : 20);
}

int FT_LastStandHit(int boss)
{
	if(FusionTier() < DIFF_TIER_ULTIMATE)
		return 0;

	int ref = EntIndexToEntRef(boss);
	if(FT_LsBoss != ref)
	{
		FT_LsBoss = ref;
		FT_LsState = 0;
	}

	switch(FT_LsState)
	{
		case 0:
		{
			FT_LsState = 1;
			FT_LsPosed = false;
			b_NpcIsInvulnerable[boss] = true;
			int limit = FT_CureLimit(boss);
			if(limit > 0 && GetEntProp(boss, Prop_Data, "m_iHealth") > limit)
				SetEntProp(boss, Prop_Data, "m_iHealth", limit);

			RequestFrame(FT_LastStandFrame, ref);
			return 1;
		}
		case 1, 2, 3:
		{
			return 1;
		}
		case 4:
		{
			return 2;
		}
	}
	return 0;
}

bool FT_LastStandThink(int boss)
{
	if(FT_LsState < 1 || FT_LsState > 4 || FT_LsBoss != EntIndexToEntRef(boss))
		return false;

	CClotBody npc = view_as<CClotBody>(boss);
	npc.StopPathing();
	npc.m_flSpeed = 0.0;
	npc.m_bisWalking = false;
	if(!IsValidEntity(npc.m_iWearable3))
	{
		npc.m_iWearable3 = npc.EquipItem("head", FT_LS_FLAG_MODEL);
		SetVariantString("1.0");
		AcceptEntityInput(npc.m_iWearable3, "SetModelScale");
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
	}

	bool firstThink = !FT_LsPosed;
	if(firstThink)
	{
		FT_LsPosed = true;
		FT_LsAnimFrom = GetGameTime();
		FT_LsSeq = npc.LookupSequence(FT_LS_ANIM);
		if(FT_LsSeq < 0)
			LogError("[Fusion tiers] sequence \"%s\" not found on the boss's model, playing \"%s\" instead", FT_LS_ANIM, FT_LS_ANIM_PLAIN);
	}

	if(FT_LsSeq < 0)
	{
		if(firstThink || npc.IsSequenceFinished() || GetEntPropFloat(boss, Prop_Send, "m_flCycle") >= 0.99)
			npc.AddActivityViaSequence(FT_LS_ANIM_PLAIN);

		return true;
	}

	float flagCycle;
	float flagSpan = npc.SequenceDuration(FT_LsSeq);
	if(flagSpan > 0.0)
		flagCycle = (GetGameTime() - FT_LsAnimFrom) * FT_LsFlagSpeed / flagSpan;

	float flagLoop = FT_LsLoopEnd - FT_LsLoopStart;
	if(flagCycle >= FT_LsLoopStart && flagLoop > 0.0)
		flagCycle = FT_LsLoopStart + (FloatFraction((flagCycle - FT_LsLoopStart) / flagLoop) * flagLoop);
	else if(flagCycle > 0.999)
		flagCycle = 0.999;

	SetEntProp(boss, Prop_Send, "m_nSequence", FT_LsSeq);
	SetEntPropFloat(boss, Prop_Send, "m_flPlaybackRate", 0.0);
	SetEntPropFloat(boss, Prop_Send, "m_flCycle", flagCycle);
	return true;
}

static void FT_LastStandMark(int boss, int target, float time)
{
	GroupMitigationSlot_Create(boss, target, FT_LS_GM_RADIUS, FT_LS_GM_DAMAGE * RaidModeScaling, time);
}

static void FT_LastStandBegin(int boss, float now)
{
	FT_LsState = 2;
	FT_LsNext = now + FT_LS_GM_TIME;
	RaidModeTime += FT_LS_GM_TIME + FT_LS_SPREAD_TIME + FT_LS_BREAK_TIME;
	fl_BEAM_DurationTime[boss] = 0.0;
	CClotBody npc = view_as<CClotBody>(boss);
	npc.m_flRangedArmor = npc.Anger ? 0.85 : 1.0;
	npc.m_flMeleeArmor = npc.Anger ? 1.0625 : 1.25;
	CastBar_StopAll(boss);
	CastBar_Start(boss, FT_LS_CAST_NAME, FT_LS_GM_TIME + FT_LS_SPREAD_TIME, TFW_BAR_Z);

	int order[MAXPLAYERS + 1];
	int count = FT_AggroOrder(boss, order);
	int swords = count / FT_LS_SWORD_SHARE;
	int slot = FT_SWORD_CORE;
	for(int i = 1; i <= swords && i < count; i++)
	{
		while(slot < FT_SWORD_MAX && (FT_SwordBoomAt[slot] > 0.0 || FT_SwordRef[slot] != INVALID_ENT_REFERENCE))
			slot++;

		if(slot >= FT_SWORD_MAX)
			break;

		FT_SwordAim(slot, order[i], FT_LS_SWORD_HP);
		slot++;
	}

	if(count > 0)
		FT_LastStandMark(boss, order[0], FT_LS_GM_TIME);
}

static void FT_LastStandClean(int boss)
{
	GroupMitigation_CancelAll(boss);
	SpreadAOE_CancelAll(boss);
	CClotBody npc = view_as<CClotBody>(boss);
	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);

	npc.m_iAnimationState = 0;

	if(FT_LsSeq >= 0 && IsValidEntity(boss))
		SetEntPropFloat(boss, Prop_Send, "m_flPlaybackRate", 1.0);

	FT_LsSeq = -1;
}

static void FT_LastStandOver(int boss)
{
	if(FT_LsState == 0 || FT_LsBoss != EntIndexToEntRef(boss))
		return;

	FT_LsState = 5;
	FT_LastStandClean(boss);
}

static void FT_LastStandWipe(int boss)
{
	FT_LastStandClean(boss);
	CastBar_StopAll(boss);
	FT_LsState = 0;
	CClotBody npc = view_as<CClotBody>(boss);
	npc.m_bisWalking = true;
	int activity = npc.LookupActivity("ACT_MP_RUN_MELEE");
	if(activity > 0)
		npc.StartActivity(activity);

	EmitSoundToAll("ambient/explosions/explode_9.wav", _, _, _, _, 1.0);
	float pos[3];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetTeam(client) != TFTeam_Red || TeutonType[client] != 0)
			continue;

		WorldSpaceCenter(client, pos);
		ParticleEffectAt(pos, "hightower_explosion", 1.0);
		ForcePlayerSuicide(client);
	}
}

static void FT_LastStandFrame(int ref)
{
	if(FT_LsBoss != ref || FT_LsState < 1 || FT_LsState > 4)
		return;

	int boss = EntRefToEntIndex(ref);
	if(boss <= MaxClients || !IsValidEntity(boss) || b_NpcHasDied[boss])
	{
		FT_LsState = 5;
		return;
	}

	float now = GetGameTime();
	switch(FT_LsState)
	{
		case 1:
		{
			FT_LastStandBegin(boss, now);
		}
		case 2:
		{
			int running = GroupMitigation_ThinkAll(boss);
			if(now >= FT_LsNext && (running < 1 || now >= FT_LsNext + 0.3))
			{
				GroupMitigation_CancelAll(boss);
				for(int client = 1; client <= MaxClients; client++)
				{
					if(FT_IsLivePlayer(client))
						SpreadAOESlot_Create(boss, client, FT_LS_SPREAD_RADIUS, FT_LS_SPREAD_DAMAGE * RaidModeScaling, FT_LS_SPREAD_TIME);
				}
				FT_LsState = 3;
				FT_LsNext = now + FT_LS_SPREAD_TIME;
			}
			else if(running < 1 && FT_LsNext - now > 0.2)
			{
				int order[MAXPLAYERS + 1];
				if(FT_AggroOrder(boss, order) > 0)
					FT_LastStandMark(boss, order[0], FT_LsNext - now);
			}
		}
		case 3:
		{
			int running = SpreadAOE_ThinkAll(boss);
			if(now >= FT_LsNext && (running < 1 || now >= FT_LsNext + 0.3))
			{
				SpreadAOE_CancelAll(boss);
				b_NpcIsInvulnerable[boss] = false;
				int health = GetEntProp(boss, Prop_Data, "m_iHealth");
				CastBar_StartInterruptible(boss, FT_LS_BREAK_NAME, FT_LS_BREAK_TIME, health - 1, TFW_BAR_Z);
				FT_LsState = 4;
				FT_LsNext = now + FT_LS_BREAK_TIME;
			}
		}
		case 4:
		{
			if(GetEntProp(boss, Prop_Data, "m_iHealth") <= 1 || CastBar_InterruptState(boss) == CASTBAR_INTERRUPTED)
			{
				FT_LsState = 5;
				TFW_ForceCure(boss);
				return;
			}
			if(now >= FT_LsNext)
			{
				FT_LastStandWipe(boss);
				return;
			}
		}
	}

	RequestFrame(FT_LastStandFrame, ref);
}
