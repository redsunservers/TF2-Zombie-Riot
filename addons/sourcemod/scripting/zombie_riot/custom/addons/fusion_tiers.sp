#pragma semicolon 1
#pragma newdecls required


static int FT_ReflectRef[MAXENTITIES];
static int FT_ReflectIcon[MAXENTITIES];
static int FT_ReflectColor[MAXENTITIES][5];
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
