#pragma semicolon 1
#pragma newdecls required

//Every beam needs its own ID otherwise we're gonna get lost in the sauce
void MechanistRobot_WarnMovingBeam(int source, int beamId, const float start[3], const float end[3], float radius, float lifetime)
{
	if (source <= 0 || !IsValidEntity(source) || radius <= 0.0 || lifetime <= 0.0)
		return;
	if (g_MechanistIonWarnings == null)
		g_MechanistIonWarnings = new ArrayList(sizeof(MechanistIonWarning));
	int sourceRef = EntIndexToEntRef(source);
	float now = GetGameTime();
	MechanistIonWarning warning;
	int found = -1;
	bool expired = false;
	for (int i = 0; i < g_MechanistIonWarnings.Length; i++)
	{
		g_MechanistIonWarnings.GetArray(i, warning);
		if (warning.isMovingBeam && warning.source == sourceRef && warning.movingBeamId == beamId)
		{
			found = i;
			expired = warning.expires <= now;
			break;
		}
	}
	warning.source = sourceRef;
	warning.center[0] = start[0];
	warning.center[1] = start[1];
	warning.center[2] = start[2];
	warning.end[0] = end[0];
	warning.end[1] = end[1];
	warning.end[2] = end[2];
	warning.radius = radius;
	warning.expires = now + lifetime;
	warning.isBeam = true;
	warning.isMovingBeam = true;
	warning.movingBeamId = beamId;
	if (found == -1)
	{
		g_MechanistIonWarnings.PushArray(warning);
		g_MechanistIonRevision++;
	}
	else
	{
		g_MechanistIonWarnings.SetArray(found, warning);
		if (expired)
			g_MechanistIonRevision++;
	}
}
void MechanistRobot_EndMovingBeam(int source, int beamId)
{
	if (source <= 0 || !IsValidEntity(source) || g_MechanistIonWarnings == null)
		return;
	
	int sourceRef = EntIndexToEntRef(source);
	MechanistIonWarning warning;
	for (int i = g_MechanistIonWarnings.Length - 1; i >= 0; i--)
	{
		g_MechanistIonWarnings.GetArray(i, warning);
		if (warning.isMovingBeam && warning.source == sourceRef && warning.movingBeamId == beamId)
		{
			g_MechanistIonWarnings.Erase(i);
			g_MechanistIonRevision++;
		}
	}
}