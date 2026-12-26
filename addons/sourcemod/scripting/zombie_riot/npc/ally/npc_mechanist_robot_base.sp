#pragma semicolon 1
#pragma newdecls required

//I got lazy but replace this later
#define MECHANIST_MEDIC_UBERSAW "models/weapons/c_models/c_ubersaw/c_ubersaw.mdl"

enum
{
	MechanistRobot_Scout = 0,
	MechanistRobot_Soldier,
	MechanistRobot_Pyro,
	MechanistRobot_Heavy,
	MechanistRobot_Medic,
	MechanistRobot_Sniper,
	MechanistRobot_Count
};

//Expand to also detect lasers/beams (same shit)
enum struct MechanistIonWarning
{
	int source;
	float center[3];
	float end[3];
	float radius;
	float expires;
	bool isBeam;
	bool isMovingBeam;
	int movingBeamId;
}

//Use different names than their internal ones so players don't get confused
static const char g_MechanistRobotNames[MechanistRobot_Count][] =
{
	"Scout Skirmisher Unit",
	"Soldier Rocket Unit",
	"Pyro Close-Range Unit",
	"Heavy Gunner Unit",
	"Medic Support Unit",
	"Sniper Long-Range Unit"
};

static const char g_MechanistRobotPlugins[MechanistRobot_Count][] =
{
	"npc_mechanist_scout_robot",
	"npc_mechanist_soldier_robot",
	"npc_mechanist_pyro_robot",
	"npc_mechanist_heavy_robot",
	"npc_mechanist_medic_robot",
	"npc_mechanist_sniper_robot"
};

static const char g_MechanistRobotModels[MechanistRobot_Count][] =
{
	"models/bots/scout/bot_scout.mdl",
	"models/bots/soldier/bot_soldier.mdl",
	"models/bots/pyro/bot_pyro.mdl",
	"models/bots/heavy/bot_heavy.mdl",
	"models/bots/medic/bot_medic.mdl",
	"models/bots/sniper/bot_sniper.mdl"
};

static const char g_MechanistWeaponModels[MechanistRobot_Count][] =
{
	"models/weapons/c_models/c_bat.mdl",
	"models/weapons/c_models/c_rocketlauncher/c_rocketlauncher.mdl",
	"models/weapons/c_models/c_flamethrower/c_flamethrower.mdl",
	"models/weapons/c_models/c_minigun/c_minigun.mdl",
	"models/weapons/c_models/c_medigun/c_medigun.mdl",
	"models/weapons/c_models/c_sniperrifle/c_sniperrifle.mdl"
};

static const char g_MechanistDeathSounds[MechanistRobot_Count][] =
{
	"vo/mvm/norm/scout_mvm_paincrticialdeath01.mp3",
	"vo/mvm/norm/soldier_mvm_paincrticialdeath01.mp3",
	"vo/mvm/norm/pyro_mvm_paincrticialdeath01.mp3",
	"vo/mvm/norm/heavy_mvm_paincrticialdeath01.mp3",
	"vo/mvm/norm/medic_mvm_paincrticialdeath01.mp3",
	"vo/mvm/norm/sniper_mvm_paincrticialdeath01.mp3"
};

static const char g_MechanistLoopSounds[][] =
{
	"",
	"weapons/flame_thrower_loop.wav",
	"weapons/minigun_shoot.wav",
	"weapons/medigun_heal.wav"
};

static const char g_MechanistIdleSounds[MechanistRobot_Count][3][96] =
{
	{
		"vo/mvm/norm/scout_mvm_standonthepoint01.mp3",
		"vo/mvm/norm/scout_mvm_standonthepoint02.mp3",
		"vo/mvm/norm/scout_mvm_standonthepoint03.mp3"
	},
	{
		"vo/mvm/norm/soldier_mvm_standonthepoint01.mp3",
		"vo/mvm/norm/soldier_mvm_standonthepoint02.mp3",
		"vo/mvm/norm/soldier_mvm_standonthepoint03.mp3"
	},
	{
		"vo/mvm/norm/pyro_mvm_jeers01.mp3",
		"vo/mvm/norm/pyro_mvm_jeers02.mp3",
		""
	},
	{
		"vo/mvm/norm/heavy_mvm_jeers03.mp3",
		"vo/mvm/norm/heavy_mvm_jeers04.mp3",
		"vo/mvm/norm/heavy_mvm_jeers06.mp3"
	},
	{
		"vo/mvm/norm/medic_mvm_battlecry01.mp3",
		"vo/mvm/norm/medic_mvm_battlecry02.mp3",
		"vo/mvm/norm/medic_mvm_battlecry03.mp3"
	},
	{
		"vo/mvm/norm/sniper_mvm_battlecry01.mp3",
		"vo/mvm/norm/sniper_mvm_battlecry02.mp3",
		"vo/mvm/norm/sniper_mvm_battlecry03.mp3"
	}
};

static const char g_MechanistAlertSounds[MechanistRobot_Count][3][96] =
{
	{
		"vo/mvm/norm/scout_mvm_battlecry01.mp3",
		"vo/mvm/norm/scout_mvm_battlecry02.mp3",
		"vo/mvm/norm/scout_mvm_battlecry03.mp3"
	},
	{
		"vo/mvm/norm/soldier_mvm_robot10.mp3",
		"vo/mvm/norm/soldier_mvm_robot11.mp3",
		"vo/mvm/norm/soldier_mvm_robot12.mp3"
	},
	{
		"vo/mvm/norm/pyro_mvm_jeers01.mp3",
		"vo/mvm/norm/pyro_mvm_jeers02.mp3",
		""
	},
	{
		"vo/mvm/norm/heavy_mvm_meleedare04.mp3",
		"vo/mvm/norm/heavy_mvm_revenge14.mp3",
		"vo/mvm/norm/heavy_mvm_meleedare12.mp3"
	},
	{
		"vo/mvm/norm/medic_mvm_battlecry04.mp3",
		"vo/mvm/norm/medic_mvm_battlecry05.mp3",
		"vo/mvm/norm/medic_mvm_battlecry06.mp3"
	},
	{
		"vo/mvm/norm/sniper_mvm_battlecry03.mp3",
		"vo/mvm/norm/sniper_mvm_battlecry04.mp3",
		"vo/mvm/norm/sniper_mvm_battlecry05.mp3"
	}
};

static const int g_MechanistVoiceCount[MechanistRobot_Count] =
{
	3, 3, 2, 3, 3, 3
};

static int g_MechanistLastVoice[MAXENTITIES];

// Used for weapons.
static int g_MechanistLoopType[MAXENTITIES];
static float g_MechanistLoopUntil[MAXENTITIES];

// Movement control.
static int g_MechanistMoveState[MAXENTITIES];

// Used for the Pyro Bot.
static int g_MechanistFlameOwnerUserId[MAXENTITIES];

// Basic kit checks.
static int g_MechanistRobotOwner[MAXENTITIES];
static int g_MechanistRobotTier[MAXENTITIES];
static int g_MechanistRobotKind[MAXENTITIES];

// Controls bot behavior.
static float g_MechanistRobotNextAttack[MAXENTITIES];
static float g_MechanistRobotNextThink[MAXENTITIES];

//Used for global bot control.
static int g_MechanistOrder[MAXPLAYERS + 1];
static int g_MechanistOrderUserId[MAXPLAYERS + 1];
static float g_MechanistHoldPosition[MAXPLAYERS + 1][3];

// Used for individual bot control.
static bool g_MechanistRobotHasOrder[MAXENTITIES];
static int g_MechanistRobotOrder[MAXENTITIES];
static float g_MechanistRobotHoldPosition[MAXENTITIES][3];

// Used for the Medic Bot.
static int g_MechanistHealBeamModel;
static float g_MechanistNextHealBeam[MAXENTITIES];
static float g_MechanistMedicThreatUntil[MAXENTITIES];
static float g_MechanistMedicNextMelee[MAXENTITIES];
static int g_MechanistMedicAttacker[MAXENTITIES];
static bool g_MechanistMedicUsingSaw[MAXENTITIES];

//Fancy tracer.
static float g_MechanistNextSniperBeam[MAXENTITIES];

//Anti Twirl.
ArrayList g_MechanistIonWarnings;
int g_MechanistIonRevision;

