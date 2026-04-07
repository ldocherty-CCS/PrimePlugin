function InstanceHub:GetQuestLines()
    self.questLines = {

        -- MM
        ["New Quest: Remmorchant, the Net of Darkness "] = 1,
        ["New Quest: Amdân Dammul, the Bloody Threshold "] = 7,
        ["New Quest: The Depths of Kidzul-kâlah "] = 9,
        ["New Quest: Shakalush, the Stair Battle "] = 10,
        ["New Quest: The Harrowing of Morgul"] = 11,
        ["New Quest: Bâr Nírnaeth, the Houses of Lamentation "] = 12,
        ["New Quest: Eithel Gwaur, the Filth-well "] = 13,
        ["New Quest: Gath Daeroval, the Shadow-roost "] = 14,
        ["New Quest: Ghashan-kútot, the Halls of Black Lore "] = 15,
        ["New Quest: Gorthad Nûr, the Deep-barrow "] = 16,
        ["New Quest: The Fallen Kings "] = 17,

        ["New Quest: Agoroth, the Narrowdelve "] = 32,
        ["New Quest: Woe of the Willow "] = 33,

        ["New Quest: Askâd-mazal, the Chamber of Shadows "] = 36,

        -- Mirkwood
        ["New Quest: Barad Guldur: The Deep Assault"] = 18,
        ["New Quest: Dark Deeds in Sammath Gûl"] = 19,
        ["New Quest: Strange Meat"] = 20,

        -- Moria
        ["New Quest: Challenge: Gurvand (Daily)"] = 21,
        ["New Quest: Challenge: General Talug (Daily)"] = 22,
        ["New Quest: Challenge: Hwandrin (Daily)"] = 23,
        ["New Quest: Challenge: Kranklûk (Daily)"] = 24,
        ["New Quest: Challenge: Igash (Daily)"] = 25,
        ["New Quest: Challenge: The Lost One (Daily)"] = 26,

        -- Garth Aragwen
        ["New Quest: Challenge: Grimbark"] = 27,
        ["New Quest: Challenge: Ivar"] = 28,
        ["New Quest: Challenge: Dúnlang"] = 29,   

        -- Filikul 30
        -- Vile maw 31

        -- Festival
        ["New Quest: Boss from the Vaults: Naruhel"] = 34,
        ["New Quest: Bee's Big Business"] = 35,

        -- ROots of fangorn
        ["New Quest: Instance: The Roots of Fangorn"] = 37,

        -- Fall of Khazad-Dum
        ["New Quest: The Fall of Khazad-dûm "] = 38,

        ["New Quest: Assault on Dhúrstrok "] = 39,
        ["New Quest: Den of Pughlak "] = 40,
        ["New Quest: Thikil-gundu, the Steel Keep"] = 41,
        ["New Quest: Caverns of Thrumfall "] = 42,
        ["New Quest: Glimmerdeep "] = 43,

        ["New Quest: Defenders of the Fortress"] = 44,
        ["New Quest: Uruk-necklaces"] = 45,

        --Annuminas
        ["New Quest: Glinghant Corrupted"] = 46,
        ["New Quest: End Dolvaethor's Menace"] = 47,
        ["New Quest: Balhest, Lord of Ost Elendil"] = 48,

        -- Barrows
        ["New Quest: Sambrog"] = 49,
        ["New Quest: Thadúr the Ravager"] = 50,
        ["New Quest: Gaerdring and Gaerthel"] = 51,
    
        -- Fornost
        ["New Quest: Raid: Spider Squasher"] = 52,
        ["New Quest: Raid: Giant-slayer"] = 53,
        ["New Quest: Raid: Drake-wrangler"] = 54,
        ["New Quest: Raid: Thorog Defeated"] = 55,

        ["New Quest: Adkhât-zahhar, the Houses of Rest "] = 56,
        
        ["New Quest: The Hiddenhoard of Abnankâra "] = 57,

        -- OD
        ["New Quest: Instance: The Lost Temple"] = 58,
        ["New Quest: Challenge: Toes in the Water"] = 59,
        ["New Quest: Challenge: The Power of Gortheron"] = 60,
        ["New Quest: Challenge: Face Your Fears"] = 61,
        ["New Quest: Challenge: Sâri-surma -- Survival"] = 62,
        ["New Quest: Challenge: The Unquenched Flame"] = 63,
        ["New Quest: Challenge: The Town of Stoneheight"] = 64,

        -- Erebor
        ["New Quest: Challenge: An Army from the East"] = 65,
        ["New Quest: Iorbar's Peak - Challenge"] = 66,
        ["New Quest: Challenge: Rapid Succession"] = 67,
        ["New Quest: The Battle for Erebor - Challenge"] = 68,
        ["New Quest: Challenge: The Bells of Dale"] = 69,
        ["New Quest: The Fires of Smaug - Challenge"] = 70,
        ["New Quest: Challenge: Webs of the Scuttledells"] = 71,
        
        -- Firework
        ["New Quest: A Flurry of Fireworks"] = 72,

        -- Before the Shadow
        ["New Quest: Doom of Caras Gelebren"] = 73,
        ["New Quest: Sarch Vorn, the Black Grave "] = 74,

        -- 
        ["New Quest: Sant Lhoer, the Poison Gardens "] = 75,
        ["New Quest: Sagroth, Lair of Vermin "] = 76,
        ["New Quest: Thaurisgar, the Vile Apothecary "] = 77,
        ["New Quest: Gwathrenost, the Witch-king's Citadel "] = 78,

        -- Umbar
        ["New Quest: The Depths of Mâkhda Khorbo "] = 79,
        ["New Quest: Instance: Isle of Storms "] = 80,
        ["New Quest: Dahâl Huliz, The Arena "] = 81,
        ["New Quest: The Streets of Râhal Bakh "] = 82,
        ["New Quest: The Dragon and the Storm "] = 83,

        -- Umbar
        ["New Quest: Ashunûg, the Fane of the Accursed "] = 84,
        ["New Quest: Nirgambâr, the Restless Tomb "] = 85,
        ["New Quest: Tûl Zakana, the Well of Forgetting "] = 86,
        ["New Quest: Temple of Utug-bûr: Dhórgruth "] = 87,
        ["New Quest: Temple of Utug-bûr: Thûr Hin, Lair of the Children "] = 88,
        ["New Quest: Temple of Utug-bûr: Inner Sanctum "] = 89,

        ["New Quest: Dun Shûma, The King's Fortress "] = 90,

        -- Harad
        ["New Quest: Ekal-nêbi, the Fallen Palace "] = 91,
        ["New Quest: Kôth Rau, the Wailing Hold "] = 92,

        ["New Quest: Storvâgûn the Traitor"] = 93,

        ["New Quest: Treasure Caves of Hurum Kâna "] = 94,
        ["New Quest: The Folly of Nagakhêdi"] = 95,

        --[01/26 08:22:28 PM] Azagath's Sea-shadow says, ''So it begins...''

    }
end