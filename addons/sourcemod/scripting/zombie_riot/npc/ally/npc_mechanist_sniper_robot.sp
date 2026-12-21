#pragma semicolon 1
#pragma newdecls required

void MechanistSniperRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Sniper);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Sniper");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_sniper_robot");
	strcopy(data.Icon, sizeof(data.Icon), "sniper");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistSniperRobot_Summon;
	NPC_Add(data);
}

static any MechanistSniperRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Sniper);
}