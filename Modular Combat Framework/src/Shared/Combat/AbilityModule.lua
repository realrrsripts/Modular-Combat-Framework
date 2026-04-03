local Types = require(script.Parent.Types)

local AbilityModule = {}

local registry = {} -- { [abilityName] = AbilityDefinition }

function AbilityModule.register(abilityDef)
	assert(type(abilityDef.Name) == "string", "Ability must have a Name (string)")
	assert(type(abilityDef.Cooldown) == "number", "Ability must have a Cooldown (number)")
	assert(type(abilityDef.Damage) == "number", "Ability must have a Damage (number)")
	assert(type(abilityDef.Execute) == "function", "Ability must have an Execute (function)")
	assert(type(abilityDef.CanActivate) == "function", "Ability must have a CanActivate (function)")

	registry[abilityDef.Name] = abilityDef
end

function AbilityModule.getAbility(name: string)
	return registry[name]
end

function AbilityModule.canActivate(name: string, playerState: string): boolean
	local ability = registry[name]
	if not ability then
		return false
	end
	return ability.CanActivate(playerState)
end

function AbilityModule.execute(name: string, context)
	local ability = registry[name]
	if not ability then
		warn("[AbilityModule] Unknown ability: " .. tostring(name))
		return
	end
	ability.Execute(context)
end

function AbilityModule.getRegisteredNames(): { string }
	local names = {}
	for name in registry do
		table.insert(names, name)
	end
	return names
end

-- BasicSlash: built in example ability
AbilityModule.register({
	Name = "BasicSlash",
	Cooldown = 0.8,
	Damage = 20,
	HitboxSize = Vector3.new(6, 5, 6),
	HitboxOffset = 4,
	AttackDuration = 0.35,
	RecoveryDuration = 0.25,

	CanActivate = function(playerState: string): boolean
		return playerState == Types.CombatState.Idle
	end,

	Execute = function(context)
		local rootPart = context.RootPart
		local abilityDef = context.AbilityDef
		local hitboxModule = context.HitboxModule
		local damageService = context.DamageService

		local hitboxOrigin = rootPart.CFrame * CFrame.new(0, 0, -abilityDef.HitboxOffset)
		local hitCharacters = hitboxModule.getHitCharacters(
			hitboxOrigin,
			abilityDef.HitboxSize,
			context.Character
		)

		for _, targetCharacter in hitCharacters do
			damageService:applyDamage({
				Source = context.Player,
				Target = targetCharacter,
				Amount = abilityDef.Damage,
				AbilityName = abilityDef.Name,
			})
		end
	end,
})

return AbilityModule
