--!strict
-- Lucky wheel on the client (#98, feature "luckyWheel"):
-- * Side bar tile "Glücksrad" (#75, order 80) with a red dot and the caption "Gratis!"
--   while a free spin is left today.
-- * Menu (from anywhere, also from the 3D wheel's prompt/click on the spawn island): a live
--   wheel drawn in the menu (coloured slices with icon and amount, #118),
--   the fields with reward and chance, today's free spins / time to the bonus spin, and the spin button ("Gratis drehen!" or the gem price).
-- * Spinning only sends the wish SpinWheel(expectFree); the server draws the field and
--   answers WheelResult. Then the wheel in the menu and the 3D wheel (only for this player)
--   turn onto that field with ticks, the lights blink faster, and the win is shown at the end.
--   Jackpot: a golden screen flash only with Settings.screenFlashes().
-- Reads the attribute Wheel (JSON, see Net / WheelService).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Features = require(ReplicatedStorage.Shared.Features)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Lang = require(script.Parent.Lang)
local Net = require(ReplicatedStorage.Shared.Net)
local Settings = require(script.Parent.Settings)
local SideBar = require(script.Parent.SideBar)
local Sounds = require(script.Parent.Sounds)
local UiKit = require(script.Parent.UiKit)

local TILE_ID = "wheel"
local MENU_ID = "wheel"
local PROMPT_NAME = "WheelPrompt"
local TILE_COLOR = Color3.fromRGB(170, 90, 220)
local PANEL_SIZE = Vector2.new(820, 540)
-- Wheel stage (#118 redesign): gold ring with bulbs around the live 3D wheel.
local STAGE_SIZE = 404
local RING = 22
local VIEW_SIZE = STAGE_SIZE - 2 * RING
local BULBS = 20
local HEADER_HEIGHT = 84
local HUB_SIZE = 96
local CARD_HEIGHT = 56
local PURPLE = Color3.fromRGB(150, 70, 210)
local PURPLE_DARK = Color3.fromRGB(105, 45, 160)
local SPIN_SECONDS = 4.5
local TURNS = 4

type Reward = { kind: string, amount: number, potionId: string? }
type Field = { id: string, jackpot: boolean, chance: number, rewards: { Reward } }
type Status = { free: number, freeTotal: number, bonusSeconds: number, price: number, fields: { Field } }

local WheelMenu = {}

local function readStatus(player: Player): Status
	local empty: Status = { free = 0, freeTotal = 0, bonusSeconds = -1, price = 0, fields = {} }
	local json = player:GetAttribute("Wheel")
	if type(json) ~= "string" then
		return empty
	end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(value) ~= "table" or type(value.fields) ~= "table" then
		return empty
	end
	return value :: Status
end

local function clockText(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", total // 60, total % 60)
end

local function percentText(chance: number): string
	local text = string.format("%g", math.floor(chance * 1000 + 0.5) / 10)
	if Lang.language == "de" then
		text = string.gsub(text, "%.", ",")
	end
	return Lang.t("wheel.chance", { percent = text })
end

-- Short label of a field (same as on the 3D wheel).
local function fieldIcon(index: number): string
	local field = GameConfig.luckyWheel.fields[index]
	if field.jackpot then
		return "⭐"
	end
	local kind = field.rewards[1].kind
	return if kind == "Coins" then "💰" elseif kind == "Gems" then "💎" else "🧪"
end

local function fieldLabel(index: number): string
	local field = GameConfig.luckyWheel.fields[index]
	if field.jackpot then
		return `{fieldIcon(index)} {Lang.t("sign.wheelJackpot")}`
	end
	local reward = field.rewards[1]
	local text
	if reward.kind == "Coins" then
		text = Lang.t("sign.wheelCoins", { minutes = reward.minutes })
	elseif reward.kind == "Gems" then
		text = Lang.t("sign.wheelGems", { amount = reward.amount })
	else
		text = Lang.t("sign.wheelPotions", { amount = reward.amount })
	end
	return `{fieldIcon(index)} {text}`
end

-- Short amount for the slice: "5 Min", "10", "2", "JACKPOT".
local function fieldAmount(index: number): string
	local field = GameConfig.luckyWheel.fields[index]
	if field.jackpot then
		return Lang.t("sign.wheelJackpot")
	end
	local reward = field.rewards[1]
	if reward.kind == "Coins" then
		return Lang.t("wheel.sliceMinutes", { minutes = reward.minutes })
	end
	return Lang.t("wheel.sliceAmount", { amount = reward.amount })
end

local function circle(target: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = target
end

local function textStroke(label: TextLabel | TextButton, thickness: number)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Thickness = thickness
	stroke.Color = UiKit.DARK
	stroke.Parent = label
end

local function fieldColor(index: number): Color3
	local rgb = GameConfig.luckyWheel.fields[index].color
	return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

-- Angle (degrees, clockwise from the top) of a field's middle on the wheel.
local function fieldAngle(index: number): number
	return (index - 1) * 360 / #GameConfig.luckyWheel.fields
end

function WheelMenu.start()
	if not Features.new(GameConfig.features).enabled("luckyWheel") then
		return
	end
	local player = Players.LocalPlayer
	local spinWheel = Net.event("SpinWheel")
	local fieldCount = #GameConfig.luckyWheel.fields

	local gui = Instance.new("ScreenGui")
	gui.Name = "WheelMenu"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	UiKit.autoScale(gui)

	local toggle: () -> () = function() end
	local openButton = SideBar.register({
		id = TILE_ID,
		order = 80,
		text = Lang.t("side.wheel"),
		color = TILE_COLOR,
		icon = { shape = "wheel" },
		open = function()
			toggle()
		end,
	})
	-- No pulsing hint for the wheel (#118): the red dot alone shows a free spin.

	-- Menu panel (#118 redesign): purple header, wheel stage on the left, prize cards,
	-- free spin tickets and the spin button on the right.
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundColor3 = UiKit.CREAM
	panel.Visible = false
	panel.ClipsDescendants = true
	UiKit.corner(panel, 24)
	UiKit.stroke(panel, 4)
	UiKit.placeMenu(gui, panel, PANEL_SIZE)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.BackgroundColor3 = PURPLE
	header.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
	header.Parent = panel
	local headerGradient = Instance.new("UIGradient")
	headerGradient.Color = ColorSequence.new(PURPLE, PURPLE_DARK)
	headerGradient.Rotation = 90
	headerGradient.Parent = header

	local title = UiKit.label(header, Lang.t("wheel.title"))
	title.Position = UDim2.fromOffset(28, 12)
	title.Size = UDim2.new(1, -140, 0, 60)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = UiKit.CREAM
	textStroke(title, 3)

	local closeButton = UiKit.button(panel, "X", UiKit.RED)
	closeButton.Name = "Close"
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, -12, 0, 6)
	closeButton.Size = UDim2.fromOffset(72, 72)
	closeButton.ZIndex = 3

	-- Wheel stage: gold ring with blinking bulbs, the live 3D wheel inside, a red pointer
	-- on top and a round spin button in the middle.
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.BackgroundColor3 = UiKit.COIN
	stage.Position = UDim2.fromOffset(24, HEADER_HEIGHT + 20)
	stage.Size = UDim2.fromOffset(STAGE_SIZE, STAGE_SIZE)
	circle(stage)
	UiKit.stroke(stage, 4)
	stage.Parent = panel
	local ringGradient = Instance.new("UIGradient")
	ringGradient.Color = ColorSequence.new(Color3.fromRGB(255, 226, 120), Color3.fromRGB(220, 150, 30))
	ringGradient.Rotation = 45
	ringGradient.Parent = stage

	local bulbs: { Frame } = {}
	for index = 1, BULBS do
		local a = (index - 1) / BULBS * math.pi * 2
		local r = STAGE_SIZE / 2 - RING / 2
		local bulb = Instance.new("Frame")
		bulb.Name = `Bulb{index}`
		bulb.AnchorPoint = Vector2.new(0.5, 0.5)
		bulb.Position = UDim2.fromOffset(STAGE_SIZE / 2 + r * math.sin(a), STAGE_SIZE / 2 - r * math.cos(a))
		bulb.Size = UDim2.fromOffset(12, 12)
		bulb.BackgroundColor3 = UiKit.CREAM
		bulb.ZIndex = 2
		circle(bulb)
		UiKit.stroke(bulb, 2)
		bulb.Parent = stage
		bulbs[index] = bulb
	end

	-- The wheel disc, drawn in the menu itself (#118: the copy of the 3D wheel did not
	-- show): one coloured slice per field, dark lines between them, an icon and the amount
	-- near the rim. A CanvasGroup turns as a whole (Rotation) and clips to a circle.
	local disc = Instance.new("CanvasGroup")
	disc.Name = "Disc"
	disc.Position = UDim2.fromOffset(RING, RING)
	disc.Size = UDim2.fromOffset(VIEW_SIZE, VIEW_SIZE)
	disc.BackgroundColor3 = UiKit.CREAM
	circle(disc)
	disc.Parent = stage
	local radius = VIEW_SIZE / 2
	local function spoke(angleDeg: number, width: number, length: number, color: Color3, z: number)
		-- A bar from the centre outwards at `angleDeg` (clockwise from the top); a
		-- GuiObject turns around its own middle, so the middle sits at half the length.
		local a = math.rad(angleDeg)
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = color
		bar.Size = UDim2.fromOffset(width, length)
		bar.Position = UDim2.fromOffset(radius + length / 2 * math.sin(a), radius - length / 2 * math.cos(a))
		bar.Rotation = angleDeg
		bar.ZIndex = z
		bar.Parent = disc
	end
	local span = 360 / fieldCount
	local fillStep = 1.5
	local fillWidth = math.ceil(2 * radius * math.sin(math.rad(fillStep / 2))) + 3
	for index = 1, fieldCount do
		local middle = fieldAngle(index)
		local from = middle - span / 2
		local steps = math.ceil(span / fillStep)
		for k = 0, steps do
			spoke(from + k * span / steps, fillWidth, radius, fieldColor(index), 1)
		end
		spoke(from, 4, radius, UiKit.DARK, 2)
	end
	-- Inner edge of the ring.
	local discStroke = UiKit.stroke(disc, 4)
	discStroke.Color = UiKit.DARK

	-- Icon and amount of each field, near the rim, turned like the field.
	for index = 1, fieldCount do
		local a = math.rad(fieldAngle(index))
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Size = UDim2.fromOffset(96, 84)
		holder.Position = UDim2.fromOffset(radius + radius * 0.66 * math.sin(a), radius - radius * 0.66 * math.cos(a))
		holder.Rotation = fieldAngle(index)
		holder.ZIndex = 3
		holder.Parent = disc
		local icon = UiKit.label(holder, fieldIcon(index))
		icon.Size = UDim2.new(1, 0, 0, 42)
		icon.ZIndex = 3
		local amount = UiKit.label(holder, fieldAmount(index))
		amount.Position = UDim2.fromOffset(0, 44)
		amount.Size = UDim2.new(1, 0, 0, 32)
		amount.TextColor3 = UiKit.CREAM
		amount.ZIndex = 3
		textStroke(amount, 2.5)
	end

	local pointer = UiKit.label(stage, "▼")
	pointer.Name = "Pointer"
	pointer.AnchorPoint = Vector2.new(0.5, 0.5)
	pointer.Position = UDim2.new(0.5, 0, 0, 10)
	pointer.Size = UDim2.fromOffset(56, 56)
	pointer.TextColor3 = UiKit.RED
	pointer.ZIndex = 5
	textStroke(pointer, 3)

	local hubButton = UiKit.button(stage, Lang.t("wheel.hub"), UiKit.RED)
	hubButton.Name = "Hub"
	hubButton.AnchorPoint = Vector2.new(0.5, 0.5)
	hubButton.Position = UDim2.fromScale(0.5, 0.5)
	hubButton.Size = UDim2.fromOffset(HUB_SIZE, HUB_SIZE)
	hubButton.ZIndex = 5
	-- Round instead of UiKit's rounded square; its border stroke turns gold.
	for _, child in hubButton:GetChildren() do
		if child:IsA("UICorner") then
			child.CornerRadius = UDim.new(0.5, 0)
		elseif child:IsA("UIStroke") and child.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
			child.Color = UiKit.COIN
			child.Thickness = 5
		end
	end

	-- Right column -----------------------------------------------------------------
	local rightX = 24 + STAGE_SIZE + 24
	local rightWidth = -(rightX + 24)

	local prizesTitle = UiKit.label(panel, Lang.t("wheel.prizes"))
	prizesTitle.Position = UDim2.fromOffset(rightX, HEADER_HEIGHT + 14)
	prizesTitle.Size = UDim2.new(1, rightWidth, 0, 32)
	prizesTitle.TextXAlignment = Enum.TextXAlignment.Left

	-- Prize cards, two columns: colour strip, icon + reward, chance.
	local grid = Instance.new("Frame")
	grid.Name = "Fields"
	grid.BackgroundTransparency = 1
	grid.Position = UDim2.fromOffset(rightX, HEADER_HEIGHT + 52)
	grid.Size = UDim2.new(1, rightWidth, 0, 4 * (CARD_HEIGHT + 8))
	grid.Parent = panel
	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellPadding = UDim2.fromOffset(8, 8)
	gridLayout.CellSize = UDim2.new(0.5, -4, 0, CARD_HEIGHT)
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.Parent = grid
	local rows: { { reward: TextLabel, chance: TextLabel } } = {}
	for index = 1, fieldCount do
		local jackpot = GameConfig.luckyWheel.fields[index].jackpot
		local card = Instance.new("Frame")
		card.Name = `Field{index}`
		card.LayoutOrder = index
		card.BackgroundColor3 = if jackpot then Color3.fromRGB(255, 226, 120) else Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		UiKit.corner(card, 12)
		local cardStroke = UiKit.stroke(card, if jackpot then 3 else 2)
		if jackpot then
			cardStroke.Color = Color3.fromRGB(200, 130, 20)
		end
		card.Parent = grid
		local strip = Instance.new("Frame")
		strip.BackgroundColor3 = fieldColor(index)
		strip.BorderSizePixel = 0
		strip.Size = UDim2.new(0, 10, 1, 0)
		strip.Parent = card
		local icon = UiKit.label(card, fieldIcon(index))
		icon.Position = UDim2.fromOffset(14, 6)
		icon.Size = UDim2.fromOffset(40, CARD_HEIGHT - 12)
		local reward = UiKit.label(card, "")
		reward.Position = UDim2.fromOffset(56, 4)
		reward.Size = UDim2.new(1, -62, 0, 30)
		reward.TextXAlignment = Enum.TextXAlignment.Left
		local chance = UiKit.label(card, "")
		chance.Position = UDim2.fromOffset(56, 32)
		chance.Size = UDim2.new(1, -62, 0, 20)
		chance.TextXAlignment = Enum.TextXAlignment.Left
		chance.TextColor3 = Color3.fromRGB(110, 80, 55)
		rows[index] = { reward = reward, chance = chance }
	end

	-- Free spin tickets (filled = still free today) and the status line.
	local ticketY = HEADER_HEIGHT + 52 + 4 * (CARD_HEIGHT + 8) + 2
	local tickets = Instance.new("Frame")
	tickets.Name = "Tickets"
	tickets.BackgroundTransparency = 1
	tickets.Position = UDim2.fromOffset(rightX, ticketY)
	tickets.Size = UDim2.new(1, rightWidth, 0, 34)
	tickets.Parent = panel
	local ticketLayout = Instance.new("UIListLayout")
	ticketLayout.FillDirection = Enum.FillDirection.Horizontal
	ticketLayout.Padding = UDim.new(0, 6)
	ticketLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ticketLayout.Parent = tickets
	local ticketLabels: { TextLabel } = {}

	local hintColor = Color3.fromRGB(110, 80, 55)
	local status = UiKit.label(panel, "")
	status.Position = UDim2.fromOffset(rightX, ticketY + 30)
	status.Size = UDim2.new(1, rightWidth, 0, 26)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextColor3 = hintColor

	local spinButton = UiKit.button(panel, "", UiKit.GREEN)
	spinButton.Name = "Spin"
	spinButton.AnchorPoint = Vector2.new(0, 1)
	spinButton.Position = UDim2.new(0, rightX, 1, -16)
	spinButton.Size = UDim2.new(1, rightWidth, 0, 60)
	local priceIcon = Instance.new("Frame")
	priceIcon.BackgroundTransparency = 1
	priceIcon.AnchorPoint = Vector2.new(1, 0.5)
	priceIcon.Position = UDim2.new(1, -6, 0.5, 0)
	priceIcon.Size = UDim2.fromOffset(34, 34)
	priceIcon.Parent = spinButton
	UiKit.gemIcon(priceIcon, 34)

	-- Win banner over the wheel at the end of a spin, with a little confetti.
	local winBanner = Instance.new("Frame")
	winBanner.Name = "WinBanner"
	winBanner.AnchorPoint = Vector2.new(0.5, 0.5)
	winBanner.Position = UDim2.fromScale(0.5, 0.5)
	winBanner.Size = UDim2.new(0.86, 0, 0, 120)
	winBanner.BackgroundColor3 = UiKit.CREAM
	winBanner.ZIndex = 8
	winBanner.Visible = false
	UiKit.corner(winBanner, 18)
	local bannerStroke = UiKit.stroke(winBanner, 4)
	bannerStroke.Color = Color3.fromRGB(220, 150, 30)
	winBanner.Parent = stage
	local winTitle = UiKit.label(winBanner, "")
	winTitle.Position = UDim2.fromOffset(10, 8)
	winTitle.Size = UDim2.new(1, -20, 0, 50)
	winTitle.TextColor3 = UiKit.COIN
	winTitle.ZIndex = 9
	textStroke(winTitle, 3)
	local winLabel = UiKit.label(winBanner, "")
	winLabel.Position = UDim2.fromOffset(10, 60)
	winLabel.Size = UDim2.new(1, -20, 0, 48)
	winLabel.ZIndex = 9

	local confettiColors = {
		UiKit.RED,
		UiKit.GREEN,
		UiKit.COIN,
		UiKit.GEM,
		PURPLE,
		UiKit.ORANGE,
	}
	local function confetti(amount: number)
		for k = 1, amount do
			local piece = Instance.new("Frame")
			piece.BorderSizePixel = 0
			piece.BackgroundColor3 = confettiColors[(k - 1) % #confettiColors + 1]
			piece.Size = UDim2.fromOffset(math.random(6, 11), math.random(10, 16))
			piece.Position = UDim2.fromOffset(math.random(20, STAGE_SIZE - 20), -10)
			piece.Rotation = math.random(0, 360)
			piece.ZIndex = 7
			piece.Parent = stage
			local fall = TweenInfo.new(1.2 + math.random() * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(piece, fall, {
				Position = UDim2.fromOffset(piece.Position.X.Offset + math.random(-60, 60), STAGE_SIZE + 10),
				Rotation = piece.Rotation + math.random(-360, 360),
				BackgroundTransparency = 0.4,
			}):Play()
			task.delay(2.2, function()
				piece:Destroy()
			end)
		end
	end

	-- Golden flash for the jackpot (only with screen flashes on).
	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = UiKit.COIN
	flash.BackgroundTransparency = 1
	flash.ZIndex = 10
	flash.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")

	-- State ------------------------------------------------------------------
	local current = readStatus(player)
	local syncedAt = os.clock()
	local angle = 0 -- current disc angle (degrees, clockwise)
	local spinning = false
	local waiting = false

	-- The world wheel (built by the server on the spawn island); it turns with the menu disc.
	local worldDisc: Model? = nil
	local worldDiscPivot: CFrame? = nil
	local worldLights: { BasePart } = {}

	local function lightsOf(model: Instance): { BasePart }
		local out = {}
		local folder = model:FindFirstChild("Lights")
		if folder then
			for _, child in folder:GetChildren() do
				if child:IsA("BasePart") then
					table.insert(out, child)
				end
			end
		end
		return out
	end

	local function applyAngle()
		-- Disc pivot = hub part, whose X axis points to the viewer: turning by -angle about
		-- it turns the disc clockwise as seen from the front.
		if worldDisc and worldDiscPivot then
			worldDisc:PivotTo(worldDiscPivot * CFrame.Angles(-math.rad(angle), 0, 0))
		end
		disc.Rotation = angle
	end

	local function attachWheel(model: Model)
		local found = model:WaitForChild("Disc", 10)
		if not (found and found:IsA("Model")) then
			return
		end
		worldDisc = found
		worldDiscPivot = found:GetPivot()
		worldLights = lightsOf(model)
		applyAngle()
		-- Click on the 3D wheel opens the menu.
		for _, item in model:GetDescendants() do
			if item:IsA("ClickDetector") then
				item.MouseClick:Connect(function(who: Player)
					if who == player and not panel.Visible then
						toggle()
					end
				end)
			end
		end
	end
	task.spawn(function()
		local island = Workspace:WaitForChild("SpawnIsland", 60)
		local model = island and island:WaitForChild("LuckyWheel", 60)
		if model and model:IsA("Model") then
			attachWheel(model)
		end
	end)
	applyAngle()

	-- UI updates ---------------------------------------------------------------
	local function bonusLeft(): number
		return if current.bonusSeconds >= 0 then current.bonusSeconds - (os.clock() - syncedAt) else -1
	end

	-- A message (win, refusal) stays until this time (os.clock()) before the status returns.
	local messageUntil = 0
	local function updateStatusLine()
		if os.clock() < messageUntil then
			return
		end
		if current.free > 0 then
			status.Text = Lang.t("wheel.freeLeft", { left = current.free, total = current.freeTotal })
		elseif bonusLeft() > 0 then
			status.Text = Lang.t("wheel.bonusIn", { time = clockText(bonusLeft()) })
		else
			status.Text = Lang.t("wheel.noFreeLeft")
		end
	end

	local function updateTickets()
		local total = math.max(current.freeTotal, 0)
		while #ticketLabels < total do
			local ticket = UiKit.label(tickets, "🎟️")
			ticket.Size = UDim2.fromOffset(40, 34)
			table.insert(ticketLabels, ticket)
		end
		for index, ticket in ticketLabels do
			ticket.Visible = index <= total
			-- Used tickets fade out; the left ones are the free spins still open today.
			ticket.TextTransparency = if index <= current.free then 0 else 0.7
		end
	end

	local function updateButton()
		hubButton.Text = if spinning or waiting then "…" else Lang.t("wheel.hub")
		hubButton.BackgroundColor3 = if spinning or waiting then UiKit.GREY else UiKit.RED
		if spinning or waiting then
			spinButton.Text = Lang.t("wheel.spinning")
			spinButton.BackgroundColor3 = UiKit.GREY
			priceIcon.Visible = false
		elseif current.free > 0 then
			spinButton.Text = if current.free > 1
				then Lang.t("wheel.spinFreeCount", { count = current.free })
				else Lang.t("wheel.spinFree")
			spinButton.BackgroundColor3 = UiKit.GREEN
			priceIcon.Visible = false
		else
			spinButton.Text = Lang.t("wheel.spinPaid", { price = Lang.integer(current.price) })
			local gems = player:GetAttribute("Gems")
			local affordable = type(gems) == "number" and gems >= current.price
			spinButton.BackgroundColor3 = if affordable then UiKit.ORANGE else UiKit.GREY
			priceIcon.Visible = true
		end
	end

	local function updateRows()
		for index, row in rows do
			local field = current.fields[index]
			if field then
				row.reward.Text = UiKit.rewardsText(field.rewards)
				row.chance.Text = if field.jackpot
					then `{Lang.t("wheel.jackpot")} · {percentText(field.chance)}`
					else percentText(field.chance)
			end
		end
	end

	local function sync()
		current = readStatus(player)
		syncedAt = os.clock()
		SideBar.setBadge(TILE_ID, current.free > 0)
		SideBar.setCaption(TILE_ID, nil) -- #118: only the red dot shows a free spin
		updateButton()
		updateTickets()
		updateStatusLine()
		if panel.Visible then
			updateRows()
		end
	end
	player:GetAttributeChangedSignal("Wheel"):Connect(sync)
	player:GetAttributeChangedSignal("Gems"):Connect(updateButton)
	sync()

	local statusId = 0
	local function showMessage(text: string, color: Color3)
		statusId += 1
		local myId = statusId
		messageUntil = os.clock() + 2.5
		status.Text = text
		status.TextColor3 = color
		task.delay(2.5, function()
			if statusId == myId then
				messageUntil = 0
				status.TextColor3 = hintColor
				updateStatusLine()
			end
		end)
	end

	-- Lights: slow alternating blink, fast running light while spinning.
	local lightStep = 0
	local lastLight = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local interval = if spinning then 0.08 else 0.5
		if now - lastLight >= interval then
			lastLight = now
			lightStep += 1
			for _, lights in { worldLights } do
				for index, light in lights do
					local on = if spinning then (index + lightStep) % 4 == 0 else (index + lightStep) % 2 == 0
					light.Color = if on then UiKit.COIN else UiKit.CREAM
				end
			end
			if panel.Visible then
				for index, bulb in bulbs do
					local on = if spinning then (index + lightStep) % 4 == 0 else (index + lightStep) % 2 == 0
					bulb.BackgroundColor3 = if on then Color3.fromRGB(255, 250, 200) else Color3.fromRGB(200, 120, 20)
				end
			end
			if not spinning then
				updateStatusLine()
			end
		end
	end)

	local function close()
		panel.Visible = false
	end
	UiKit.registerMenu(MENU_ID, close)

	toggle = function()
		UiKit.pop(openButton)
		if panel.Visible then
			close()
			return
		end
		updateRows()
		updateButton()
		panel.Visible = true
		UiKit.menuOpened(MENU_ID)
		UiKit.pop(panel)
	end
	closeButton.Activated:Connect(close)

	local function requestSpin(source: GuiObject)
		if spinning or waiting then
			return
		end
		UiKit.pop(source)
		waiting = true
		winBanner.Visible = false
		updateButton()
		spinWheel:FireServer(current.free > 0)
		-- No answer (e.g. feature switched off on the server): free the button again.
		task.delay(5, function()
			if waiting then
				waiting = false
				updateButton()
			end
		end)
	end
	spinButton.Activated:Connect(function()
		requestSpin(spinButton)
	end)
	hubButton.Activated:Connect(function()
		requestSpin(hubButton)
	end)

	local function celebrate(fieldIndex: number, rewards: { Reward })
		local field = GameConfig.luckyWheel.fields[fieldIndex]
		local jackpot = field ~= nil and field.jackpot
		winTitle.Text = if jackpot then `⭐ {Lang.t("wheel.jackpot")} ⭐` else Lang.t("wheel.winTitle")
		winLabel.Text = `+{UiKit.rewardsText(rewards)}`
		if jackpot then
			Sounds.play("Rebirth")
			if Settings.screenFlashes() then
				flash.BackgroundTransparency = 0.3
				TweenService:Create(flash, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
			end
		end
		Sounds.play("WheelWin")
		winBanner.Visible = true
		UiKit.pop(winBanner, 0.5)
		confetti(if jackpot then 60 else 24)
		showMessage(Lang.t("wheel.won", { rewards = UiKit.rewardsText(rewards) }), Color3.fromRGB(40, 150, 60))
		task.delay(3, function()
			if not spinning then
				winBanner.Visible = false
			end
		end)
	end

	local function spinTo(fieldIndex: number, rewards: { Reward })
		spinning = true
		updateButton()
		local segment = 360 / fieldCount
		local jitter = (math.random() - 0.5) * segment * 0.6
		local target = (-fieldAngle(fieldIndex) + jitter) % 360
		local start = angle
		local delta = TURNS * 360 + (target - start % 360) % 360
		local began = os.clock()
		local lastTick = math.floor((start + segment / 2) / segment)
		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			local t = math.min(1, (os.clock() - began) / SPIN_SECONDS)
			angle = start + delta * (1 - (1 - t) ^ 3)
			applyAngle()
			local passed = math.floor((angle + segment / 2) / segment)
			if passed ~= lastTick then
				lastTick = passed
				Sounds.play("WheelTick")
			end
			if t >= 1 then
				connection:Disconnect()
				angle %= 360
				applyAngle()
				spinning = false
				updateButton()
				updateStatusLine()
				celebrate(fieldIndex, rewards)
			end
		end)
	end

	Net.event("WheelResult").OnClientEvent:Connect(function(ok: boolean, fieldOrReason: any, rewards: { Reward })
		waiting = false
		if ok and type(fieldOrReason) == "number" then
			if not panel.Visible then
				toggle()
			end
			spinTo(fieldOrReason, rewards)
		else
			updateButton()
			local key = `wheel.{fieldOrReason}`
			local text = Lang.t(key)
			showMessage(if text == key then Lang.t("common.notNow") else text, UiKit.RED)
		end
	end)

	-- Prompt on the 3D wheel: text in the player's language, opens the menu.
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		if prompt.Name == PROMPT_NAME then
			prompt.ActionText = Lang.t("sign.wheelPrompt")
			prompt.ObjectText = Lang.t("sign.wheel")
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if prompt.Name == PROMPT_NAME and who == player and not panel.Visible then
			toggle()
		end
	end)
end

return WheelMenu
