#pragma semicolon 1
#pragma newdecls required

#define CASTBAR_FRAME_MATERIAL	"zombie_riot/castbar/castbar_frame.vmt"
#define CASTBAR_FILL_MATERIAL	"zombie_riot/castbar/castbar_fill.vmt"
#define CASTBAR_FILL_STEPS	100
#define CASTBAR_FILL_HEIGHT	12.5
#define CASTBAR_SPRITE_HEIGHT	24.0
#define CASTBAR_NAME_GAP	3.0
#define CASTBAR_LANES	4
#define CASTBAR_POOL	128
#define CASTBAR_LANE_GAP	48.0
#define CASTBAR_TEXT_SIZE	21
#define CASTBAR_TICK	0.1
#define CASTBAR_FLASH	0.8
#define CASTBAR_BUFF	"Ability Cast"
#define CASTBAR_NEAR	192.0
#define CASTBAR_NEAR_KEEP	224.0
#define CASTBAR_CLEAR	48.0
#define CASTBAR_LIFT_PASSES	8
#define CASTBAR_SMALL_SCALE	0.5

#define CASTBAR_TIMED	0
#define CASTBAR_MANUAL	1
#define CASTBAR_INTERRUPTIBLE	2

#define CASTBAR_NONE	-1
#define CASTBAR_RUNNING	0
#define CASTBAR_INTERRUPTED	1
#define CASTBAR_EXPIRED	2

static int i_CastBarOwner[CASTBAR_POOL] = {INVALID_ENT_REFERENCE, ...};
static int i_CastBarLane[CASTBAR_POOL];
static int i_CastBarText[CASTBAR_POOL] = {INVALID_ENT_REFERENCE, ...};
static int i_CastBarSprite[CASTBAR_POOL] = {INVALID_ENT_REFERENCE, ...};
static int i_CastBarFillSprite[CASTBAR_POOL] = {INVALID_ENT_REFERENCE, ...};
static int i_CastBarStep[CASTBAR_POOL];
static int i_CastBarKind[CASTBAR_POOL];
static float f_CastBarStart[CASTBAR_POOL];
static float f_CastBarEnd[CASTBAR_POOL];
static float f_CastBarFrac[CASTBAR_POOL];
static float f_CastBarBase[CASTBAR_POOL];
static float f_CastBarHeight[CASTBAR_POOL];
static int i_CastBarColor[CASTBAR_POOL][4];
static char c_CastBarName[CASTBAR_POOL][64];
static int i_CastBarBreak[CASTBAR_POOL];
static int i_CastBarHealth[CASTBAR_POOL];
static bool b_CastBarBroken[CASTBAR_POOL];
static float f_CastBarNextBuff[CASTBAR_POOL];
static Handle h_CastBarTimer;
static bool b_CastBarNoSprite;
static bool b_CastBarOnName[CASTBAR_POOL];
static float f_CastBarLift[CASTBAR_POOL];
static bool b_CastBarHide[CASTBAR_POOL][MAXPLAYERS + 1];
static bool b_CastBarHooked[CASTBAR_POOL];
static bool b_CastBarPair[CASTBAR_POOL][CASTBAR_POOL];
static int i_CastBarSlotOf[MAXENTITIES];
static float f_CastBarHit[MAXENTITIES][MAXPLAYERS + 1];
static float f_CastBarScaleBig = 1.0;
static float f_CastBarScaleSmall = CASTBAR_SMALL_SCALE;
static bool b_CastBarSmall[CASTBAR_POOL];

static int CastBar_Find(int entity, int lane)
{
	if(entity <= 0 || entity >= MAXENTITIES || lane < 0 || lane >= CASTBAR_LANES || !IsValidEntity(entity))
		return -1;

	int ref = EntIndexToEntRef(entity);
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] == ref && i_CastBarLane[slot] == lane)
			return slot;
	}
	return -1;
}

static bool CastBar_Any(int ref)
{
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] == ref)
			return true;
	}
	return false;
}

