local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("BossKillsLeaderboardViewer")
if old then
	old:Destroy()
end

-- Поиск самой таблицы в Workspace
local function getBoardPart()
	local folder = Workspace:FindFirstChild("ChristmasGingerbreadAvoid")
	if folder then
		local board = folder:FindFirstChild("BossKillsLeaderboard")
		if board then return board end
	end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj.Name == "BossKillsLeaderboard" then
			return obj
		end
	end
	return nil
end

-- Считываем все строки из SurfaceGui внутри BossKillsLeaderboard
local function readLeaderboardEntries()
	local board = getBoardPart()
	if not board then
		return nil, "Доска BossKillsLeaderboard не найдена в Workspace"
	end

	local surfaceGui = board:FindFirstChildWhichIsA("SurfaceGui", true)
	if not surfaceGui then
		return nil, "Внутри BossKillsLeaderboard нет SurfaceGui"
	end

	local scroll = surfaceGui:FindFirstChildWhichIsA("ScrollingFrame", true)
	if scroll then
		pcall(function()
			scroll.ScrollingEnabled = true
		end)
	end

	local container = scroll or surfaceGui
	local rows = {}

	-- Собираем строки (обычно это Frame/ImageLabel на каждую строчку в топе)
	local rowContainers = {}
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then
			table.insert(rowContainers, child)
		end
	end

	-- Сортируем по LayoutOrder или Y-позиции, чтобы порядок совпадал с таблицей
	table.sort(rowContainers, function(a, b)
		if a.LayoutOrder ~= b.LayoutOrder then
			return a.LayoutOrder < b.LayoutOrder
		end
		return a.Position.Y.Offset < b.Position.Y.Offset
	end)

	for _, item in ipairs(rowContainers) do
		local texts = {}
		if item:IsA("TextLabel") or item:IsA("TextButton") then
			local t = item.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
			if t ~= "" then table.insert(texts, t) end
		end
		for _, sub in ipairs(item:GetDescendants()) do
			if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Visible then
				local t = sub.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if t ~= "" then
					table.insert(texts, t)
				end
			end
		end

		if #texts > 0 then
			table.insert(rows, table.concat(texts, "   |   "))
		end
	end

	-- Запасной вариант, если строки лежат глубже без контейнеров
	if #rows == 0 then
		for _, sub in ipairs(surfaceGui:GetDescendants()) do
			if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Visible then
				local t = sub.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if t ~= "" then
					table.insert(rows, t)
				end
			end
		end
	end

	return rows, nil, scroll
end

-- =========================================================
-- GUI ПРОСМОТРА ТАБЛИЦЫ (ПОД ТЕЛЕФОН + ПОИСК + СКРОЛЛ)
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "BossKillsLeaderboardViewer"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 330)
main.Position = UDim2.new(0.5, -175, 0.5, -165)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 210, 70)
stroke.Thickness = 1.2
stroke.Transparency = 0.4
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -46, 0, 36)
title.Position = UDim2.fromOffset(12, 2)
title.BackgroundTransparency = 1
title.Text = "🏆 BOSS KILLS LEADERBOARD"
title.TextColor3 = Color3.fromRGB(255, 210, 70)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 14
title.Font = Enum.Font.GothamBlack
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(26, 24)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(235, 95, 95)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Строка поиска по нику + кнопки управления
local topControls = Instance.new("Frame")
topControls.Position = UDim2.fromOffset(10, 42)
topControls.Size = UDim2.new(1, -20, 0, 32)
topControls.BackgroundTransparency = 1
topControls.Parent = main

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -148, 1, 0)
searchBox.Position = UDim2.fromOffset(0, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
searchBox.PlaceholderText = "Поиск ника..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11
searchBox.ClearTextOnFocus = false
searchBox.Parent = topControls
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 7)

local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.fromOffset(72, 32)
refreshBtn.Position = UDim2.new(1, -142, 0, 0)
refreshBtn.BackgroundColor3 = Color3.fromRGB(52, 120, 210)
refreshBtn.Text = "Обновить"
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 11
refreshBtn.Parent = topControls
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 7)

local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.fromOffset(64, 32)
tpBtn.Position = UDim2.new(1, -64, 0, 0)
tpBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
tpBtn.Text = "ТП к ней"
tpBtn.TextColor3 = Color3.new(1, 1, 1)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 11
tpBtn.Parent = topControls
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 7)

-- Скроллируемый список строк таблицы
local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(10, 82)
list.Size = UDim2.new(1, -20, 1, -92)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.ScrollingEnabled = true
list.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.Parent = list

listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	list.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
end)

local cachedRows = {}

local function renderList()
	for _, v in ipairs(list:GetChildren()) do
		if v:IsA("TextLabel") then
			v:Destroy()
		end
	end

	local filter = string.lower(searchBox.Text or "")
	local shown = 0

	for i, textLine in ipairs(cachedRows) do
		if filter == "" or string.find(string.lower(textLine), filter, 1, true) then
			shown = shown + 1
			local row = Instance.new("TextLabel")
			row.Size = UDim2.new(1, -8, 0, 34)
			row.BackgroundColor3 = (i == 1) and Color3.fromRGB(68, 56, 26) or Color3.fromRGB(38, 38, 48)
			row.BorderSizePixel = 0
			row.TextColor3 = (i == 1) and Color3.fromRGB(255, 225, 110) or Color3.fromRGB(245, 245, 250)
			row.TextSize = 12
			row.Font = Enum.Font.GothamBold
			row.Text = textLine
			row.TextWrapped = true
			row.Parent = list
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
		end
	end

	if shown == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, -8, 0, 38)
		empty.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
		empty.BorderSizePixel = 0
		empty.TextColor3 = Color3.fromRGB(190, 190, 205)
		empty.TextSize = 12
		empty.Font = Enum.Font.Gotham
		empty.Text = "Нет данных (подойди ближе или нажми «ТП к ней» + «Обновить»)"
		empty.TextWrapped = true
		empty.Parent = list
		Instance.new("UICorner", empty).CornerRadius = UDim.new(0, 7)
	end
end

local function reloadBoard()
	local rows, err = readLeaderboardEntries()
	if rows then
		cachedRows = rows
	else
		cachedRows = { tostring(err) }
	end
	renderList()
end

refreshBtn.MouseButton1Click:Connect(reloadBoard)
searchBox:GetPropertyChangedSignal("Text"):Connect(renderList)

tpBtn.MouseButton1Click:Connect(function()
	local board = getBoardPart()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if board and root then
		local pos = board:IsA("BasePart") and board.Position or Vector3.new(-19850.0, 148.2, -19749.9)
		root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 12))
		task.wait(0.3)
		reloadBoard()
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

reloadBoard()
