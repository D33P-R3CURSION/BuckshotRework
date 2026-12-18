class X2Ability_BuckshotRework extends X2Ability;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(BuckshotDamageFalloff());
	Templates.AddItem(SawedOffShotgunDamageModifierCovertype());
	return Templates;
}

static function X2AbilityTemplate BuckshotDamageFalloff()
{
	local X2AbilityTemplate Template;
	local X2Effect_BuckshotDamageFalloff DamageEffect;

	Template = PurePassive('BuckshotDamageFalloff', "", false, 'eAbilitySource_Perk', false);
	DamageEffect = new class'X2Effect_BuckshotDamageFalloff';
	DamageEffect.BuildPersistentEffect(1, true, true, false, eGameRule_TacticalGameStart);
	Template.AddTargetEffect(DamageEffect);
	Template.bDisplayInUITacticalText = false;
	Template.bDisplayInUITooltip = false;

	return Template;
}

static function X2AbilityTemplate SawedOffShotgunDamageModifierCovertype()
{
	local X2AbilityTemplate Template;
	local X2Effect_BuckshotCoverType DamageEffect;

	Template = PurePassive('SawedOffShotgunDamageModifierCovertype', "", false, 'eAbilitySource_Perk', false);
	DamageEffect = new class'X2Effect_BuckshotCoverType';
	DamageEffect.BuildPersistentEffect(1, true, true, false, eGameRule_TacticalGameStart);
	Template.AddTargetEffect(DamageEffect);
	Template.bDisplayInUITacticalText = false;
	Template.bDisplayInUITooltip = false;

	return Template;
}
