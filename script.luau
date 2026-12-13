local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local pGui = player:WaitForChild("PlayerGui")

local old = pGui:FindFirstChild("ActiveBoardsList")
if old then old:Destroy() end

local boards = {}
for _, obj in ipairs(Workspace:GetDescendants()) do
	if obj:IsA("SurfaceGui") then
		local texts = {}
		for _, d in ipairs(obj:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
				local clean = d.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if clean ~= "" then
					table.insert(texts, clean)
				end
			end
		end
		if #texts >= 4 then
			local part = obj.Adornee or obj:FindFirstAncestorWhichIsA("BasePart")
			table.insert(boards, {
				name = part and part.Name or obj.Parent.Name,
				path = part and part:GetFullName() or obj:GetFullName(),
				count = #texts,
				sample = table.concat(texts, " | "):sub(1, 140),
			})
		end
	end
end

local sg = Instance.new("ScreenGui")
sg.Name = "ActiveBoardsList"
sg.ResetOnSpawn = false
sg.Parent = pGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 250)
frame.Position = UDim2.new(0.5, -170, 0.22, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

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

local sf = Instance.new("ScrollingFrame")
sf.Size = UDim2.new(1, -14, 1, -36)
sf.Position = UDim2.fromOffset(7, 32)
sf.BackgroundTransparency = 1
sf.ScrollBarThickness = 5
sf.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = sf

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
end)

if #boards == 0 then
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 44)
	lbl.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
	lbl.TextColor3 = Color3.fromRGB(255, 200, 120)
	lbl.TextWrapped = true
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.Text = "Живых досок с >=4 строками в текущей зоне не найдено"
	lbl.Parent = sf
	Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
else
	for _, b in ipairs(boards) do
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -6, 0, 54)
		lbl.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
		lbl.BorderSizePixel = 0
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 10
		lbl.Text = string.format(" %s (%d строк)\n %s\n %s", b.name, b.count, b.path, b.sample)
		lbl.Parent = sf
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
	end
end
