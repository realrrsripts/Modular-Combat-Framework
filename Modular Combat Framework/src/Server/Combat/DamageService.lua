local DamageService = {}
DamageService.__index = DamageService

function DamageService.new()
	local self = setmetatable({}, DamageService)
	self.DamageDealt = Instance.new("BindableEvent")
	return self
end

-- Extensibility hook: override to add armor, buffs, crits, etc.
function DamageService:calculateDamage(baseDamage: number, _context): number
	return math.max(0, baseDamage)
end

function DamageService:applyDamage(damageInfo)
	local target = damageInfo.Target
	if not target then
		warn("[DamageService] applyDamage called with nil target")
		return false
	end

	local success, err = pcall(function()
		local humanoid = target:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			warn("[DamageService] Target has no Humanoid: " .. target.Name)
			return
		end

		if humanoid.Health <= 0 then
			return
		end

		local finalDamage = self:calculateDamage(damageInfo.Amount, damageInfo)
		humanoid:TakeDamage(finalDamage)

		self.DamageDealt:Fire({
			Source = damageInfo.Source,
			Target = target,
			Amount = finalDamage,
			AbilityName = damageInfo.AbilityName,
		})
	end)

	if not success then
		warn("[DamageService] Error applying damage: " .. tostring(err))
	end

	return success
end

function DamageService:destroy()
	if self.DamageDealt then
		self.DamageDealt:Destroy()
		self.DamageDealt = nil
	end
end

return DamageService
