-- The art: every shape made for the game is one MeshPart in ReplicatedStorage.Meshes, painted by its corner colours.
-- A part's attribute "Centre" is where its middle lies when the shape stands on the origin.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MeshKit = {}
local folder: Instance = nil -- set once the whole set is there

-- waits until the whole set is there (without uploaded art the server first has to build it)
function MeshKit.wait(): Instance
	local found = ReplicatedStorage:WaitForChild("Meshes")
	while (found:GetAttribute("Count") or math.huge) > #found:GetChildren() do
		task.wait(0.1)
	end
	folder = found
	return found
end

function MeshKit.get(name: string): MeshPart
	return (folder or MeshKit.wait()):FindFirstChild(name) :: MeshPart
end

function MeshKit.has(name: string): boolean
	return MeshKit.get(name) ~= nil
end

function MeshKit.clone(name: string): MeshPart
	return assert(MeshKit.get(name), "no such shape: " .. name):Clone()
end

function MeshKit.centre(name: string): Vector3
	return MeshKit.get(name):GetAttribute("Centre")
end

return MeshKit
