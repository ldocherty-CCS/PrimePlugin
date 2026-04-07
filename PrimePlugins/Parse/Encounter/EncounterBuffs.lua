function Encounter:HandleBuffsSource(Source, SkillName, Target)

    if self.notActive then return end 

    if not(self.Buffs[SkillName]) then
        self.Buffs[SkillName] = 0
    end

    self.Buffs[SkillName] = self.Buffs[SkillName] + 1

    if not(self.BuffsSource[SkillName]) then
        self.BuffsSource[SkillName] = {}
    end

    if not(self.BuffsSource[SkillName][Source]) then
        self.BuffsSource[SkillName][Source] = 0
    end

    self.BuffsSource[SkillName][Source] = self.BuffsSource[SkillName][Source] + 1
end

function Encounter:HandleBuffsTarget(Source, SkillName, Target)

    if self.notActive then return end 
    
    if not(self.BuffsApplied[SkillName]) then
        self.BuffsApplied[SkillName] = 0
    end

    self.BuffsApplied[SkillName] = self.BuffsApplied[SkillName] + 1

    if not(self.BuffsTarget[SkillName]) then
        self.BuffsTarget[SkillName] = {}
    end

    if not(self.BuffsTarget[SkillName][Target]) then
        self.BuffsTarget[SkillName][Target] = 0
    end

    self.BuffsTarget[SkillName][Target] = self.BuffsTarget[SkillName][Target] + 1
end