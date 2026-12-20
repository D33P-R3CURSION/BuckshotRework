class X2Effect_BuckshotCoverType extends X2Effect_Persistent config(Game);

var config float DAMAGE_HALFCOVERTMODIFIER;
var config float DAMAGE_FULLCOVERTMODIFIER;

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
	local GameRulesCache_VisibilityInfo VisInfo;
	local ECoverType CoverType;
	local int HistoryIndex, DamageModifier;
	local bool bUnderbarrelShotgunAttack;

	if (!class'XComGameStateContext_Ability'.static.IsHitResultHit(AppliedData.AbilityResultContext.HitResult) ||
		AppliedData.AbilityResultContext.HitResult == eHit_Crit)
		return 0;

	History = `XCOMHISTORY;
	HistoryIndex = History.GetCurrentHistoryIndex();
	TargetUnit = XComGameState_Unit(History.GetGameStateForObjectID(AppliedData.AbilityInputContext.PrimaryTarget.ObjectID));
	WeaponState = XComGameState_Item(History.GetGameStateForObjectID(AppliedData.ItemStateObjectRef.ObjectID));

	if (TargetUnit == none || WeaponState == none || !TargetUnit.GetMyTemplate().bCanTakeCover)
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

	`TACTICALRULES.VisibilityMgr.GetVisibilityInfo(Attacker.ObjectID, TargetUnit.ObjectID, VisInfo, HistoryIndex);
	CoverType = VisInfo.TargetCover;

	if (CoverType == CT_MidLevel)
		DamageModifier = int(CurrentDamage * DAMAGE_HALFCOVERTMODIFIER) * -1;
	else if (CoverType == CT_Standing)
		DamageModifier = int(CurrentDamage * DAMAGE_FULLCOVERTMODIFIER) * -1;
	else
		return 0;

	if (CurrentDamage + DamageModifier > 0)
		return DamageModifier;

	return 0;
}

static function bool IsUnderbarrelShotgunAbility(name AbilityName)
{
	return AbilityName == 'Fire_UBS_Conv' || AbilityName == 'Fire_UBS_Mag' || AbilityName == 'Fire_UBS_Beam';
}