static void CastBar_RemoveText(int slot)
{
	int text = EntRefToEntIndex(i_CastBarText[slot]);
	if(text > MaxClients && IsValidEntity(text))
		RemoveEntity(text);

	i_CastBarText[slot] = INVALID_ENT_REFERENCE;
}

static void CastBar_RemoveSprite(int slot)
{
	int sprite = EntRefToEntIndex(i_CastBarFillSprite[slot]);
	if(sprite > MaxClients && IsValidEntity(sprite))
		RemoveEntity(sprite);

	sprite = EntRefToEntIndex(i_CastBarSprite[slot]);
	if(sprite > MaxClients && IsValidEntity(sprite))
		RemoveEntity(sprite);

	i_CastBarFillSprite[slot] = INVALID_ENT_REFERENCE;
	i_CastBarSprite[slot] = INVALID_ENT_REFERENCE;
	b_CastBarOnName[slot] = false;
}

static void CastBar_Free(int slot)
{
	CastBar_RemoveSprite(slot);
	CastBar_RemoveText(slot);
	i_CastBarOwner[slot] = INVALID_ENT_REFERENCE;
}

static void CastBar_SpawnText(int slot, int entity)
{
	if(!c_CastBarName[slot][0])
		return;

	float off[3];
	off[2] = CastBar_Top(slot) + (CASTBAR_NAME_GAP * CastBar_Scale(slot));
	int text = SpawnFormattedWorldText(c_CastBarName[slot], off, RoundToNearest(float(CASTBAR_TEXT_SIZE) * CastBar_Scale(slot)), i_CastBarColor[slot], entity);
	if(IsValidEntity(text))
		i_CastBarText[slot] = EntIndexToEntRef(text);
	b_CastBarHooked[slot] = false;
}

static int CastBar_MakeSprite(int slot, int entity, const char[] material, float height)
{
	int sprite = CreateEntityByName("env_sprite");
	if(sprite == -1)
		return INVALID_ENT_REFERENCE;

	if(!HasEntProp(sprite, Prop_Send, "m_bWorldSpaceScale"))
	{
		b_CastBarNoSprite = true;
		RemoveEntity(sprite);
		LogError("[Cast bar] env_sprite has no m_bWorldSpaceScale: cast bars show their name only");
		return INVALID_ENT_REFERENCE;
	}

	DispatchKeyValue(sprite, "model", material);
	DispatchKeyValueFloat(sprite, "scale", height);
	DispatchKeyValue(sprite, "rendermode", "7");
	DispatchKeyValue(sprite, "rendercolor", "255 255 255");
	DispatchKeyValue(sprite, "renderamt", "255");
	DispatchSpawn(sprite);
	ActivateEntity(sprite);
	SetEntProp(sprite, Prop_Send, "m_bWorldSpaceScale", 1);
	AcceptEntityInput(sprite, "ShowSprite");
	SetParent(b_CastBarOnName[slot] ? EntRefToEntIndex(i_CastBarText[slot]) : entity, sprite);

	float off[3];
	off[2] = CastBar_SpriteZ(slot);
	SDKCall_SetLocalOrigin(sprite, off);
	return EntIndexToEntRef(sprite);
}

static void CastBar_SpawnSprite(int slot, int entity)
{
	CastBar_RemoveSprite(slot);
	if(b_CastBarNoSprite)
		return;

	int text = EntRefToEntIndex(i_CastBarText[slot]);
	b_CastBarOnName[slot] = (text > MaxClients && IsValidEntity(text));
	i_CastBarSprite[slot] = CastBar_MakeSprite(slot, entity, CASTBAR_FRAME_MATERIAL, CastBar_Scaled(slot, CASTBAR_SPRITE_HEIGHT));
	if(i_CastBarSprite[slot] == INVALID_ENT_REFERENCE)
		return;

	i_CastBarFillSprite[slot] = CastBar_MakeSprite(slot, entity, CASTBAR_FILL_MATERIAL, CastBar_Scaled(slot, CASTBAR_FILL_HEIGHT));
	i_CastBarStep[slot] = 0;
	b_CastBarHooked[slot] = false;
}

