#pragma semicolon 1
#pragma newdecls required

#define MECHANIST_SHIELD_MODEL "models/buildables/sentry_shield.mdl"
#define MECHANIST_JETPACK_SOUND "weapons/rocket_pack_boosters_fire.wav"

//Arrays
static int g_MechanistScrap[MAXPLAYERS + 1];
static int g_MechanistTier[MAXPLAYERS + 1];
static bool g_MechanistEquipped[MAXPLAYERS + 1];
static float g_MechanistNextSummon[MAXPLAYERS + 1][MechanistRobot_Count];
static float g_MechanistShieldUntil[MAXPLAYERS + 1];
static float g_MechanistShieldCooldown[MAXPLAYERS + 1];
static float g_MechanistShieldInputDelay[MAXPLAYERS + 1];
static float g_MechanistJetpackCooldown[MAXPLAYERS + 1];
static float g_MechanistJetpackUntil[MAXPLAYERS + 1];
static float g_MechanistNextPassiveScrap[MAXPLAYERS + 1];
static int g_MechanistStateUserId[MAXPLAYERS + 1];
static bool g_MechanistJetpackSpoken[MAXPLAYERS + 1];

//Have all of these to have raid specific shittalks LOL
static const char g_MechanistRaidTaunts[][5][160] =
{
	{
		"npc_true_fusion_warrior", "gold",
		"I liked you more in your original version!",
		"self-proclaimed warrior? It can't be any other way.",
		"I would gladly accept you in my empire...not! You're a level above dumb rodents."
	},
	{
		"npc_xeno_raidboss_silvester", "gold",
		"What's wrong, didn't get enough from Round 1?",
		"Like I said, a level above dumb rodents!",
		"If you're so smart, why don't you heed your own warning and get out of my way?"
	},
	{
		"npc_infected_goggles", "darkblue",
		"Maybe putting those goggles on would improve your aim!",
		"What's the matter? Your weapon too heavy for you?",
		"You should start listening to your lover over there!"
	},
	{
		"npc_blitzkrieg", "crimson",
		"You sure don't engage fast despite being called Blitzkrieg!",
		"Whoever built you must be ashamed of themselves!",
		"I pity you, a shameful imitation of what robots can truly do!"
	},
	{
		"npc_god_alaxios", "lightblue",
		"A god? Get in line!",
		"Pffsh, I too can enslave a bunch of species and call myself a god!",
		"Let's see if gods come with a warranty!"
	},
	{
		"npc_sea_god_alaxios", "lightblue",
		"So much for a self-proclaimed god!",
		"You expect me to feel pitiful for you? You're right where you belong!",
		"That awful screech something that comes from you naturally?"
	},
	{
		"npc_sensal", "blue",
		"Aww, did a kitten lose its dryer ball to play with?",
		"Do not patronize me, I am way out of your league for that!",
		"Didn't your mother teach you not to play with sharp objects?"
	},
	{
		"npc_stella", "aqua",
		"A very interesting specimen. Unfortunately that's the only thing remarkable about you!",
		"I'd like to retain my eyesight, stay away from me!",
		"You sure do seem like a descendant of Ruina, not in a good way!"
	},
	{
		"npc_karlas", "crimson",
		"What's wrong, cats got your tongue?",
		"I need you to speak up, son!",
		"Got bullied at school today?"
	},
	{
		"npc_bob_the_first_last_savior", "white",
		"Oh don't worry about saving me, worry about saving yourself!",
		"Keep your fancy sword to yourself!",
		"Let's see whose army is better, then!"
	},
	{
		"npc_ruina_twirl", "purple",
		"5000 years old but still acting like a newborn?",
		"How are you even more annoying than Stella and Karlas?",
		"Here's a pop culture reference for you, get a load of this!"
	},
	{
		"npc_xeno_raidboss_nemesis", "green",
		"Keep that grotesque brain bit to yourself! If there's any brain in there to begin with!",
		"And I thought you couldn't get any uglier!",
		"So you're infected too? How very original!"
	},
	{
		"npc_xeno_mrx", "green",
		"I can build you a robot lady after this, not like a real woman would want to be with you!",
		"Keep your braindead army to yourself, I've got actual impressive work here!",
		"Remove the 'Vivi' and that's all you are!"
	},
	{
		"npc_the_wall", "lightblue",
		"You're a lazy fat ogre! Are those Vesta's core values?",
		"Go back to your drinking buddies, I'm sure they miss you!",
		"I take one glance at your mechs and they're pathetic!"
	},
	{
		"npc_atomizer", "blue",
		"Something tells me that you and Twirl would be an amazing couple!",
		"Keep drinking more soda! Maybe you'll drop dead sooner!",
		"You're quite the speedster, still slow compared to me!"
	},
	{
		"npc_harrison", "skyblue",
		"I usually fight my opponents sober!",
		"With an aim that shaky, try not to shoot yourself!",
		"You shouldn't waste all of your resources in one attack! Better luck next time!"
	},
	{
		"npc_castellan", "steelblue",
		"The four of you attacking at once and it's not enough? Call the cavalry!",
		"Maybe they'll let me rule over your country after this!",
		"Throwing everything at once and seeing what sticks? Quite the militaristic strategy!"
	},
	{
		"npc_void_unspeakable", "purple",
		"What's so funny, you failing?",
		"? Yeah, Unspeakably ugly!",
		"Are you trying to compensate for something?"
	},
	{
		"npc_zilius", "black",
		"How about...YOU go back where you came from? You like that?",
		"You wanna be a tyrant, I want to be a conquerer, we are not the same!",
		"It's a shame your genius is wasted on prejudicial values!"
	},
	{
		"npc_the_purge", "crimson",
		"I take back what I said about Blitzkrieg, you are a true victim!",
		"Your targeting systems could use work, goes to show how 'intellectual' Kahmlstein truly is!",
		"You'll do anything for a dog treat!"
	},
	{
		"npc_the_messenger", "lightblue",
		"Didn't get enough love as a child and now you're seeking validation from Kahmlstein?",
		"Here's my message for you! You're a failure!",
		"Kahmlstein was right, you are a waste of time!"
	},
	{
		"npc_chaos_kahmlstein", "darkblue",
		"Your monologue is the scariest thing about you! That almost put me to sleep!",
		"Yammering about animals getting hurt, yet you've let your own group of animals get hurt, hypocrite!",
		"Chaos this, chaos that, I think you're using too much of that substance!"
	},
	{
		"npc_bladedance", "crimson",
		"You don't seem like the dancing type, misleading name!",
		"You brought a whole army, that isn't yours, to fight one man? You scared?",
		"Once you're curbstomped, I'll be taking that blade!"
	},
	{
		"npc_raid_silvester", "gold",
		"You're back for the third time! I guess being a masochist pays well!",
		"Maybe we could practice manners first?",
		"I changed my mind, you're a dumb rodent at heart!"
	},
	{
		"npc_nemal", "lightblue",
		"Just how many of your kind are there?",
		"I'm more impressed by your technology than your fighting skills!",
		"If you want to win, don't bring him with you next time!"
	},
	{
		"npc_twins", "forestgreen",
		"Two targets? Double the beatdown!",
		"I should also make my own clone of me, that's just how great I am!",
		"One casket or two caskets?"
	},
	{
		"npc_agent_smith", "olive",
		"I'll conquer the simulation if I have to!",
		"Your 'purpose' will be defined once I get ahold of the system!",
		"Made to serve one 'purpose' and still failing!"
	},
	{
		"npc_agent_thompson", "community",
		"You can keep teleporting, but my robots will catch up eventually!",
		"You're only an agent in the system, and my programming's superior!",
		"I'm starting to think that you're the so-called 'glitch in the matrix'!"
	},
	{
		"npc_agent_johnson", "community",
		"Who are you again?",
		"Impressive legwork, unfortunately you've missed out on arm-day!",
		"Your world, your rules, and your failures!"
	},
	{
		"npc_whiteflower_boss", "crimson",
		"We would've made an excellent team! Unfortunately, you're you...and I'm me!",
		"Huh? Well let me know how they smell once I'm done with you!",
		"Bob sends his best regards!"
	},
	{
		"npc_corruptedbarney", "midnightblue",
		"I've had nightmares more discomforting than you!",
		"Maybe using that chainsaw on your face would improve your looks!",
		"Bringing that poor boy into this and still failing?"
	},
	{
		"npc_omega_raid", "gold",
		"You run a pretty big mouth for a failure!",
		"Let me guess, dishonorable discharge?",
		"Your attempts at being a 'one-man army' are laughable!"
	},
	{
		"npc_overlord_rogue", "default",
		"An Overlord of nothing, and that's what you'll always be remembered as!",
		"The end of times are upon you indeed!",
		"I'll smelt your meaningless crown and use it as scrap!"
	},
	{
		"npc_vhxis", "purple",
		"Hold that gate! I'll watch!",
		"Maybe that visor of yours will help you calculate the outcome of your failing!",
		"You devoted your life for this? Hah!"
	},
	{
        //idk I couldn't think of anything for these two
		"npc_lelouch", "black",
		"Just stop. You're embarrassing yourself!",
		"Better call that worm support!",
		"Better call that worm support!"
	},
	{
		"npc_shadowing_darkness_boss", "darkgray",
		"Keep that throne to yourself, you filthy animal!",
		"Keep that throne to yourself, you filthy animal!",
		"Keep that throne to yourself, you filthy animal!"
	},
	{
		"npc_vincent", "rare",
		"I can see why they left you behind!",
		"They could've at least repurposed you to be a basketball player!",
		"I feel no remorse for you, robots are meant to obey!"
	},
	{
		"npc_chimera", "darkblue",
		"Could this by any chance be another one of Kahmlstein's failed contraptions?",
		"You'd make a good refrigerator, I'll give you that!",
		"You're a walking, talking trashheap, waiting to be disassembled!"
	},
	{
		"npc_cat", "rare",
		"Let's play a game of C.A.T. and M.O.U.S.E., except we all know who always wins!",
		"Your surface-level cohesion is embarassing!",
		"All that speed, and still failing!"
	},
	{
		"npc_aris", "rare",
		"What a nasty speech impediment! Have you considered sign language?",
		"You would make a great addition...to my scrapyard!",
		"At least you're not Blitzkrieg levels of failing!"
	},
};

