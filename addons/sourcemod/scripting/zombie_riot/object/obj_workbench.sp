#pragma semicolon 1
#pragma newdecls required

#define WORKBENCH_MODEL "models/props_spytech/work_table001.mdl"
#define MECHANIST_ROBOT_LIMIT 3

static Menu g_WorkbenchMenu[MAXPLAYERS + 1];
static int g_WorkbenchMenuGeneration[MAXPLAYERS + 1];
static bool g_WorkbenchRefreshing[MAXPLAYERS + 1];
static float g_WorkbenchMenuExpires[MAXPLAYERS + 1];
static int g_WorkbenchSelectedBuilding[MAXPLAYERS + 1];

static const int g_WorkbenchRobotCosts[] =
{
	10, 20, 30, 40, 50, 60
};

void ObjectWorkbench_MapStart()
{
	PrecacheModel(WORKBENCH_MODEL);
	PrecacheSound("weapons/teleporter_receive.wav");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Workbench");
	strcopy(data.Plugin, sizeof(data.Plugin), "obj_workbench");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = Workbench_ClotSummon;
	NPC_Add(data);

	BuildingInfo build;
	build.Section = 1;
	strcopy(build.Plugin, sizeof(build.Plugin), "obj_workbench");
	build.Cost = 1200;
	build.Health = 150;
	build.Cooldown = 15.0;
	build.Func = Workbench_CanBuild;
	Building_Add(build);
}

static any Workbench_ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return Workbench_Object(client, vecPos, vecAng);
}

public bool Workbench_CanBuild(int client, int &count, int &maxcount)
{
	count = 0;
	maxcount = 0;

	if (!IsValidClient(client) || !Mechanist_IsEquipped(client))
		return false;

	maxcount = 1;

	int entity = -1;
	while ((entity = FindEntityByClassname(entity, "obj_building")) != -1)
	{
		if (GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity") != client)
			continue;

		if (view_as<ObjectGeneric>(entity).SentryBuilding)
			count++;
	}

	return count == 0;
}

bool Workbench_OwnerHasWorkbench(int client)
{
	int workbenchId = NPC_GetByPlugin("obj_workbench");
	if (workbenchId == -1)
		return false;

	int entity = -1;
	while ((entity = FindEntityByClassname(entity, "obj_building")) != -1)
	{
		if (i_NpcInternalId[entity] == workbenchId
			&& GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity") == client)
			return true;
	}

	return false;
}

methodmap WorkbenchObject < ObjectGeneric
{
	public WorkbenchObject(int client, const float vecPos[3], const float vecAng[3])
	{
		WorkbenchObject npc = view_as<WorkbenchObject>(ObjectGeneric(client, vecPos, vecAng, WORKBENCH_MODEL, "1.0", "150", {24.0, 24.0, 48.0}));

		if (client > 0 && client <= MaxClients)
			i_PlayerToCustomBuilding[client] = EntIndexToEntRef(npc.index);
		npc.SentryBuilding = true;
		npc.FuncCanBuild = Workbench_CanBuild;
		npc.FuncShowInteractHud = Workbench_ShowInteractHud;
		func_NPCInteract[npc.index] = Workbench_Interact;
		return npc;
	}
}

static any Workbench_Object(int client, const float vecPos[3], const float vecAng[3])
{
	return WorkbenchObject(client, vecPos, vecAng);
}

static void Workbench_ShowInteractHud(WorkbenchObject npc, int client)
{
	if (GetEntPropEnt(npc.index, Prop_Send, "m_hOwnerEntity") != client)
		return;

	PrintCenterText(client, "Interact to open Workbench");
}

static bool Workbench_Interact(int client, int weapon, WorkbenchObject npc)
{
	MechanistWorkbench_OpenMenu(client, npc.index);
	return true;
}

public void MechanistWorkbench_OpenMenu(int client, int building)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client) || !Mechanist_IsWorkbench(building))
		return;

	if (GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity") != client)
	{
		PrintHintText(client, "This is not your Workbench.");
		return;
	}

	g_WorkbenchSelectedBuilding[client] = EntIndexToEntRef(building);

	int generation = ++g_WorkbenchMenuGeneration[client];
	g_WorkbenchMenuExpires[client] = GetGameTime() + 25.0;

	if (!MechanistWorkbench_DrawMenu(client, building))
	{
		g_WorkbenchMenu[client] = null;
		return;
	}

	MechanistWorkbench_ScheduleRefresh(client, building, generation);
}

