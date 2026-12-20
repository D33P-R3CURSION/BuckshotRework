class X2Effect_BuckshotDamageFalloff extends X2Effect_Persistent config(Game);

/// <summary>
/// Fraction of the shot's current damage removed at each tile distance.
/// </summary>
var config array<float> DamageFalloff;

function int GetAttackingDamageModifier(
	XComGameState_Effect EffectState,
	XComGameState_Unit Attacker,
	Damageable TargetDamageable,
	XComGameState_Ability AbilityState,
	const out EffectAppliedData AppliedData,
	const int CurrentDamage,
	optional XComGameState NewGameState)
{
	local XComGameStateHistory History;
	local XComGameState_Unit TargetUnit;
	local XComGameState_Item WeaponState;
	local X2WeaponTemplate WeaponTemplate;
	local int Tiles, FalloffIndex, DamageReduction;
	local bool bUnderbarrelShotgunAttack;

	if (DamageFalloff.Length == 0 || CurrentDamage <= 1)
		return 0;

	if (!class'XComGameStateContext_Ability'.static.IsHitResultHit(AppliedData.AbilityResultContext.HitResult))
		return 0;

	History = `XCOMHISTORY;
	TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(AppliedData.AbilityInputContext.PrimaryTarget.ObjectID));
	WeaponState = XComGameState_Item(History.GetGameStateForObjectID(AppliedData.ItemStateObjectRef.ObjectID));

	if (TargetUnit == none || WeaponState == none)
		return 0;

	bUnderbarrelShotgunAttack = IsUnderbarrelShotgunAbility(AbilityState.GetMyTemplateName());
	if (!bUnderbarrelShotgunAttack)
	{
		if (AbilityState.SourceWeapon.ObjectID != EffectState.ApplyEffectParameters.ItemStateObjectRef.ObjectID)
			return 0;

		WeaponTemplate = X2WeaponTemplate(WeaponState.GetMyTemplate());
		if (WeaponTemplate == none || (WeaponTemplate.WeaponCat != 'shotgun' && WeaponTemplate.WeaponCat != 'SawedOffShotgun'))
			return 0;
	}

	Tiles = Attacker.TileDistanceBetween(TargetUnit);
	FalloffIndex = Tiles;
	if (FalloffIndex < 0)
		FalloffIndex = 0;
	if (FalloffIndex >= DamageFalloff.Length)
		FalloffIndex = DamageFalloff.Length - 1;
	DamageReduction = int(CurrentDamage * DamageFalloff[FalloffIndex]);

	// Keep the attack's minimum damage at one.
	if (DamageReduction >= CurrentDamage)
		DamageReduction = CurrentDamage - 1;

	return -DamageReduction;
}

static function bool IsUnderbarrelShotgunAbility(name AbilityName)
{
	return AbilityName == 'Fire_UBS_Conv' || AbilityName == 'Fire_UBS_Mag' || AbilityName == 'Fire_UBS_Beam';
}
