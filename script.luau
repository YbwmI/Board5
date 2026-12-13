local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local pGui = player:WaitForChild("PlayerGui")

local old = pGui:FindFirstChild("BossKillsLiveBoard")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "BossKillsLiveBoard"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = pGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 330)
main.Position = UDim2.new(0.5, -175, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 210, 70)
stroke.Thickness = 1.2
stroke.Transparency = 0.35
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 0, 34)
title.Position = UDim2.fromOffset(10, 2)
title.BackgroundTransparency = 1
title.Text = "BOSS KILLS GLOBAL TOP"
title.TextColor3 = Color3.fromRGB(255, 210, 70)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 14
title.Font = Enum.Font.GothamBlack
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -32, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(235, 95, 95)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(8, 40)
scroll.Size = UDim2.new(1, -16, 1, -48)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollingEnabled = true
scroll.ElasticBehavior = Enum.ElasticBehavior.Always
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end)

local function getBoardPart()
	local gym = Workspace:FindFirstChild("ChristmasGym")
	local lbFolder = gym and gym:FindFirstChild("Leaderboards")
	local bossBoard = lbFolder and lbFolder:FindFirstChild("BossKillsLeaderboard")
	if bossBoard then
		local part = bossBoard:FindFirstChild("leaderboardPart") or bossBoard:FindFirstChildWhichIsA("BasePart", true)
		if part then return part end
	end
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d.Name == "leaderboardPart" and d.Parent and d.Parent.Name == "BossKillsLeaderboard" then
			return d
		end
	end
	return nil
end

local function readBoardLines()
	local part = getBoardPart()
	if not part then
		return { "BossKillsLeaderboard.leaderboardPart не найден" }
	end

	local sGui = part:FindFirstChildWhichIsA("SurfaceGui", true)
	if not sGui then
		return { "SurfaceGui внутри leaderboardPart не найден" }
	end

	local src = sGui:FindFirstChildWhichIsA("ScrollingFrame", true) or sGui
	if src:IsA("ScrollingFrame") then
		pcall(function()
			src.ScrollingEnabled = true
		end)
	end

	-- Собираем строки из контейнеров или напрямую из видимых текстовых элементов
	local rowObjs = {}
	for _, child in ipairs(src:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(rowObjs, child)
		end
	end

	table.sort(rowObjs, function(a, b)
		if a.LayoutOrder ~= b.LayoutOrder then
			return a.LayoutOrder < b.LayoutOrder
		end
		return a.Position.Y.Offset < b.Position.Y.Offset
	end)

	local lines = {}
	for _, r in ipairs(rowObjs) do
		local cells = {}
		if r:IsA("TextLabel") or r:IsA("TextButton") then
			local t = r.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
			if t ~= "" then table.insert(cells, t) end
		end
		for _, sub in ipairs(r:GetDescendants()) do
			if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Visible then
				local t = sub.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if t ~= "" then
					table.insert(cells, t)
				end
			end
		end
		if #cells > 0 then
			table.insert(lines, table.concat(cells, "  |  "))
		end
	end

	-- Если строки лежат не по отдельным контейнерам, собираем все тексты из SurfaceGui
	if #lines == 0 then
		for _, sub in ipairs(sGui:GetDescendants()) do
			if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Visible then
				local t = sub.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if t ~= "" then
					table.insert(lines, t)
				end
			end
		end
	end

	if #lines == 0 then
		return { "Список в доске пока пустой" }
	end

	return lines
end

local running = true
local lastKey = ""

closeBtn.MouseButton1Click:Connect(function()
	running = false
	sg:Destroy()
end)

local function updateBoard()
	local lines = readBoardLines()
	local key = table.concat(lines, "\n")
	if key == lastKey then
		return
	end
	lastKey = key

	for _, c in ipairs(scroll:GetChildren()) do
		if c:IsA("TextLabel") then
			c:Destroy()
		end
	end

	for idx, lineText in ipairs(lines) do
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -6, 0, 34)
		lbl.LayoutOrder = idx
		lbl.BackgroundColor3 = (idx == 1) and Color3.fromRGB(72, 58, 24) or Color3.fromRGB(36, 36, 48)
		lbl.BorderSizePixel = 0
		lbl.TextColor3 = (idx == 1) and Color3.fromRGB(255, 225, 110) or Color3.fromRGB(245, 245, 250)
		lbl.TextSize = 12
		lbl.TextWrapped = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = lineText
		lbl.Parent = scroll
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 7)
	end
end

task.spawn(function()
	while running do
		pcall(updateBoard)
		task.wait(1)
	end
end)