static bool MechanistWorkbench_DrawMenu(int client, int building)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client) || !Mechanist_IsWorkbench(building) || GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity") != client)
		return false;

	int tier = Mechanist_GetTier(client);
	int active = MechanistRobotBase_CountOwned(client);
	int scrap = Mechanist_GetScrap(client);

	Menu menu = new Menu(MechanistWorkbench_MenuHandler);

	menu.SetTitle("Workbench | Scrap: %d | Robots: %d/%d | Tier: %d/%d", scrap, active, MechanistWorkbench_GetRobotLimit(), tier, MECHANIST_MAX_TIER);

	for (int robot = 0; robot < MechanistRobot_Count; robot++)
	{
		char info[8], label[128], robotName[64];

		IntToString(robot, info, sizeof(info));
		MechanistRobotBase_GetName(robot, robotName, sizeof(robotName));

		bool unlocked = tier >= robot + 1;

		if (unlocked)
		{
			Format(label, sizeof(label), "%s - %d scrap", robotName, g_WorkbenchRobotCosts[robot]);
		}
		else
		{
			Format(label, sizeof(label), "%s - %d scrap [Tier %d]", robotName, g_WorkbenchRobotCosts[robot], robot + 1);
		}

		float cooldown = Mechanist_GetSummonCooldown(client, robot);
		if (cooldown > 0.0)
		{
			Format(label, sizeof(label), "%s [%.1fs]", label, cooldown);
		}

		bool enoughScrap = scrap >= g_WorkbenchRobotCosts[robot];
		bool underLimit = active < MechanistWorkbench_GetRobotLimit();

		menu.AddItem(info, label, (unlocked && enoughScrap && underLimit) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
	}

	menu.AddItem("order_aggressive", "Order: Aggressive");
	menu.AddItem("order_defend", "Order: Defend me");
	menu.AddItem("order_hold", "Order: Hold aimed-at position");

	// Nine choices plus Exit fit on one page.
	menu.Pagination = MENU_NO_PAGINATION;
	menu.ExitButton = true;

	g_WorkbenchRefreshing[client] = true;
	bool displayed = menu.Display(client, 25);
	g_WorkbenchRefreshing[client] = false;

	if (!displayed)
	{
		delete menu;
		g_WorkbenchMenu[client] = null;
		return false;
	}

	g_WorkbenchMenu[client] = menu;
	return true;
}

static void MechanistWorkbench_ScheduleRefresh(int client, int building, int generation)
{
	DataPack pack;
	CreateDataTimer(0.5, MechanistWorkbench_RefreshTimer, pack, TIMER_FLAG_NO_MAPCHANGE);

	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(EntIndexToEntRef(building));
	pack.WriteCell(generation);
}