//We're searching for the appropriate raid to make fun of
int Mechanist_FindRaidTaunt(int enemy)
{
	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[enemy], plugin, sizeof(plugin));

	for (int i = 0; i < sizeof(g_MechanistRaidTaunts); i++)
	{
		if (StrEqual(plugin, g_MechanistRaidTaunts[i][0]))
			return i;
	}

	return -1;
}

//Found our target, make them kill themselves (metaphorically)
void Mechanist_PrintJetpackTaunt(int client, int enemy)
{
	char name[256];
	strcopy(name, sizeof(name), NpcStats_ReturnNpcName(enemy));

	int taunt = Mechanist_FindRaidTaunt(enemy);
	int line = GetRandomInt(0, 2);

	if (taunt != -1)
	{
		CPrintToChatAllEx(client, "{teamcolor}%N: {%s}%s{default}, %s", client, g_MechanistRaidTaunts[taunt][1], name, g_MechanistRaidTaunts[taunt][2 + line]);
		return;
	}

	static const char raidFallback[][] =
	{
		"Hate second place?",
		"No matter what you look like, you're still that dumb failure that I've encountered!",
		"Aww, did someone sleep wrong on Irln?"
	};

	static const char enemyFallback[][] =
	{
		"Hate second place?",
		"Too slow!",
		"No matter what you look like"
	};

	char message[160];

	if (b_thisNpcIsARaid[enemy])
		strcopy(message, sizeof(message), raidFallback[line]);
	else
		strcopy(message, sizeof(message), enemyFallback[line]);

	int length = strlen(message);
	if (StrEqual(message, "Hate second place?"))
	{
		CPrintToChatAllEx(client, "{teamcolor}%N: {default}What's wrong, %s, hate second place?", client, name);
		return;
	}
	if (StrEqual(message, "No matter what you look like"))
	{
		CPrintToChatAllEx(client, "{teamcolor}%N: {default}No matter what you look like, %s, you're still that dumb Irlnian that I've encountered!", client, name);
		return;
	}
	char punctuation = '!';

	if (length > 0 && (message[length - 1] == '!' || message[length - 1] == '?' || message[length - 1] == '.'))
	{
		punctuation = message[length - 1];
		message[length - 1] = '\0';
	}

	CPrintToChatAllEx(client, "{teamcolor}%N: {default}%s, %s%c", client, message, name, punctuation);
}

