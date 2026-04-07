Undefined = {0}

Essences = { 235}

Class = { 17, 26, 19, 22, 4, 48, 288, 106, 13,               111, 105, 171, 179, 187, 14, 163 }

Barter = { 178}

Reputation = {89}

Kinship = {43}

Festival = { 205 }

Decoration = { 87, 86, 21, 88, 85, 98, 83, 99, 82 , 84, 285, 291}

Consumable = {28, 55, 57, 189, 190}

Cosmetic = { 192, 183, 185, 180, 182, 184, 96, 181, 97, 253 }

Weapon = {46, 30, 12, 36, 29, 42, 44, 110, 24, 34, 1, 40, 10, 290 }

Trophy = { 172, 170, 47, 287}

Task = {207}

Quest = { 27, }

LI = { 194, 108, 176, 166, 168, 206, 107, 193, 167, 51, 233}

Armour = { 7, 15, 23, 3, 6, 33, 5, 18, 45 }

Instrument = { 11, }

Healing = {25, }

Fishing = {100, 101, 102, 103}

CraftingMaterials = {56, 38, 188, 35, 32}

ClassItems = {  }

Skirmish = {177}

Jewelry = { 49}

Travel = {191, 175, 186}

Deconstructable = {109}

Lootbox = {251}

Miscellaneous = {31, 52, 91, 53, 2, 104, 9, 164, 279}

Social = {174, 41, 54, 173, 39}

Useables = {37, 50, 16, 20, 8}

CraftingScrolls = {120, 64, 145, 134, 113, 148, 167, 61, 131, 149, 119, 129, 115, 125, 143, 158, 198, 118, 156, 137, 58, 123, 142, 199, 136, 152, 196, 204, 127, 202, 162, 135, 139, 197, 201, 200, 203,
66, 144, 114, 126, 153, 147, 155, 138, 141, 63, 130, 124, 128, 150, 159, 161, 62, 117, 151, 65, 59, 60, 133, 146, 160, 157, 195, 132, 121, 154, 140, 116, 122 }

HealthPots = {292}

ItemGroups = {
    ["Crafting Scrolls"] = CraftingScrolls,
    ["Travel"] = Travel,
    ["Jewelry"] = Jewelry,
    ["Skirmish"] = Skirmish,
    ["Class Items"] = ClassItems,
    ["Crafting"] = CraftingMaterials,
    ["Fishing"] = Fishing,
    ["Healing"] = Healing,
    ["Instruments"] = Instrument,
    ["Armour"] = Armour,
    ["Legendary Items"] = LI,
    ["Quest Items"] = Quest,
    ["Trophy"] = Trophy,
    ["Weapons"] = Weapon,
    ["Cosmetics"] = Cosmetic,
    ["Consumables"] = Consumable,
    ["Decorations"] = Decoration,
    ["Festival"] = Festival,
    ["Kinship"] = Kinship,
    ["Reputation"] = Reputation,
    ["Barter"] = Barter,
    ["Class"] = Class,
    ["Essences"] = Essences,
    ["Deconstructable"] = Deconstructable,
    ["Miscellaneous"] = Miscellaneous,
    ["Lootbox"] = Lootbox,
    ["Social"] = Social,
    ["Useables"] = Useables,
    ["Task"] = Task,
    ["Potions"] = HealthPots,
    ["Undefined"] = Undefined,
}

ItemLUT = {}
for key, value in pairs(ItemGroups) do
    if key  then 
        for key2, value2 in pairs(value) do
            ItemLUT[value2] = key
        end
    end