static float g_MechanistIonHoldUntil[MAXENTITIES];
static float g_MechanistIonNextReplan[MAXENTITIES];
static int g_MechanistIonSeenRevision[MAXENTITIES];
static bool g_MechanistIonHasGoal[MAXENTITIES];
static float g_MechanistIonGoal[MAXENTITIES][3];
static bool g_MechanistIonSpeedBoosted[MAXENTITIES];	//give some speed if it's an ion
static float g_MechanistIonPreviousSpeed[MAXENTITIES];

#include "npc_mechanist_laser_base.sp"

static void MechanistRobot_StopLoop(int entity)
{
	int soundType = g_MechanistLoopType[entity];

	if (soundType > 0 && soundType < sizeof(g_MechanistLoopSounds))
		StopSound(entity, SNDCHAN_STATIC, g_MechanistLoopSounds[soundType]);

	g_MechanistLoopType[entity] = 0;
	g_MechanistLoopUntil[entity] = 0.0;
}

static void MechanistRobot_PlayLoop(int entity, int soundType)
{
	if (g_MechanistLoopType[entity] != soundType)
	{
		MechanistRobot_StopLoop(entity);
		EmitSoundToAll(g_MechanistLoopSounds[soundType], entity, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, 0.7);
		g_MechanistLoopType[entity] = soundType;
	}

	g_MechanistLoopUntil[entity] = GetGameTime(entity) + 0.75;
}

//Control how different robots behave differently.
static void MechanistRobot_AttackEffects(int entity, int kind)
{
	CClotBody npc = view_as<CClotBody>(entity);

	if (kind == MechanistRobot_Heavy)
	{
		npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY", false);
		MechanistRobot_PlayLoop(entity, 2);
		return;
	}

	if (kind == MechanistRobot_Scout)
	{
		npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		EmitSoundToAll("weapons/bat_hit.wav", entity, SNDCHAN_WEAPON);
	}
	else
	{
		npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");

		switch (kind)
		{
			case MechanistRobot_Soldier:
				EmitSoundToAll("weapons/rocket_shoot.wav", entity, SNDCHAN_WEAPON);

			case MechanistRobot_Pyro:
				MechanistRobot_PlayLoop(entity, 1);

			case MechanistRobot_Heavy:
				MechanistRobot_PlayLoop(entity, 2);

			case MechanistRobot_Medic:
				EmitSoundToAll("weapons/shotgun_shoot.wav", entity, SNDCHAN_WEAPON);

			case MechanistRobot_Sniper:
				EmitSoundToAll("weapons/sniper_rifle_classic_shoot.wav", entity, SNDCHAN_WEAPON);
		}
	}
}

//Custom movement for robots.
static void MechanistRobot_SetMoving(int entity, bool moving)
{
	CClotBody npc = view_as<CClotBody>(entity);
	int state = moving ? 1 : 0;

	if (g_MechanistMoveState[entity] != state)
	{
		g_MechanistMoveState[entity] = state;
		npc.m_bisWalking = moving;

		int kind = g_MechanistRobotKind[entity];

		if (moving)
		{
			if (kind == MechanistRobot_Scout)
				npc.SetActivity("ACT_MP_RUN_MELEE");
			else if (kind == MechanistRobot_Medic)
				npc.SetActivity(g_MechanistMedicUsingSaw[entity] ? "ACT_MP_RUN_MELEE" : "ACT_MP_RUN_SECONDARY");
			else
				npc.SetActivity("ACT_MP_RUN_PRIMARY");
		}
		else
		{
			if (kind == MechanistRobot_Scout)
				npc.SetActivity("ACT_MP_STAND_MELEE");
			else if (kind == MechanistRobot_Medic)
				npc.SetActivity(g_MechanistMedicUsingSaw[entity] ? "ACT_MP_STAND_MELEE" : "ACT_MP_STAND_SECONDARY");
			else if (kind == MechanistRobot_Heavy)
				npc.SetActivity("ACT_MP_DEPLOYED_PRIMARY");
			else
				npc.SetActivity("ACT_MP_STAND_PRIMARY");

			npc.SetPlaybackRate(1.0, true);
		}
	}

	if (moving)
		npc.StartPathing();
	else
		npc.StopPathing();
}

void MechanistRobot_ResetIonWarnings()
{
	if (g_MechanistIonWarnings != null)
		g_MechanistIonWarnings.Clear();

	g_MechanistIonRevision = 0;
}

void MechanistRobot_WarnIon(int source, const float center[3], float radius, float delay)
{
	if (!IsValidEntity(source) || radius <= 0.0 || delay <= 0.0)
		return;

	if (g_MechanistIonWarnings == null)
		g_MechanistIonWarnings = new ArrayList(sizeof(MechanistIonWarning));

	MechanistIonWarning warning;
	warning.source = EntIndexToEntRef(source);
	warning.center[0] = center[0];
	warning.center[1] = center[1];
	warning.center[2] = center[2];
	warning.radius = radius;
	warning.expires = GetGameTime() + delay + 0.15;
	warning.isBeam = false;
	warning.isMovingBeam = false;
	warning.movingBeamId = 0;

	g_MechanistIonWarnings.PushArray(warning);
	g_MechanistIonRevision++;
}

static void MechanistRobot_PruneIonWarnings()
{
	if (g_MechanistIonWarnings == null)
		return;

	float now = GetGameTime();
	MechanistIonWarning warning;

	for (int i = g_MechanistIonWarnings.Length - 1; i >= 0; i--)
	{
		g_MechanistIonWarnings.GetArray(i, warning);

		int source = EntRefToEntIndex(warning.source);

		if (warning.expires <= now || !IsValidEntity(source))
			g_MechanistIonWarnings.Erase(i);
	}
}

static float MechanistRobot_IonClearance(int entity, const float position[3])
{
	if (g_MechanistIonWarnings == null)
		return 999999.0;

	float clearance = 999999.0;
	MechanistIonWarning warning;

	for (int i = 0; i < g_MechanistIonWarnings.Length; i++)
	{
		g_MechanistIonWarnings.GetArray(i, warning);

		int source = EntRefToEntIndex(warning.source);

		if (!IsValidEntity(source) || GetTeam(source) == GetTeam(entity))
			continue;

		//Need to update our current with the new laser shenanigans
		float current = MechanistRobot_WarningDistance2D(warning, position) - warning.radius;

		if (current < clearance)
			clearance = current;
	}

	return clearance;
}

static bool MechanistRobot_IonPathClear(int entity, const float start[3], const float end[3])
{
	MechanistIonWarning warning;

	float dx = end[0] - start[0];
	float dy = end[1] - start[1];
	float lengthSquared = dx * dx + dy * dy;

	if (lengthSquared < 1.0)
		return false;

	for (int i = 0; i < g_MechanistIonWarnings.Length; i++)
	{
		g_MechanistIonWarnings.GetArray(i, warning);

		int source = EntRefToEntIndex(warning.source);

		if (!IsValidEntity(source) || GetTeam(source) == GetTeam(entity))
			continue;

		float radius = warning.radius + 96.0;

		if (MechanistRobot_WarningDistance2D(warning, start) <= radius)
			continue;

		float pathDistance;
		if (warning.isBeam)
			pathDistance = MechanistRobot_SegmentDistance2D(start, end, warning.center, warning.end);
		else
			pathDistance = MechanistRobot_PointSegmentDistance2D(warning.center, start, end);

		if (pathDistance <= radius)
			return false;
	}

	float mins[3];
	float maxs[3];
	float traceStart[3];
	float traceEnd[3];

	GetEntPropVector(entity, Prop_Data, "m_vecMins", mins);
	GetEntPropVector(entity, Prop_Data, "m_vecMaxs", maxs);

	traceStart[0] = start[0];
	traceStart[1] = start[1];
	traceStart[2] = start[2] + 2.0;

	traceEnd[0] = end[0];
	traceEnd[1] = end[1];
	traceEnd[2] = end[2] + 2.0;

	Handle trace = TR_TraceHullFilterEx(traceStart, traceEnd, mins, maxs, MASK_NPCSOLID | MASK_PLAYERSOLID, TraceRayHitWorldOnly, entity);
	bool blocked = TR_DidHit(trace);
	delete trace;

	return !blocked;
}

