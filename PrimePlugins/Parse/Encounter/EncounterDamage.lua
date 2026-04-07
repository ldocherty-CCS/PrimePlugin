function Encounter:UpdateDamage(damage, damageType, hitType, skillName, target, source)

    if self.notActive then return end 

    if self.DamageSkillFilterList[skillName] then return end

    -- Update total
    self.CurrentTotalDamage = self.CurrentTotalDamage + damage

    -- Add to type totals
    self.DamagetTypeData[damageType] = self.DamagetTypeData[damageType] + damage

    -- Add to type totals
    self.TotalHits = self.TotalHits + 1
    self.HitTypeData[hitType] = self.HitTypeData[hitType] + 1

    -- Max damage
    if damage > self.MaxDamage then self.MaxDamage = damage end

    -- Skill damage saving
    self:AddSkillDamage(damage, skillName, damageType, hitType)

    -- Target damage saving
    self:AddTargetDamage(damage, skillName, damageType, hitType, target)

    table.insert(self.DamageOutput, {["Time"] = Turbine.Engine.GetGameTime() - self.CombatStartTime, ["Damage"] = damage, ["DamageType"] = damageType, ["HitType"] = hitType, ["SkillName"] = skillName, ["Target"] = target, ["Source"] = source})
end

function Encounter:AddTargetDamage(damage, skillName, damageType, hitType, targetName)
    if not(self.TargetDamage[targetName]) then
        self.TargetDamage[targetName] = 0
        self.TargetHits[targetName] = {
            [""] = 0,
            ["critical "] = 0,
            ["devastating "] = 0,
            ["partially blocked "] = 0,
            ["partially parried "] = 0,
            ["partially evaded "] = 0,
            ["blocked"] = 0,
            ["parried"] = 0,
            ["evaded"] = 0,
            ["resisted"] = 0,
            ["immune"] = 0,
            ["missed"] = 0,
        }
        self.TargetDamageTypes[targetName] = {
            -- True damage - reflect 
            [""] = 0,

            -- Physical damages
            ["Common"] = 0,
            ["Ancient Dwarf-make"] = 0,
            ["Beleriand"] = 0,
            ["Fell-wrought"] = 0,
            ["Orc-craft"] = 0,
            ["Westernesse"] = 0,

            -- Tactical types
            ["Acid"] = 0,
            ["Fire"] = 0,
            ["Frost"] = 0,
            ["Light"] = 0,
            ["Lightning"] = 0,
            ["Shadow"] = 0,
            ["Morgul-forged"] = 0,
        }
        self.TargetSkillDamage[targetName] = {}
        self.TargetSkillHits[targetName]= {}
        self.TargetSkillDamageTypes[targetName] = {}
    end

    self.TargetDamage[targetName] = self.TargetDamage[targetName] + damage
    self.TargetHits[targetName][hitType] = self.TargetHits[targetName][hitType] + 1
    self.TargetDamageTypes[targetName][damageType] = self.TargetDamageTypes[targetName][damageType] + damage

    self:AddTargetSkillDamage(damage, skillName, damageType, hitType, targetName)
end

function Encounter:AddSkillDamage(damage, skillName, damageType, hitType)
    if not(self.SkillDamage[skillName]) then
        self.SkillDamage[skillName] = 0
        self.SkillHits[skillName] = {
            [""] = 0,
            ["critical "] = 0,
            ["devastating "] = 0,
            ["partially blocked "] = 0,
            ["partially parried "] = 0,
            ["partially evaded "] = 0,
            ["blocked"] = 0,
            ["parried"] = 0,
            ["evaded"] = 0,
            ["resisted"] = 0,
            ["immune"] = 0,
            ["missed"] = 0,
        }
        self.SkillDamageTypes[skillName] = {
            -- True damage - reflect 
            [""] = 0,

            -- Physical damages
            ["Common"] = 0,
            ["Ancient Dwarf-make"] = 0,
            ["Beleriand"] = 0,
            ["Fell-wrought"] = 0,
            ["Orc-craft"] = 0,
            ["Westernesse"] = 0,

            -- Tactical types
            ["Acid"] = 0,
            ["Fire"] = 0,
            ["Frost"] = 0,
            ["Light"] = 0,
            ["Lightning"] = 0,
            ["Shadow"] = 0,
            ["Morgul-forged"] = 0,
        }
        self.SkillMaxDamage[skillName] = 0
        self.SkillTotalHits[skillName] = 0
    end
    if damage > self.SkillMaxDamage[skillName] then self.SkillMaxDamage[skillName] = damage end
    self.SkillTotalHits[skillName] = self.SkillTotalHits[skillName] + 1
    self.SkillDamage[skillName] = self.SkillDamage[skillName] + damage
    self.SkillHits[skillName][hitType] = self.SkillHits[skillName][hitType] + 1
    self.SkillDamageTypes[skillName][damageType] = self.SkillDamageTypes[skillName][damageType] + damage

    if not self.DamageBreakdownMapped[self.currentCombatTime] then
        self.DamageBreakdownMapped[self.currentCombatTime] = {}
    end

    if not self.DamageBreakdownMapped[self.currentCombatTime][skillName] then
        self.DamageBreakdownMapped[self.currentCombatTime][skillName] = damage
    else
        self.DamageBreakdownMapped[self.currentCombatTime][skillName] = self.DamageBreakdownMapped[self.currentCombatTime][skillName] + damage
    end
end

function Encounter:AddTargetSkillDamage(damage, skillName, damageType, hitType, targetName)
    if not(self.TargetSkillDamage[targetName][skillName]) then
        self.TargetSkillDamage[targetName][skillName] = 0
        self.TargetSkillHits[targetName][skillName] = {
            [""] = 0,
            ["critical "] = 0,
            ["devastating "] = 0,
            ["partially blocked "] = 0,
            ["partially parried "] = 0,
            ["partially evaded "] = 0,
            ["blocked"] = 0,
            ["parried"] = 0,
            ["evaded"] = 0,
            ["resisted"] = 0,
            ["immune"] = 0,
            ["missed"] = 0,
        }
        self.TargetSkillDamageTypes[targetName][skillName] = {
            -- True damage - reflect 
            [""] = 0,

            -- Physical damages
            ["Common"] = 0,
            ["Ancient Dwarf-make"] = 0,
            ["Beleriand"] = 0,
            ["Fell-wrought"] = 0,
            ["Orc-craft"] = 0,
            ["Westernesse"] = 0,

            -- Tactical types
            ["Acid"] = 0,
            ["Fire"] = 0,
            ["Frost"] = 0,
            ["Light"] = 0,
            ["Lightning"] = 0,
            ["Shadow"] = 0,
            ["Morgul-forged"] = 0,
        }
    end

    self.TargetSkillDamage[targetName][skillName] = self.TargetSkillDamage[targetName][skillName] + damage
    self.TargetSkillHits[targetName][skillName][hitType] = self.TargetSkillHits[targetName][skillName][hitType] + 1
    self.TargetSkillDamageTypes[targetName][skillName][damageType] = self.TargetSkillDamageTypes[targetName][skillName][damageType] + damage

    if not self.DamageBreakdownMappedTarget[self.currentCombatTime] then
        self.DamageBreakdownMappedTarget[self.currentCombatTime] = {}
    end

    if not self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName] then
        self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName] = {}
    end

    if not self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] then
        self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] = damage
    else
        self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] = self.DamageBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] + damage
    end
end