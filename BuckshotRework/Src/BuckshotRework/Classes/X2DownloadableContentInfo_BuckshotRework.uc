//---------------------------------------------------------------------------------------
//  FILE:   XComDownloadableContentInfo_BuckshotRework.uc                                    
//           
//	Use the X2DownloadableContentInfo class to specify unique mod behavior when the 
//  player creates a new campaign or loads a saved game.
//  
//---------------------------------------------------------------------------------------
//  Copyright (c) 2016 Firaxis Games, Inc. All rights reserved.
//---------------------------------------------------------------------------------------

class X2DownloadableContentInfo_BuckshotRework extends X2DownloadableContentInfo config(Game);

var config WeaponDamageValue SawedOffCVBaseDamage;
var config WeaponDamageValue SawedOffMGBaseDamage;
var config WeaponDamageValue SawedOffBMBaseDamage;
var config int CritBonus;

/// <summary>
/// This method is run if the player loads a saved game that was created prior to this DLC / Mod being installed, and allows the 
/// DLC / Mod to perform custom processing in response. This will only be called once the first time a player loads a save that was
/// create without the content installed. Subsequent saves will record that the content was installed.
/// </summary>
static event OnLoadedSavedGame()
{}

/// <summary>
/// Called when the player starts a new campaign while this DLC / Mod is installed
/// </summary>
static event InstallNewCampaign(XComGameState StartState)
{}

/// <summary>
/// Add the range damage passive to every shotgun weapon template, including
/// difficulty variants and sawed-off shotguns supplied by other mods.
/// </summary>
static event OnPostTemplatesCreated()
{
	local X2ItemTemplateManager ItemTemplateManager;
	local array<name> TemplateNames;
	local array<X2DataTemplate> DifficultyVariants;
	local name TemplateName;
	local X2DataTemplate ItemTemplate;
	local X2WeaponTemplate WeaponTemplate;

	ItemTemplateManager = class'X2ItemTemplateManager'.static.GetItemTemplateManager();
	ItemTemplateManager.GetTemplateNames(TemplateNames);

	foreach TemplateNames(TemplateName)
	{
		DifficultyVariants.Length = 0;
		ItemTemplateManager.FindDataTemplateAllDifficulties(TemplateName, DifficultyVariants);

		foreach DifficultyVariants(ItemTemplate)
		{
			WeaponTemplate = X2WeaponTemplate(ItemTemplate);
			AddBuckshotFalloffToWeapon(WeaponTemplate);
		}

		WeaponTemplate = X2WeaponTemplate(ItemTemplateManager.FindItemTemplate(TemplateName));
		AddBuckshotFalloffToWeapon(WeaponTemplate);
	}

	PatchUnderbarrelShotguns(ItemTemplateManager);
}

static function AddBuckshotFalloffToWeapon(X2WeaponTemplate WeaponTemplate)
{
	if (WeaponTemplate == none)
		return;

	if (WeaponTemplate.WeaponCat != 'shotgun' && WeaponTemplate.WeaponCat != 'SawedOffShotgun')
		return;

	ApplySawedOffBaseDamage(WeaponTemplate);
	if (WeaponTemplate.Abilities.Find('DamageModifierCovertype') == INDEX_NONE)
		WeaponTemplate.Abilities.AddItem('DamageModifierCovertype');
	WeaponTemplate.CritChance += default.CritBonus;

	if (WeaponTemplate.Abilities.Find('BuckshotDamageFalloff') == INDEX_NONE)
		WeaponTemplate.Abilities.AddItem('BuckshotDamageFalloff');
}

static function PatchUnderbarrelShotguns(X2ItemTemplateManager ItemTemplateManager)
{
	local array<name> UpgradeNames, AbilityNames;
	local name TemplateName, AbilityName;
	local X2WeaponUpgradeTemplate UpgradeTemplate;
	local X2AbilityTemplateManager AbilityTemplateManager;
	local X2AbilityTemplate AbilityTemplate;
	local X2AbilityToHitCalc_StandardAim ToHitCalc;

	UpgradeNames.AddItem('UBS_Conv');
	UpgradeNames.AddItem('UBS_Mag');
	UpgradeNames.AddItem('UBS_Beam');

	foreach UpgradeNames(TemplateName)
	{
		UpgradeTemplate = X2WeaponUpgradeTemplate(ItemTemplateManager.FindItemTemplate(TemplateName));
		if (UpgradeTemplate == none)
			continue;

		if (UpgradeTemplate.BonusAbilities.Find('BuckshotDamageFalloff') == INDEX_NONE)
			UpgradeTemplate.BonusAbilities.AddItem('BuckshotDamageFalloff');
		if (UpgradeTemplate.BonusAbilities.Find('DamageModifierCovertype') == INDEX_NONE)
			UpgradeTemplate.BonusAbilities.AddItem('DamageModifierCovertype');
	}

	AbilityNames.AddItem('Fire_UBS_Conv');
	AbilityNames.AddItem('Fire_UBS_Mag');
	AbilityNames.AddItem('Fire_UBS_Beam');
	AbilityTemplateManager = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager();

	foreach AbilityNames(AbilityName)
	{
		AbilityTemplate = AbilityTemplateManager.FindAbilityTemplate(AbilityName);
		if (AbilityTemplate == none)
			continue;

		ToHitCalc = X2AbilityToHitCalc_StandardAim(AbilityTemplate.AbilityToHitCalc);
		if (ToHitCalc != none)
			ToHitCalc.BuiltInCritMod += default.CritBonus;
	}
}

static function ApplySawedOffBaseDamage(X2WeaponTemplate WeaponTemplate)
{
	local string TemplateName;

	TemplateName = string(WeaponTemplate.DataName);

	if (InStr(TemplateName, "CV",, true) != INDEX_NONE)
		WeaponTemplate.BaseDamage = default.SawedOffCVBaseDamage;
	else if (InStr(TemplateName, "MG",, true) != INDEX_NONE)
		WeaponTemplate.BaseDamage = default.SawedOffMGBaseDamage;
	else if (InStr(TemplateName, "BM",, true) != INDEX_NONE)
		WeaponTemplate.BaseDamage = default.SawedOffBMBaseDamage;
}