static bool MechanistRobot_FindIonGoal(int entity, const float start[3], float goal[3])
{
	float initialClearance = MechanistRobot_IonClearance(entity, start);
	float bestClearance = initialClearance;
	float bestDistance = 999999.0;
	bool found = false;
	bool foundSafe = false;

	for (int step = 1; step <= 6; step++)
	{
		float distance = float(step) * 128.0;

		for (int direction = 0; direction < 12; direction++)
		{
			float angle = float(direction) * 0.5235988;
			float sample[3];

			sample[0] = start[0] + Cosine(angle) * distance;
			sample[1] = start[1] + Sine(angle) * distance;
			sample[2] = start[2];

			CNavArea area = TheNavMesh.GetNearestNavArea(sample, false, 128.0);

			if (area == NULL_AREA || (area.GetAttributes() & NAV_MESH_AVOID))
				continue;

			//have to do it differently in-case maps have shit nav
			float corner[3];
			area.GetCorner(NORTH_WEST, corner);

			float minX = corner[0];
			float maxX = corner[0];
			float minY = corner[1];
			float maxY = corner[1];

			for (NavCornerType index = NORTH_WEST; index < NUM_CORNERS; index++)
			{
				area.GetCorner(index, corner);

				if (corner[0] < minX)
					minX = corner[0];
				if (corner[0] > maxX)
					maxX = corner[0];
				if (corner[1] < minY)
					minY = corner[1];
				if (corner[1] > maxY)
					maxY = corner[1];
			}

			float candidate[3];
			candidate[0] = sample[0];
			candidate[1] = sample[1];

			if (candidate[0] < minX)
				candidate[0] = minX;
			else if (candidate[0] > maxX)
				candidate[0] = maxX;

			if (candidate[1] < minY)
				candidate[1] = minY;
			else if (candidate[1] > maxY)
				candidate[1] = maxY;

			candidate[2] = area.GetZ(candidate[0], candidate[1]);

			if (FloatAbs(candidate[2] - start[2]) > 48.0)
				continue;

			if (GetVectorDistance(sample, candidate) > 128.0)
				continue;

			float clearance = MechanistRobot_IonClearance(entity, candidate);
			float candidateDistance = GetVectorDistance(start, candidate);
			bool safe = clearance > 96.0;

			if (candidateDistance < 32.0)
				continue;

			if (!safe && (foundSafe || clearance <= bestClearance + 8.0))
				continue;

			if (safe && foundSafe && candidateDistance >= bestDistance)
				continue;

			if (!MechanistRobot_IonPathClear(entity, start, candidate))
				continue;

			goal[0] = candidate[0];
			goal[1] = candidate[1];
			goal[2] = candidate[2];

			found = true;
			bestClearance = clearance;
			bestDistance = candidateDistance;

			if (safe)
				foundSafe = true;
		}

		if (foundSafe)
			break;
	}

	return found;
}

static void MechanistRobot_SetIonDodgeSpeed(int entity, bool boosted)
{
	CClotBody npc = view_as<CClotBody>(entity);

	//bots are slow as shit so even if they can hypothetically dodge them, most of the time they won't be able to because of their speed
	if (boosted && !g_MechanistIonSpeedBoosted[entity])
	{
		g_MechanistIonPreviousSpeed[entity] = npc.m_flSpeed;
		npc.m_flSpeed *= 1.5;
		g_MechanistIonSpeedBoosted[entity] = true;
	}
	else if (!boosted && g_MechanistIonSpeedBoosted[entity])
	{
		float boostedSpeed = g_MechanistIonPreviousSpeed[entity] * 1.5;

		if (FloatAbs(npc.m_flSpeed - boostedSpeed) < 0.01)
			npc.m_flSpeed = g_MechanistIonPreviousSpeed[entity];

		g_MechanistIonSpeedBoosted[entity] = false;
	}
}