//Precache and clear
public void Mechanist_OnMapStart()
{
	PrecacheModel(MECHANIST_SHIELD_MODEL, true);
	PrecacheSound(MECHANIST_JETPACK_SOUND);
	PrecacheSound("items/powerup_pickup_reflect.wav");

	Zero(g_MechanistScrap);
	Zero(g_MechanistNextPassiveScrap);
	Zero(g_MechanistTier);
	Zero(g_MechanistEquipped);
	Zero(g_MechanistStateUserId);

	PrecacheMechanistMusic();
	MechanistRobotBase_ResetOrders();
	MechanistRobot_ResetIonWarnings();
	CreateTimer(0.25, Mechanist_PassiveTimer, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

//Clear
void Mechanist_RoundStart()
{
	Zero(g_MechanistScrap);
	Zero(g_MechanistTier);
	Zero(g_MechanistNextPassiveScrap);
	Zero(g_MechanistShieldUntil);
	Zero(g_MechanistShieldCooldown);
	Zero(g_MechanistJetpackCooldown);
	Zero(g_MechanistJetpackUntil);

	MechanistRobotBase_ResetOrders();
	Mechanist_ResetSummonCooldowns();
}

//Check if it's equipped even
bool Mechanist_IsEquipped(int client)
{
	if (!IsValidClient(client))
		return false;

	Mechanist_EnsureStateOwner(client);

	//Don't let people get scrap/etc. whatever bullshit if it's not equipped
	if (!g_MechanistEquipped[client])
		return false;

	int weapon = GetPlayerWeaponSlot(client, TFWeaponSlot_Melee);

	return weapon > MaxClients && weapon < MAXENTITIES && IsValidEntity(weapon) && EntityFuncAttack[weapon] == Mechanist_WrenchAttack;
}

//In the event where we get money but no enemies to fight to collect our scrap (Boss Rush, Gladiator Arena, etc.) we should just get it for papping
public void Mechanist_OnEnhance(int client, Item item)
{
	if (!IsValidClient(client))
		return;

	Mechanist_EnsureStateOwner(client);

	if (g_MechanistScrap[client] == 0)
	{
		g_MechanistScrap[client] += 100;
	}
}

//I wonder what LMS that could be...
void PrecacheMechanistMusic()
{
	PrecacheSoundCustom("#zombiesurvival/mechanist_lastman.mp3", _, 1);
}

public void Mechanist_WeaponCreated(int client, int weapon)
{
	if (!IsValidClient(client) || !IsValidEntity(weapon))
		return;

	Mechanist_EnsureStateOwner(client);

	g_MechanistTier[client] = RoundFloat(Attributes_Get(weapon, 868, 0.0));

	if (g_MechanistTier[client] > MECHANIST_MAX_TIER)
		g_MechanistTier[client] = MECHANIST_MAX_TIER;

	g_MechanistEquipped[client] = true;
	MechanistRobotBase_UpdateOwnedTier(client, g_MechanistTier[client]);
}

public void Mechanist_Unequip(int client)
{
	if (!IsValidClient(client))
		return;

	Mechanist_EnsureStateOwner(client);

	//Scrap and tiers should remain available if a player equips the kit again...
	g_MechanistEquipped[client] = false;
	g_MechanistShieldUntil[client] = 0.0;
	g_MechanistJetpackUntil[client] = 0.0;
}

public void ZR_OnKilledNPC(int client, const char[] name)
{
	if (!Mechanist_IsEquipped(client))
		return;

	g_MechanistScrap[client] += 5;
	PrintHintText(client, "Mechanist Scrap: %d", g_MechanistScrap[client]);
}

static void Mechanist_EnsureStateOwner(int client)
{
	int userid = GetClientUserId(client);

	if (g_MechanistStateUserId[client] == userid)
		return;

	g_MechanistStateUserId[client] = userid;
	g_MechanistScrap[client] = 0;
	g_MechanistTier[client] = 0;
	g_MechanistEquipped[client] = false;

	for (int robot = 0; robot < MechanistRobot_Count; robot++)
		g_MechanistNextSummon[client][robot] = 0.0;

	g_MechanistShieldUntil[client] = 0.0;
	g_MechanistShieldCooldown[client] = 0.0;
	g_MechanistShieldInputDelay[client] = 0.0;
	g_MechanistJetpackCooldown[client] = 0.0;
	g_MechanistJetpackUntil[client] = 0.0;
	g_MechanistNextPassiveScrap[client] = 0.0;
	g_MechanistJetpackSpoken[client] = false;
}

float Mechanist_GetSummonCooldown(int client, int robot)
{
	if (!IsValidClient(client) || robot < 0 || robot >= MechanistRobot_Count)
		return 0.0;

	if (LastMann)
		return 0.0;

	Mechanist_EnsureStateOwner(client);

	float remaining = g_MechanistNextSummon[client][robot] - GetGameTime();
	return remaining > 0.0 ? remaining : 0.0;
}

bool Mechanist_CanSummon(int client, int robot)
{
	float remaining = Mechanist_GetSummonCooldown(client, robot);

	if (remaining > 0.0)
	{
		PrintHintText(client, "Robot cooling down: %.1f seconds.", remaining);
		return false;
	}

	return true;
}

void Mechanist_SummonSucceeded(int client, int robot)
{
	if (!IsValidClient(client) || robot < 0 || robot >= MechanistRobot_Count)
		return;

	Mechanist_EnsureStateOwner(client);
	g_MechanistNextSummon[client][robot] = LastMann ? 0.0 : GetGameTime() + 5.0;
}

void Mechanist_ResetSummonCooldowns()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		for (int robot = 0; robot < MechanistRobot_Count; robot++)
			g_MechanistNextSummon[client][robot] = 0.0;
	}
}

