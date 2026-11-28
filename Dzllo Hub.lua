local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local Window = WindUI:CreateWindow({
	Title = "Dzllo Hub",
	Icon = "rbxassetid://90757117594285",
	Author = "Dzllo Hub",
	Folder = "DzlloHub",

	Size = UDim2.fromOffset(580, 460),
	MinSize = Vector2.new(560, 350),
	MaxSize = Vector2.new(850, 560),
	ToggleKey = Enum.KeyCode.LeftShift,
	Transparent = true,
	Theme = "Dark",
	Resizable = true,
	SideBarWidth = 200,
	BackgroundImageTransparency = 0.42,
	HideSearchBar = true,
	ScrollBarEnabled = false,
})

Window:Tag({
	Title = "v1.6.8",
	Icon = "github",
	Color = Color3.fromHex("#30ff6a"),
	Radius = 4,
})

local Tabs = {
	Room1 = Window:Tab({ Title = "ห้อง 1 | Aimbot", Icon = "crosshair" }),
	Room2 = Window:Tab({ Title = "ห้อง 2 | Player", Icon = "user" }),
	Room3 = Window:Tab({ Title = "ห้อง 3 | Visuals", Icon = "eye" }),
	Room4 = Window:Tab({ Title = "ห้อง 4 | Settings", Icon = "settings" }),
}

local Sections = {
	Room1FOV = Tabs.Room1:Section({ Title = "วง FOV & Silent Aim", Opened = true }),
	Room1Target = Tabs.Room1:Section({ Title = "โหมดอุปกรณ์ & ตำแหน่งล็อค", Opened = true }),

	Room2Move = Tabs.Room2:Section({ Title = "การเคลื่อนไหวตัวละคร", Opened = true }),

	Room3ESP = Tabs.Room3:Section({ Title = "ระบบมองทะลุผู้เล่น (ESP)", Opened = true }),

	Room4Config = Tabs.Room4:Section({ Title = "บันทึก & รีเซ็ตสคริปต์", Opened = true }),
	Room4Server = Tabs.Room4:Section({ Title = "เซิร์ฟเวอร์ & ประสิทธิภาพ", Opened = true }),
}

local DefaultConfig = {
	ShowFOV = false,
	FOVRadius = 200,
	SilentAim = false,
	PlatformMode = "โทรศัพท์ (กลางจอ)",
	HitPartMode = "ล็อคหัว",
	SilentMaxDist = 2000,
	FOVColorName = "ขาว",
	FOVColor = Color3.fromRGB(255, 255, 255),
	InfStamina = false,
	InfJump = false,
	BoxESP = false,
	HealthBarESP = false,
	DistanceESP = false,
	NameESP = false,
	FPSBoost = false,
}

local Config = {}
for k, v in pairs(DefaultConfig) do
	Config[k] = v
end

local ColorChoices = {
	{ Name = "ขาว", Color = Color3.fromRGB(255, 255, 255) },
	{ Name = "แดง", Color = Color3.fromRGB(255, 65, 65) },
	{ Name = "เขียว", Color = Color3.fromRGB(70, 235, 130) },
	{ Name = "ฟ้า", Color = Color3.fromRGB(65, 195, 255) },
	{ Name = "เหลือง", Color = Color3.fromRGB(255, 215, 65) },
	{ Name = "ม่วง", Color = Color3.fromRGB(185, 110, 255) },
}

local function getColorNames(list)
	local names = {}
	for _, item in ipairs(list) do
		table.insert(names, item.Name)
	end
	return names
end

local function findColorByName(name)
	for _, item in ipairs(ColorChoices) do
		if item.Name == name then
			return item.Color
		end
	end
	return Color3.fromRGB(255, 255, 255)
end

local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "DzlloOverlay"
OverlayGui.IgnoreGuiInset = true
OverlayGui.ResetOnSpawn = false
OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
OverlayGui.DisplayOrder = 999999
pcall(function()
	if gethui then
		OverlayGui.Parent = gethui()
	else
		OverlayGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end)

local FOVCircleFrame = Instance.new("Frame")
FOVCircleFrame.Name = "FOVCircle"
FOVCircleFrame.Parent = OverlayGui
FOVCircleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircleFrame.BackgroundTransparency = 1
FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
FOVCircleFrame.Visible = false

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircleFrame

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = Config.FOVColor
FOVStroke.Thickness = 1.5
FOVStroke.Parent = FOVCircleFrame

