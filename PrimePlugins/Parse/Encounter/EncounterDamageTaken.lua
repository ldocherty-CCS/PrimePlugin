function Encounter:UpdateTakenDamage(damage, damageType, hitType, skillName, target, source)

    if self.notActive then return end 

    -- Update total
    self.DamageTaken = self.DamageTaken + damage

    -- Add to type totals
    self.DamageTakenType[damageType] = self.DamageTakenType[damageType] + damage

    -- Add to type totals
    self.TotalTakenHits = self.TotalTakenHits + 1
    self.DamageTakenHitType[hitType] = self.DamageTakenHitType[hitType] + 1

    -- Max damage
    if damage > self.MaxDamageTaken then self.MaxDamageTaken = damage end

    -- Skill damage saving
    self:AddSkillDamageTaken(damage, skillName, damageType, hitType)

    -- Target damage saving
    self:AddTargetDamageTaken(damage, skillName, damageType, hitType, target)

    table.insert(self.DamageTakenOutput, {["Time"] = Turbine.Engine.GetGameTime() - self.CombatStartTime , ["Damage"] = damage, ["DamageType"] = damageType, ["HitType"] = hitType, ["SkillName"] = skillName, ["Source"] = target, ["Target"] = source})
end

function Encounter:AddSkillDamageTaken(damage, skillName, damageType, hitType)
    if not(self.DamageTakenSkills[skillName]) then
        self.DamageTakenSkills[skillName] = 0
        self.DamageTakenSkillsHitType[skillName] = {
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
        self.DamageTakenSkillsType[skillName] = {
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
        self.DamageTakenSkillMaxDamage[skillName] = 0
        self.DamageTakenSkillTotalHits[skillName] = 0
    end
    if damage > self.DamageTakenSkillMaxDamage[skillName] then self.DamageTakenSkillMaxDamage[skillName] = damage end
    self.DamageTakenSkillTotalHits[skillName] = self.DamageTakenSkillTotalHits[skillName] + 1
    self.DamageTakenSkills[skillName] = self.DamageTakenSkills[skillName] + damage
    self.DamageTakenSkillsHitType[skillName][hitType] = self.DamageTakenSkillsHitType[skillName][hitType] + 1
    self.DamageTakenSkillsType[skillName][damageType] = self.DamageTakenSkillsType[skillName][damageType] + damage

    if not self.DamageTakenBreakdownMapped[self.currentCombatTime] then
        self.DamageTakenBreakdownMapped[self.currentCombatTime] = {}
    end

    if not self.DamageTakenBreakdownMapped[self.currentCombatTime][skillName] then
        self.DamageTakenBreakdownMapped[self.currentCombatTime][skillName] = damage
    else
        self.DamageTakenBreakdownMapped[self.currentCombatTime][skillName] = self.DamageTakenBreakdownMapped[self.currentCombatTime][skillName] + damage
    end
end

function Encounter:AddTargetDamageTaken(damage, skillName, damageType, hitType, targetName)
    if not(self.DamageTakenTargets[targetName]) then
        self.DamageTakenTargets[targetName] = 0
        self.DamageTakenTargetHitType[targetName] = {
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
        self.DamageTakenTargetType[targetName] = {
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
        self.DamageTakenTargetsSkillDamage[targetName] = {}
        self.DamageTakenTargetSkillsHitType[targetName]= {}
        self.DamageTakenTargetSkillsType[targetName] = {}
        self.DamageTakenTargetsTotalHits[targetName] = 0
        self.DamageTakenTargetsMaxDamage[targetName] = 0
    end

    if damage > self.DamageTakenTargetsMaxDamage[targetName] then self.DamageTakenTargetsMaxDamage[targetName] = damage end
    self.DamageTakenTargetsTotalHits[targetName] = self.DamageTakenTargetsTotalHits[targetName] + 1
    self.DamageTakenTargets[targetName] = self.DamageTakenTargets[targetName] + damage
    self.DamageTakenTargetHitType[targetName][hitType] = self.DamageTakenTargetHitType[targetName][hitType] + 1
    self.DamageTakenTargetType[targetName][damageType] = self.DamageTakenTargetType[targetName][damageType] + damage

    self:AddTargetSkillDamageTaken(damage, skillName, damageType, hitType, targetName)

    
    if not self.DamageTakenBreakdownMappedTarget[self.currentCombatTime] then
        self.DamageTakenBreakdownMappedTarget[self.currentCombatTime] = {}
    end

    if not self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName] then
        self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName] = {}
    end

    if not self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] then
        self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] = damage
    else
        self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] = self.DamageTakenBreakdownMappedTarget[self.currentCombatTime][targetName][skillName] + damage
    end

    
end

function Encounter:AddTargetSkillDamageTaken(damage, skillName, damageType, hitType, targetName)
    if not(self.DamageTakenTargetsSkillDamage[targetName][skillName]) then
        self.DamageTakenTargetsSkillDamage[targetName][skillName] = 0
        self.DamageTakenTargetSkillsHitType[targetName][skillName] = {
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
        self.DamageTakenTargetSkillsType[targetName][skillName] = {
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

    self.DamageTakenTargetsSkillDamage[targetName][skillName] = self.DamageTakenTargetsSkillDamage[targetName][skillName] + damage
    self.DamageTakenTargetSkillsHitType[targetName][skillName][hitType] = self.DamageTakenTargetSkillsHitType[targetName][skillName][hitType] + 1
    self.DamageTakenTargetSkillsType[targetName][skillName][damageType] = self.DamageTakenTargetSkillsType[targetName][skillName][damageType] + damage
end