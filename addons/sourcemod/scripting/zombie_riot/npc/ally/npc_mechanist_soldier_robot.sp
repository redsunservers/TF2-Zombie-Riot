#pragma semicolon 1
#pragma newdecls required

void MechanistSoldierRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Soldier);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Soldier");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_soldier_robot");
	strcopy(data.Icon, sizeof(data.Icon), "soldier");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistSoldierRobot_Summon;
	NPC_Add(data);
}

static any MechanistSoldierRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Soldier);
}