-- Freecam (executor/local). Toggle: F | Speed: MouseWheel / [ ] | Reset: G
-- WASD move, Space up, LeftCtrl down, Shift = faster
local UIS = game:GetService("UserInputService")
local RS  = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local CFG = {
	ToggleKey = Enum.KeyCode.F,
	SpeedUp   = Enum.KeyCode.RightBracket,
	SpeedDown = Enum.KeyCode.LeftBracket,
	ResetKey  = Enum.KeyCode.G,
	BaseSpeed = 60,      -- studs/sec
	FastMul   = 4,
	SlowMul   = 0.25,
	Sens      = 0.25,    -- degrees per pixel
}

local active = false
local cam = workspace.CurrentCamera
local pos = Vector3.new(0, 50, 0)
local yaw, pitch = 0, 0
local speed = CFG.BaseSpeed
local keys = {}
local rotConn, stepConn
local saved = {}

local function getCam()
	cam = workspace.CurrentCamera
	return cam
end

local function start()
	cam = getCam()
	if not cam then return end
	saved.Type = cam.CameraType
	saved.FOV = cam.FieldOfView
	saved.Subject = cam.CameraSubject
	pos = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	yaw = math.deg(math.atan2(-look.X, -look.Z))
	pitch = math.deg(math.asin(math.clamp(look.Y, -1, 1)))
	active = true
	cam.CameraType = Enum.CameraType.Scriptable

	stepConn = RS.RenderStepped:Connect(function(dt)
		if not active then return end
		cam = getCam()
		cam.CameraType = Enum.CameraType.Scriptable

		local mul = 1
		if keys[Enum.KeyCode.LeftShift] or keys[Enum.KeyCode.RightShift] then mul = CFG.FastMul end
		if keys[Enum.KeyCode.LeftAlt] or keys[Enum.KeyCode.RightAlt] then mul = CFG.SlowMul end

		local cf = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
		local move = Vector3.zero
		if keys[Enum.KeyCode.W] then move += cf.LookVector end
		if keys[Enum.KeyCode.S] then move -= cf.LookVector end
		if keys[Enum.KeyCode.D] then move += cf.RightVector end
		if keys[Enum.KeyCode.A] then move -= cf.RightVector end
		if keys[Enum.KeyCode.Space] or keys[Enum.KeyCode.E] then move += Vector3.new(0, 1, 0) end
		if keys[Enum.KeyCode.LeftControl] or keys[Enum.KeyCode.Q] then move -= Vector3.new(0, 1, 0) end

		if move.Magnitude > 0 then
			pos = pos + move.Unit * speed * mul * dt
		end
		cam.CFrame = CFrame.new(pos) * cf
	end)

	print("[Freecam] ON | speed=" .. speed .. " | F toggle, [ ] speed, G reset, RMB drag look")
end

local function stop()
	active = false
	if stepConn then stepConn:Disconnect(); stepConn = nil end
	if rotConn then rotConn:Disconnect(); rotConn = nil end
	cam = getCam()
	if cam then
		cam.CameraType = saved.Type or Enum.CameraType.Custom
		if saved.FOV then cam.FieldOfView = saved.FOV end
		if saved.Subject then cam.CameraSubject = saved.Subject end
	end
	keys = {}
	print("[Freecam] OFF")
end

local function resetPos()
	cam = getCam()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		pos = hrp.Position + Vector3.new(0, 10, 0)
		yaw = 0; pitch = -20
	elseif cam then
		pos = cam.CFrame.Position
	end
	print("[Freecam] position reset")
end

-- mouse look while RMB held
local dragging = false
UIS.InputBegan:Connect(function(inp, gpe)
	if inp.UserInputType == Enum.UserInputType.MouseButton2 then dragging = true end
	if gpe then return end
	if inp.KeyCode == CFG.ToggleKey then
		if active then stop() else start() end
	elseif inp.KeyCode == CFG.ResetKey and active then
		resetPos()
	elseif inp.KeyCode == CFG.SpeedUp and active then
		speed = math.clamp(speed * 1.25, 5, 2000)
		print("[Freecam] speed=" .. math.floor(speed))
	elseif inp.KeyCode == CFG.SpeedDown and active then
		speed = math.clamp(speed / 1.25, 5, 2000)
		print("[Freecam] speed=" .. math.floor(speed))
	end
	keys[inp.KeyCode] = true
end)

UIS.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton2 then dragging = false end
	keys[inp.KeyCode] = false
end)

UIS.InputChanged:Connect(function(inp, gpe)
	if not active then return end
	if inp.UserInputType == Enum.UserInputType.MouseMovement and dragging then
		local d = inp.Delta
		yaw = yaw - d.X * CFG.Sens
		pitch = math.clamp(pitch - d.Y * CFG.Sens, -89, 89)
	end
	if inp.UserInputType == Enum.UserInputType.MouseWheel then
		-- wheel up = faster
		local dir = inp.Position.Z
		if dir > 0 then speed = math.clamp(speed * 1.15, 5, 2000)
		elseif dir < 0 then speed = math.clamp(speed / 1.15, 5, 2000) end
		print("[Freecam] speed=" .. math.floor(speed))
	end
end)

print("[Freecam] loaded. Press F to toggle. RMB drag to look, WASD/Space/Ctrl move, wheel/[] speed, G reset.")
return {
	Start = start, Stop = stop, Toggle = function() if active then stop() else start() end end,
	IsActive = function() return active end,
	SetSpeed = function(v) speed = tonumber(v) or speed end,
}