//Returns true when M1 + E was used, even if the shield is on cooldown
bool Mechanist_TryShieldFromMedicCall(int client)
{
	if (!Mechanist_IsEquipped(client) || !IsPlayerAlive(client) || !(GetClientButtons(client) & IN_ATTACK))
		return false;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");

	if (weapon <= MaxClients || !IsValidEntity(weapon) || EntityFuncAttack[weapon] != Mechanist_WrenchAttack)
		return false;

	Mechanist_EnsureStateOwner(client);
	float gameTime = GetGameTime();

	//Both Medic-call paths can fire for one keypress
	if (g_MechanistShieldInputDelay[client] > gameTime)
		return true;

	g_MechanistShieldInputDelay[client] = gameTime + 0.5;

	if (EntityFuncTakeDamage[weapon][1] != Mechanist_ShieldTakeDamage)
	{
		LogError("Mechanist shield: incoming damage callback is missing.");
		PrintHintText(client, "Shield configuration error; check server logs.");
		return true;
	}

	if (g_MechanistShieldCooldown[client] > gameTime)
	{
		PrintHintText(client, "Shield cooldown: %.1f seconds.", g_MechanistShieldCooldown[client] - gameTime);
		return true;
	}

	g_MechanistShieldUntil[client] = gameTime + 5.0;
	g_MechanistShieldCooldown[client] = gameTime + (30.0 * CooldownReductionAmount(client));

	Mechanist_StartShieldVisual(client, weapon);

	EmitSoundToClient(client, "items/powerup_pickup_reflect.wav");
	PrintHintText(client, "Energy shield active for 5 seconds.");
	return true;
}

