-- Restores original Gift Box models (lids) even if they were opened.
-- Works for all 13 Beesmas 2026 gift boxes. Press R to re-run restoration.
local UIS = game:GetService("UserInputService")
local Toys = workspace:WaitForChild("Toys")

local BOW_MESH = "rbxassetid://2649024957"

local COMMON = {
	lidSize = Vector3.new(12.188430786132812, 4.3017988204956055, 12.188430786132812),
	lidY = 1.5489654541015625,
	bowSize = Vector3.new(10.481687545776367, 10.683388710021973, 5.3813395500183105),
	bowY = 5.697540283203125,
	bowRot = CFrame.Angles(math.rad(90), 0, 0),
}

-- Colors/materials taken from the original 2026 gift boxes.
local SPECS = {
	{ name = "Flamingo", lidColor = Color3.fromRGB(214, 163, 192), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(236, 237, 115), bowMat = Enum.Material.Glass },
	{ name = "Pistachio", lidColor = Color3.fromRGB(126, 169, 98), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(158, 145, 82), bowMat = Enum.Material.Glass },
	{ name = "Lilac", lidColor = Color3.fromRGB(159, 124, 194), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(231, 250, 237), bowMat = Enum.Material.Glass },
	{ name = "Saffron", lidColor = Color3.fromRGB(255, 153, 51), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(222, 58, 8), bowMat = Enum.Material.Glass },
	{ name = "Azure", lidColor = Color3.fromRGB(0, 109, 219), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(11, 13, 90), bowMat = Enum.Material.Glass },
	{ name = "Puffy", lidColor = Color3.fromRGB(221, 61, 68), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(255, 255, 255), bowMat = Enum.Material.Glass,
		lidSize = Vector3.new(14.097887992858887, 5, 14.765375137329102),
		lidY = 1.9474868774414062, bowY = 6.445167541503906 },
	{ name = "Pectin", lidColor = Color3.fromRGB(239, 139, 229), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(113, 246, 235), bowMat = Enum.Material.SmoothPlastic },
	{ name = "Rainbow", lidColor = Color3.fromRGB(38, 255, 72), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(79, 244, 125), bowMat = Enum.Material.Glass },
	{ name = "Forest", lidColor = Color3.fromRGB(108, 204, 127), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(69, 148, 98), bowMat = Enum.Material.Glass },
	{ name = "Mythic6", lidColor = Color3.fromRGB(73, 53, 133), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(223, 223, 222), bowMat = Enum.Material.Glass },
	{ name = "Festive6", lidColor = Color3.fromRGB(54, 117, 67), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(223, 223, 222), bowMat = Enum.Material.Glass },
	{ name = "Corrugated", lidColor = Color3.fromRGB(181, 137, 86), lidMat = Enum.Material.SmoothPlastic,
		bowColor = Color3.fromRGB(240, 68, 54), bowMat = Enum.Material.Glass },
	{ name = "Mondo8", lidColor = Color3.fromRGB(218, 211, 106), lidMat = Enum.Material.Glass,
		bowColor = Color3.fromRGB(75, 151, 75), bowMat = Enum.Material.Glass },
}

local bowDonor = nil
local function findBowDonor()
	if bowDonor and bowDonor.Parent then return bowDonor end
	local found = nil
	local ok = pcall(function()
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("MeshPart") and d.MeshId == BOW_MESH and d.MeshSize.Magnitude > 0.01 then
				found = d
				break
			end
		end
	end)
	if ok and found then
		bowDonor = found
		return found
	end
	return nil
end

local function findDonorLid()
	for _, spec in ipairs(SPECS) do
		local gb = Toys:FindFirstChild(spec.name .. " Gift Box")
		local present = gb and gb:FindFirstChild("Present")
		local lm = present and present:FindFirstChild("Lid")
		if lm and lm:IsA("Model") and lm:FindFirstChild("Lid") and lm:FindFirstChild("Bow") then
			return lm
		end
	end
	return nil
