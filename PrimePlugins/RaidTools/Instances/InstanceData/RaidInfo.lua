
function InstanceHub:GetRaidInfo()  
    return {
        --[[
        [""] = {
            ["Boss_ID"] = 1,
            ["Phase_Lines"] = {},
            ["End_Lines"] = {},
            ["Boss_Name"] = "",
            ["Boss_Count"] = 1,
        },
        --]]
        -- Remmorchant
        ["Bratha Tasakh, Lady of Many Venoms"] = {
            ["No, no! I cannot be the last! The Ungoledain will not fall this day!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                    ["This will not do. Perhaps this may work...."] = {1, 2}
                },
                ["End_Lines"] = {
                    ["No! Erk... Felgúr.... You were right.... The Ungoledain die with me...."] = {1, "Bratha Tasakh", true}
                },
                ["Boss_Name"] = "Bratha Tasakh",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 1,
            },
        },
        ["Captain Zabothak"] = {
            ["For the Pale Herald!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    ["It is over, Zabothak... and you have failed."] = {3, 2}
                },
                ["End_Lines"] = {
                    ["You are... too late...."] = {3, "Zabothak & Rukhor", true}
                },
                ["Boss_Name"] = "Zabothak & Rukhor",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 1,

            },
        },
        ["Legolas"] = {
            ["You must wield the Gilgalar, my friend. Hold off Ungwetári for as long as you can!"] = {
                ["Boss_ID"] = 4,
                ["Phase_Lines"] = {},
                ["End_Lines"] = {
                    ["Ungwetári means to flee! We cannot allow her to escape, my friends!"] = {4, "Shelob", true}
                },
                ["Boss_Name"] = "Shelob",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 1,

            },
        },
        -- Arena
        ["Gorgar the Ruthless"] = {
            ["Let's see how they handle Bardhrukh, or as my boys call him... THE KILLBEAST!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {},
                ["End_Lines"] = {
                    ["What a pathetic showing by the dwarves! At least the beasts will eat well tonight! Hah!"] = {1, "The Killbeast", false},
                    ["Look at that! The dwarves killed the Killbeast!"] = {1, "The Killbeast", true}
                },
                ["Boss_Name"] = "The Killbeast",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 7,
            },
            ["Good warg. To battle!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                    ["ENOUGH! I AM NO ONE'S MOUNT!"] = {2, 2}
                },
                ["End_Lines"] = {
                        ["The warg chieftain is victorious! I guess you get to live, mongrel!"] = {2, "Gorgar & Ránulur", false},
                        ["None can stand against Gorgar the Ruthless!"] = {2, "Gorgar & Ránulur", false},
                        ["Prince Durin shouts Well done, heroes!"] = {2, "Gorgar & Ránulur", true},
                        ["At last... my suffering... is over...."] = {2, "Gorgar & Ránulur", true},
                },
                ["Boss_Name"] = "Gorgar & Ránulur",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 7,
            },
        },
        ["Gultháva, Maiden of the Gladden"] = {
            ["You must prove you are strong enough to triumph over the shadows below."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {},
                ["End_Lines"] = {
                    ["You are indeed strong. Please, help me remove the shadows that corrupt this place."] = {1, "Gultháva", true},
                },
                ["Boss_Name"] = "Gultháva",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 9,

            },
        },
        -- Balrog
        ["Commander Formáth Firmhand"] = {
            ["This is it, dwarves! All we must do is survive! For Durin! For Náin!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                    ["Retreat! He will slaughter us!"] = {1, 2},
                    ["Fall back!"] = {1, 3},
                    ["Blast! He keeps pushing us back!"] = {1, 4},
                    ["We are quickly running out of ground!"] = {1, 5},
                },
                ["End_Lines"] = {
                    ["We have no more time. Go, cross the bridge and live! I will hold him off!"] = {1, "Durin's Bane", true},
                },
                ["Boss_Name"] = "Durin's Bane",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 38,

            },
        },
        -- Hiddenhoard
        ["Threkvegg"] = {
            ["We shall cast you down to the frozen deeps!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {},
                ["End_Lines"] = {
                    ["Our sacrifice must not be in vain...."] = {1, "Kvethár, Threkvegg & Armód", true},
                    ["We have failed you...."] = {1, "Kvethár, Threkvegg & Armód", true},
                    ["It seems we chose... poorly...."] = {1, "Kvethár, Threkvegg & Armód", true},
                    ["Vengeance for Hrungrod! All hail the Frost-heart!"] = {1, "Kvethár, Threkvegg & Armód", false},
                },
                ["Boss_Name"] = "Kvethár, Threkvegg & Armód",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 57,

            },
        },
        ["Thrall-lord Dushtalbúk"] = {
            ["Death to Durin! Glory to the Frost-heart!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                    ["Defend the Frost-heart! Let none escape!"] = {2, 2},
                    ["The Frost-horde will devour you!"] = {2, 3},
                    ["Kill them or it'll be the lash for the lot of you!"] = {2, 4},
                    ["I am Dushtalbúk and I. SERVE. NO ONE!"] = {2, 5},
                },
                ["End_Lines"] = {
                    ["But... I... am the... War... lord... I..."] = {2, "Thrall-lord Dushtalbúk", true},
                    ["Urbhármokh will never be yours!"] = {2, "Thrall-lord Dushtalbúk", false},
                },
                ["Boss_Name"] = "Thrall-lord Dushtalbúk",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 57,

            },
        },
        ["Durin"] = {
            ["My kin and kindred! The moment is at hand!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    ["None can withstand the Frost-horde!"] = {3, 2},
                    ["The Orcs of Gundabad answer to me!"] = {3, 3},
                    ["Feast, my children!"] = {3, 4},
                    ["It is time you faced your fear!"] = {3, 5},
                },
                ["End_Lines"] = {
                    ["You are beaten, Hrímil."] = {3, "Hrímil Frost-heart", true},
                },
                ["Boss_Name"] = "Hrímil Frost-heart",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 57,

            },
        },
        -- angmar 3 man
        ["Tarkka-oka"] = {
            ["Time to see what Oganuin's sorceries have wrought!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {},
                ["End_Lines"] = {
                    ["May the garden... reclaim me...."] = {1, "Cráthair & Tarkka-oka", true},
                    ["It was not... enough, Oganuin."] = {1, "Cráthair & Tarkka-oka", true},
                },
                ["Boss_Name"] = "Cráthair & Tarkka-oka",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 75,

            },
        },
        ["Grand Cultivator Oganuin"] = {
            ["Guards!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                    ["Impertinent fools! You drag me from my rituals? You slay my assistants?"] = {2, 2},
                    ["Come forth, my children! Show them what glories I have created!"] = {2, 3},
                    ["Come forth my creations!"] = {2, 4},
                    ["Come forth my children!"] = {2, 5},
                },
                ["End_Lines"] = {
                    ["Bury me in... the garden...."] = {2, "Grand Cultivator Oganuin", true},
                },
                ["Boss_Name"] = "Grand Cultivator Oganuin",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 75,

            },
        },
        -- angmar raid
        ["Gurkrak"] = {
            ["None may oppose the Witch-queen of Angmar!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {

                },
                ["End_Lines"] = {
                    ["I... failed you... my queen..."] = {1, "Gurkrak", true}
                },
                ["Boss_Name"] = "Gurkrak",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 78,

            },
        },
        ["Castellan Obáshurz"] = {
            ["It seems I shall have to entertain you myself!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                    ["'I tire of these hollow pleasantries. Perhaps a more formal welcome is in order!"] = {2, 2},
                },
                ["End_Lines"] = {
                    ["How... rude...."] = {2, "Castellan Obáshurz", true},
                },
                ["Boss_Name"] = "Castellan Obáshurz",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 78,

            },
        },
        ["High Priestess Ásachal"] = {
            ["So be it!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    ["Do as you are told, Claghórd!"] = {3, 2},
                    ["My faithful servants, you have stood watch over this hall for long enough."] = {3, 3},
                },
                ["End_Lines"] = {
                    ["We are... betrayed...."] = {3, "High Priestess Ásachal & High Chieftain Claghórd", true},
                    ["But I... swore...."] = {3, "High Priestess Ásachal & High Chieftain Claghórd", true},
                },
                ["Boss_Name"] = "High Priestess Ásachal & High Chieftain Claghór",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 78,

            },
        },
        [""] = {
            ["<rgb=#FF0000>Tauressar turns its malice upon you!</rgb>"] = {
                ["Boss_ID"] = 4,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Shard of Tauressar",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 78,

            },
            -- MK
            ["Umshûra rises from the deep!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Umshûra the Glutton",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 79,

            },
            ["Badharál the Gorger prepares to feast upon the invaders!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Badharál the Gorger",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 95,
            },
            ["Maukhorn readies for battle!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Maukhorn",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 95,
            },
            ["Zamâktar's roar shakes the earth beneath your feet."] = {
                ["Boss_ID"] = 4,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Zamâktar the Putrescent",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 95,
            },
        },
        -- MK
        ["Azagath's Sea-shadow"] = {
            ["So it begins..."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Azagath's Sea-shadow",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 79,

            },
        },
        ["Belondor"] = {
            ["Very well. Let us begin."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                    ["'Azagath's voice fills the room. \"Your crew fails you, Belondor. I do not abide Failure.\"'"] = {2, 2},
                },
                ["End_Lines"] = {
                    ["I will return to the city and face my penance. Azagath will pay by my hand."] = {2, "Belondor", true},
                },
                ["Boss_Name"] = "Belondor",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 79,

            },
        },
        -- Fane
        ["Eshêgur the Reaper"] = {
            ["You should not have come here. You will go no deeper into Ashunûg!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Eshêgur the Reaper",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 84,

            },
        },
        ["Sharâtu"] = {
            ["You dare stand against the Anâkhi? We must stop them from reaching Nâkhugir!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Kizurdâl, Hashûga & Sharâtu",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 84,

            },
        },
        -- Tomb
        ["Sakhârshag"] = {
            ["You shall not be allowed to venture further into this place. Your fleshy forms shall be useful to my master."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Sakhârshag",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 85,
            },
        },
        ["Imanak-tûr"] = {
            ["Sands shall drown."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Imanak-tûr",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 85,
            },
        },
        ["Aratûg"] = {
            ["The master seeks to draw others to this place, for his uses. Our hope was that you would be of use as well, however you have proved to be troublesome. Instead your corpse will litter the cavern below."] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Aratûg",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 85,
            },
        },
        -- Wells
        ["Bauko, Left Hand of Forgetting"] = {
            ["Blood it shall be."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Bauko, Left Hand of Forgetting & Daiko, Right Hand of Forgetting",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 86,
            },
        },
        ["Mûkh Bahora, the Mouth of Forgetting"] = {
            ["Its so close."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Mûkh Bahora, the Mouth of Forgetting",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 86,
            },
        },
        ["Bahádring the Unmindful"] = {
            ["By coming here you seek only your own obliteration!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Bahádring the Unmindful",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 86,
            },
        },
        -- TUB 1
        ["Kulkorth"] = {
            ["The Masters have ordered me to hold this place. You will not go further. My beasts will feast upon your bones."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Kulkorth",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 87,
            },
        },
        ["Maluchon, the Pale Brother"] = {
            ["Your bones shall litter the floor below. Then I shall pull every ounce of power from your twisted broken husks."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Maluchon, the Pale Brother",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 87,
            },
        },
        -- TUB 2
        ["Khablag"] = {
            ["Try not to die too quickly, small ones."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    ["I must thank you. You saved my life. That is no small thing."] = {1, "Khablag & Daikhag", true},
                    ["All the Elven Menders have faltered!"] = {1, "Khablag & Daikhag", false},
                    ["Legolas has faltered!"] = {1, "Khablag & Daikhag", false},
                },
                ["Boss_Name"] = "Khablag & Daikhag",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 88,
            },
        },
        ["Kormoltur, Lord of Terror"] = {
            ["Now you will face me!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                },
                ["Boss_Name"] = "Kormoltur, Lord of Terror",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 88,
            },
        },
        --[[
        ["Azagath Sea-shadow"] = {
            ["My blood begets my aspects!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    ["Azagath screams and clutches his chest, a wave of nausea fills the room. 'enough'! I will not be denied my prize!'"] = {1, "Azagath Sea-shadow", true}
                },
                ["Boss_Name"] = "Azagath Sea-shadow",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 89,
            },
        },

        
        --]]
        ["Gandalf"] = {
            ["Call on me, friends! I will lend strength to drive back the Darkness."] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    ["Back to the Shadow whence you came!"] = {3, "Gárash, the Emptiness", true}
                },
                ["Boss_Name"] = "Gárash, the Emptiness",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 89,
            },
        },
        ["Weaponmaster Mâkhragab"] = {
            ["I am undefeated in the fighting pits of Ekhamât. Come and meet your end!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Weaponmaster Mâkhragab",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 90,
            },
        },
        ["Ushdâla, Lady of the Pride"] = {
            ["The pride fights as one!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Ushdâla, Lady of the Pride",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 90,
            },
        },
        ["Zidunâm, the Spirit-caller"] = {
            ["Come fallen princes, Methân Sai and Raghtâ Sai! Destroy the enemies of Ordâkh!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Zidunâm, the Serpent Reborn",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 90,
            },
        },
        -- Ekal-nêbi 91
        ["Ratúlko the Bloody"] = {
            ["This will be fun! Hahaha!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    ["I did not slay the King of Rohan... Théoden..."] = {1, "Ratúlko the Bloody", true},
                    ["Are you dead? Already?"] = {1, "Ratúlko the Bloody", false}
                },
                ["Boss_Name"] = "Ratúlko the Bloody",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 91,
            }
        },
        ["Dark Priestess Barkhuráni"] = {
            ["My voice is the last you will hear!"] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {

                },
                ["Boss_Name"] = "Dark Priestess Barkhuráni",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 91,
            }
        },
        
        ["Góramul Sai"] = {
            ["A new Black Serpent rises, with the power to command the world!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    ["I have allowed you to live this long because I enjoy testing my puppets against each other, but you have gone too far this time."] = {3, 2}
                },
                ["End_Lines"] = {

                },
                ["Boss_Name"] = "Thothril the Entangler",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 91,
            }
        },
        -- Kôth Rau 92
        ["Gáthtrag Gloomhammer"] = {
            ["I will bring glory to your name."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Gáthtrag Gloomhammer & Rátinur",
                ["Boss_Count"] = 2,
                ["Instance_ID"] = 92,
            }
        },
        ["Sorceress Ombátha"] = {
            ["Ah the Ranger's puppets have bested the first test, no matter. You shall make wonderful thralls."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Sorceress Ombátha",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 92,
            }
        },
        ["Râkdakul"] = {
            ["While Ombátha has failed, I will not share her fate. Come forward."] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Râkdakul",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 92,
            }
        },

        ["Storvâgûn"] = {
            ["They will not lay a hand on you, little Man, but I made no such promise...."] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Storvâgûn",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 93,
            }
        },

        ["Pakhán-gebar, Servant of Stone"] = {
            ["You have not yet begun to feel the fury of the sands!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Pakhán-gebar, Servant of Stone",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 94,
            }
        },
        ["Samâshu, Thief of Blight"] = {
            ["Everyone pays Bârlat in blood or coin. Unfortunate for you, that you did not come bearing gifts."] = {
                ["Boss_ID"] = 2,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Samâshu, Thief of Blight, Giríshu, Thief of Blades & Gizûshu, Thief of Shadows",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 94,
            }
        },
        ["Bârlat the Bold"] = {
            ["My treasure? You can never take it from me!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Bârlat the Bold",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 94,
            }
        },
        --[[
        ["Badharál the Gorger"] = {
            ["You will feel my fury!"] = {
                ["Boss_ID"] = 1,
                ["Phase_Lines"] = {
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Badharál the Gorger",
                ["Boss_Count"] = 1,
                ["Instance_ID"] = 95,
            }
        },
        --]]
        ["Blood Sorceress Agaris"] = {
            ["Let us dance, mortals!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    --["Pathetic. I will end them for you, sister!"] = {3, 2},
                    --["Let me show you the strength of the Commander of the Lady of Blight's forces!"] = {3, 2}
                    ["Then let us face them together!"] = {3,2}
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Blood Sorceress Agaris, Commander Mornang & Cristhir the Night-shadow",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 95,
            }
        },
        ["Commander Mornang"] = {
            ["Prepare to face the full might of the Legion!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    --["Pathetic. I will end them for you, sister!"] = {3, 2},
                    --["Let me show you the strength of the Commander of the Lady of Blight's forces!"] = {3, 3}
                    ["Then let us face them together!"] = {3,2}
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Blood Sorceress Agaris, Commander Mornang & Cristhir the Night-shadow",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 95,
            }
        },
        ["Cristhir the Night-shadow"] = {
            ["Allow me to show you!"] = {
                ["Boss_ID"] = 3,
                ["Phase_Lines"] = {
                    --["Pathetic. I will end them for you, sister!"] = {3, 3},
                    --["Let me show you the strength of the Commander of the Lady of Blight's forces!"] = {3, 2}
                    ["Then let us face them together!"] = {3,2}
                },
                ["End_Lines"] = {
                    
                },
                ["Boss_Name"] = "Blood Sorceress Agaris, Commander Mornang & Cristhir the Night-shadow",
                ["Boss_Count"] = 3,
                ["Instance_ID"] = 95,
            }
        },
    }

    -- middle ->  Blood Sorceress Agaris shouts, ''Allow me to show you how it is done, sisters!'' ->  Cristhir the Night-shadow shouts, ''Pathetic. I will end them for you, sister!'' -> 