end
--[[


Social174
Dye41
Thrown54
Special173
Clothing39

Tool32

Component37
Device50
Effect16
Trap20
Mounts8

Key31
Book52
Implement91
NonInventory53
Treasure2
Orb104
Pennant9
Misc164

Effect16 pipeweed
Device50 specimen jar / prized mailbag

Undefined0








290 battlegauntlets?

ApprenticeWoodworkScroll67
CosmeticClass192
NonInventory53
Spear46
ApprenticeFarmerScroll61
FloorDecoration86
Mace30
SpecialTrophy172
Quest27
SupremeFarmerScroll131
LegendaryWeaponUnslotRelics194
Head7
ArtisanMetalworkScroll149
Decoration21
Guardian26
Social174
MasterWeaponsmithScroll119
MasterFarmerScroll129
Instrument11
Axe12
ArtisanCookScroll115
CosmeticHead183
WallDecoration88
Key31
MasterTailorScroll125
CraftingTrophy170
JourneymanJewellerScroll143
ArtisanWeaponsmithScroll158
Loremaster19
Healing25
Book52
FishingBait100
FurnitureDecoration85
WestfoldWeaponsmithScroll198
SpecialDecoration98
MasterWoodworkScroll118
MasterJewellerScroll156
MasterProspectingScroll137
Implement91
ApprenticeTailorScroll58
CosmeticLegs185
Champion22
Tool32
Travel191
CosmeticFeet180
SupremeWoodworkScroll123
CosmeticChest182
Resource56
SurfacePaintDecoration83
Scroll57
ArtisanScholarScroll142
WestfoldTailorScroll199
GuardianBelt111
Halberd36
Device50
LegendaryWeaponReset108
ArtisanProspectingScroll136
Mounts8
Crossbow29
ExpertWoodworkScroll152
Dye41
Legs15
WestfoldJewellerScroll196
WestfoldScholarScroll204
ExpertForestryScroll127
Component37
Treasure2
WestfoldProspectingScroll202
JourneymanFarmerScroll162
ExpertProspectingScroll135
JourneymanScholarScroll139
WestfoldWoodworkScroll197
WestfoldForestryScroll201
WestfoldFarmerScroll200
WestfoldCookScroll203
CosmeticHands184
Weapon42
CeilingDecoration99
Ingredient38
ApprenticeWeaponsmithScroll66
Feet23
Chest3
Warden105
Potion28
ExpertMetalworkScroll144
ExpertCookScroll114
ArtisanFarmerScroll126
Perk189
LegendaryWeaponIncreaseItemLevel176
ExpertWeaponsmithScroll153
Festival205
JourneymanWoodworkScroll147
JourneymanTailorScroll155
Trap20
Sword44
SupremeProspectingScroll138
Tome190
JourneymanMetalworkScroll141
ApprenticeForestryScroll63
ArtisanForestryScroll130
Minstrel4
Orb104
Barter178
Thrown54
SupremeWeaponsmithScroll124
Map175
SupremeTailorScroll128
SupremeScholarScroll150
Effect16
LegendaryWeaponReplaceLegacy166
LegendaryWeaponUpgradeLegacy168
LoremasterFood171
Javelin110
Hammer24
LegendaryWeaponAddLegacy206
CosmeticHeld96
SupremeMetalworkScroll159
SupremeJewellerScroll161
ApprenticeScholarScroll62
Pennant9
OptionalIngredient188
SupremeCookScroll117
Staff34
Shoulders6
LegendaryWeaponExperience107
Skirmish177
Special173
Shieldspike179
ArtisanJewellerScroll151
Shield33
ApprenticeCookScroll65
LegendaryWeaponLegacyReveal193
ApprenticeJewellerScroll59
Horn187
KinshipCharter43
Bow1
ApprenticeProspectingScroll60
Burglar48
CosmeticShoulders181
Reputation89
Relic51
SupremeForestryScroll133
Oil14
ExpertJewellerScroll146
FishingPole103
ExpertTailorScroll160
Club40
Misc164
Crafting35
Hands5
MinstrelBook163
LegendaryWeaponIncreaseMaxLevel167
Food55
ArtisanWoodworkScroll157
FishingOther101
WestfoldMetalworkScroll195
MusicDecoration82
Brawler288
CosmeticBack97
MasterForestryScroll132
ExpertFarmerScroll121
Fish102
Clothing39
MasterMetalworkScroll154
Dagger10
Armor18
ExpertScholarScroll140
Jewelry49
Runekeeper106
Deconstructable109
MasterCookScroll116
Captain13
JourneymanForestryScroll122
Back45
TrophyDecoration84
Undefined0
Trophy47


JourneymanWeaponsmithScroll148
JourneymanCookScroll113
JourneymanProspectingScroll134
Hunter17
MasterScholarScroll145
ArtisanTailorScroll120

]]