static bool CastBar_HasSprites(int slot)
{
	int sprite = EntRefToEntIndex(i_CastBarSprite[slot]);
	if(sprite <= MaxClients || !IsValidEntity(sprite))
		return false;

	sprite = EntRefToEntIndex(i_CastBarFillSprite[slot]);
	return (sprite > MaxClients && IsValidEntity(sprite));
}

static float CastBar_SpriteZ(int slot)
{
	if(b_CastBarOnName[slot])
		return -((CASTBAR_NAME_GAP + (CASTBAR_SPRITE_HEIGHT * 0.5)) * CastBar_Scale(slot));

	return CastBar_Top(slot) - (CASTBAR_SPRITE_HEIGHT * 0.5 * CastBar_Scale(slot));
}

static void CastBar_Place(int slot)
{
	float off[3];
	int part = EntRefToEntIndex(i_CastBarText[slot]);
	if(part > MaxClients && IsValidEntity(part))
	{
		off[2] = CastBar_Top(slot) + (CASTBAR_NAME_GAP * CastBar_Scale(slot));
		SDKCall_SetLocalOrigin(part, off);
	}

	part = EntRefToEntIndex(i_CastBarSprite[slot]);
	if(part > MaxClients && IsValidEntity(part))
	{
		off[2] = CastBar_SpriteZ(slot);
		SDKCall_SetLocalOrigin(part, off);
	}

	part = EntRefToEntIndex(i_CastBarFillSprite[slot]);
	if(part > MaxClients && IsValidEntity(part))
	{
		off[2] = CastBar_SpriteZ(slot);
		SDKCall_SetLocalOrigin(part, off);
	}
}

static void CastBar_Layout(int ref)
{
	int below;
	for(int lane; lane < CASTBAR_LANES; lane++)
	{
		for(int slot; slot < CASTBAR_POOL; slot++)
		{
			if(i_CastBarOwner[slot] != ref || i_CastBarLane[slot] != lane)
				continue;

			float height = f_CastBarBase[slot] + (CASTBAR_LANE_GAP * CastBar_Scale(slot) * float(below));
			below++;
			if(height != f_CastBarHeight[slot])
			{
				f_CastBarHeight[slot] = height;
				CastBar_Place(slot);
			}
			break;
		}
	}
}

static float CastBar_Fill(int slot, float now)
{
	if(i_CastBarKind[slot] == CASTBAR_MANUAL)
		return f_CastBarFrac[slot];

	float span = f_CastBarEnd[slot] - f_CastBarStart[slot];
	if(span <= 0.0)
		return 1.0;

	float frac = (now - f_CastBarStart[slot]) / span;
	if(frac < 0.0)
		frac = 0.0;
	else if(frac > 1.0)
		frac = 1.0;

	return frac;
}

static void CastBar_Draw(int slot, float now)
{
	int sprite = EntRefToEntIndex(i_CastBarSprite[slot]);
	if(sprite <= MaxClients || !IsValidEntity(sprite))
		sprite = -1;

	int fillSprite = EntRefToEntIndex(i_CastBarFillSprite[slot]);
	if(fillSprite <= MaxClients || !IsValidEntity(fillSprite))
		fillSprite = -1;

	if(fillSprite != -1)
	{
		int step = RoundToFloor(CastBar_Fill(slot, now) * float(CASTBAR_FILL_STEPS));
		if(step != i_CastBarStep[slot])
		{
			SetEntPropFloat(fillSprite, Prop_Send, "m_flFrame", float(step) + 0.25);
			i_CastBarStep[slot] = step;
		}
	}

	if(i_CastBarKind[slot] != CASTBAR_INTERRUPTIBLE)
		return;

	int green = 40 + RoundToNearest(110.0 * (0.5 + (0.5 * Sine(now * 6.2831853 / CASTBAR_FLASH))));
	if(sprite != -1)
		SetEntityRenderColor(sprite, 255, green, 40, 255);

	if(fillSprite != -1)
		SetEntityRenderColor(fillSprite, 255, green, 40, 255);

	int text = EntRefToEntIndex(i_CastBarText[slot]);
	if(text > MaxClients && IsValidEntity(text))
	{
		char colour[32];
		FormatEx(colour, sizeof(colour), " 255 %d 40 255 ", green);
		DispatchKeyValue(text, "color", colour);
	}
}

