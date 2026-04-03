/*
==============================================================================
STOMP KILL

When the player walks into a fully-shrunk (50%) monster, it is instantly
killed: no death animation, just a flat corpse, lots of blood, and a stomp
sound.

Forward declarations needed because monster files load after shrinkgun.qc.
==============================================================================
*/

void() army_die10;
void() demon1_die9;
void() dog_die9;
void() knight_die10;
void() ogre_die14;
void() sham_death11;
void() wiz_death8;
void() zombie_paine1;

void() monster_stomp_touch =
{
	if (!(other.flags & FL_CLIENT))
		return;		// only player can stomp
	if (self.health <= 0)
		return;		// already dead (prevent re-entry)

	// Mark dead immediately so re-touching does nothing
	self.health = -99;

	// Stomp sound
	sound (self, CHAN_BODY, "blob/land1.wav", 1, ATTN_NORM);

	// LOTS of blood — particles in all directions
	particle (self.origin, '0 0 500', 73, 500);
	particle (self.origin, '300 0 200', 73, 300);
	particle (self.origin, '-300 0 200', 73, 300);
	particle (self.origin, '0 300 200', 73, 300);
	particle (self.origin, '0 -300 200', 73, 300);
	particle (self.origin, '200 200 300', 73, 200);
	particle (self.origin, '-200 200 300', 73, 200);
	particle (self.origin, '200 -200 300', 73, 200);
	particle (self.origin, '-200 -200 300', 73, 200);
	particle (self.origin, '400 0 0', 73, 200);
	particle (self.origin, '-400 0 0', 73, 200);
	particle (self.origin, '0 400 0', 73, 200);
	particle (self.origin, '0 -400 0', 73, 200);

	// Jump to the last death frame so the corpse looks like it's on the ground.
	// Each of these sets self.frame, self.think, and self.nextthink — we then
	// immediately override think/nextthink to freeze the animation there.
	if (self.classname == "monster_army")        army_die10 ();
	else if (self.classname == "monster_demon1") demon1_die9 ();
	else if (self.classname == "monster_dog")    dog_die9 ();
	else if (self.classname == "monster_knight") knight_die10 ();
	else if (self.classname == "monster_ogre")   ogre_die14 ();
	else if (self.classname == "monster_shambler") sham_death11 ();
	else if (self.classname == "monster_wizard") wiz_death8 ();
	else if (self.classname == "monster_zombie")
	{
		zombie_paine1 ();
		self.angles_x = -90;	// tilt onto back — zombie has no lying-flat death anim
		setsize (self, '-8 -8 -1', '8 8 16');	// flatten hull so droptofloor lands origin at floor
	}


	// Drop to ground before freezing — handles monsters killed mid-air.
	// droptofloor() needs a solid hull to trace against, so we call it
	// while still SOLID_SLIDEBOX, then switch to SOLID_NOT afterwards.
	self.velocity = '0 0 0';
	droptofloor();

	// Freeze: override whatever the frame function scheduled
	self.takedamage = DAMAGE_NO;
	self.solid = SOLID_NOT;
	self.movetype = MOVETYPE_NONE;
	self.deadflag = DEAD_DEAD;
	self.think = SUB_Null;
	self.nextthink = -1;
	self.touch = SUB_Null;
};

/*
==============================================================================
SHRINK GUN

When a shrinkable monster (shrink_size > 0) is hit by a nail (spike):
- shrink_size decrements by 2 each hit (minimum 50)
- model and hitbox only update when shrink_size crosses a multiple of 10
  e.g. 100->98->96->94->92->90 (model swaps at 90), 90->88->...->80 (swaps at 80)
- nails deal 0 HP damage to shrinkable monsters (handled in combat.qc)
==============================================================================
*/

void(entity targ) ShrinkEnemy =
{
	local float factor;
	local vector base_min, base_max;

	if (targ.shrink_size <= 0)
		return;		// not a shrinkable monster
	if (targ.shrink_size <= 50)
		return;		// already at minimum size

	targ.shrink_size = targ.shrink_size - 10;

	// Only swap model and resize hitbox at multiples of 10 (90, 80, 70, 60, 50)
	if (floor(targ.shrink_size * 0.1) * 10 != targ.shrink_size)
		return;

	factor = targ.shrink_size * 0.01;

	// Swap to the appropriately scaled model
	if (targ.classname == "monster_army")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/soldier_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/soldier_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/soldier_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/soldier_60.mdl");
		else setmodel (targ, "progs/soldier_50.mdl");
	}
	else if (targ.classname == "monster_dog")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/dog_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/dog_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/dog_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/dog_60.mdl");
		else setmodel (targ, "progs/dog_50.mdl");
	}
	else if (targ.classname == "monster_zombie")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/zombie_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/zombie_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/zombie_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/zombie_60.mdl");
		else setmodel (targ, "progs/zombie_50.mdl");
	}
	else if (targ.classname == "monster_ogre")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/ogre_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/ogre_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/ogre_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/ogre_60.mdl");
		else setmodel (targ, "progs/ogre_50.mdl");
	}
	else if (targ.classname == "monster_wizard")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/wizard_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/wizard_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/wizard_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/wizard_60.mdl");
		else setmodel (targ, "progs/wizard_50.mdl");
	}
	else if (targ.classname == "monster_shambler")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/shambler_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/shambler_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/shambler_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/shambler_60.mdl");
		else setmodel (targ, "progs/shambler_50.mdl");
	}
	else if (targ.classname == "monster_knight")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/knight_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/knight_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/knight_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/knight_60.mdl");
		else setmodel (targ, "progs/knight_50.mdl");
	}
	else if (targ.classname == "monster_demon1")
	{
		if (targ.shrink_size == 90) setmodel (targ, "progs/demon_90.mdl");
		else if (targ.shrink_size == 80) setmodel (targ, "progs/demon_80.mdl");
		else if (targ.shrink_size == 70) setmodel (targ, "progs/demon_70.mdl");
		else if (targ.shrink_size == 60) setmodel (targ, "progs/demon_60.mdl");
		else setmodel (targ, "progs/demon_50.mdl");
	}

	// Scale the hitbox proportionally so smaller monsters are harder to hit.
	// Dog has its own unique hull size; ogre/shambler/demon use the large hull;
	// everyone else uses the standard small hull.
	if (targ.classname == "monster_dog")
	{
		base_min = '-32 -32 -24';
		base_max = '32 32 40';
	}
	else if (targ.classname == "monster_ogre"
		|| targ.classname == "monster_shambler"
		|| targ.classname == "monster_demon1")
	{
		base_min = '-32 -32 -24';
		base_max = '32 32 64';
	}
	else
	{
		base_min = '-16 -16 -24';
		base_max = '16 16 40';
	}
	setsize (targ, base_min * factor, base_max * factor);

	// At minimum size the monster can be stomped by walking into it
	if (targ.shrink_size == 50)
		targ.touch = monster_stomp_touch;
};
