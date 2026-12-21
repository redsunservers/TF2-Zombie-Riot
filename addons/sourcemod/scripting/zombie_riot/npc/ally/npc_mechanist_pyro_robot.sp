#pragma semicolon 1
#pragma newdecls required

void MechanistPyroRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Pyro);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Pyro");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_pyro_robot");
	strcopy(data.Icon, sizeof(data.Icon), "pyro");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistPyroRobot_Summon;
	NPC_Add(data);
}

static any MechanistPyroRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Pyro);
}