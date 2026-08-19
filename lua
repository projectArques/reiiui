--[[
	Reii UI Library
	Usage:
	local Reii = loadstring(game:HttpGet('https://pastebin.com/raw/yourpastebinid'))()
	local Window = Reii:CreateWindow({Title = "My UI", Size = Vector2.new(500, 400)})
	local Tab = Window:AddTab({Name = "Player"})
	local SubTab = Tab:AddSubTab({Name = "Print"})
	SubTab:AddToggle({Name = "Print Toggle", Callback = function(state) print("Toggle:", state) end})
]]

local Reii = {}
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ReiiUI"
ScreenGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

-- Utility Functions
local function CreateDraggable(frame)
	local dragging = false
	local dragStart = nil
	local startPos = nil
	
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)
	
	frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

-- Main Window Class
local Window = {}
Window.__index = Window

function Window.new(config)
	local self = setmetatable({}, Window)
	config = config or {}
	
	self.Title = config.Title or "Reii UI"
	self.Size = config.Size or Vector2.new(500, 400)
	self.Tabs = {}
	
	-- Main Frame
	self.MainFrame = Instance.new("Frame")
	self.MainFrame.Name = "MainFrame"
	self.MainFrame.Size = UDim2.new(0, self.Size.X, 0, self.Size.Y)
	self.MainFrame.Position = UDim2.new(0.5, -self.Size.X/2, 0.5, -self.Size.Y/2)
	self.MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	self.MainFrame.BorderSizePixel = 0
	self.MainFrame.ClipsDescendants = true
	self.MainFrame.Parent = ScreenGui
	
	-- Title Bar
	local TitleBar = Instance.new("Frame")
	TitleBar.Name = "TitleBar"
	TitleBar.Size = UDim2.new(1, 0, 0, 30)
	TitleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
	TitleBar.BorderSizePixel = 0
	TitleBar.Parent = self.MainFrame
	
	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Name = "TitleLabel"
	TitleLabel.Size = UDim2.new(1, -30, 1, 0)
	TitleLabel.Position = UDim2.new(0, 10, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = self.Title
	TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TitleLabel.TextScaled = true
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = TitleBar
	
	-- Close Button
	local CloseButton = Instance.new("TextButton")
	CloseButton.Name = "CloseButton"
	CloseButton.Size = UDim2.new(0, 30, 1, 0)
	CloseButton.Position = UDim2.new(1, -30, 0, 0)
	CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	CloseButton.BorderSizePixel = 0
	CloseButton.Text = "X"
	CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	CloseButton.TextScaled = true
	CloseButton.Font = Enum.Font.GothamBold
	CloseButton.Parent = TitleBar
	
	CloseButton.MouseButton1Click:Connect(function()
		self:Destroy()
	end)
	
	-- Make draggable
	CreateDraggable(self.MainFrame)
	
	-- Top Tab Bar
	self.TopTabBar = Instance.new("Frame")
	self.TopTabBar.Name = "TopTabBar"
	self.TopTabBar.Size = UDim2.new(1, 0, 0, 35)
	self.TopTabBar.Position = UDim2.new(0, 0, 0, 30)
	self.TopTabBar.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	self.TopTabBar.BorderSizePixel = 0
	self.TopTabBar.Parent = self.MainFrame
	
	-- Content Container
	self.ContentContainer = Instance.new("Frame")
	self.ContentContainer.Name = "ContentContainer"
	self.ContentContainer.Size = UDim2.new(1, 0, 1, -65)
	self.ContentContainer.Position = UDim2.new(0, 0, 0, 65)
	self.ContentContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	self.ContentContainer.BorderSizePixel = 0
	self.ContentContainer.ClipsDescendants = true
	self.ContentContainer.Parent = self.MainFrame
	
	-- Hide all tabs initially
	self.ActiveTab = nil
	
	return self
end

function Window:Destroy()
	self.MainFrame:Destroy()
end

function Window:AddTab(config)
	config = config or {}
	local tabName = config.Name or "Tab"
	
	-- Create tab button
	local tabButton = Instance.new("TextButton")
	tabButton.Name = tabName .. "TabButton"
	tabButton.Size = UDim2.new(0, 100, 1, 0)
	tabButton.Position = UDim2.new(0, 10 + (#self.Tabs * 110), 0, 0)
	tabButton.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	tabButton.BorderSizePixel = 0
	tabButton.Text = tabName
	tabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	tabButton.TextScaled = true
	tabButton.Font = Enum.Font.GothamBold
	tabButton.Parent = self.TopTabBar
	
	-- Create tab content container
	local tabContent = Instance.new("Frame")
	tabContent.Name = tabName .. "Content"
	tabContent.Size = UDim2.new(1, 0, 1, 0)
	tabContent.BackgroundTransparency = 1
	tabContent.Parent = self.ContentContainer
	tabContent.Visible = false
	
	-- Create sub-tab bar (left side)
	local subTabBar = Instance.new("Frame")
	subTabBar.Name = tabName .. "SubTabBar"
	subTabBar.Size = UDim2.new(0, 120, 1, 0)
	subTabBar.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
	subTabBar.BorderSizePixel = 0
	subTabBar.Parent = tabContent
	
	-- Create content area (right side)
	local contentArea = Instance.new("Frame")
	contentArea.Name = tabName .. "ContentArea"
	contentArea.Size = UDim2.new(1, -130, 1, 0)
	contentArea.Position = UDim2.new(0, 130, 0, 0)
	contentArea.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	contentArea.BorderSizePixel = 0
	contentArea.Parent = tabContent
	
	local tabData = {
		Button = tabButton,
		Name = tabName,
		Content = tabContent,
		SubTabBar = subTabBar,
		ContentArea = contentArea,
		SubTabs = {},
		ActiveSubTab = nil
	}
	
	-- Tab button click handler
	tabButton.MouseButton1Click:Connect(function()
		self:SelectTab(tabData)
	end)
	
	table.insert(self.Tabs, tabData)
	
	-- Auto-select first tab
	if #self.Tabs == 1 then
		self:SelectTab(tabData)
	end
	
	return tabData
end

function Window:SelectTab(tabData)
	-- Hide all tabs
	for _, tab in ipairs(self.Tabs) do
		tab.Content.Visible = false
		tab.Button.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	end
	
	-- Show selected tab
	tabData.Content.Visible = true
	tabData.Button.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
	self.ActiveTab = tabData
	
	-- Auto-select first sub-tab
	if #tabData.SubTabs > 0 then
		self:SelectSubTab(tabData, tabData.SubTabs[1])
	end
end

function Window:SelectSubTab(tabData, subTabData)
	-- Hide all sub-tabs in this tab
	for _, subTab in ipairs(tabData.SubTabs) do
		subTab.Content.Visible = false
		subTab.Button.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
	end
	
	-- Show selected sub-tab
	subTabData.Content.Visible = true
	subTabData.Button.BackgroundColor3 = Color3.fromRGB(75, 75, 85)
	tabData.ActiveSubTab = subTabData
end

-- SubTab Class
local SubTab = {}
SubTab.__index = SubTab

function Window:AddSubTab(tabData, config)
	config = config or {}
	local subTabName = config.Name or "SubTab"
	
	-- Create sub-tab button
	local subTabButton = Instance.new("TextButton")
	subTabButton.Name = subTabName .. "SubTabButton"
	subTabButton.Size = UDim2.new(1, 0, 0, 40)
	subTabButton.Position = UDim2.new(0, 0, 0, 10 + (#tabData.SubTabs * 50))
	subTabButton.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
	subTabButton.BorderSizePixel = 0
	subTabButton.Text = subTabName
	subTabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	subTabButton.TextScaled = true
	subTabButton.Font = Enum.Font.GothamBold
	subTabButton.Parent = tabData.SubTabBar
	
	-- Create sub-tab content
	local subTabContent = Instance.new("Frame")
	subTabContent.Name = subTabName .. "Content"
	subTabContent.Size = UDim2.new(1, 0, 1, 0)
	subTabContent.BackgroundTransparency = 1
	subTabContent.Parent = tabData.ContentArea
	subTabContent.Visible = false
	
	local subTabData = {
		Button = subTabButton,
		Name = subTabName,
		Content = subTabContent,
		Elements = {}
	}
	
	-- Sub-tab button click handler
	subTabButton.MouseButton1Click:Connect(function()
		Window.SelectSubTab(self, tabData, subTabData)
	end)
	
	table.insert(tabData.SubTabs, subTabData)
	
	-- Auto-select first sub-tab
	if #tabData.SubTabs == 1 and tabData == self.ActiveTab then
		self:SelectSubTab(tabData, subTabData)
	end
	
	-- Return methods for adding elements
	return {
		AddToggle = function(config)
			return self:AddToggle(subTabData, config)
		end,
		AddButton = function(config)
			return self:AddButton(subTabData, config)
		end,
		AddLabel = function(config)
			return self:AddLabel(subTabData, config)
		end
	}
end

-- Element Methods
function Window:AddToggle(subTabData, config)
	config = config or {}
	local toggleName = config.Name or "Toggle"
	local callback = config.Callback or function() end
	
	local yOffset = #subTabData.Elements * 50 + 20
	
	local toggleContainer = Instance.new("Frame")
	toggleContainer.Name = toggleName .. "Container"
	toggleContainer.Size = UDim2.new(1, -20, 0, 40)
	toggleContainer.Position = UDim2.new(0, 10, 0, yOffset)
	toggleContainer.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
	toggleContainer.BorderSizePixel = 0
	toggleContainer.Parent = subTabData.Content
	
	local toggleLabel = Instance.new("TextLabel")
	toggleLabel.Name = "ToggleLabel"
	toggleLabel.Size = UDim2.new(0.7, 0, 1, 0)
	toggleLabel.Position = UDim2.new(0, 10, 0, 0)
	toggleLabel.BackgroundTransparency = 1
	toggleLabel.Text = toggleName
	toggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleLabel.TextScaled = true
	toggleLabel.Font = Enum.Font.Gotham
	toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
	toggleLabel.Parent = toggleContainer
	
	local toggleButton = Instance.new("TextButton")
	toggleButton.Name = "ToggleButton"
	toggleButton.Size = UDim2.new(0, 60, 0, 25)
	toggleButton.Position = UDim2.new(1, -70, 0.5, -12.5)
	toggleButton.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
	toggleButton.BorderSizePixel = 0
	toggleButton.Text = "OFF"
	toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleButton.TextScaled = true
	toggleButton.Font = Enum.Font.GothamBold
	toggleButton.Parent = toggleContainer
	
	local state = false
	
	toggleButton.MouseButton1Click:Connect(function()
		state = not state
		toggleButton.Text = state and "ON" or "OFF"
		toggleButton.BackgroundColor3 = state and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(80, 80, 90)
		callback(state)
	end)
	
	table.insert(subTabData.Elements, toggleContainer)
	
	return toggleButton
end

function Window:AddButton(subTabData, config)
	config = config or {}
	local buttonName = config.Name or "Button"
	local callback = config.Callback or function() end
	
	local yOffset = #subTabData.Elements * 50 + 20
	
	local buttonContainer = Instance.new("Frame")
	buttonContainer.Name = buttonName .. "Container"
	buttonContainer.Size = UDim2.new(1, -20, 0, 40)
	buttonContainer.Position = UDim2.new(0, 10, 0, yOffset)
	buttonContainer.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
	buttonContainer.BorderSizePixel = 0
	buttonContainer.Parent = subTabData.Content
	
	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.Size = UDim2.new(1, -20, 1, -10)
	button.Position = UDim2.new(0, 10, 0, 5)
	button.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
	button.BorderSizePixel = 0
	button.Text = buttonName
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextScaled = true
	button.Font = Enum.Font.GothamBold
	button.Parent = buttonContainer
	
	button.MouseButton1Click:Connect(callback)
	
	table.insert(subTabData.Elements, buttonContainer)
	
	return button
end

function Window:AddLabel(subTabData, config)
	config = config or {}
	local labelText = config.Text or "Label"
	
	local yOffset = #subTabData.Elements * 50 + 20
	
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -20, 0, 30)
	label.Position = UDim2.new(0, 10, 0, yOffset)
	label.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
	label.BorderSizePixel = 0
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.Gotham
	label.Parent = subTabData.Content
	
	table.insert(subTabData.Elements, label)
	
	return label
end

-- Create Window function
function Reii:CreateWindow(config)
	return Window.new(config)
end

return Reii
