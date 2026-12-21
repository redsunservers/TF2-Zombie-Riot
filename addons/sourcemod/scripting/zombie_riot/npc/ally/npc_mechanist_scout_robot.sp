#pragma semicolon 1
#pragma newdecls required

void MechanistScoutRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Scout);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Scout");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_scout_robot");
	strcopy(data.Icon, sizeof(data.Icon), "scout");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistScoutRobot_Summon;
	NPC_Add(data);
}

static any MechanistScoutRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Scout);
}