public Action MechanistWorkbench_RefreshTimer(Handle timer, DataPack pack)
{
	pack.Reset();

	int client = GetClientOfUserId(pack.ReadCell());
	int building = EntRefToEntIndex(pack.ReadCell());
	int generation = pack.ReadCell();

	if (!IsValidClient(client) || generation != g_WorkbenchMenuGeneration[client] || g_WorkbenchMenu[client] == null)
		return Plugin_Stop;

	if (GetClientMenu(client) != MenuSource_Normal)
	{
		g_WorkbenchMenu[client] = null;
		g_WorkbenchMenuGeneration[client]++;
		return Plugin_Stop;
	}

	if (!IsPlayerAlive(client) || !Mechanist_IsWorkbench(building) || GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity") != client || GetGameTime() >= g_WorkbenchMenuExpires[client])
	{
		CancelClientMenu(client);
		g_WorkbenchMenu[client] = null;
		g_WorkbenchMenuGeneration[client]++;
		return Plugin_Stop;
	}

	if (!MechanistWorkbench_DrawMenu(client, building))
	{
		g_WorkbenchMenuGeneration[client]++;
		return Plugin_Stop;
	}

	MechanistWorkbench_ScheduleRefresh(client, building, generation);
	return Plugin_Stop;
}

public int MechanistWorkbench_MenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		if (g_WorkbenchMenu[client] != menu)
			return 0;

		g_WorkbenchMenu[client] = null;
		g_WorkbenchMenuGeneration[client]++;

		char info[32];
		menu.GetItem(item, info, sizeof(info));

		int building = EntRefToEntIndex(g_WorkbenchSelectedBuilding[client]);

		if (!Mechanist_IsWorkbench(building) || GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity") != client)
			return 0;

		int mounted = EntRefToEntIndex(Building_Mounted[client]);

		if (mounted != building)
		{
			float playerPos[3], buildingPos[3];
			GetClientEyePosition(client, playerPos);
			WorldSpaceCenter(building, buildingPos);

			if (GetVectorDistance(playerPos, buildingPos, true) > 150.0 * 150.0)
			{
				PrintHintText(client, "Move closer to your Workbench.");
				return 0;
			}
		}

		if (StrEqual(info, "order_aggressive"))
		{
			MechanistRobotBase_SetOrder(client, MechanistOrder_Aggressive);
			PrintHintText(client, "Robots, ATTACK!");
		}
		else if (StrEqual(info, "order_defend"))
		{
			MechanistRobotBase_SetOrder(client, MechanistOrder_Defend);
			PrintHintText(client, "Robots, PROTECT ME!");
		}
		else if (StrEqual(info, "order_hold"))
		{
			if (MechanistRobotBase_SetHoldPosition(client))
				PrintHintText(client, "Robots, STAND GUARD!");
		}
		else
		{
			MechanistWorkbench_BuildRobot(client, building, StringToInt(info));
		}

		MechanistWorkbench_OpenMenu(client, building);
	}
	else if (action == MenuAction_Cancel)
	{
		if (!g_WorkbenchRefreshing[client] && g_WorkbenchMenu[client] == menu)
		{
			g_WorkbenchMenu[client] = null;
			g_WorkbenchMenuGeneration[client]++;
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}

	return 0;
}

static void MechanistWorkbench_BuildRobot(int client, int building, int robot)
{
	if (!IsValidClient(client) || !Mechanist_IsWorkbench(building))
		return;

	if (GetEntPropEnt(building, Prop_Send, "m_hOwnerEntity") != client)
		return;

	if (robot < 0 || robot >= MechanistRobot_Count)
		return;

	if (!Mechanist_CanSummon(client, robot))
		return;

	if (Mechanist_GetTier(client) < robot + 1)
	{
		return;
	}

	int limit = MechanistWorkbench_GetRobotLimit();
	if (MechanistRobotBase_CountOwned(client) >= limit)
	{
		PrintHintText(client, "You already have %d active robots.", limit);
		return;
	}

	int cost = g_WorkbenchRobotCosts[robot];
	if (Mechanist_GetScrap(client) < cost)
	{
		PrintHintText(client, "Not enough scrap.");
		return;
	}

	float pos[3], ang[3];
	GetEntPropVector(building, Prop_Data, "m_vecAbsOrigin", pos);
	GetEntPropVector(building, Prop_Data, "m_angRotation", ang);
	pos[0] += GetRandomFloat(-70.0, 70.0);
	pos[1] += GetRandomFloat(-70.0, 70.0);
	pos[2] += 8.0;

	char tierData[8];
	IntToString(Mechanist_GetTier(client), tierData, sizeof(tierData));

	char plugin[64];
	MechanistRobotBase_GetPlugin(robot, plugin, sizeof(plugin));
	int entity = NPC_CreateByName(plugin, client, pos, ang, GetTeam(client), tierData);

	if (entity == -1)
	{
		PrintHintText(client, "Robot construction failed; no scrap was spent.");
		return;
	}

	if (!Mechanist_TrySpendScrap(client, cost))
	{
		RemoveEntity(entity);
		PrintHintText(client, "Not enough scrap.");
		return;
	}

	Mechanist_SummonSucceeded(client, robot);
	EmitSoundToAll("weapons/teleporter_receive.wav", entity, SNDCHAN_AUTO, 75);

	char robotName[64];
	MechanistRobotBase_GetName(robot, robotName, sizeof(robotName));
	PrintHintText(client, "Built %s.", robotName);
}

// Something for Rogue.
int MechanistWorkbench_GetRobotLimit()
{
	return MECHANIST_ROBOT_LIMIT + (Rogue_Barracks_BonusSupply() * 2);
}