static void Mechanist_TrackAbilityVisual(int client, int weapon, int entity, bool shield)
{
	DataPack pack;
	CreateDataTimer(0.1, Mechanist_AbilityVisualTimer, pack, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(EntIndexToEntRef(weapon));
	pack.WriteCell(EntIndexToEntRef(entity));
	pack.WriteCell(shield);
	pack.WriteFloat(shield ? g_MechanistShieldUntil[client] : g_MechanistJetpackUntil[client]);
}

public Action Mechanist_AbilityVisualTimer(Handle timer, DataPack pack)
{
	pack.Reset();

	int client = GetClientOfUserId(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	int entity = EntRefToEntIndex(pack.ReadCell());
	bool shield = pack.ReadCell() != 0;
	float expires = pack.ReadFloat();

	if (entity == INVALID_ENT_REFERENCE)
		return Plugin_Stop;

	bool active = false;

	if (client > 0 && IsClientInGame(client) && IsPlayerAlive(client) && Mechanist_IsEquipped(client) && weapon > MaxClients && IsValidEntity(weapon) && IsValidCurrentWeapon(client, weapon))
	{
		float now = GetGameTime();
		float until = shield ? g_MechanistShieldUntil[client] : g_MechanistJetpackUntil[client];
		active = now < until && now < expires;
	}

	if (!active)
	{
		RemoveEntity(entity);
		return Plugin_Stop;
	}

	return Plugin_Continue;
}

static void Mechanist_StartShieldVisual(int client, int weapon)
{
	int shield = CreateEntityByName("prop_dynamic_override");

	if (shield == -1)
	{
		LogError("Mechanist: failed to create Wrangler shield visual.");
		return;
	}

	DispatchKeyValue(shield, "model", MECHANIST_SHIELD_MODEL);
	DispatchKeyValue(shield, "solid", "0");
	DispatchKeyValue(shield, "disableshadows", "1");
	DispatchKeyValue(shield, "DisableBoneFollowers", "1");

	if (!DispatchSpawn(shield))
	{
		LogError("Mechanist: failed to spawn Wrangler shield visual.");
		RemoveEntity(shield);
		return;
	}

	SetTeam(shield, GetTeam(client));
	SetEntProp(shield, Prop_Send, "m_nSkin", GetTeam(client) == TFTeam_Red ? 0 : 1);

	SetEntPropFloat(shield, Prop_Send, "m_flModelScale", 1.0);
	SetEntityMoveType(shield, MOVETYPE_NONE);
	SetEntityRenderMode(shield, RENDER_TRANSTEXTURE);
	SetEntityRenderColor(shield, 255, 255, 255, 255);

	b_ThisEntityIgnored[shield] = true;
	MakeObjectIntangeable(shield);

	float position[3];
	GetClientAbsOrigin(client, position);
	TeleportEntity(shield, position, view_as<float>({0.0, 0.0, 0.0}), NULL_VECTOR);

	ActivateEntity(shield);

	Mechanist_TrackAbilityVisual(client, weapon, shield, true);

	DataPack pack = new DataPack();
	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(EntIndexToEntRef(weapon));
	pack.WriteCell(EntIndexToEntRef(shield));
	RequestFrame(Mechanist_ShieldVisualFrame, pack);

	Mechanist_TrackAbilityVisual(client, weapon, shield, true);
}

public void Mechanist_ShieldTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, int equippedWeapon, float damagePosition[3], int customDamage)
{
	if (CheckInHud() || damage <= 0.0 || !Mechanist_IsEquipped(victim))
		return;

	Mechanist_EnsureStateOwner(victim);

	if (g_MechanistShieldUntil[victim] <= GetGameTime() || attacker <= 0 || attacker >= MAXENTITIES || !IsValidEntity(attacker) || !IsValidEnemy(victim, attacker, true, true))
		return;

	g_MechanistShieldUntil[victim] = 0.0;
	damage = 0.0;

	Mechanist_ShowParryBeam(victim, attacker);

	//Let his shield do more in lms against a raid, he deserves it
	if (attacker > MaxClients && b_thisNpcIsARaid[attacker])
	{
		if (LastMann)
			FreezeNpcInTime(attacker, 3.0, true);
		else
			FreezeNpcInTime(attacker, 1.0);
	}
	else
	{
		FreezeNpcInTime(attacker, 3.0);
	}
	EmitSoundToClient(victim, "items/powerup_pickup_reflect.wav");
	PrintHintText(victim, "Parried!");
}

//Have to update every frame unfortunately
public void Mechanist_ShieldVisualFrame(any data)
{
	DataPack pack = view_as<DataPack>(data);
	pack.Reset();

	int client = GetClientOfUserId(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	int shield = EntRefToEntIndex(pack.ReadCell());

	if (shield == INVALID_ENT_REFERENCE || !IsValidEntity(shield))
	{
		delete pack;
		return;
	}

	if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client) || !Mechanist_IsEquipped(client) || weapon == INVALID_ENT_REFERENCE || !IsValidCurrentWeapon(client, weapon) || GetGameTime() >= g_MechanistShieldUntil[client])
	{
		RemoveEntity(shield);
		delete pack;
		return;
	}

	float position[3];
	GetClientAbsOrigin(client, position);
	TeleportEntity(shield, position, NULL_VECTOR, NULL_VECTOR);

	RequestFrame(Mechanist_ShieldVisualFrame, pack);
}

static void Mechanist_ShowParryBeam(int client, int enemy)
{
	float start[3], end[3];
	GetClientAbsOrigin(client, start);
	start[2] += 40.0;

	WorldSpaceCenter(enemy, end);

	int color[4] = {80, 210, 255, 255};

	TE_SetupBeamPoints(start, end, g_iLaserMaterial_Trace, 0, 0, 0, 0.4, 5.0, 2.0, 0, 0.0, color, 0);
	TE_SendToAll();
}

