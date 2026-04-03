local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedCombat = ReplicatedStorage.Shared.Combat
local Types = require(SharedCombat.Types)
local AbilityModule = require(SharedCombat.AbilityModule)
local CooldownManager = require(SharedCombat.CooldownManager)
local HitboxModule = require(SharedCombat.HitboxModule)

local ServerCombat = script.Parent
local StateService = require(ServerCombat.StateService)
local DamageService = require(ServerCombat.DamageService)

local CombatService = {}

local MIN_REQUEST_INTERVAL = 0.15

local stateService = StateService.new()
local cooldownManager = CooldownManager.new()
local damageService = DamageService.new()

local lastRequestTime = {} -- { [Player] = timestamp }

local combatRemote: RemoteEvent
local feedbackRemote: RemoteEvent

local function validateRequest(player: Player, abilityName: any): (boolean, string?)
	if type(abilityName) ~= "string" then
		return false, "Invalid ability name type"
	end

	-- Rate limit
	local now = os.clock()
	local lastTime = lastRequestTime[player]
	if lastTime and (now - lastTime) < MIN_REQUEST_INTERVAL then
		return false, "Rate limited"
	end
	lastRequestTime[player] = now

	local abilityDef = AbilityModule.getAbility(abilityName)
	if not abilityDef then
		return false, "Unknown ability: " .. abilityName
	end

	local character = player.Character
	if not character then
		return false, "No character"
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return false, "No HumanoidRootPart"
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false, "Player is dead"
	end

	if not stateService:canAct(player) then
		return false, "Cannot act in current state"
	end

	if not cooldownManager:isReady(player, abilityName) then
		return false, "Ability on cooldown"
	end

	local playerState = stateService:getState(player)
	if not AbilityModule.canActivate(abilityName, playerState) then
		return false, "Activation conditions not met"
	end

	return true, nil
end

local function processRequest(player: Player, abilityName: string)
	local valid, reason = validateRequest(player, abilityName)
	if not valid then
		return
	end

	local abilityDef = AbilityModule.getAbility(abilityName)
	local character = player.Character
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	local transitioned = stateService:setState(player, Types.CombatState.Attacking)
	if not transitioned then
		return
	end

	cooldownManager:start(player, abilityName, abilityDef.Cooldown)

	local context = {
		Player = player,
		Character = character,
		RootPart = rootPart,
		AbilityDef = abilityDef,
		DamageService = damageService,
		HitboxModule = HitboxModule,
	}

	local success, err = pcall(function()
		AbilityModule.execute(abilityName, context)
	end)

	if not success then
		warn("[CombatService] Ability execution error: " .. tostring(err))
		stateService:forceIdle(player)
		return
	end

	if feedbackRemote then
		feedbackRemote:FireClient(player, abilityName, "attack")
	end

	-- State transitions: Attacking → Recovery → Idle
	-- Only transitions if state hasn't been overridden (e.g., by stun)
	local attackDuration = abilityDef.AttackDuration or 0.35
	local recoveryDuration = abilityDef.RecoveryDuration or 0.25

	task.delay(attackDuration, function()
		if stateService:getState(player) == Types.CombatState.Attacking then
			stateService:setState(player, Types.CombatState.Recovery)

			task.delay(recoveryDuration, function()
				if stateService:getState(player) == Types.CombatState.Recovery then
					stateService:setState(player, Types.CombatState.Idle)
				end
			end)
		end
	end)
end

function CombatService.init()
	combatRemote = Instance.new("RemoteEvent")
	combatRemote.Name = "CombatRemote"
	combatRemote.Parent = ReplicatedStorage

	feedbackRemote = Instance.new("RemoteEvent")
	feedbackRemote.Name = "CombatFeedback"
	feedbackRemote.Parent = ReplicatedStorage

	combatRemote.OnServerEvent:Connect(processRequest)

	Players.PlayerRemoving:Connect(function(player)
		stateService:onPlayerRemoving(player)
		cooldownManager:reset(player)
		lastRequestTime[player] = nil
	end)

	print("[CombatService] Initialized")
end

function CombatService.getStateService()
	return stateService
end

function CombatService.getCooldownManager()
	return cooldownManager
end

function CombatService.getDamageService()
	return damageService
end

return CombatService
