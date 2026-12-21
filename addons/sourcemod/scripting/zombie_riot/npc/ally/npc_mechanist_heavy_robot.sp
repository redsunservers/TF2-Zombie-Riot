#pragma semicolon 1
#pragma newdecls required

void MechanistHeavyRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Heavy);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Heavy");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_heavy_robot");
	strcopy(data.Icon, sizeof(data.Icon), "heavy");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistHeavyRobot_Summon;
	NPC_Add(data);
}

static any MechanistHeavyRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Heavy);
}