static bool MechanistRobot_DodgeIon(int entity)
{
	MechanistRobot_PruneIonWarnings();

	float now = GetGameTime();
	float position[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", position);

	bool threatened = false;
	bool ionThreatened = false;
	MechanistIonWarning warning;

	if (g_MechanistIonWarnings != null)
	{
		for (int i = 0; i < g_MechanistIonWarnings.Length; i++)
		{
			g_MechanistIonWarnings.GetArray(i, warning);

			int source = EntRefToEntIndex(warning.source);

			if (!IsValidEntity(source) || GetTeam(source) == GetTeam(entity))
				continue;

			float radius = warning.radius + 96.0;

			if (MechanistRobot_WarningDistance2D(warning, position) > radius)
				continue;

			threatened = true;

			if (!warning.isBeam)
				ionThreatened = true;

			if (warning.expires > g_MechanistIonHoldUntil[entity])
				g_MechanistIonHoldUntil[entity] = warning.expires;
		}
	}

	MechanistRobot_SetIonDodgeSpeed(entity, ionThreatened);

	if (!threatened && g_MechanistIonHoldUntil[entity] <= now)
	{
		g_MechanistIonHasGoal[entity] = false;
		return false;
	}

	CClotBody npc = view_as<CClotBody>(entity);
	npc.m_iTarget = 0;

	if (g_MechanistLoopType[entity])
		MechanistRobot_StopLoop(entity);

	if (!threatened)
	{
		g_MechanistIonHasGoal[entity] = false;
		MechanistRobot_SetMoving(entity, false);
		return true;
	}

	if (g_MechanistIonNextReplan[entity] <= now || g_MechanistIonSeenRevision[entity] != g_MechanistIonRevision)
	{
		g_MechanistIonNextReplan[entity] = now + 0.35;
		g_MechanistIonSeenRevision[entity] = g_MechanistIonRevision;
		g_MechanistIonHasGoal[entity] = MechanistRobot_FindIonGoal(entity, position, g_MechanistIonGoal[entity]);

		if (g_MechanistIonHasGoal[entity])
		{
			MechanistRobot_SetMoving(entity, true);
			npc.SetGoalVector(g_MechanistIonGoal[entity], true);
			return true;
		}
	}

	MechanistRobot_SetMoving(entity, g_MechanistIonHasGoal[entity]);
	return true;
}
//Anti Twirl ends here...

//Anti Laser, we want bots to be even smarter and to dodge lasers on their own without just standing there and taking it
void MechanistRobot_WarnBeam(int source, const float start[3], const float end[3], float radius, float delay)
{
	if (!IsValidEntity(source) || radius <= 0.0 || delay <= 0.0)
		return;

	if (g_MechanistIonWarnings == null)
		g_MechanistIonWarnings = new ArrayList(sizeof(MechanistIonWarning));

	MechanistIonWarning warning;
	warning.source = EntIndexToEntRef(source);
	warning.center[0] = start[0];
	warning.center[1] = start[1];
	warning.center[2] = start[2];
	warning.end[0] = end[0];
	warning.end[1] = end[1];
	warning.end[2] = end[2];
	warning.radius = radius;
	warning.expires = GetGameTime() + delay + 0.15;
	warning.isMovingBeam = false;
	warning.movingBeamId = 0;
	warning.isBeam = true;

	g_MechanistIonWarnings.PushArray(warning);
	g_MechanistIonRevision++;
}

static float MechanistRobot_PointSegmentDistance2D(const float point[3], const float start[3], const float end[3])
{
	float dx = end[0] - start[0];
	float dy = end[1] - start[1];
	float lengthSquared = dx * dx + dy * dy;

	if (lengthSquared < 0.001)
	{
		float x = point[0] - start[0];
		float y = point[1] - start[1];
		return SquareRoot(x * x + y * y);
	}

	float projection = ((point[0] - start[0]) * dx + (point[1] - start[1]) * dy) / lengthSquared;

	if (projection < 0.0)
		projection = 0.0;
	else if (projection > 1.0)
		projection = 1.0;

	float x = point[0] - (start[0] + projection * dx);
	float y = point[1] - (start[1] + projection * dy);
	return SquareRoot(x * x + y * y);
}

static float MechanistRobot_SegmentDistance2D(const float firstStart[3], const float firstEnd[3], const float secondStart[3], const float secondEnd[3])
{
	float ax = firstEnd[0] - firstStart[0];
	float ay = firstEnd[1] - firstStart[1];
	float bx = secondEnd[0] - secondStart[0];
	float by = secondEnd[1] - secondStart[1];
	float cross = ax * by - ay * bx;

	if (FloatAbs(cross) > 0.0001)
	{
		float dx = secondStart[0] - firstStart[0];
		float dy = secondStart[1] - firstStart[1];
		float first = (dx * by - dy * bx) / cross;
		float second = (dx * ay - dy * ax) / cross;

		if (first >= 0.0 && first <= 1.0 && second >= 0.0 && second <= 1.0)
			return 0.0;
	}

	float distance = MechanistRobot_PointSegmentDistance2D(firstStart, secondStart, secondEnd);
	float candidate = MechanistRobot_PointSegmentDistance2D(firstEnd, secondStart, secondEnd);
	if (candidate < distance)
		distance = candidate;

	candidate = MechanistRobot_PointSegmentDistance2D(secondStart, firstStart, firstEnd);
	if (candidate < distance)
		distance = candidate;

	candidate = MechanistRobot_PointSegmentDistance2D(secondEnd, firstStart, firstEnd);
	if (candidate < distance)
		distance = candidate;

	return distance;
}

static float MechanistRobot_WarningDistance2D(MechanistIonWarning warning, const float position[3])
{
	if (warning.isBeam)
		return MechanistRobot_PointSegmentDistance2D(position, warning.center, warning.end);

	float x = position[0] - warning.center[0];
	float y = position[1] - warning.center[1];
	return SquareRoot(x * x + y * y);
}

//General anti-molestation against raids
static bool MechanistRobot_IsRaidDamage(int entity)
{
	for (int depth = 0; depth < 3; depth++)
	{
		if (entity <= MaxClients || entity >= MAXENTITIES || !IsValidEntity(entity))
			return false;

		if (b_thisNpcIsARaid[entity] || EntRefToEntIndex(RaidBossActive) == entity)
			return true;

		int owner = -1;

		if (HasEntProp(entity, Prop_Send, "m_hOwnerEntity"))
			owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		else if (HasEntProp(entity, Prop_Data, "m_hOwnerEntity"))
			owner = GetEntPropEnt(entity, Prop_Data, "m_hOwnerEntity");

		if (owner == entity)
			return false;

		entity = owner;
	}

	return false;
}

void MechanistRobotBase_ProtectFromRaidDamage(int victim, int attacker, int inflictor, float &damage)
{
	int owner = GetClientOfUserId(g_MechanistRobotOwner[victim]);
	int tier = Mechanist_GetTier(owner);

	if (func_NPCThink[victim] != MechanistRobotBase_Think || damage <= 0.0)
		return;

	if (!MechanistRobot_IsRaidDamage(attacker) && !MechanistRobot_IsRaidDamage(inflictor))
	{
		//give them some lms resis
		if (LastMann && !IsValidEntity(EntRefToEntIndex(RaidBossActive)) && IsValidClient(owner) && IsPlayerAlive(owner) && dieingstate[owner] == 0 && TeutonType[owner] == TEUTON_NONE && Mechanist_IsEquipped(owner))
			damage *= 0.75;

		return;
	}

	int health = GetEntProp(victim, Prop_Data, "m_iHealth");

	if (health <= 0)
		return;

	//Reduce normal incoming damage by 50%, otherwise we are victims
	//Though actually, 50% is pretty fucking strong, so reserve it only for end-raids, Kahmlstein, Vincent, Rogue raids, etc.
	if (damage < float(health))
	{
		if (tier == 1)
		{
			damage *= 0.9;
		}
		if (tier == 2)
		{
			damage *= 0.8;
		}
		if (tier == 3)
		{
			damage *= 0.75;
		}
		if (tier == 4)
		{
			damage *= 0.66;
		}
		if (tier == 5)
		{
			damage *= 0.55;
		}
		if (tier >= 6)
		{
			damage *= 0.50;
		}
		if (tier == 9)
		{
			damage *= 0.40;
		}
		return;
	}

	int maxHealth = ReturnEntityMaxHealth(victim);

	if (maxHealth <= 0)
		return;

	//Some raids just molest npcs in one hit so we prevent that and make it 25% damage taken instead, kinda like therapy
	float damageCap = float(maxHealth) * 0.25;

	if (damage > damageCap)
		damage = damageCap;
}

//for the barracks exclusive slop...well, not anymore
void MechanistRobotBase_ApplyRogueArmor(int victim, float &damage)
{
	if (func_NPCThink[victim] != MechanistRobotBase_Think || damage <= 0.0)
		return;

	damage -= Rogue_Barracks_FlatArmor();

	if (damage < 0.0)
		damage = 0.0;
}

static void MechanistRobot_PlayIdleVoice(int entity)
{
	CClotBody npc = view_as<CClotBody>(entity);
	float gameTime = GetGameTime(entity);

	if (npc.m_flNextIdleSound > gameTime)
		return;

	int kind = g_MechanistRobotKind[entity];
	if (kind < 0 || kind >= MechanistRobot_Count)
		return;

	int count = g_MechanistVoiceCount[kind];
	int last = g_MechanistLastVoice[entity];
	int choice;

	if (last >= 0 && last < count)
	{
		choice = GetRandomInt(0, count - 2);

		if (choice >= last)
			choice++;
	}
	else
	{
		choice = GetRandomInt(0, count - 1);
	}

	g_MechanistLastVoice[entity] = choice;

	if (IsValidEnemy(entity, npc.m_iTarget))
	{
		EmitSoundToAll(g_MechanistAlertSounds[kind][choice], entity, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		npc.m_flNextIdleSound = gameTime + GetRandomFloat(12.0, 24.0);
	}
	else
	{
		EmitSoundToAll(g_MechanistIdleSounds[kind][choice], entity, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		npc.m_flNextIdleSound = gameTime + GetRandomFloat(24.0, 48.0);
	}
}

static void MechanistRobot_FireFlame(int entity, int owner, float targetPos[3], float damage)
{
	float start[3], direction[3], angles[3];
	GetAbsOrigin(entity, start);
	start[2] += 54.0;

	MakeVectorFromPoints(start, targetPos, direction);
	GetVectorAngles(direction, angles);

	int projectile = Wand_Projectile_Spawn(entity, 1000.0, 0.6, damage, -1, -1, "m_brazier_flame", angles, true, start);

	if (projectile <= MaxClients || !IsValidEntity(projectile))
		return;

	g_MechanistFlameOwnerUserId[projectile] = IsValidClient(owner) ? GetClientUserId(owner) : 0;
	WandProjectile_ApplyFunctionToEntity(projectile, MechanistRobot_FlameTouch);
}

public void MechanistRobot_FlameTouch(int projectile, int target)
{
	if (!IsValidEntity(projectile))
		return;

	// Let friendly entities pass through rather than consuming the flame.
	if (target > 0 && target < MAXENTITIES && IsValidEntity(target) && GetTeam(target) == GetTeam(projectile))
		return;

	int owner = GetClientOfUserId(g_MechanistFlameOwnerUserId[projectile]);
	int robot = GetEntPropEnt(projectile, Prop_Send, "m_hOwnerEntity");
	int attacker = IsValidClient(owner) ? owner : robot;

	if (target > 0 && target < MAXENTITIES && IsValidEntity(target) && IsValidEntity(attacker) && IsValidEnemy(projectile, target))
	{
		float damage = f_WandDamage[projectile];

		SDKHooks_TakeDamage(target, projectile, attacker, damage, DMG_BURN | DMG_PREVENT_PHYSICS_FORCE);

		if (IsValidEntity(target) && IsEntityAlive(target))
			NPC_Ignite(target, attacker, 4.0, -1, damage * (5.0 / 28.0));
	}

	int particle = EntRefToEntIndex(i_WandParticle[projectile]);

	if (particle > MaxClients && IsValidEntity(particle))
		RemoveEntity(particle);

	RemoveEntity(projectile);
}

//DIFFERENT VALUES FOR DIFFERENT ROBOTS, THE ORDER IS ALWAYS
//SCOUT || SOLDIER || PYRO || HEAVY || MEDIC || SNIPER
static const int g_MechanistRobotHealth[MechanistRobot_Count] =
{
	250, 450, 350, 700, 350, 300
};

static const float g_MechanistRobotSpeed[MechanistRobot_Count] =
{
	300.0, 220.0, 230.0, 180.0, 220.0, 210.0
};

static const float g_MechanistRobotDamage[MechanistRobot_Count] =
{
	250.0, 500.0, 250.0, 300.0, 25.0, 5000.0
};

static const float g_MechanistRobotRange[MechanistRobot_Count] =
{
	120.0, 900.0, 150.0, 850.0, 700.0, 1600.0
};

static const float g_MechanistRobotAttackDelay[MechanistRobot_Count] =
{
	0.65, 1.45, 0.45, 0.30, 1.0, 2.0
};

enum
{
	MechanistOrder_Aggressive = 0,
	MechanistOrder_Defend,
	MechanistOrder_Hold
};

void MechanistRobotBase_ResetOrders()
{
	Zero(g_MechanistOrder);
	Zero(g_MechanistOrderUserId);

	for (int client = 1; client <= MaxClients; client++)
	{
		g_MechanistHoldPosition[client][0] = 0.0;
		g_MechanistHoldPosition[client][1] = 0.0;
		g_MechanistHoldPosition[client][2] = 0.0;
	}
}

static void MechanistRobotBase_EnsureOrderOwner(int client)
{
	int userid = GetClientUserId(client);

	if (g_MechanistOrderUserId[client] == userid)
		return;

	g_MechanistOrderUserId[client] = userid;
	g_MechanistOrder[client] = MechanistOrder_Aggressive;
	g_MechanistHoldPosition[client][0] = 0.0;
	g_MechanistHoldPosition[client][1] = 0.0;
	g_MechanistHoldPosition[client][2] = 0.0;
}

bool MechanistRobotBase_IsOwnedRobot(int client, int entity)
{
	if (!IsValidClient(client) || entity <= MaxClients || entity >= MAXENTITIES || !IsValidEntity(entity) || !IsEntityAlive(entity) || g_MechanistRobotOwner[entity] != GetClientUserId(client) || GetTeam(entity) != GetTeam(client))
		return false;

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));
	return StrContains(plugin, "npc_mechanist_", false) == 0;
}

void MechanistRobotBase_SetOrder(int client, int order)
{
	if (!IsValidClient(client))
		return;

	MechanistRobotBase_EnsureOrderOwner(client);
	g_MechanistOrder[client] = order;
	MechanistRobotBase_ClearIndividualOrders(client);
}

bool MechanistRobotBase_SetHoldPosition(int client)
{
	if (!IsValidClient(client))
		return false;

	float position[3];

	if (!MechanistRobotBase_TraceHoldPosition(client, position))
		return false;

	MechanistRobotBase_EnsureOrderOwner(client);
	g_MechanistHoldPosition[client] = position;
	g_MechanistOrder[client] = MechanistOrder_Hold;
	MechanistRobotBase_ClearIndividualOrders(client);

	CreateParticle("ping_circle", position, NULL_VECTOR);
	return true;
}

static void MechanistRobotBase_ClearIndividualOrders(int client)
{
	for (int entity = MaxClients + 1; entity < MAXENTITIES; entity++)
	{
		if (MechanistRobotBase_IsOwnedRobot(client, entity))
			g_MechanistRobotHasOrder[entity] = false;
	}
}

static bool MechanistRobotBase_TraceHoldPosition(int client, float position[3])
{
	float start[3], angles[3], normal[3];
	GetClientEyePosition(client, start);
	GetClientEyeAngles(client, angles);

	Handle trace = TR_TraceRayFilterEx(start, angles, MASK_NPCSOLID_BRUSHONLY, RayType_Infinite, HitOnlyWorld, client);

	bool hit = TR_DidHit(trace);

	if (hit)
	{
		TR_GetEndPosition(position, trace);
		TR_GetPlaneNormal(trace, normal);
	}

	delete trace;

	if (!hit || normal[2] < 0.5)
	{
		PrintHintText(client, "Aim at the ground to set a guard position.");
		return false;
	}

	return true;
}

bool MechanistRobot_Interact(int client, int entity)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client) || entity <= MaxClients || entity >= MAXENTITIES || !IsValidEntity(entity))
		return false;

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));

	if (StrContains(plugin, "npc_mechanist_", false) != 0)
		return false;

	if (!MechanistRobotBase_IsOwnedRobot(client, entity))
	{
		PrintHintText(client, "This robot belongs to another Mechanist.");
		return true;
	}

	MechanistRobot_OpenCommandMenu(client, entity);
	return true;
}

