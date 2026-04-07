function Encounter:GetTargetInfo()
    return self.TargetDamage, self.TargetHits, self.TargetDamageTypes
end

function Encounter:GetSkillInfo()
    return self.SkillDamage, self.SkillHits, self.SkillDamageTypes
end

function Encounter:GetTotalDamage()
    return self.CurrentTotalDamage
end

function Encounter:GetTotalCrit()
    return self.HitTypeData["critical "]
end

function Encounter:GetTotalCritPercentage()
    return self.HitTypeData["critical "] / self.TotalHits * 100
end

function Encounter:GetInformation()
    return self:GetData()
end

function Encounter:GetData()
    return {
        ["DPSMapped"] = self.DPSMapped,

        -- Skill Data
        ["SkillsMapped"] = self.SkillsMapped,
        ["ItemsMapped"] = self.ItemsMapped,
        ["SkillIcons"] = self.SkillIcons,
        ["SkillDamage"] = self.SkillDamage,
        ["SkillHits"] = self.SkillHits,
        ["SkillDamageTypes"] = self.SkillDamageTypes,
        ["SkillMaxDamage"] = self.SkillMaxDamage,
        ["SkillTotalHits"] = self.SkillTotalHits,

        -- Target Skill Data
        ["TargetSkillsMapped"] = self.TargetSkillsMapped,
        ["TargetItemsMapped"] = self.TargetItemsMapped,
        ["TargetSkillIcons"] = self.TargetSkillIcons,
        ["TargetSkillDamage"] = self.TargetSkillDamage,
        ["TargetSkillHits"] = self.TargetSkillHits,
        ["TargetSkillDamageTypes"] = self.TargetSkillDamageTypes,
        ["TargetSkillMaxDamage"] = self.SkillMaxDamage,
        ["TargetSkillTotalHits"] = self.SkillTotalHits,
    
        -- Target Data
        ["TargetDamage"] = self.TargetDamage,
        ["TargetHits"] = self.TargetHits,
        ["TargetDamageTypes"] = self.TargetDamageTypes,
    
        -- Misc tracking
        ["TargetBreakdown"] = self.TargetBreakdown,
        ["PowerMapped"] = self.PowerMapped,
        ["MoraleMapped"] = self.MoraleMapped,
        ["DamageMapped"] = self.DamageMapped,
    
        -- Damage types totals
        ["DamagetTypeData"] = self.DamagetTypeData,
    
        ["HitTypeData"] = self.HitTypeData,
    
        -- Totals
        ["CurrentTotalDamage"] = self.CurrentTotalDamage,
        ["Actions"] = self.Actions,
        ["ItemActions"] = self.ItemActions,
        ["MaxDamage"] = self.MaxDamage,
        ["TotalHits"] = self.TotalHits,

        ["CombatStartTime"] = self.CombatStartTime,
        ["Date"] = self.date,
    }
end