static void CastBar_Watch(int slot, int entity)
{
	if(b_CastBarBroken[slot] || i_CastBarBreak[slot] < 1 || GetGameTime() >= f_CastBarEnd[slot])
		return;

	if(i_CastBarHealth[slot] - GetEntProp(entity, Prop_Data, "m_iHealth") >= i_CastBarBreak[slot])
		b_CastBarBroken[slot] = true;
}

static int CastBar_Begin(int entity, const char[] name, float zOffset, const int color[4], int lane, int kind)
{
	if(entity <= 0 || entity >= MAXENTITIES || lane < 0 || lane >= CASTBAR_LANES || !IsValidEntity(entity))
		return -1;

	int slot = CastBar_Find(entity, lane);
	if(slot != -1)
	{
		CastBar_RemoveSprite(slot);
		CastBar_RemoveText(slot);
	}
	else
	{
		for(int i; i < CASTBAR_POOL; i++)
		{
			if(i_CastBarOwner[i] == INVALID_ENT_REFERENCE)
			{
				slot = i;
				break;
			}
		}
		if(slot == -1)
			return -1;
	}

	int ref = EntIndexToEntRef(entity);
	i_CastBarOwner[slot] = ref;
	i_CastBarLane[slot] = lane;
	i_CastBarKind[slot] = kind;
	f_CastBarStart[slot] = GetGameTime();
	f_CastBarEnd[slot] = f_CastBarStart[slot];
	f_CastBarFrac[slot] = 0.0;
	f_CastBarBase[slot] = zOffset;
	f_CastBarHeight[slot] = zOffset;
	for(int i; i < 4; i++)
		i_CastBarColor[slot][i] = color[i];

	strcopy(c_CastBarName[slot], sizeof(c_CastBarName[]), name);
	i_CastBarBreak[slot] = 0;
	i_CastBarHealth[slot] = 0;
	b_CastBarBroken[slot] = false;
	f_CastBarNextBuff[slot] = 0.0;
	CastBar_ResetShow(slot);
	b_CastBarSmall[slot] = !CastBar_IsBig(entity);

	CastBar_Layout(ref);
	CastBar_SpawnText(slot, entity);
	CastBar_SpawnSprite(slot, entity);
	if(i_CastBarText[slot] == INVALID_ENT_REFERENCE && i_CastBarSprite[slot] == INVALID_ENT_REFERENCE)
	{
		i_CastBarOwner[slot] = INVALID_ENT_REFERENCE;
		CastBar_Layout(ref);
		return -1;
	}
	CastBar_Arrange();
	return slot;
}

stock void CastBar_Start(int entity, const char[] name, float duration, float zOffset = 110.0, const int color[4] = {255, 220, 40, 255}, int lane = 0)
{
	int slot = CastBar_Begin(entity, name, zOffset, color, lane, CASTBAR_TIMED);
	if(slot == -1)
		return;

	f_CastBarEnd[slot] = f_CastBarStart[slot] + duration;
	CastBar_Draw(slot, f_CastBarStart[slot]);
}

stock void CastBar_StartManual(int entity, const char[] name, float zOffset = 110.0, int lane = 0, const int color[4] = {255, 220, 40, 255})
{
	int slot = CastBar_Begin(entity, name, zOffset, color, lane, CASTBAR_MANUAL);
	if(slot == -1)
		return;

	CastBar_Draw(slot, f_CastBarStart[slot]);
}

