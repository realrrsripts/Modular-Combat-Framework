local Players = game:GetService("Players")

local HitboxModule = {}

function HitboxModule.queryBox(origin: CFrame, size: Vector3, filterInstances: { Instance }): { BasePart }
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = filterInstances or {}

	return workspace:GetPartBoundsInBox(origin, size, overlapParams)
end

-- Resolves parts to unique player characters wit Humanoids
function HitboxModule.getCharactersFromParts(parts: { BasePart }): { Model }
	local seen = {}
	local characters = {}

	for _, part in parts do
		local character = part:FindFirstAncestorOfClass("Model")
		if character and not seen[character] then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				local player = Players:GetPlayerFromCharacter(character)
				if player then
					seen[character] = true
					table.insert(characters, character)
				end
			end
		end
	end

	return characters
end

-- Queries a box and returns hit characters, excluding the attacker
function HitboxModule.getHitCharacters(
	origin: CFrame,
	size: Vector3,
	attackerCharacter: Model
): { Model }
	local parts = HitboxModule.queryBox(origin, size, { attackerCharacter })
	return HitboxModule.getCharactersFromParts(parts)
end

return HitboxModule