//Have another menu in-case you wanna reposition your robots separately, ie. the sniper bot.
static void MechanistRobot_OpenCommandMenu(int client, int entity)
{
	if (!MechanistRobotBase_IsOwnedRobot(client, entity))
		return;

	int kind = g_MechanistRobotKind[entity];

	if (kind < 0 || kind >= MechanistRobot_Count)
		return;

	Menu menu = new Menu(MechanistRobot_CommandMenuHandler);

	char name[64], info[32];
	MechanistRobotBase_GetName(kind, name, sizeof(name));
	menu.SetTitle("%s - Commands", name);

	int reference = EntIndexToEntRef(entity);

	Format(info, sizeof(info), "a:%d", reference);
	menu.AddItem(info, "Aggressive");

	Format(info, sizeof(info), "d:%d", reference);
	menu.AddItem(info, "Defend me");

	Format(info, sizeof(info), "h:%d", reference);
	menu.AddItem(info, "Hold aimed-at position");

	Format(info, sizeof(info), "s:%d", reference);
	menu.AddItem(info, "Sacrifice robot");

	menu.ExitButton = true;

	if (!menu.Display(client, 20))
		delete menu;
}

public int MechanistRobot_CommandMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		char info[32];
		menu.GetItem(item, info, sizeof(info));

		int entity = EntRefToEntIndex(StringToInt(info[2]));

		if (!IsValidClient(client) || !IsPlayerAlive(client) || !MechanistRobotBase_IsOwnedRobot(client, entity))
		{
			if (IsValidClient(client))
				PrintHintText(client, "That robot is no longer available.");

			return 0;
		}

		switch (info[0])
		{
			case 'a':
			{
				g_MechanistRobotOrder[entity] = MechanistOrder_Aggressive;
				g_MechanistRobotHasOrder[entity] = true;
				PrintHintText(client, "Robots, ATTACK!");
			}

			case 'd':
			{
				g_MechanistRobotOrder[entity] = MechanistOrder_Defend;
				g_MechanistRobotHasOrder[entity] = true;
				PrintHintText(client, "Robots, PROTECT ME!");
			}

			case 'h':
			{
				float position[3];

				if (MechanistRobotBase_TraceHoldPosition(client, position))
				{
					g_MechanistRobotHoldPosition[entity] = position;
					g_MechanistRobotOrder[entity] = MechanistOrder_Hold;
					g_MechanistRobotHasOrder[entity] = true;
					CreateParticle("ping_circle", position, NULL_VECTOR);
					PrintHintText(client, "Robots, STAND GUARD!");
				}
			}

			case 's':
			{
				SmiteNpcToDeath(entity);
				PrintHintText(client, "Robot sacrificed.");
			}
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}

	return 0;
}

void MechanistRobotBase_GetName(int kind, char[] buffer, int maxlen)
{
	strcopy(buffer, maxlen, g_MechanistRobotNames[kind]);
}

void MechanistRobotBase_GetPlugin(int kind, char[] buffer, int maxlen)
{
	strcopy(buffer, maxlen, g_MechanistRobotPlugins[kind]);
}

//Precache stuffs.
void MechanistRobotBase_Precache(int kind)
{
	if (kind < 0 || kind >= MechanistRobot_Count)
		return;

	PrecacheModel(g_MechanistRobotModels[kind]);
	PrecacheModel(g_MechanistWeaponModels[kind]);
	PrecacheModel(MECHANIST_MEDIC_UBERSAW);
	PrecacheSound(g_MechanistDeathSounds[kind]);
	PrecacheSound("weapons/ubersaw_hit1.wav");

	for (int i = 0; i < g_MechanistVoiceCount[kind]; i++)
	{
		PrecacheSound(g_MechanistIdleSounds[kind][i]);
		PrecacheSound(g_MechanistAlertSounds[kind][i]);
	}

	PrecacheSound("weapons/bat_hit.wav");
	PrecacheSound("weapons/rocket_shoot.wav");
	PrecacheSound("weapons/shotgun_shoot.wav");
	PrecacheSound("weapons/sniper_rifle_classic_shoot.wav");
	PrecacheSound("weapons/flame_thrower_loop.wav");
	PrecacheSound("weapons/minigun_shoot.wav");
	PrecacheSound("weapons/medigun_heal.wav");

	g_MechanistHealBeamModel = PrecacheModel("sprites/laserbeam.vmt");
}