stock void CastBar_StartInterruptible(int entity, const char[] name, float duration, int breakHealth = 0, float zOffset = 110.0, int lane = 0)
{
	static const int red[4] = {255, 40, 40, 255};
	int slot = CastBar_Begin(entity, name, zOffset, red, lane, CASTBAR_INTERRUPTIBLE);
	if(slot == -1)
		return;

	f_CastBarEnd[slot] = f_CastBarStart[slot] + duration;
	i_CastBarBreak[slot] = breakHealth;
	i_CastBarHealth[slot] = GetEntProp(entity, Prop_Data, "m_iHealth");
	CastBar_Draw(slot, f_CastBarStart[slot]);
}

stock int CastBar_InterruptState(int entity, int lane = 0)
{
	int slot = CastBar_Find(entity, lane);
	if(slot == -1 || i_CastBarKind[slot] != CASTBAR_INTERRUPTIBLE)
		return CASTBAR_NONE;

	CastBar_Watch(slot, entity);
	if(b_CastBarBroken[slot])
		return CASTBAR_INTERRUPTED;

	if(GetGameTime() >= f_CastBarEnd[slot])
		return CASTBAR_EXPIRED;

	return CASTBAR_RUNNING;
}

stock void CastBar_Interrupt(int entity, int lane = 0)
{
	int slot = CastBar_Find(entity, lane);
	if(slot != -1 && i_CastBarKind[slot] == CASTBAR_INTERRUPTIBLE && GetGameTime() < f_CastBarEnd[slot])
		b_CastBarBroken[slot] = true;
}

stock void CastBar_SetProgress(int entity, float frac, int lane = 0)
{
	int slot = CastBar_Find(entity, lane);
	if(slot == -1 || i_CastBarKind[slot] != CASTBAR_MANUAL)
		return;

	if(frac < 0.0)
		frac = 0.0;
	else if(frac > 1.0)
		frac = 1.0;

	f_CastBarFrac[slot] = frac;
}

stock float CastBar_GetProgress(int entity, int lane = 0)
{
	int slot = CastBar_Find(entity, lane);
	if(slot == -1 || i_CastBarKind[slot] != CASTBAR_MANUAL)
		return -1.0;

	return f_CastBarFrac[slot];
}

stock bool CastBar_IsActive(int entity, int lane = 0)
{
	return CastBar_Find(entity, lane) != -1;
}

stock void CastBar_Update(int entity)
{
	#pragma unused entity
}

stock void CastBar_Stop(int entity, int lane = 0)
{
	int slot = CastBar_Find(entity, lane);
	if(slot == -1)
		return;

	int ref = i_CastBarOwner[slot];
	CastBar_Free(slot);
	CastBar_Layout(ref);
	if(!CastBar_Any(ref))
		RemoveSpecificBuff(entity, CASTBAR_BUFF);
}

stock void CastBar_StopAll(int entity)
{
	if(entity <= 0 || entity >= MAXENTITIES || !IsValidEntity(entity))
		return;

	int ref = EntIndexToEntRef(entity);
	bool found;
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] != ref)
			continue;

		CastBar_Free(slot);
		found = true;
	}

	if(found)
		RemoveSpecificBuff(entity, CASTBAR_BUFF);
}

stock float CastBar_HudRead(int entity, char[] name, int maxlen)
{
	if(entity <= 0 || entity >= MAXENTITIES || !IsValidEntity(entity))
		return -1.0;

	int ref = EntIndexToEntRef(entity);
	float now = GetGameTime();
	float best = -1.0;
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] != ref)
			continue;

		if(i_CastBarKind[slot] != CASTBAR_MANUAL && f_CastBarEnd[slot] <= f_CastBarStart[slot])
			continue;

		float frac = CastBar_Fill(slot, now);
		if(frac > best)
		{
			best = frac;
			strcopy(name, maxlen, c_CastBarName[slot]);
		}
	}

	if(best < 0.0)
		return -1.0;

	return best * 100.0;
}