-- Commander Mornang shouts, ''Then let us face them together!''
    -- Last phase
     --Commander Mornang shouts, ''Then let us face them together!''

     
    --Commander Mornang shouts, ''Then let us face them together!''
    --Cristhir the Night-shadow shouts, ''Pathetic. I will end them for you, sister!''
--Commander Mornang shouts, ''I must retreat for now!''
    --Zamâktar the Putrescent
--Blood Sorceress Agaris shouts, ''Let us dance, mortals!' Left
--Commander Mornang shouts, ''Prepare to face the full might of the Legion!'' Middle
--Cristhir the Night-shadow shouts, ''Allow me to show you!'' Right

--Cristhir the Night-shadow shouts, ''Pathetic. I will end them for you, sister!'' Left first p2
-- Commander Mornang shouts, ''Let me show you the strength of the Commander of the Lady of Blight's forces!'' Left first p3

-- right first -> commander => blood

--Khablag says, ''Try not to die too quickly, small ones.''
        -- Belondor says, ''Gather your crew, quickly. Once the gate is closed we will teach you about discipline.''
--Belondor says, ''No more! I am spent. My crew...my friends are dead. I yield.''
        --[[
        [32] = {
            -- boss 1
            ["Aigrith the Ashen"] = {
                ["Outsiders! You will be destroyed at the hands of Aigrith the Ashen! The Witch-King has commanded it!"] = {
                    1,
                    nil,
                    {
                        ["Useless Gauredain magic... not enough... I have failed you, my Master!"] = {1, "Aigrith the Ashen", true},
                        ["Argh! No! Gauradan... take my power, and keep your word to Angmar...."] = {1, "Aigrith the Ashen", true},
                        ["Ashes to ashes!"] = {1, "Aigrith the Ashen", false},
                    },
                    "Aigrith the Ashen"
                },


            },
            -- boss 2
            ["Rucrog Hoarpelt"] = {
                ["I have failed! Angmarim, I have one last boon to offer. Take it and gain victory!"] = {
                    2,
                    nil,
                    {
                        ["I have failed! Angmarim, I have one last boon to offer. Take it and gain victory!"] = {2, "Rucrog Hoarpelt", true},
                        ["Erk.... Your foul magic was not enough, Angmarim. I go to meet my ancestors...."] = {2, "Rucrog Hoarpelt", true}
                    },
                    "Rucrog Hoarpelt"
                }
            },
            -- Boss 3
            ["Captain Glamagon"] = {
                [Turbine.Gameplay.LocalPlayer.GetInstance():GetName() .. ", Lothrandir, be ready for anything!"] = {
                    3,
                    nil,
                    {
                        ["We have lost control! The ship is being torn apart!"] = {3, "Witch-King in Narrowdelve", true}
                    },
                    "Witch-King in Narrowdelve"
                }
            }

        },
        [33] = {
            -- Boss 1
            [""] = {
                ["Pesky vermin... these woods are ours!"] = {

                }
            }
        }
        --]]

    --[[
        
        Gultháva, Maiden of the Gladden shouts, ''You must prove you are strong enough to triumph over the shadows below.''
        Gultháva, Maiden of the Gladden shouts, ''You are indeed strong. Please, help me remove the shadows that corrupt this place.''

        Kulkorth
        The Masters have ordered me to hold this place. You will not go further. My beasts will feast upon your bones.

        Maluchon, the Pale Brother says, ''Your bones shall litter the floor below. Then I shall pull every ounce of power from your twisted broken husks.''

        Kormoltur, Lord of Terror says, ''Play with my Utûgi. Let's see how you do.''
    ]]
end