any MechanistRobotBase_Spawn(int client, float vecPos[3], float vecAng[3], int team, const char[] tierData, int kind)
{
	if (kind < 0 || kind >= MechanistRobot_Count)
		return -1;

	int tier = StringToInt(tierData);

	if (tier < 0)
		tier = 0;

	if (tier > MECHANIST_MAX_TIER)
		tier = MECHANIST_MAX_TIER;

	int maxHealth = RoundToNearest(float(g_MechanistRobotHealth[kind]) * (1.0 + 0.5 * float(tier)));

	char health[16];
	IntToString(maxHealth, health, sizeof(health));

	CClotBody npc = view_as<CClotBody>(CClotBody(vecPos, vecAng, g_MechanistRobotModels[kind], "1.0", health, team));

	g_MechanistRobotOwner[npc.index] = IsValidClient(client) ? GetClientUserId(client) : 0;
	g_MechanistRobotTier[npc.index] = tier;
	g_MechanistRobotKind[npc.index] = kind;

	g_MechanistRobotNextAttack[npc.index] = 0.0;
	g_MechanistRobotNextThink[npc.index] = 0.0;
	g_MechanistNextHealBeam[npc.index] = 0.0;
	
	g_MechanistLastVoice[npc.index] = -1;
	
	g_MechanistMedicAttacker[npc.index] = INVALID_ENT_REFERENCE;
	g_MechanistMedicThreatUntil[npc.index] = 0.0;
	g_MechanistMedicNextMelee[npc.index] = 0.0;
	g_MechanistMedicUsingSaw[npc.index] = false;

	g_MechanistNextSniperBeam[npc.index] = 0.0;

	g_MechanistRobotHasOrder[npc.index] = false;

	g_MechanistIonHoldUntil[npc.index] = 0.0;
	g_MechanistIonNextReplan[npc.index] = 0.0;
	g_MechanistIonSeenRevision[npc.index] = -1;
	g_MechanistIonHasGoal[npc.index] = false;
	g_MechanistIonSpeedBoosted[npc.index] = false;
	g_MechanistIonPreviousSpeed[npc.index] = 0.0;

	if (kind == MechanistRobot_Medic)
		func_NPCOnTakeDamage[npc.index] = MechanistRobot_MedicOnTakeDamage;

	npc.m_iBleedType = BLEEDTYPE_METAL;
	npc.m_iStepNoiseType = STEPSOUND_GIANT;
	npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
	npc.m_flSpeed = g_MechanistRobotSpeed[kind];
	npc.m_flNextThinkTime = 0.0;
	npc.m_flNextDelayTime = 0.0;

	func_NPCThink[npc.index] = MechanistRobotBase_Think;
	func_NPCDeath[npc.index] = MechanistRobotBase_Death;

	g_MechanistLoopType[npc.index] = 0;
	g_MechanistLoopUntil[npc.index] = 0.0;

	npc.m_iStepNoiseType = STEPSOUND_NORMAL;
	npc.m_iNpcStepVariation = STEPTYPE_ROBOT;
	npc.m_iWearable1 = npc.EquipItem("head", g_MechanistWeaponModels[kind]);

	g_MechanistMoveState[npc.index] = -1;
	npc.m_flNextIdleSound = GetGameTime(npc.index) + GetRandomFloat(4.0, 10.0);
	MechanistRobot_SetMoving(npc.index, true);
	return npc.index;
}

int MechanistRobotBase_CountOwned(int client)
{
	if (!IsValidClient(client))
		return MECHANIST_ROBOT_LIMIT;

	int userid = GetClientUserId(client);
	int count;

	for (int entity = MaxClients + 1; entity < MAXENTITIES; entity++)
	{
		if (IsValidEntity(entity) && g_MechanistRobotOwner[entity] == userid && IsEntityAlive(entity))
			count++;
	}

	return count;
}

void MechanistRobotBase_Think(int entity)
{
	CClotBody npc = view_as<CClotBody>(entity);
	float gameTime = GetGameTime(entity);

	int owner = GetClientOfUserId(g_MechanistRobotOwner[entity]);
	float remaining = Mechanist_AcceleratedThinkingRemaining(owner);

	if (remaining > 0.0)
	{
		if (!HasSpecificBuff(entity, "Accelerated Thinking"))
		{
			ApplyStatusEffect(0, entity, "Accelerated Thinking", remaining);

			char debuffs[64], buffs[64];
			StatusEffects_HudHurt(entity, entity, debuffs, buffs, sizeof(debuffs), 0);
		}
	}
	else
	{
		RemoveSpecificBuff(entity, "Accelerated Thinking");
	}

	if (g_MechanistLoopType[entity] && g_MechanistLoopUntil[entity] <= gameTime)
		MechanistRobot_StopLoop(entity);

	if (npc.m_flNextDelayTime > gameTime)
		return;

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if (g_MechanistRobotNextThink[entity] > gameTime)
		return;

	g_MechanistRobotNextThink[entity] = gameTime + 0.1;
	MechanistRobot_PlayIdleVoice(entity);

	if (npc.m_flNextThinkTime > gameTime)
		return;

	npc.m_flNextThinkTime = gameTime + 0.1;

	if (MechanistRobot_DodgeIon(entity))
		return;

	if (g_MechanistRobotKind[entity] == MechanistRobot_Medic && MechanistRobot_MedicDefend(entity, owner))
		return;

	int order = MechanistOrder_Aggressive;
	float anchor[3];
	float selfPos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", selfPos);

	if (IsValidClient(owner))
	{
		MechanistRobotBase_EnsureOrderOwner(owner);
		order = g_MechanistRobotHasOrder[entity] ? g_MechanistRobotOrder[entity] : g_MechanistOrder[owner];

		if (order == MechanistOrder_Defend)
		{
			if (!IsPlayerAlive(owner))
			{
				npc.m_iTarget = 0;
				MechanistRobot_SetMoving(entity, false);
				return;
			}

			GetEntPropVector(owner, Prop_Data, "m_vecAbsOrigin", anchor);
		}
		else if (order == MechanistOrder_Hold)
		{
			if (g_MechanistRobotHasOrder[entity])
				anchor = g_MechanistRobotHoldPosition[entity];
			else
				anchor = g_MechanistHoldPosition[owner];
		}
	}

	int kind = g_MechanistRobotKind[entity];

	if (order != MechanistOrder_Aggressive)
	{
		float returnDistance = order == MechanistOrder_Hold ? 96.0 : 650.0;

		if (GetVectorDistance(selfPos, anchor, true) > returnDistance * returnDistance)
		{
			npc.m_iTarget = 0;
			npc.SetGoalVector(anchor);
			MechanistRobot_SetMoving(entity, true);
			return;
		}
	}

	if (kind == MechanistRobot_Medic)
	{
		npc.m_iTarget = 0;
		MechanistRobotBase_MedicThink(entity, owner, order, anchor);
		return;
	}

	if (order == MechanistOrder_Aggressive)
	{
		if (npc.m_iTarget <= 0 || !IsValidEnemy(entity, npc.m_iTarget))
		{
			npc.m_iTarget = GetClosestTarget(entity);
		}
	}
	else
	{
		float range = g_MechanistRobotRange[kind];

		if (npc.m_iTarget > 0 && IsValidEnemy(entity, npc.m_iTarget))
		{
			float enemyPos[3];
			GetEntPropVector(npc.m_iTarget, Prop_Data, "m_vecAbsOrigin", enemyPos);

			if (GetVectorDistance(selfPos, enemyPos, true) > range * range || !Can_I_See_Enemy_Only(entity, npc.m_iTarget))
			{
				npc.m_iTarget = 0;
			}
		}
		else
		{
			npc.m_iTarget = 0;
		}

		if (npc.m_iTarget <= 0)
		{
			npc.m_iTarget = GetClosestTarget(entity, false, range, false, false, -1, selfPos, true, range, false, true);
		}

		if (!IsValidEnemy(entity, npc.m_iTarget) && order == MechanistOrder_Defend)
		{
			npc.m_iTarget = GetClosestTarget(entity, false, 500.0, false, false, -1, anchor, false, 500.0, false, true);
		}
	}

	if (!IsValidEnemy(entity, npc.m_iTarget))
	{
		npc.m_iTarget = 0;

		if (order == MechanistOrder_Defend && GetVectorDistance(selfPos, anchor, true) > 180.0 * 180.0)
		{
			npc.SetGoalVector(anchor);
			MechanistRobot_SetMoving(entity, true);
		}
		else
		{
			MechanistRobot_SetMoving(entity, false);
		}

		return;
	}

	float targetPos[3], center[3];
	WorldSpaceCenter(npc.m_iTarget, targetPos);
	WorldSpaceCenter(entity, center);

	float distance = GetVectorDistance(targetPos, center, true);
	float range = g_MechanistRobotRange[kind];

	if (distance > range * range)
	{
		if (order == MechanistOrder_Hold)
		{
			MechanistRobot_SetMoving(entity, false);
		}
		else
		{
			npc.SetGoalEntity(npc.m_iTarget);
			MechanistRobot_SetMoving(entity, true);
		}

		return;
	}

	if (!Can_I_See_Enemy_Only(entity, npc.m_iTarget))
	{
		if (g_MechanistLoopType[entity] == 2)
			MechanistRobot_StopLoop(entity);

		if (order == MechanistOrder_Hold)
		{
			MechanistRobot_SetMoving(entity, false);
		}
		else
		{
			npc.SetGoalEntity(npc.m_iTarget);
			MechanistRobot_SetMoving(entity, true);
		}

		return;
	}

	MechanistRobot_SetMoving(entity, false);
	npc.FaceTowards(targetPos, 10000.0);
	
	//Facy tracer.
	if (kind == MechanistRobot_Sniper)
		MechanistRobot_DrawSniperLaser(entity, npc.m_iTarget);

	if (g_MechanistRobotNextAttack[entity] > gameTime)
		return;

	g_MechanistRobotNextAttack[entity] = gameTime + g_MechanistRobotAttackDelay[kind];

	float multiplier = Mechanist_GetRobotDamageMultiplier(g_MechanistRobotTier[entity]);

	float damage = g_MechanistRobotDamage[kind] * multiplier;

	MechanistRobot_AttackEffects(entity, kind);

	if (kind == MechanistRobot_Soldier)
	{
		npc.FireRocket(targetPos, damage, 1100.0, _, _, _, _, IsValidClient(owner) ? owner : INVALID_ENT_REFERENCE);
	}
	else if (kind == MechanistRobot_Pyro)
	{
		MechanistRobot_FireFlame(entity, owner, targetPos, damage);
	}
	else
	{
		int damageType = kind == MechanistRobot_Scout ? DMG_CLUB : DMG_BULLET;
		SDKHooks_TakeDamage(npc.m_iTarget, entity, IsValidClient(owner) ? owner : entity, damage, damageType);
	}
}

