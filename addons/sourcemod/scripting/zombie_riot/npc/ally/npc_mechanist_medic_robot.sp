#pragma semicolon 1
#pragma newdecls required

void MechanistMedicRobot_OnMapStart_NPC()
{
	MechanistRobotBase_Precache(MechanistRobot_Medic);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Mechanist Robot Medic");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_mechanist_medic_robot");
	strcopy(data.Icon, sizeof(data.Icon), "medic");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = MechanistMedicRobot_Summon;
	NPC_Add(data);
}

static any MechanistMedicRobot_Summon(int client, float pos[3], float ang[3], int team, const char[] data)
{
	return MechanistRobotBase_Spawn(client, pos, ang, team, data, MechanistRobot_Medic);
}