local ActiveTargetPlayer = nil
local CachedAimPart = nil
local LastCameraCFrame = (Camera and Camera.CFrame) or CFrame.new()

local function getAnchorScreenPos()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	if Config.PlatformMode == "คอม (ตามเมาส์)" and Mouse then
		return Vector2.new(Mouse.X, Mouse.Y)
	end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function pickBodyPart(char)
	if not char then
		return nil
	end
	local pool = {}
	if Config.HitPartMode == "ล็อคหัว" then
		local h = char:FindFirstChild("Head")
		if h and h:IsA("BasePart") then
			table.insert(pool, h)
		end
	elseif Config.HitPartMode == "ล็อคตัว" then
		for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then
				table.insert(pool, p)
			end
		end
	elseif Config.HitPartMode == "ล็อคขา" then
		for _, n in ipairs({ "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg", "LeftLeg", "RightLeg" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then
				table.insert(pool, p)
			end
		end
	end

	if #pool == 0 then
		local fallback = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if fallback and fallback:IsA("BasePart") then
			table.insert(pool, fallback)
		end
	end

	if #pool == 0 then
		return nil
	end
	return pool[math.random(1, #pool)]
end

local function getCandidatesInFOV()
	local list = {}
	if not Camera then
		return list
	end
	local anchor = getAnchorScreenPos()
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root then
				local distStuds = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - Camera.CFrame.Position).Magnitude
				local distMeters = distStuds * 0.28
				if distMeters <= Config.SilentMaxDist then
					local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
					if onScreen and screenPos.Z > 0 then
						local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - anchor).Magnitude
						if screenDist <= Config.FOVRadius then
							table.insert(list, { Player = plr, ScreenDist = screenDist })
						end
					end
				end
			end
		end
	end
	return list
end

local function updateLockedTarget()
	local candidates = getCandidatesInFOV()
	if #candidates == 0 then
		ActiveTargetPlayer = nil
		CachedAimPart = nil
		return
	end

	local cameraRotated = false
	if Camera then
		local dotVal = math.clamp(Camera.CFrame.LookVector:Dot(LastCameraCFrame.LookVector), -1, 1)
		local rotDelta = math.acos(dotVal)
		if rotDelta > 0.015 then
			cameraRotated = true
		end
		LastCameraCFrame = Camera.CFrame
	end

	local currentStillInPool = false
	for _, item in ipairs(candidates) do
		if item.Player == ActiveTargetPlayer then
			currentStillInPool = true
			break
		end
	end

	if not ActiveTargetPlayer or not currentStillInPool or (cameraRotated and #candidates >= 2) then
		local filtered = {}
		for _, item in ipairs(candidates) do
			if not (cameraRotated and #candidates >= 2 and item.Player == ActiveTargetPlayer) then
				table.insert(filtered, item)
			end
		end
		if #filtered == 0 then
			filtered = candidates
		end
		ActiveTargetPlayer = filtered[math.random(1, #filtered)].Player
		CachedAimPart = ActiveTargetPlayer and pickBodyPart(ActiveTargetPlayer.Character) or nil
	elseif not CachedAimPart or not CachedAimPart.Parent or (ActiveTargetPlayer.Character and not CachedAimPart:IsDescendantOf(ActiveTargetPlayer.Character)) then
		CachedAimPart = pickBodyPart(ActiveTargetPlayer.Character)
	end
end

-- ==========================================
-- ห้องที่ 1: วง FOV, Silent Aim, โหมดอุปกรณ์, ตำแหน่งล็อค, ระยะ, สีวง FOV
-- ==========================================
Sections.Room1FOV:Toggle({
	Title = "1.1 เปิด/ปิด วง FOV",
	Default = Config.ShowFOV,
	Callback = function(state)
		Config.ShowFOV = state
		FOVCircleFrame.Visible = state
	end,
})

Sections.Room1FOV:Slider({
	Title = "1.2 ขนาดวง FOV (200 - 1000)",
	Value = { Min = 200, Max = 1000, Default = Config.FOVRadius },
	Callback = function(value)
		Config.FOVRadius = value
		FOVCircleFrame.Size = UDim2.fromOffset(value * 2, value * 2)
	end,
})

Sections.Room1FOV:Toggle({
	Title = "2. Silent Aim (เปิด/ปิด)",
	Default = Config.SilentAim,
	Callback = function(state)
		Config.SilentAim = state
		if not state then
			CachedAimPart = nil
		end
	end,
})

Sections.Room1Target:Dropdown({
	Title = "3.1 โหมดการเล่น (โทรศัพท์กลางจอ / คอมตามเมาส์)",
	Values = { "โทรศัพท์ (กลางจอ)", "คอม (ตามเมาส์)" },
	Value = Config.PlatformMode,
	Callback = function(selected)
		Config.PlatformMode = selected
	end,
})

Sections.Room1Target:Dropdown({
	Title = "3.2 ตำแหน่งล็อคเป้า (ล็อคหัว / ล็อคตัว / ล็อคขา)",
	Values = { "ล็อคหัว", "ล็อคตัว", "ล็อคขา" },
	Value = Config.HitPartMode,
	Callback = function(selected)
		Config.HitPartMode = selected
		if ActiveTargetPlayer and ActiveTargetPlayer.Character then
			CachedAimPart = pickBodyPart(ActiveTargetPlayer.Character)
		end
	end,
})

Sections.Room1FOV:Slider({
	Title = "4. ระยะ Silent Aim (100 - 2000)",
	Value = { Min = 100, Max = 2000, Default = Config.SilentMaxDist },
	Callback = function(value)
		Config.SilentMaxDist = value
	end,
})

Sections.Room1FOV:Dropdown({
	Title = "5. เปลี่ยนสีวง FOV",
	Values = getColorNames(ColorChoices),
	Value = Config.FOVColorName,
	Callback = function(selected)
		Config.FOVColorName = selected
		Config.FOVColor = findColorByName(selected)
		FOVStroke.Color = Config.FOVColor
	end,
})

-- ==========================================
-- ห้องที่ 2: วิ่งไม่จำกัด & กระโดดได้เรื่อยๆ
-- ==========================================
Sections.Room2Move:Toggle({
	Title = "1. วิ่งไม่จำกัด (Inf Stamina)",
	Default = Config.InfStamina,
	Callback = function(state)
		Config.InfStamina = state
	end,
})

Sections.Room2Move:Toggle({
	Title = "2. กระโดดได้เรื่อยๆ (Inf Jump)",
	Default = Config.InfJump,
	Callback = function(state)
		Config.InfJump = state
	end,
})

UserInputService.JumpRequest:Connect(function()
	if Config.InfJump then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if Config.InfStamina then
		pcall(function()
			LocalPlayer:SetAttribute("Stamina", 100)
			LocalPlayer:SetAttribute("Energy", 100)
			LocalPlayer:SetAttribute("RunStamina", 100)
		end)
	end
end)

-- ==========================================
-- ห้องที่ 3: กรอบตัวศัตรู (ใหญ่กว่าตัวศัตรู), กรอบเลือด, ระยะเมตร, มองทะลุเห็นชื่อ
-- ==========================================
Sections.Room3ESP:Toggle({
	Title = "1. กรอบตัวศัตรู (ขาว=ยังไม่ล็อก / แดง=ถูกล็อก)",
	Default = Config.BoxESP,
	Callback = function(state)
		Config.BoxESP = state
	end,
})

Sections.Room3ESP:Toggle({
	Title = "2. กรอบเลือดข้างๆ ตัวศัตรู",
	Default = Config.HealthBarESP,
	Callback = function(state)
		Config.HealthBarESP = state
	end,
})

Sections.Room3ESP:Toggle({
	Title = "3. ระยะเมตรว่าอยู่ไกลขนาดไหน",
	Default = Config.DistanceESP,
	Callback = function(state)
		Config.DistanceESP = state
	end,
})

Sections.Room3ESP:Toggle({
	Title = "4. มองทะลุเห็นชื่อ",
	Default = Config.NameESP,
	Callback = function(state)
		Config.NameESP = state
	end,
})

local ESPEntries = {}

local function getOrCreateESP(plr)
	if ESPEntries[plr] then
		return ESPEntries[plr]
	end

	local box = Instance.new("Frame")
	box.Name = plr.Name .. "_Box"
	box.Parent = OverlayGui
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(255, 255, 255)
	boxStroke.Thickness = 1.8
	boxStroke.Parent = box

	local hpBg = Instance.new("Frame")
	hpBg.Name = plr.Name .. "_HPBg"
	hpBg.Parent = OverlayGui
	hpBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	hpBg.BorderSizePixel = 0
	hpBg.Visible = false

	local hpFill = Instance.new("Frame")
	hpFill.Name = plr.Name .. "_HPFill"
	hpFill.Parent = hpBg
	hpFill.BackgroundColor3 = Color3.fromRGB(60, 235, 110)
	hpFill.BorderSizePixel = 0
	hpFill.Size = UDim2.fromScale(1, 1)

	local topLbl = Instance.new("TextLabel")
	topLbl.Name = plr.Name .. "_Top"
	topLbl.Parent = OverlayGui
	topLbl.BackgroundTransparency = 1
	topLbl.Font = Enum.Font.GothamBold
	topLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	topLbl.TextStrokeTransparency = 0.2
	topLbl.TextSize = 12
	topLbl.Visible = false

	local distLbl = Instance.new("TextLabel")
	distLbl.Name = plr.Name .. "_Dist"
	distLbl.Parent = OverlayGui
	distLbl.BackgroundTransparency = 1
	distLbl.Font = Enum.Font.GothamBold
	distLbl.TextColor3 = Color3.fromRGB(255, 220, 90)
	distLbl.TextStrokeTransparency = 0.2
	distLbl.TextSize = 11
	distLbl.Visible = false

	ESPEntries[plr] = {
		Box = box,
		BoxStroke = boxStroke,
		HPBg = hpBg,
		HPFill = hpFill,
		TopLbl = topLbl,
		DistLbl = distLbl,
	}
	return ESPEntries[plr]
end

local function clearPlayerESP(plr)
	local e = ESPEntries[plr]
	if e then
		pcall(function() e.Box:Destroy() end)
		pcall(function() e.HPBg:Destroy() end)
		pcall(function() e.TopLbl:Destroy() end)
		pcall(function() e.DistLbl:Destroy() end)
		ESPEntries[plr] = nil
	end
end

Players.PlayerRemoving:Connect(clearPlayerESP)
-- ==========================================
-- ห้องที่ 4: โหมดตั้งค่า (แบบติ๊ก Toggle ทั้งหมด)
-- ==========================================
local function getCurrentPingMs()
	local pingMs = 0
	pcall(function()
		pingMs = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
	end)
	return pingMs
end

Sections.Room4Config:Toggle({
	Title = "1. Save Script (บันทึกการตั้งค่า)",
	Default = false,
	Callback = function(state)
		if state then
			pcall(function()
				if writefile then
					writefile("DzlloHub_Config.json", HttpService:JSONEncode({
						ShowFOV = Config.ShowFOV,
						FOVRadius = Config.FOVRadius,
						SilentAim = Config.SilentAim,
						PlatformMode = Config.PlatformMode,
						HitPartMode = Config.HitPartMode,
						SilentMaxDist = Config.SilentMaxDist,
						FOVColorName = Config.FOVColorName,
						InfStamina = Config.InfStamina,
						InfJump = Config.InfJump,
						BoxESP = Config.BoxESP,
						HealthBarESP = Config.HealthBarESP,
						DistanceESP = Config.DistanceESP,
						NameESP = Config.NameESP,
						FPSBoost = Config.FPSBoost,
					}))
				end
				WindUI:Notify({
					Title = "Save Script",
					Content = "บันทึกการตั้งค่าเรียบร้อยแล้ว",
					Duration = 3,
				})
			end)
		end
	end,
})

Sections.Room4Config:Toggle({
	Title = "2. รีเซ็ต Script (คืนค่าเริ่มต้น)",
	Default = false,
	Callback = function(state)
		if state then
			for k, v in pairs(DefaultConfig) do
				Config[k] = v
			end
			ActiveTargetPlayer = nil
			CachedAimPart = nil
			FOVCircleFrame.Visible = Config.ShowFOV
			FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
			FOVStroke.Color = Config.FOVColor
			pcall(function()
				Lighting.GlobalShadows = true
				WindUI:Notify({
					Title = "รีเซ็ต Script",
					Content = "คืนค่าการตั้งค่าเริ่มต้นเรียบร้อยแล้ว",
					Duration = 3,
				})
			end)
		end
	end,
})

Sections.Room4Server:Toggle({
	Title = "3. ย้ายเซิร์ฟคนน้อย + แสดงจำนวนคน & ค่าเน็ต",
	Default = false,
	Callback = function(state)
		if state then
			local pingMs = getCurrentPingMs()
			local curCount = #Players:GetPlayers()
			local maxCount = Players.MaxPlayers

			pcall(function()
				WindUI:Notify({
					Title = "ข้อมูลเซิร์ฟเวอร์ปัจจุบัน",
					Content = "จำนวนผู้เล่น: " .. tostring(curCount) .. "/" .. tostring(maxCount) .. " คน | ค่าเน็ต (Ping): " .. tostring(pingMs) .. " ms",
					Duration = 6,
				})
			end)

			task.spawn(function()
				pcall(function()
					local req = game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
					local data = HttpService:JSONDecode(req)
					local bestServer = nil
					for _, srv in ipairs(data.data or {}) do
						if srv.id ~= game.JobId and type(srv.playing) == "number" and srv.playing > 0 and srv.playing < curCount then
							if not bestServer or srv.playing < bestServer.playing then
								bestServer = srv
							end
						end
					end
					if bestServer then
						local targetPing = bestServer.ping and (tostring(bestServer.ping) .. " ms") or "ไม่ระบุ"
						pcall(function()
							WindUI:Notify({
								Title = "กำลังย้ายเซิร์ฟเวอร์",
								Content = "เซิร์ฟปลายทาง: " .. tostring(bestServer.playing) .. "/" .. tostring(bestServer.maxPlayers or maxCount) .. " คน | ค่าเน็ต: " .. targetPing,
								Duration = 5,
							})
						end)
						TeleportService:TeleportToPlaceInstance(game.PlaceId, bestServer.id, LocalPlayer)
					else
						pcall(function()
							WindUI:Notify({
								Title = "ไม่พบเซิร์ฟที่คนน้อยกว่า",
								Content = "เซิร์ฟปัจจุบันมีผู้เล่น: " .. tostring(curCount) .. "/" .. tostring(maxCount) .. " คน | ค่าเน็ต: " .. tostring(pingMs) .. " ms",
								Duration = 5,
							})
						end)
					end
				end)
			end)
		end
	end,
})

Sections.Room4Server:Toggle({
	Title = "4. ออกเซิร์ฟ (ออกจากเกม)",
	Default = false,
	Callback = function(state)
		if state then
			LocalPlayer:Kick("ออกจากเซิร์ฟเวอร์ผ่าน Dzllo Hub")
		end
	end,
})

Sections.Room4Server:Toggle({
	Title = "5. ปรับ FPS (ลดแลค/บูสต์เฟรม)",
	Default = Config.FPSBoost,
	Callback = function(state)
		Config.FPSBoost = state
		if state then
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 8999999488
				for _, obj in ipairs(Workspace:GetDescendants()) do
					if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
						obj.Enabled = false
					elseif obj:IsA("Decal") or obj:IsA("Texture") then
						obj.Transparency = 1
					end
				end
			end)
		else
			pcall(function()
				Lighting.GlobalShadows = true
			end)
		end
	end,
})

-- ==========================================
-- Hook Silent Aim (ปลอดภัยบนมือถือ ไม่ค้าง/ไม่เด้ง)
-- ==========================================
pcall(function()
	if not _G.DzlloSilentHooked and hookmetamethod and getnamecallmethod and newcclosure then
		_G.DzlloSilentHooked = true
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			if Config.SilentAim and CachedAimPart and CachedAimPart.Parent and self == Workspace then
				local callerOk = true
				if checkcaller then
					local okCall, isExecutor = pcall(checkcaller)
					if okCall and isExecutor then
						callerOk = false
					end
				end

				if callerOk then
					local okMethod, method = pcall(getnamecallmethod)
					if okMethod and (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "Raycast") then
						local args = { ... }
						local aimPos = CachedAimPart.Position

						if (method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay") and typeof(args[1]) == "Ray" then
							local origin = args[1].Origin
							local dir = aimPos - origin
							if dir.Magnitude > 0.01 then
								args[1] = Ray.new(origin, dir.Unit * math.clamp(dir.Magnitude + 50, 100, 2000))
								return oldNamecall(self, table.unpack(args))
							end
						elseif method == "Raycast" and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
							local origin = args[1]
							local dir = aimPos - origin
							if dir.Magnitude > 0.01 then
								local maxLen = math.max(args[2].Magnitude, dir.Magnitude + 25)
								args[2] = dir.Unit * math.clamp(maxLen, 50, 2000)
								return oldNamecall(self, table.unpack(args))
							end
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end))
	end
end)

-- ==========================================
-- Render Loop แสดงผลวง FOV และ ESP (กรอบสี่เหลี่ยมใหญ่กว่าตัวศัตรู)
-- ==========================================
RunService.RenderStepped:Connect(function()
	Camera = Workspace.CurrentCamera
	if not Camera then
		return
	end

	local anchor = getAnchorScreenPos()

	FOVCircleFrame.Visible = Config.ShowFOV
	FOVCircleFrame.Position = UDim2.fromOffset(anchor.X, anchor.Y)
	FOVCircleFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)

	updateLockedTarget()

	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local entry = getOrCreateESP(plr)
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if hum and hum.Health > 0 and root and (Config.BoxESP or Config.HealthBarESP or Config.DistanceESP or Config.NameESP) then
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
				if onScreen and pos.Z > 0.5 then
					local baseH = math.clamp((1 / (pos.Z * math.tan(math.rad(Camera.FieldOfView * 0.5)) * 2)) * 1000, 22, 420)
					-- ขยายกรอบสี่เหลี่ยมให้ใหญ่กว่าตัวศัตรูอย่างชัดเจน
					local h = math.clamp(baseH * 1.28, 28, 460)
					local w = math.clamp(h * 0.72, 20, 320)
					local x = pos.X - (w * 0.5)
					local y = pos.Y - (h * 0.5)

					local isLocked = (plr == ActiveTargetPlayer)
					if Config.BoxESP then
						entry.Box.Visible = true
						entry.Box.Position = UDim2.fromOffset(x, y)
						entry.Box.Size = UDim2.fromOffset(w, h)
						entry.BoxStroke.Color = isLocked and Color3.fromRGB(255, 55, 55) or Color3.fromRGB(255, 255, 255)
					else
						entry.Box.Visible = false
					end

					if Config.HealthBarESP then
						local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						entry.HPBg.Visible = true
						entry.HPBg.Position = UDim2.fromOffset(x - 7, y)
						entry.HPBg.Size = UDim2.fromOffset(4, h)
						entry.HPFill.Size = UDim2.fromScale(1, hpRatio)
						entry.HPFill.Position = UDim2.fromScale(0, 1 - hpRatio)
						entry.HPFill.BackgroundColor3 = Color3.fromHSV(hpRatio * 0.33, 0.9, 1)
					else
						entry.HPBg.Visible = false
					end

					if Config.NameESP then
						entry.TopLbl.Visible = true
						entry.TopLbl.Position = UDim2.fromOffset(pos.X - 90, y - 18)
						entry.TopLbl.Size = UDim2.fromOffset(180, 16)
						entry.TopLbl.Text = plr.DisplayName or plr.Name
					else
						entry.TopLbl.Visible = false
					end

					if Config.DistanceESP then
						local rawDist = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - Camera.CFrame.Position).Magnitude
						local meters = math.floor(rawDist * 0.28)
						entry.DistLbl.Visible = true
						entry.DistLbl.Position = UDim2.fromOffset(pos.X - 70, y + h + 2)
						entry.DistLbl.Size = UDim2.fromOffset(140, 14)
						entry.DistLbl.Text = tostring(meters) .. " ม."
					else
						entry.DistLbl.Visible = false
					end
				else
					entry.Box.Visible = false
					entry.HPBg.Visible = false
					entry.TopLbl.Visible = false
					entry.DistLbl.Visible = false
				end
			else
				entry.Box.Visible = false
				entry.HPBg.Visible = false
				entry.TopLbl.Visible = false
				entry.DistLbl.Visible = false
			end
		end
	end
end)