//Fart boost ohhhh yeah
static void Mechanist_TryJetpack(int client, int weapon)
{
	if (!Mechanist_IsEquipped(client) || !IsPlayerAlive(client))
		return;

	Mechanist_EnsureStateOwner(client);

	float gameTime = GetGameTime();

	if (g_MechanistJetpackCooldown[client] > gameTime)
		return;

	//These must exist on every Mechanist wrench tier in weapons.cfg
	if (!Attributes_Has(weapon, 107) || !Attributes_Has(weapon, Attrib_TauntRangeValue))
	{
		LogError("Mechanist jetpack: missing speed or taunt attribute.");
		PrintHintText(client, "Jetpack configuration error; check server logs.");
		return;
	}

	g_MechanistJetpackCooldown[client] = gameTime + (20.0 * CooldownReductionAmount(client));
	g_MechanistJetpackUntil[client] = gameTime + 2.5;
	g_MechanistJetpackSpoken[client] = false;

	Mechanist_StartJetpackVisual(client, weapon);
	Mechanist_ClearJetpackStun(client);
	EmitSoundToAll(MECHANIST_JETPACK_SOUND, client, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, 0.5);

	ApplyTempAttrib(weapon, 107, LastMann ? 2.25 : 2.0, 2.5);
	ApplyTempAttrib(weapon, Attrib_TauntRangeValue, 600.0, 2.5);

	DataPack pack;
	CreateDataTimer(0.25, Mechanist_JetpackTimer, pack, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(EntIndexToEntRef(weapon));
}

//Add some visual
static void Mechanist_StartJetpackVisual(int client, int weapon)
{
	float position[3];
	GetClientAbsOrigin(client, position);

	for (int side = 0; side < 2; side++)
	{
		int particle = ParticleEffectAt(position, "rocketpack_exhaust", 0.0);

		if (particle == -1)
		{
			LogError("Mechanist: failed to create jetpack exhaust.");
			continue;
		}

		SetParent(client, particle);

		float offset[3];
		offset[0] = -8.0;
		offset[1] = side == 0 ? -10.0 : 10.0;
		offset[2] = 5.0;
		SDKCall_SetLocalOrigin(particle, offset);

		Mechanist_TrackAbilityVisual(client, weapon, particle, false);
	}
}

//begone with your chuddy stuns
void Mechanist_ClearJetpackStun(int client)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client) || !Mechanist_IsEquipped(client))
		return;

	if (g_MechanistJetpackUntil[client] <= GetGameTime())
		return;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");

	if (weapon <= MaxClients || !IsValidEntity(weapon) || EntityFuncAttack[weapon] != Mechanist_WrenchAttack)
		return;

	if (TF2_IsPlayerInCondition(client, TFCond_Dazed))
		TF2_RemoveCondition(client, TFCond_Dazed);
}

public Action Mechanist_JetpackTimer(Handle timer, DataPack pack)
{
	pack.Reset();

	int client = GetClientOfUserId(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());

	if (!IsValidClient(client) || !IsPlayerAlive(client) || !Mechanist_IsEquipped(client) || weapon == INVALID_ENT_REFERENCE || !IsValidCurrentWeapon(client, weapon) || GetGameTime() >= g_MechanistJetpackUntil[client])
		return Plugin_Stop;

	//Piss enemies the fuck off
	Enmity_AddRelativeInRadius(client, 600.0, 500.0, true);

	if (g_MechanistJetpackSpoken[client])
		return Plugin_Continue;

	float playerPos[3], enemyPos[3];
	GetClientAbsOrigin(client, playerPos);

	int chosen = -1;

	for (int i = 0; i < i_MaxcountNpcTotal; i++)
	{
		int enemy = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);

		if (enemy <= MaxClients || !IsValidEntity(enemy) || !IsValidEnemy(client, enemy))
			continue;

		GetEntPropVector(enemy, Prop_Data, "m_vecAbsOrigin", enemyPos);

		if (GetVectorDistance(playerPos, enemyPos, true) > 250.0 * 250.0)
			continue;

		int specific = Mechanist_FindRaidTaunt(enemy);

		if (specific != -1 || b_thisNpcIsARaid[enemy])
		{
			chosen = enemy;
			break;
		}

		if (chosen == -1)
			chosen = enemy;
	}

	if (chosen != -1)
	{
		Mechanist_PrintJetpackTaunt(client, chosen);
		g_MechanistJetpackSpoken[client] = true;
	}

	return Plugin_Continue;
}

//this'll be used for the very very short bot buff
float Mechanist_AcceleratedThinkingRemaining(int client)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client) || !Mechanist_IsEquipped(client))
		return 0.0;

	float remaining = g_MechanistJetpackUntil[client] - GetGameTime();

	if (remaining <= 0.0)
		return 0.0;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");

	if (weapon <= MaxClients || !IsValidEntity(weapon) || EntityFuncAttack[weapon] != Mechanist_WrenchAttack)
		return 0.0;

	return remaining;
}

public void Mechanist_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int zr_custom_damage)
{
	if (!Mechanist_IsEquipped(attacker))
		return;

	damage *= Mechanist_GetDamageMultiplier(attacker);

	if (!CheckInHud() && damage > 0.0 && inflictor == attacker && victim > MaxClients && victim < MAXENTITIES && IsValidEntity(victim) && b_ThisWasAnNpc[victim] && IsValidEnemy(attacker, victim))
		g_MechanistScrap[attacker] += (Mechanist_GetScrapPerHit(attacker) + Rogue_Barracks_BonusSupply()) * (b_thisNpcIsARaid[victim] ? 2 : 1);
}

int Mechanist_GetTier(int client)
{
	if (!IsValidClient(client))
		return 0;

	Mechanist_EnsureStateOwner(client);
	return g_MechanistTier[client];
}

