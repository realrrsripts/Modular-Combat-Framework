local Types = require(game:GetService("ReplicatedStorage").Shared.Combat.Types)

local StateService = {}
StateService.__index = StateService

function StateService.new()
	local self = setmetatable({}, StateService)
	self._states = {} -- { [Player] = CombatState }
	return self
end

function StateService:getState(player: Player): string
	return self._states[player] or Types.CombatState.Idle
end

function StateService:setState(player: Player, newState: string): boolean
	local currentState = self:getState(player)

	-- Any → Stunned is always allowed
	if newState == Types.CombatState.Stunned then
		self._states[player] = newState
		return true
	end

	local allowed = Types.ValidTransitions[currentState]
	if allowed and allowed[newState] then
		self._states[player] = newState
		return true
	end

	warn(string.format(
		"[StateService] Invalid transition: %s → %s for %s",
		currentState, newState, player.Name
	))
	return false
end

function StateService:canAct(player: Player): boolean
	return self:getState(player) == Types.CombatState.Idle
end

function StateService:isStunned(player: Player): boolean
	return self:getState(player) == Types.CombatState.Stunned
end

function StateService:forceIdle(player: Player)
	self._states[player] = Types.CombatState.Idle
end

function StateService:onPlayerRemoving(player: Player)
	self._states[player] = nil
end

return StateService