static void CastBar_StatusHud(int attacker, int victim, StatusEffect Apply_MasterStatusEffect, E_StatusEffect Apply_StatusEffect, int SizeOfChar, char[] HudToDisplay)
{
	char name[64];
	float pct = CastBar_HudRead(victim, name, sizeof(name));
	if(pct < 0.0)
	{
		RemoveSpecificBuff(victim, CASTBAR_BUFF);
		return;
	}

	Format(HudToDisplay, SizeOfChar, "[۞ %.0f％] ", pct);
}

static Action CastBar_Tick(Handle timer)
{
	float now = GetGameTime();
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] == INVALID_ENT_REFERENCE)
			continue;

		int owner = EntRefToEntIndex(i_CastBarOwner[slot]);
		if(owner <= 0 || !IsValidEntity(owner))
		{
			CastBar_Free(slot);
			continue;
		}

		int part = EntRefToEntIndex(i_CastBarText[slot]);
		if(part <= MaxClients || !IsValidEntity(part))
			CastBar_SpawnText(slot, owner);

		if(!CastBar_HasSprites(slot))
			CastBar_SpawnSprite(slot, owner);

		if(i_CastBarKind[slot] == CASTBAR_INTERRUPTIBLE)
			CastBar_Watch(slot, owner);

		if(f_CastBarNextBuff[slot] <= now && (i_CastBarKind[slot] == CASTBAR_MANUAL || f_CastBarEnd[slot] > f_CastBarStart[slot]))
		{
			f_CastBarNextBuff[slot] = now + 2.0;
			ApplyStatusEffect(owner, owner, CASTBAR_BUFF, 5.0);
		}

		CastBar_Draw(slot, now);
	}
	CastBar_Arrange();
	return Plugin_Continue;
}

void CastBar_MapStart()
{
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] != INVALID_ENT_REFERENCE)
			CastBar_Free(slot);
	}

	b_CastBarNoSprite = false;
	for(int entity; entity < MAXENTITIES; entity++)
	{
		for(int client; client <= MAXPLAYERS; client++)
			f_CastBarHit[entity][client] = 0.0;
	}
	PrecacheModel(CASTBAR_FRAME_MATERIAL);
	PrecacheModel(CASTBAR_FILL_MATERIAL);

	StatusEffect data;
	data.Blank();
	strcopy(data.BuffName, sizeof(data.BuffName), CASTBAR_BUFF);
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "۞");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	strcopy(data.PrefixEnemyName, sizeof(data.PrefixEnemyName), "");
	data.Positive = true;
	data.ElementalLogic = true;
	data.ShouldScaleWithPlayerCount = false;
	data.HudDisplay_Func = CastBar_StatusHud;
	StatusEffect_AddGlobal(data);

	if(!h_CastBarTimer)
		h_CastBarTimer = CreateTimer(CASTBAR_TICK, CastBar_Tick, _, TIMER_REPEAT);
}

static float CastBar_Top(int slot)
{
	return f_CastBarHeight[slot] + f_CastBarLift[slot] + (CASTBAR_SPRITE_HEIGHT * (CastBar_Scale(slot) - 1.0));
}

static void CastBar_ResetShow(int slot)
{
	f_CastBarLift[slot] = 0.0;
	b_CastBarHooked[slot] = false;
	for(int client; client <= MAXPLAYERS; client++)
		b_CastBarHide[slot][client] = false;

	for(int other; other < CASTBAR_POOL; other++)
	{
		b_CastBarPair[slot][other] = false;
		b_CastBarPair[other][slot] = false;
	}
}

void CastBar_NoteHit(int client, int victim)
{
	if(client < 1 || client > MaxClients || victim <= MaxClients || victim >= MAXENTITIES)
		return;

	f_CastBarHit[victim][client] = GetGameTime();
}

