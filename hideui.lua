-- Hide BSS UI / clean screen. Toggle: H
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local LP = Players.LocalPlayer

local STORE = {}
local CONNS = {}
local active = false

local function getRoots()
	local roots = {}
	local pg = LP:FindFirstChild("PlayerGui")
	if pg then roots[#roots + 1] = pg end
	pcall(function()
		local cg = game:GetService("CoreGui")
		if cg then roots[#roots + 1] = cg end
	end)
	pcall(function()
		local gh = gethui and gethui()
		if gh then
			for _, r in ipairs(roots) do
				if r == gh then return end
			end
			roots[#roots + 1] = gh
		end
	end)
	return roots
end

local function hideGui(g)
	if STORE[g] ~= nil then return end
	local ok, en = pcall(function() return g.Enabled end)
	if not ok then return end
	STORE[g] = en
	pcall(function() g.Enabled = false end)
end

local function applyHidden()
	for _, root in ipairs(getRoots()) do
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("ScreenGui") then hideGui(d) end
		end
	end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	pcall(function() StarterGui:SetCore("ChatActive", false) end)
end

local function connectRoots()
	for _, root in ipairs(getRoots()) do
		if not CONNS[root] then
			CONNS[root] = root.DescendantAdded:Connect(function(d)
				if active and d:IsA("ScreenGui") then hideGui(d) end
			end)
		end
	end
end

local function hide()
	if active then return end
	active = true
	applyHidden()
	connectRoots()
	print("[UI] hidden")
end

local function unhide()
	if not active then return end
	active = false
	for g, was in pairs(STORE) do
		if typeof(g) == "Instance" and g.Parent then
			pcall(function() g.Enabled = was end)
		end
	end
	for _, c in pairs(CONNS) do c:Disconnect() end
	table.clear(STORE)
	table.clear(CONNS)
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
	print("[UI] restored")
end

hide()

UIS.InputBegan:Connect(function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.H then
		if active then unhide() else hide() end
	end
end)

return { Hide = hide, Show = unhide, Toggle = function() if active then unhide() else hide() end end }