//We need to have the Medic bot be a little smarter otherwise he will get diddled.
static void MechanistRobotBase_MedicThink(int entity, int owner, int order, const float anchor[3])
{
	CClotBody npc = view_as<CClotBody>(entity);

	if (!IsValidClient(owner))
	{
		MechanistRobot_SetMoving(entity, false);
		return;
	}

	if (MechanistRobot_MedicRevive(entity, order, anchor))
		return;

	float selfPos[3];
	WorldSpaceCenter(entity, selfPos);

	int target = -1;
	float lowestFraction = 2.0;
	bool bestCanHealNow = false;

	for (int other = 1; other < MAXENTITIES; other++)
	{
		if (other == entity)
			continue;

		if (other <= MaxClients)
		{
			if (!IsValidClient(other) || !IsPlayerAlive(other) || dieingstate[other] > 0 || GetTeam(other) != GetTeam(entity))
				continue;
		}
		else if (!MechanistRobotBase_IsOwnedRobot(owner, other))
		{
			continue;
		}

		int health = GetEntProp(other, Prop_Data, "m_iHealth");
		int maxHealth = ReturnEntityMaxHealth(other);

		if (maxHealth <= 0 || health >= maxHealth)
			continue;

		float targetPos[3];
		WorldSpaceCenter(other, targetPos);

		bool canHealNow = GetVectorDistance(selfPos, targetPos, true) <= 450.0 * 450.0 && Can_I_See_Enemy_Only(entity, other);

		if (order == MechanistOrder_Defend)
		{
			float targetOrigin[3];
			GetEntPropVector(other, Prop_Data, "m_vecAbsOrigin", targetOrigin);

			if (GetVectorDistance(targetOrigin, anchor, true) > 500.0 * 500.0)
				continue;
		}
		else if (order == MechanistOrder_Hold && !canHealNow)
		{
			continue;
		}

		float fraction = float(health) / float(maxHealth);

		if (target == -1 || (canHealNow && !bestCanHealNow) || (canHealNow == bestCanHealNow && fraction < lowestFraction))
		{
			lowestFraction = fraction;
			bestCanHealNow = canHealNow;
			target = other;
		}
	}

	if (target == -1)
	{
		if (g_MechanistLoopType[entity] == 3)
			MechanistRobot_StopLoop(entity);

		if (order != MechanistOrder_Hold && IsPlayerAlive(owner))
		{
			float ownerPos[3];
			GetEntPropVector(owner, Prop_Data, "m_vecAbsOrigin", ownerPos);

			float origin[3];
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);

			if (GetVectorDistance(origin, ownerPos, true) > 180.0 * 180.0)
			{
				npc.SetGoalEntity(owner);
				MechanistRobot_SetMoving(entity, true);
				return;
			}
		}

		MechanistRobot_SetMoving(entity, false);
		return;
	}

	float targetPos[3];
	WorldSpaceCenter(target, targetPos);

	if (GetVectorDistance(selfPos, targetPos, true) > 450.0 * 450.0 || !Can_I_See_Enemy_Only(entity, target))
	{
		if (g_MechanistLoopType[entity] == 3)
			MechanistRobot_StopLoop(entity);

		if (order != MechanistOrder_Hold)
		{
			npc.SetGoalEntity(target);
			MechanistRobot_SetMoving(entity, true);
		}
		else
		{
			MechanistRobot_SetMoving(entity, false);
		}

		return;
	}

	MechanistRobot_SetMoving(entity, false);
	npc.FaceTowards(targetPos, 2000.0);
	MechanistRobot_PlayLoop(entity, 3);
	MechanistRobot_DrawHealBeam(entity, target);

	float gameTime = GetGameTime(entity);

	if (g_MechanistRobotNextAttack[entity] <= gameTime)
	{
		g_MechanistRobotNextAttack[entity] = gameTime + 1.0;
		npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY", false);
		int upgradesAfterMedic = g_MechanistRobotTier[entity] - 5;
		
		if (upgradesAfterMedic < 0)
			upgradesAfterMedic = 0;
		
		float healing = 150.0 + (50.0 * float(upgradesAfterMedic));
		HealEntityGlobal(entity, target, healing, 1.0, 0.0);
	}
}

static void MechanistRobot_DrawHealBeam(int entity, int target)
{
	float gameTime = GetGameTime(entity);

	if (g_MechanistNextHealBeam[entity] > gameTime)
		return;

	g_MechanistNextHealBeam[entity] = gameTime + 0.2;

	float start[3], end[3];
	WorldSpaceCenter(entity, start);
	WorldSpaceCenter(target, end);

	int color[4] = {100, 255, 150, 255};

	TE_SetupBeamPoints(start, end, g_MechanistHealBeamModel, 0, 0, 0, 0.25, 3.0, 3.0, 0, 1.0, color, 0);
	TE_SendToAll();
}

//Let him defend himself if enemies attack him.
public Action MechanistRobot_MedicOnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if (damage > 0.0 && attacker > 0 && IsValidEntity(attacker) && IsValidEnemy(victim, attacker))
	{
		g_MechanistMedicAttacker[victim] = EntIndexToEntRef(attacker);
		g_MechanistMedicThreatUntil[victim] = GetGameTime() + 3.0;
	}

	return Plugin_Continue;
}