end

local function newLidPart()
	local p = Instance.new("Part")
	p.Name = "Lid"
	p.Shape = Enum.PartType.Block
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = true
	p.CanCollide = false
	p.CastShadow = true
	return p
end

local function newBowPart()
	local donor = findBowDonor()
	if donor then
		local b = donor:Clone()
		b.Name = "Bow"
		b.Anchored = true
		b.CanCollide = false
		return b
	end
	-- fallback if no loaded bow mesh exists anywhere in the world
	local p = Instance.new("Part")
	p.Name = "Bow"
	p.Shape = Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = false
	return p
end

local function buildLidModel()
	local donor = findDonorLid()
	local lm
	if donor then
		lm = donor:Clone()
		lm.Name = "Lid"
	else
		lm = Instance.new("Model")
		lm.Name = "Lid"
		local lid = newLidPart()
		lid.Parent = lm
		local bow = newBowPart()
		bow.Parent = lm
		lm.PrimaryPart = lid
	end
	return lm
end

local function ensureChildren(lm)
	local lid = lm:FindFirstChild("Lid")
	if not lid or not lid:IsA("BasePart") then
		if lid then lid:Destroy() end
		lid = newLidPart()
		lid.Parent = lm
	end
	local bow = lm:FindFirstChild("Bow")
	local needNewBow = (not bow) or (not bow:IsA("BasePart")) or (bow:IsA("MeshPart") and bow.MeshSize.Magnitude < 0.01)
	if needNewBow then
		if bow then bow:Destroy() end
		bow = newBowPart()
		bow.Parent = lm
	end
	lm.PrimaryPart = lid
	return lid, bow
end

local function applyToBox(spec, present)
	local lm = present:FindFirstChild("Lid")
	local rebuilt = false
	if not lm or not lm:IsA("Model") then
		if lm then lm:Destroy() end
		lm = buildLidModel()
		lm.Parent = present
		rebuilt = true
	end
	local lid, bow = ensureChildren(lm)

	local lidSize = spec.lidSize or COMMON.lidSize
	local lidY = spec.lidY or COMMON.lidY
	local bowY = spec.bowY or COMMON.bowY

	lid.Size = lidSize
	lid.Color = spec.lidColor
	lid.Material = spec.lidMat
	lid.Transparency = 0
	lid.Reflectance = 0
	lid.Anchored = true
	lid.CanCollide = false
	lid.CastShadow = true
	pcall(function() lid.UsePartColor = true end)

	bow.Size = COMMON.bowSize
	bow.Color = spec.bowColor
	bow.Material = spec.bowMat
	bow.Transparency = 0
	bow.Reflectance = 0.2
	bow.Anchored = true
	bow.CanCollide = false
	if bow:IsA("MeshPart") then pcall(function() bow.DoubleSided = false end) end

	local pivot = present:GetPivot()
	lid.CFrame = pivot * CFrame.new(0, lidY, 0)
	bow.CFrame = pivot * CFrame.new(0, bowY, 0) * COMMON.bowRot
	return rebuilt
end

local function restoreAll()
	local restored = 0
	for _, spec in ipairs(SPECS) do
		local gb = Toys:FindFirstChild(spec.name .. " Gift Box")
		local present = gb and gb:FindFirstChild("Present")
		if present then
			if applyToBox(spec, present) then restored += 1 end
		end
	end
	return restored
end

local function restoreNow(holdSeconds)
	task.spawn(function()
		local finish = os.clock() + (holdSeconds or 0)
		repeat
			restoreAll()
			if os.clock() < finish then task.wait(0.05) end
		until os.clock() >= finish
		print("[GiftRestore] ready (press R to re-run)")
	end)
end

restoreNow(2.6)
UIS.InputBegan:Connect(function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.R then
		restoreNow(2.6)
	end
end)

return { Restore = function() restoreNow(2.6) end }
