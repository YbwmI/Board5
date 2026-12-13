local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local pGui = player:WaitForChild("PlayerGui")

local old = pGui:FindFirstChild("GlobalSourceFinder")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "GlobalSourceFinder"
sg.ResetOnSpawn = false
sg.Parent = pGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 260)
frame.Position = UDim2.new(0.5, -170, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 0, 30)
title.Position = UDim2.fromOffset(8, 2)
title.BackgroundTransparency = 1
title.Text = "Global Data Finder"
title.TextColor3 = Color3.fromRGB(255, 210, 70)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(24, 22)
close.Position = UDim2.new(1, -28, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(150, 35, 35)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 11
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 5)
close.MouseButton1Click:Connect(function() sg:Destroy() end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -14, 1, -38)
scroll.Position = UDim2.fromOffset(7, 34)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = scroll

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
end)

local found = {}
local keywords = { "top", "global", "leader", "board", "rank", "boss", "christmas", "winter", "kill" }

local function hasKeyword(name)
	local low = string.lower(tostring(name))
	for _, k in ipairs(keywords) do
		if string.find(low, k, 1, true) then
			return true
		end
	end
	return false
end

for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
	if hasKeyword(obj.Name) then
		table.insert(found, "[RS] " .. obj.ClassName .. ": " .. obj:GetFullName())
	end
end

for _, obj in ipairs(pGui:GetDescendants()) do
	if obj ~= sg and not obj:IsDescendantOf(frame) and hasKeyword(obj.Name) then
		table.insert(found, "[PG] " .. obj.ClassName .. ": " .. obj:GetFullName())
	end
end

if #found == 0 then
	table.insert(found, "Явных объектов с названиями Top/Global/Leader/Boss в RS и PlayerGui не найдено")
end

for _, line in ipairs(found) do
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 28)
	lbl.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
	lbl.BorderSizePixel = 0
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextSize = 10
	lbl.TextWrapped = true
	lbl.Font = Enum.Font.Code
	lbl.Text = line
	lbl.Parent = scroll
	Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)
	print(line)
end