int Mechanist_GetScrap(int client)
{
	if (!IsValidClient(client))
		return 0;

	Mechanist_EnsureStateOwner(client);
	return g_MechanistScrap[client];
}

int Mechanist_GetScrapPerHit(int client)
{
	int tier = Mechanist_GetTier(client);

	if (tier >= 9)
		return 6;

	if (tier >= 8)
		return 5;

	if (tier >= 6)
		return 4;

	if (tier >= 4)
		return 3;

	if (tier >= 3)
	if (Mechanist_GetTier(client) >= 2)
		return 2;

	return 1;
}

float Mechanist_GetDamageMultiplier(int client)
{
	return 1.0 + (0.15 * Mechanist_GetTier(client));
}

float Mechanist_GetRobotDamageMultiplier(int tier)
{
	return 1.0 + (4.0 * float(tier) / 6.0);
}

bool Mechanist_TrySpendScrap(int client, int amount)
{
	if (!IsValidClient(client) || amount < 0)
		return false;

	Mechanist_EnsureStateOwner(client);

	if (g_MechanistScrap[client] < amount)
		return false;

	g_MechanistScrap[client] -= amount;
	return true;
}

public void Mechanist_OpenWorkbench(int client, int weapon, bool crit, int slot)
{
	if (!IsValidClient(client) || !IsPlayerAlive(client))
		return;

	int building = EntRefToEntIndex(Building_Mounted[client]);

	if (!Mechanist_IsWorkbench(building))
		building = GetClientPointVisible(client, 150.0, false, false, _, 1);

	if (Mechanist_IsWorkbench(building))
		MechanistWorkbench_OpenMenu(client, building);
	else
		PrintHintText(client, "Aim at your Workbench or mount it to build robots.");
}

bool Mechanist_IsWorkbench(int entity)
{
	if (!IsValidEntity(entity))
		return false;

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));
	return StrEqual(plugin, "obj_workbench");
}

public void Mechanist_WrenchAttack(int client, int weapon, bool &result, int slot)
{
	if (GetClientButtons(client) & IN_DUCK)
		Mechanist_TryJetpack(client, weapon);

	DataPack pack = new DataPack();
	pack.WriteCell(GetClientUserId(client));
	pack.WriteCell(EntIndexToEntRef(weapon));
	RequestFrames(Mechanist_WrenchAttackInternal, 12, pack);

	if (IsPlayerCarringObject(client))
		Pickup_Building_M2(client, weapon, false);
}