static float CastBar_HitTime(int client, int entity)
{
	float time = f_CastBarHit[entity][client];
	if(time < flNpcCreationTime[entity])
		return 0.0;

	return time;
}

static bool CastBar_Better(float hitA, float distA, int slotA, float hitB, float distB, int slotB)
{
	if(hitA != hitB)
		return hitA > hitB;

	if(distA != distB)
		return distA < distB;

	return slotA < slotB;
}

public Action CastBar_Transmit(int entity, int client)
{
	if(client < 1 || client > MaxClients || entity < 0 || entity >= MAXENTITIES)
		return Plugin_Continue;

	int slot = i_CastBarSlotOf[entity] - 1;
	if(slot < 0 || slot >= CASTBAR_POOL || !b_CastBarHide[slot][client])
		return Plugin_Continue;

	return Plugin_Stop;
}

static void CastBar_HookPart(int slot, int ref, bool hook)
{
	int part = EntRefToEntIndex(ref);
	if(part <= MaxClients || part >= MAXENTITIES || !IsValidEntity(part))
		return;

	SDKUnhook(part, SDKHook_SetTransmit, CastBar_Transmit);
	if(hook)
	{
		i_CastBarSlotOf[part] = slot + 1;
		SDKHook(part, SDKHook_SetTransmit, CastBar_Transmit);
	}
}

static void CastBar_SetHook(int slot, bool hook)
{
	CastBar_HookPart(slot, i_CastBarText[slot], hook);
	CastBar_HookPart(slot, i_CastBarSprite[slot], hook);
	CastBar_HookPart(slot, i_CastBarFillSprite[slot], hook);
	b_CastBarHooked[slot] = hook;
}

