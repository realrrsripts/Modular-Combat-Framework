local CooldownManager = {}
CooldownManager.__index = CooldownManager

function CooldownManager.new()
	local self = setmetatable({}, CooldownManager)
	self._cooldowns = {} -- { [Player] = { [abilityName] = expiryTimestamp } }
	return self
end

function CooldownManager:start(player: Player, abilityName: string, duration: number)
	if not self._cooldowns[player] then
		self._cooldowns[player] = {}
	end
	self._cooldowns[player][abilityName] = os.clock() + duration
end

function CooldownManager:isReady(player: Player, abilityName: string): boolean
	local playerCooldowns = self._cooldowns[player]
	if not playerCooldowns then
		return true
	end

	local expiry = playerCooldowns[abilityName]
	if not expiry then
		return true
	end

	return os.clock() >= expiry
end

function CooldownManager:getRemaining(player: Player, abilityName: string): number
	local playerCooldowns = self._cooldowns[player]
	if not playerCooldowns then
		return 0
	end

	local expiry = playerCooldowns[abilityName]
	if not expiry then
		return 0
	end

	return math.max(0, expiry - os.clock())
end

function CooldownManager:reset(player: Player)
	self._cooldowns[player] = nil
end

return CooldownManager