public void Mechanist_WrenchAttackInternal(DataPack pack)
{
	pack.Reset();

	int client = GetClientOfUserId(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	delete pack;

	if (!client || weapon == -1 || !IsValidCurrentWeapon(client, weapon))
		return;

	Handle swingTrace;
	float swingForward[3];

	//Unlike the building-repair trace, this trace includes allied NPCs
	Allowbuildings_BulletAndMeleeTraceAllyLogic(false);
	DoSwingTrace_Custom(swingTrace, client, swingForward, _, true);

	int target = TR_GetEntityIndex(swingTrace);
	delete swingTrace;

	if (MechanistRobotBase_IsOwnedRobot(client, target))
	{
		int health = GetEntProp(target, Prop_Data, "m_iHealth");
		int maxHealth = ReturnEntityMaxHealth(target);

		if (health >= maxHealth)
		{
			PrintHintText(client, "This robot is already at full health.");
			return;
		}

		int tier = Mechanist_GetTier(client);
		int metalCost = 25;
		int repairHealth = 100;

		if (tier > 0)
		{
			metalCost = 50 * tier;
			repairHealth = 100 + 150 * (tier - 1);
		}

		int metal = GetAmmo(client, Ammo_Metal);

		if (metal < metalCost)
		{
			PrintHintText(client, "You need %d metal to repair this robot.", metalCost);
			return;
		}

		int healed = HealEntityGlobal(client, target, float(repairHealth), 1.0, 0.0, HEAL_NO_RULES, repairHealth);

		if (healed > 0)
		{
			SetAmmo(client, Ammo_Metal, metal - metalCost);
			CurrentAmmo[client][Ammo_Metal] = GetAmmo(client, Ammo_Metal);

			EmitSoundToAll("weapons/wrench_hit_build_success1.wav", client);
			PrintHintText(client, "Repaired robot: +%d health, -%d metal.", healed, metalCost);
		}
		else
		{
			PrintHintText(client, "This robot could not be repaired.");
		}

		return;
	}

	//Preserve repair behavior
	DataPack buildingPack = new DataPack();
	buildingPack.WriteCell(GetClientUserId(client));
	buildingPack.WriteCell(EntIndexToEntRef(weapon));
	Wrench_Hit_Repair_ReplacementInternal(buildingPack);
}

static void Mechanist_FormatCooldown(float remaining, char[] text, int length)
{
	if (remaining <= 0.0)
		strcopy(text, length, "READY");
	else
		Format(text, length, "%.1fs", remaining);
}

bool Mechanist_AppendMainHud(int client, int weapon, char[] buffer, int length)
{
	if (!Mechanist_IsEquipped(client) || weapon <= MaxClients || !IsValidEntity(weapon) || EntityFuncAttack[weapon] != Mechanist_WrenchAttack)
		return false;

	Mechanist_EnsureStateOwner(client);
	float now = GetGameTime();

	char shield[24], jetpack[24];

	if (g_MechanistShieldUntil[client] > now)
		strcopy(shield, sizeof(shield), "ACTIVE");
	else
		Mechanist_FormatCooldown(g_MechanistShieldCooldown[client] - now, shield, sizeof(shield));

	Mechanist_FormatCooldown(g_MechanistJetpackCooldown[client] - now, jetpack, sizeof(jetpack));

	int tier = Mechanist_GetTier(client);

	for (int robot = 0; robot < MechanistRobot_Count; robot++)
	{
		char status[24];

		if (tier < robot + 1)
			strcopy(status, sizeof(status), "LOCKED");
		else
			Mechanist_FormatCooldown(Mechanist_GetSummonCooldown(client, robot), status, sizeof(status));
	}

	Format(buffer, length, "%s%s[M1+E Shield: %s] [CROUCH+M1 Jetpack: %s]", buffer, buffer[0] ? "\n" : "", shield, jetpack);
	return true;
}

static int Mechanist_GetRobotDamageOwner(int attacker, int inflictor)
{
	int candidates[3];
	candidates[0] = attacker;
	candidates[1] = inflictor;
	candidates[2] = -1;

	if (inflictor > MaxClients && inflictor < MAXENTITIES && IsValidEntity(inflictor) && HasEntProp(inflictor, Prop_Send, "m_hOwnerEntity"))
		candidates[2] = GetEntPropEnt(inflictor, Prop_Send, "m_hOwnerEntity");

	for (int i = 0; i < sizeof(candidates); i++)
	{
		int robot = candidates[i];

		if (robot <= MaxClients || robot >= MAXENTITIES || !IsValidEntity(robot))
			continue;

		char plugin[64];
		NPC_GetPluginById(i_NpcInternalId[robot], plugin, sizeof(plugin));

		if (StrContains(plugin, "npc_mechanist_", false) != 0)
			continue;

		int owner = MechanistRobotBase_GetOwnerClient(robot);

		if (Mechanist_IsEquipped(owner))
			return owner;
	}

	return 0;
}

void Mechanist_OnRobotRaidDamage(int victim, int attacker, int inflictor, float damage)
{
	if (CheckInHud() || damage <= 0.0 || victim <= MaxClients || victim >= MAXENTITIES || !IsValidEntity(victim) || !b_thisNpcIsARaid[victim])
		return;

	int owner = Mechanist_GetRobotDamageOwner(attacker, inflictor);

	if (owner == 0 || GetTeam(owner) == GetTeam(victim))
		return;

	Mechanist_EnsureStateOwner(owner);
}

int Mechanist_GetPriorityHudRobot(int client)
{
	if (!Mechanist_IsEquipped(client) || !IsPlayerAlive(client))
		return -1;

	int aimed = GetClientPointVisible(client, 1200.0, false);

	if (MechanistRobotBase_IsOwnedRobot(client, aimed))
		return aimed;

	int selected = -1;
	float lowestFraction = 2.0;

	for (int i = 0; i < i_MaxcountNpcTotal; i++)
	{
		int robot = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);

		if (!MechanistRobotBase_IsOwnedRobot(client, robot))
			continue;

		int maxHealth = ReturnEntityMaxHealth(robot);

		if (maxHealth <= 0)
			continue;

		float fraction = float(GetEntProp(robot, Prop_Data, "m_iHealth")) / float(maxHealth);

		if (fraction < lowestFraction)
		{
			lowestFraction = fraction;
			selected = robot;
		}
	}

	return selected;
}

public Action Mechanist_PassiveTimer(Handle timer)
{
	float now = GetGameTime();

	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || !IsPlayerAlive(client) || dieingstate[client] > 0 || !Mechanist_IsEquipped(client))
		{
			g_MechanistNextPassiveScrap[client] = 0.0;
			continue;
		}

		Mechanist_EnsureStateOwner(client);

		if (!LastMann)
		{
			g_MechanistNextPassiveScrap[client] = 0.0;
		}
		else if (g_MechanistNextPassiveScrap[client] == 0.0)
		{
			g_MechanistNextPassiveScrap[client] = now + 1.0;
		}
		else if (now >= g_MechanistNextPassiveScrap[client])
		{
			g_MechanistScrap[client]++;
			g_MechanistNextPassiveScrap[client] = now + 1.0;
		}

		int robot = Mechanist_GetPriorityHudRobot(client);
		int raid = EntRefToEntIndex(RaidBossActive);
		
		if (IsValidEntity(raid))
		{
			if (robot != -1 && !SkillTree_InMenu(client))
			{
				i_HudVictimToDisplay[client] = EntIndexToEntRef(robot);
				b_DisplayDamageHud[client][0] = true;
			}
		}
		else
		{
			int current = EntRefToEntIndex(i_HudVictimToDisplay[client]);
		
			if (MechanistRobotBase_IsOwnedRobot(client, current))
			{
				i_HudVictimToDisplay[client] = INVALID_ENT_REFERENCE;
				b_DisplayDamageHud[client][0] = false;
				f_RepeatShowHudFor[client] = 0.0;
			}
		
			if (robot != -1 && !SkillTree_InMenu(client))
				Mechanist_DisplayRobotHealth(client, robot);
		}
	}

	return Plugin_Continue;
}