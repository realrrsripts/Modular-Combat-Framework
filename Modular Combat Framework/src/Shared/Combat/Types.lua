local Types = {}

Types.CombatState = {
	Idle = "Idle",
	Attacking = "Attacking",
	Recovery = "Recovery",
	Stunned = "Stunned",
}

-- CurrentState → { allowed next states }
Types.ValidTransitions = {
	[Types.CombatState.Idle] = {
		[Types.CombatState.Attacking] = true,
		[Types.CombatState.Stunned] = true,
	},
	[Types.CombatState.Attacking] = {
		[Types.CombatState.Recovery] = true,
		[Types.CombatState.Stunned] = true,
	},
	[Types.CombatState.Recovery] = {
		[Types.CombatState.Idle] = true,
		[Types.CombatState.Stunned] = true,
	},
	[Types.CombatState.Stunned] = {
		[Types.CombatState.Idle] = true,
	},
}

--[[
	AbilityDefinition: Name, Cooldown, Damage, HitboxSize, HitboxOffset,
	AttackDuration, RecoveryDuration, CanActivate(state)->bool, Execute(context)->()

	ExecutionContext: Player, Character, RootPart, AbilityDef, DamageService, HitboxModule
	DamageInfo: Source, Target, Amount, AbilityName
	HitboxParams: Origin (CFrame), Size (Vector3), Filter ({Instance})
]]

return Types