static void MechanistRobot_MedicSetSaw(int entity, bool useSaw)
{
	if (g_MechanistMedicUsingSaw[entity] == useSaw)
		return;

	CClotBody npc = view_as<CClotBody>(entity);
	g_MechanistMedicUsingSaw[entity] = useSaw;

	if (IsValidEntity(npc.m_iWearable1))
	{
		if (useSaw)
			SetEntityModel(npc.m_iWearable1, MECHANIST_MEDIC_UBERSAW);
		else
			SetEntityModel(npc.m_iWearable1, g_MechanistWeaponModels[MechanistRobot_Medic]);
	}

	g_MechanistMoveState[entity] = -1;
}

static bool MechanistRobot_MedicDefend(int entity, int owner)
{
	float selfPos[3];
	WorldSpaceCenter(entity, selfPos);

	int attacker = EntRefToEntIndex(g_MechanistMedicAttacker[entity]);
	bool validAttacker = false;

	if (g_MechanistMedicThreatUntil[entity] > GetGameTime() && attacker > 0 && IsValidEntity(attacker) && IsValidEnemy(entity, attacker))
	{
		float attackerPos[3];
		WorldSpaceCenter(attacker, attackerPos);

		validAttacker = GetVectorDistance(selfPos, attackerPos, true) <= 120.0 * 120.0 && Can_I_See_Enemy_Only(entity, attacker);
	}

	if (!validAttacker)
	{
		float origin[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);

		attacker = GetClosestTarget(
			entity, false, 120.0, false, false, -1,
			origin, true, 120.0, false, true
		);

		if (attacker <= 0 || !IsValidEnemy(entity, attacker))
		{
			MechanistRobot_MedicSetSaw(entity, false);
			return false;
		}

		float attackerPos[3];
		WorldSpaceCenter(attacker, attackerPos);

		if (GetVectorDistance(selfPos, attackerPos, true) > 120.0 * 120.0 || !Can_I_See_Enemy_Only(entity, attacker))
		{
			MechanistRobot_MedicSetSaw(entity, false);
			return false;
		}
	}

	CClotBody npc = view_as<CClotBody>(entity);
	MechanistRobot_MedicSetSaw(entity, true);

	if (g_MechanistLoopType[entity] == 3)
		MechanistRobot_StopLoop(entity);

	MechanistRobot_SetMoving(entity, false);

	float enemyPos[3];
	WorldSpaceCenter(attacker, enemyPos);
	npc.FaceTowards(enemyPos, 10000.0);

	float now = GetGameTime();

	if (g_MechanistMedicNextMelee[entity] > now)
		return true;

	g_MechanistMedicNextMelee[entity] = now + 0.8;

	float multiplier = Mechanist_GetRobotDamageMultiplier(g_MechanistRobotTier[entity]);

	if (IsValidClient(owner))
		multiplier = Mechanist_GetDamageMultiplier(owner);

	npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
	EmitSoundToAll("weapons/ubersaw_hit1.wav", entity, SNDCHAN_WEAPON);
	SDKHooks_TakeDamage(attacker, entity, IsValidClient(owner) ? owner : entity, 50.0 * multiplier, DMG_CLUB);

	//Give him (more than) a lil bit of knockback
	if (IsValidEntity(attacker) && IsEntityAlive(attacker))
		Custom_Knockback(entity, attacker, 800.0, true);

	return true;
}

//Let him revive players! He's a medic bot for a reason!
static bool MechanistRobot_MedicRevive(int entity, int order, const float anchor[3])
{
	CClotBody npc = view_as<CClotBody>(entity);
	float selfPos[3];
	WorldSpaceCenter(entity, selfPos);

	int target = 0;
	float closest = 0.0;

	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsValidClient(client) || !IsPlayerAlive(client) || GetTeam(client) != GetTeam(entity))
			continue;

		if (dieingstate[client] <= 0 || TeutonType[client] != TEUTON_NONE || b_LeftForDead[client])
			continue;

		float targetPos[3];
		WorldSpaceCenter(client, targetPos);

		if (order == MechanistOrder_Defend)
		{
			float origin[3];
			GetEntPropVector(client, Prop_Data, "m_vecAbsOrigin", origin);

			if (GetVectorDistance(origin, anchor, true) > 250.0 * 250.0)
				continue;
		}

		float distance = GetVectorDistance(selfPos, targetPos, true);

		if (order == MechanistOrder_Hold && (distance > 70.0 * 70.0 || !Can_I_See_Enemy_Only(entity, client)))
			continue;

		if (!target || distance < closest)
		{
			target = client;
			closest = distance;
		}
	}

	if (!target)
		return false;

	float targetPos[3];
	WorldSpaceCenter(target, targetPos);

	if (closest > 70.0 * 70.0 || !Can_I_See_Enemy_Only(entity, target))
	{
		if (g_MechanistLoopType[entity] == 3)
			MechanistRobot_StopLoop(entity);

		npc.SetGoalEntity(target);
		MechanistRobot_SetMoving(entity, true);
		return true;
	}

	MechanistRobot_SetMoving(entity, false);
	npc.FaceTowards(targetPos, 2000.0);
	MechanistRobot_PlayLoop(entity, 3);
	MechanistRobot_DrawHealBeam(entity, target);

	ReviveClientFromOrToEntity(target, entity);
	return true;
}

//Fancy tracer.
static void MechanistRobot_DrawSniperLaser(int entity, int target)
{
	float now = GetGameTime();

	if (g_MechanistNextSniperBeam[entity] > now)
		return;

	CClotBody npc = view_as<CClotBody>(entity);
	int rifle = npc.m_iWearable1;

	if (rifle <= MaxClients || !IsValidEntity(rifle))
		return;

	float start[3], angles[3], end[3];

	if (!view_as<CClotBody>(rifle).GetAttachment("muzzle", start, angles))
		return;

	g_MechanistNextSniperBeam[entity] = now + 0.1;
	WorldSpaceCenter(target, end);

	int color[4] = {255, 25, 25, 200};
	TE_SetupBeamPoints(start, end, g_MechanistHealBeamModel, 0, 0, 0, 0.15, 0.8, 0.8, 0, 0.0, color, 0);
	TE_SendToAll();
}

//Update in live time if the client is enhancing.
void MechanistRobotBase_UpdateOwnedTier(int client, int tier)
{
	if (!IsValidClient(client))
		return;

	for (int entity = MaxClients + 1; entity < MAXENTITIES; entity++)
	{
		if (!MechanistRobotBase_IsOwnedRobot(client, entity))
			continue;

		int oldTier = g_MechanistRobotTier[entity];

		if (oldTier == tier)
			continue;

		int oldMax = ReturnEntityMaxHealth(entity);
		int oldHealth = GetEntProp(entity, Prop_Data, "m_iHealth");

		if (oldMax <= 0 || oldHealth <= 0)
			continue;

		float oldMultiplier = 1.0 + 0.5 * float(oldTier);
		float newMultiplier = 1.0 + 0.5 * float(tier);

		int newMax = RoundToNearest(float(oldMax) * newMultiplier / oldMultiplier);

		if (newMax < 1)
			newMax = 1;

		int newHealth = RoundToNearest(float(oldHealth) * float(newMax) / float(oldMax));

		if (newHealth < 1)
			newHealth = 1;

		SetEntProp(entity, Prop_Data, "m_iMaxHealth", newMax);
		SetEntProp(entity, Prop_Data, "m_iHealth", newHealth);
		g_MechanistRobotTier[entity] = tier;
	}
}

int MechanistRobotBase_GetOwnerClient(int entity)
{
	if (entity <= MaxClients || entity >= MAXENTITIES || !IsValidEntity(entity))
		return 0;

	return GetClientOfUserId(g_MechanistRobotOwner[entity]);
}

//Clear on death.
void MechanistRobotBase_Death(int entity)
{
	int kind = g_MechanistRobotKind[entity];
	MechanistRobot_StopLoop(entity);

	if (kind >= 0 && kind < MechanistRobot_Count)
	{
		EmitSoundToAll(g_MechanistDeathSounds[kind], entity, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}

	CClotBody npc = view_as<CClotBody>(entity);

	if (IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	g_MechanistRobotOwner[entity] = 0;
	g_MechanistRobotTier[entity] = 0;
	g_MechanistRobotKind[entity] = 0;
	g_MechanistRobotNextAttack[entity] = 0.0;
	g_MechanistRobotNextThink[entity] = 0.0;
	g_MechanistRobotHasOrder[entity] = false;
}