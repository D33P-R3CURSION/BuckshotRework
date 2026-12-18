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
}

static function AddBuckshotFalloffToWeapon(X2WeaponTemplate WeaponTemplate)
{
	if (WeaponTemplate == none)
		return;

	if (WeaponTemplate.WeaponCat != 'shotgun' && WeaponTemplate.WeaponCat != 'SawedOffShotgun')
		return;

	if (WeaponTemplate.WeaponCat == 'SawedOffShotgun')
	{
		ApplySawedOffBaseDamage(WeaponTemplate);
		if (WeaponTemplate.Abilities.Find('SawedOffShotgunDamageModifierCovertype') == INDEX_NONE)
			WeaponTemplate.Abilities.AddItem('SawedOffShotgunDamageModifierCovertype');
	}

	if (WeaponTemplate.Abilities.Find('BuckshotDamageFalloff') == INDEX_NONE)
		WeaponTemplate.Abilities.AddItem('BuckshotDamageFalloff');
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
