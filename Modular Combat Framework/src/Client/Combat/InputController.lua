local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputController = {}

local KEYBINDS = {
	[Enum.UserInputType.MouseButton1] = "BasicSlash",
	-- [Enum.KeyCode.E] = "HeavyStrike",
	-- [Enum.KeyCode.Q] = "DashAttack",
}

local combatRemote = ReplicatedStorage:WaitForChild("CombatRemote", 10)
local feedbackRemote = ReplicatedStorage:WaitForChild("CombatFeedback", 10)

if not combatRemote then
	warn("[InputController] CombatRemote not found")
	return
end

UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed then
		return
	end

	local abilityName = KEYBINDS[input.UserInputType]

	if not abilityName then
		abilityName = KEYBINDS[input.KeyCode]
	end

	if abilityName then
		combatRemote:FireServer(abilityName)
	end
end)

if feedbackRemote then
	feedbackRemote.OnClientEvent:Connect(function(abilityName: string, feedbackType: string)
		-- Integrate animation and VFX systems here
	end)
end

return InputController