static void CastBar_Arrange()
{
	static int list[CASTBAR_POOL];
	static int owner[CASTBAR_POOL];
	static int npcId[CASTBAR_POOL];
	static int lead[CASTBAR_POOL];
	static float pos[CASTBAR_POOL][3];
	static float low[CASTBAR_POOL];
	static float high[CASTBAR_POOL];
	static float hit[CASTBAR_POOL];
	static float dist[CASTBAR_POOL];
	static bool done[CASTBAR_POOL];
	int count;
	for(int slot; slot < CASTBAR_POOL; slot++)
	{
		if(i_CastBarOwner[slot] == INVALID_ENT_REFERENCE)
			continue;

		int entity = EntRefToEntIndex(i_CastBarOwner[slot]);
		if(entity <= 0 || entity >= MAXENTITIES || !IsValidEntity(entity))
			continue;

		owner[slot] = entity;
		npcId[slot] = i_NpcInternalId[entity];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos[slot]);
		lead[slot] = slot;
		low[slot] = pos[slot][2] + CastBar_Top(slot) - f_CastBarLift[slot];
		high[slot] = low[slot];
		for(int b; b < count; b++)
		{
			int first = list[b];
			if(owner[first] != entity)
				continue;

			lead[slot] = first;
			if(low[slot] < low[first])
				low[first] = low[slot];

			if(high[slot] > high[first])
				high[first] = high[slot];

			break;
		}
		list[count++] = slot;
	}
	if(!count)
		return;

	for(int a; a < count; a++)
	{
		int slot = list[a];
		if(lead[slot] != slot)
			continue;

		float lift;
		for(int b; b < a; b++)
		{
			int other = list[b];
			if(lead[other] != other)
				continue;

			float reach = (b_CastBarPair[slot][other] ? CASTBAR_NEAR_KEEP : CASTBAR_NEAR) * CastBar_PairScale(slot, other);
			float dx = pos[slot][0] - pos[other][0];
			float dy = pos[slot][1] - pos[other][1];
			bool inReach = ((dx * dx) + (dy * dy)) <= (reach * reach);
			b_CastBarPair[slot][other] = inReach;
			b_CastBarPair[other][slot] = inReach;
		}

		for(int pass; pass < CASTBAR_LIFT_PASSES; pass++)
		{
			bool clash;
			for(int b; b < a; b++)
			{
				int other = list[b];
				if(lead[other] != other || npcId[other] == npcId[slot] || !b_CastBarPair[slot][other])
					continue;

				float clearance = CASTBAR_CLEAR * CastBar_PairScale(slot, other);
				if((low[slot] + lift) - high[other] < clearance - 0.01 && low[other] - (high[slot] + lift) < clearance - 0.01)
				{
					lift = high[other] + clearance - low[slot];
					clash = true;
				}
			}
			if(!clash)
				break;
		}
		low[slot] += lift;
		high[slot] += lift;

		for(int c = a; c < count; c++)
		{
			int mine = list[c];
			if(lead[mine] != slot)
				continue;

			if((lift > 0.0) == (f_CastBarLift[mine] > 0.0) && FloatAbs(lift - f_CastBarLift[mine]) < 1.0)
				continue;

			f_CastBarLift[mine] = lift;
			CastBar_Place(mine);
		}
	}

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client))
		{
			for(int a; a < count; a++)
				b_CastBarHide[list[a]][client] = false;

			continue;
		}

		float me[3];
		GetClientAbsOrigin(client, me);
		for(int a; a < count; a++)
		{
			int slot = list[a];
			done[slot] = false;
			if(lead[slot] != slot)
				continue;

			hit[slot] = CastBar_HitTime(client, owner[slot]);
			dist[slot] = GetVectorDistance(me, pos[slot], true);
		}

		for(int n; n < count; n++)
		{
			int slot = -1;
			for(int a; a < count; a++)
			{
				int check = list[a];
				if(lead[check] != check || done[check])
					continue;

				if(slot == -1 || CastBar_Better(hit[check], dist[check], check, hit[slot], dist[slot], slot))
					slot = check;
			}
			if(slot == -1)
				break;

			done[slot] = true;
			bool hide;
			if(b_OnlyTargetCastBars[client])
			{
				hide = n != 0;
			}
			else if(!b_AlwaysShowCastBars[client])
			{
				for(int b; b < count; b++)
				{
					int other = list[b];
					if(other == slot || lead[other] != other || !done[other] || b_CastBarHide[other][client])
						continue;

					if(npcId[other] != npcId[slot] || !b_CastBarPair[slot][other])
						continue;

					float clearance = CASTBAR_CLEAR * CastBar_PairScale(slot, other);
					if(low[slot] - high[other] >= clearance || low[other] - high[slot] >= clearance)
						continue;

					hide = true;
					break;
				}
			}
			b_CastBarHide[slot][client] = hide;
		}

		for(int a; a < count; a++)
		{
			int slot = list[a];
			if(lead[slot] != slot)
				b_CastBarHide[slot][client] = b_CastBarHide[lead[slot]][client];
		}
	}

	for(int a; a < count; a++)
	{
		int slot = list[a];
		bool need;
		for(int client = 1; client <= MaxClients; client++)
		{
			if(b_CastBarHide[slot][client])
			{
				need = true;
				break;
			}
		}
		if(need != b_CastBarHooked[slot])
			CastBar_SetHook(slot, need);
	}
}

static float CastBar_Scaled(int slot, float size)
{
	float scaled = float(RoundToNearest(size * CastBar_Scale(slot) * 4.0)) / 4.0;
	if(scaled < 0.25)
		scaled = 0.25;

	return scaled;
}

static float CastBar_Scale(int slot)
{
	return b_CastBarSmall[slot] ? f_CastBarScaleSmall : f_CastBarScaleBig;
}

static float CastBar_PairScale(int slot, int other)
{
	return (CastBar_Scale(slot) + CastBar_Scale(other)) * 0.5;
}

static bool CastBar_IsBig(int entity)
{
	return b_thisNpcIsARaid[entity] || EntRefToEntIndex(RaidBossActive) == entity;
}
