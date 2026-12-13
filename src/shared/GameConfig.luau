--!strict
-- Central game configuration: every balancing number lives here.
-- Pure data, no Roblox API, so the game rules can be tested outside Roblox (Lune).
-- New worlds and toppings are added here only.

local GameConfig = {
	-- MEGA UPDATE feature switches (#73): one boolean per new feature. A switched-off
	-- feature shows no UI and its server handlers refuse requests (Shared.Features).
	-- New feature: add its id here (default true) and check it via Features.new(...).
	features = {
		-- Foundation and tools
		adminPanel = true, -- admin panel, only user 372358501
		analytics = true, -- funnel events (tutorial, first unlocks, first rebirth, quests)
		-- Worlds and rebirth
		eventWorlds = true, -- event islands with their own currency (prepared only)
		worldMenu = true, -- world menu with cards and 3D preview
		worldIntro = true, -- camera flight on the first visit of a world
		rebirthPreview = true, -- rebirth menu shows multiplier before/after and opened worlds
		-- Pets
		petMerge = true, -- 5 equal -> Gold, 5 Gold -> Rainbow
		shinyPets = true,
		secretPets = true, -- rarity "Secret", one pet per world
		secretAnnouncement = true, -- message to all servers on a Secret hatch
		petLevels = true,
		petIndex = true,
		toppingIndex = true,
		petAutoDelete = true,
		petMultiDelete = true,
		petLock = true,
		petDetails = true, -- pet detail card
		petTeams = true,
		petRename = true,
		petAuras = true, -- auras, shine and animations
		effectiveEggChances = true, -- egg panel shows chances incl. potions/upgrades
		-- Gameplay
		goldenToppings = true, -- incl. the "Gold Luck" gem upgrade
		newPotions = true, -- Shiny, Gold, Mega
		dailyQuests = true,
		weeklyQuests = true,
		luckyWheel = true,
		codes = true,
		hiddenChests = true,
		loginCalendar30 = true, -- 30-day login calendar
		travelingMerchant = true,
		friendsBonus = true,
		weather = true,
		dayNight = true,
		worldDeco = true, -- scripted decoration of the new worlds (corals, ruins, bubbles, lights; #82)
		-- Progress and social
		stats = true, -- lifetime statistics
		badges = true,
		titles = true,
		profile = true,
		newLeaderboards = true, -- eggs opened, toppings collected
		weeklyChampion = true,
		-- Look and UI
		sideBar = true, -- new HUD side bar with tiles and red dots
		settings = true,
		spawnMarketplace = true, -- spawn island stands (wheel, update board, merchant)
		christmasCountdown = true,
		whatsNew = true,
		juice = true,
		loadingScreen = true,
		featureHints = true,
	},

	-- Loading screen (#111): seconds. It stays at least minSeconds (so the first tip can
	-- be read), goes away once the game has loaded, and always after maxSeconds; from
	-- skipAfterSeconds on a tap hides it. Switch: features.loadingScreen.
	loadingScreen = {
		minSeconds = 2.5,
		maxSeconds = 15,
		tipSeconds = 4,
		skipAfterSeconds = 5,
		fadeSeconds = 0.6,
	},

	-- Admin panel (#74): only these Roblox user ids see it and may run its actions
	-- (checked on the server for every action, in Studio and live).
	-- Badges (#103): created by the user in the Creator Hub (texts and icon ideas in
	-- docs/store/badges.md); badgeId 0 = placeholder, skipped without error until filled
	-- in. Awarded by the server when reached and retroactively on join. kind: see
	-- rules.badgeReached. Switch: features.badges.
	badges = {
		{ id = "Welcome", badgeId = 0, kind = "Welcome" },
		{ id = "Coins1K", badgeId = 0, kind = "CoinsEarned", goal = 1e3 },
		{ id = "Coins1M", badgeId = 0, kind = "CoinsEarned", goal = 1e6 },
		{ id = "Coins1B", badgeId = 0, kind = "CoinsEarned", goal = 1e9 },
		{ id = "Coins1T", badgeId = 0, kind = "CoinsEarned", goal = 1e12 },
		{ id = "Toppings100", badgeId = 0, kind = "ToppingsCollected", goal = 100 },
		{ id = "Toppings10K", badgeId = 0, kind = "ToppingsCollected", goal = 1e4 },
		{ id = "Toppings1M", badgeId = 0, kind = "ToppingsCollected", goal = 1e6 },
		{ id = "Eggs10", badgeId = 0, kind = "EggsOpened", goal = 10 },
		{ id = "Eggs100", badgeId = 0, kind = "EggsOpened", goal = 100 },
		{ id = "Eggs1K", badgeId = 0, kind = "EggsOpened", goal = 1e3 },
		{ id = "Eggs10K", badgeId = 0, kind = "EggsOpened", goal = 1e4 },
		{ id = "FirstLegendary", badgeId = 0, kind = "Rarity", rarity = "Legendary" },
		{ id = "FirstMythic", badgeId = 0, kind = "Rarity", rarity = "Mythic" },
		{ id = "FirstShiny", badgeId = 0, kind = "Shiny" },
		{ id = "FirstSecret", badgeId = 0, kind = "Rarity", rarity = "Secret" },
	},

	-- Titles over the head (#103), in rank order: world = highest world ever reached
	-- (index), rebirths = rebirths done, weekly = Weekly Champion (granted by #109).
	-- Without a choice the last unlocked one is shown. Texts: title.<id>. Switch:
	-- features.titles.
	titles = {
		{ id = "Newbie" },
		{ id = "Collector", world = 3 },
		{ id = "OvenPro", world = 5 },
		{ id = "Chef", rebirths = 1 },
		{ id = "MasterChef", world = 10 },
		{ id = "Legend", world = 15 },
		{ id = "PizzaGod", rebirths = 10 },
		{ id = "WeeklyChampion", weekly = true },
	},

	admin = {
		userIds = { 372358501 },
	},

	save = {
		-- DataStore of all player states. MEGA UPDATE (#73): fresh start for everybody
		-- in a new store; the old "PlayerState" store is left untouched (no migration).
		storeName = "PlayerState_Mega1",
		-- Seconds between periodic saves of every player (also renews the session lock).
		autosaveSeconds = 120,
		-- A session lock older than this is treated as orphaned (its server crashed)
		-- and may be taken over. Must be clearly longer than autosaveSeconds.
		lockExpirySeconds = 300,
		-- While another server holds a fresh lock, loading retries this often ...
		lockRetrySeconds = 5,
		-- ... for at most this long; then the player is kicked with a hint to rejoin.
		lockWaitSeconds = 60,
	},

	-- Global leaderboards on the spawn island (#38): one ordered DataStore per board,
	-- written on every periodic save and on leave; every server reads the top entries
	-- this often. Board ids match rules.leaderboardScores; boards are shown in this
	-- order on the island's panels. Bump a store name to start a board over.
	leaderboards = {
		refreshSeconds = 120,
		top = 10,
		boards = {
			{ id = "Playtime", store = "Leaderboard_Playtime_mega1", title = "⏱ Spielzeit", format = "Duration" },
			{
				id = "CoinsEarned",
				store = "Leaderboard_CoinsEarned_mega1",
				title = "💰 Münzen verdient",
				format = "Number",
			},
			{ id = "Rebirths", store = "Leaderboard_Rebirths_mega1", title = "🔁 Rebirths", format = "Number" },
			-- New boards (#109) on the reserved spots Board4/Board5 of the spawn island (#106):
			-- lifetime top 10, plus a weekly store per week (weeklyStore .. week .. "_mega1");
			-- last week's top `championTop` of each get the Weekly Champion title (#103).
			{
				id = "EggsOpened",
				store = "Leaderboard_EggsOpened_mega1",
				weeklyStore = "Leaderboard_EggsOpened_week",
				title = "🥚 Eier geöffnet",
				format = "Number",
				anchor = "Board4",
				feature = "newLeaderboards",
			},
			{
				id = "ToppingsCollected",
				store = "Leaderboard_ToppingsCollected_mega1",
				weeklyStore = "Leaderboard_ToppingsCollected_week",
				title = "🍕 Beläge gesammelt",
				format = "Number",
				anchor = "Board5",
				feature = "newLeaderboards",
			},
		},
		championTop = 3,
	},

	pizza = {
		-- Toppings a new player's pizza can hold.
		startCapacity = 2,
	},

	collect = {
		-- Max distance (studs) between player and topping for clicking/tapping it.
		range = 10,
		-- Pickup radius (studs, horizontal) when walking over toppings with auto-collect on.
		autoRadius = 4,
	},

	toppingField = {
		-- Toppings lying around per world at the same time.
		count = 60,
		-- Seconds until a collected topping reappears at a random spot.
		respawnSeconds = 5,
	},

	-- Topping id -> display name and sell value in coins.
	toppings = {
		Salami = { displayName = "Salami", displayNameEn = "Salami", value = 2 },
		Mushroom = { displayName = "Pilz", displayNameEn = "Mushroom", value = 4 },
		Mozzarella = { displayName = "Mozzarella", displayNameEn = "Mozzarella", value = 10 },
		-- Values per world (#108): set so a rebirth run takes ~45-90 min (docs/balancing.md);
		-- the step between two worlds follows the rebirths planned between them (x1.5-x20).
		-- World 1 values were doubled for a quick start (#108).
		-- World 2 (Bauernhof).
		Onion = { displayName = "Zwiebel", displayNameEn = "Onion", value = 4 },
		BellPepper = { displayName = "Paprika", displayNameEn = "Bell Pepper", value = 8 },
		Corn = { displayName = "Mais", displayNameEn = "Corn", value = 12 },
		Ham = { displayName = "Schinken", displayNameEn = "Ham", value = 20 },
		-- World 3 (Strand).
		Tuna = { displayName = "Thunfisch", displayNameEn = "Tuna", value = 25 },
		Shrimp = { displayName = "Garnele", displayNameEn = "Shrimp", value = 45 },
		Pineapple = { displayName = "Ananas", displayNameEn = "Pineapple", value = 65 },
		-- World 4 (Eisberge).
		FrozenPeas = { displayName = "Gefrorene Erbsen", displayNameEn = "Frozen Peas", value = 100 },
		Salmon = { displayName = "Lachs", displayNameEn = "Salmon", value = 180 },
		IcebergLettuce = { displayName = "Eisberg-Salat", displayNameEn = "Iceberg Lettuce", value = 260 },
		-- World 5 (Vulkan; the pizza stays at 12 until shop 3).
		Chili = { displayName = "Chili", displayNameEn = "Chili", value = 260 },
		Pepperoni = { displayName = "Peperoni", displayNameEn = "Hot Pepper", value = 440 },
		Jalapeno = { displayName = "Jalapeño", displayNameEn = "Jalapeño", value = 650 },
		-- World 6 (Süßigkeitenland).
		ChocolateChips = { displayName = "Schoko-Stücke", displayNameEn = "Choco Chips", value = 420 },
		GummyBears = { displayName = "Gummibärchen", displayNameEn = "Gummy Bears", value = 710 },
		Marshmallow = { displayName = "Marshmallow", displayNameEn = "Marshmallow", value = 1000 },
		-- World 7 (Weltraum).
		MoonCheese = { displayName = "Mond-Käse", displayNameEn = "Moon Cheese", value = 620 },
		StarOlives = { displayName = "Sternen-Oliven", displayNameEn = "Star Olives", value = 1100 },
		AlienMushroom = { displayName = "Alien-Pilz", displayNameEn = "Alien Mushroom", value = 1600 },
		-- World 8 (Atlantis, #82).
		Seaweed = { displayName = "Seetang", displayNameEn = "Seaweed", value = 1300 },
		PearlCapers = { displayName = "Perlen-Kapern", displayNameEn = "Pearl Capers", value = 2200 },
		SquidRings = { displayName = "Tintenfisch-Ringe", displayNameEn = "Squid Rings", value = 3200 },
		-- World 9 (Jungle Temple, #83).
		Mango = { displayName = "Mango", displayNameEn = "Mango", value = 4200 },
		CocoaBean = { displayName = "Kakaobohne", displayNameEn = "Cocoa Bean", value = 7300 },
		DragonFruit = { displayName = "Drachenfrucht", displayNameEn = "Dragon Fruit", value = 11000 },
		-- World 10 (Desert Pyramids, #84).
		Date = { displayName = "Dattel", displayNameEn = "Date", value = 32000 },
		PricklyPear = { displayName = "Kaktusfeige", displayNameEn = "Prickly Pear", value = 56000 },
		DesertTruffle = { displayName = "Wüsten-Trüffel", displayNameEn = "Desert Truffle", value = 82000 },
		-- World 11 (Haunted Castle, #85).
		Pumpkin = { displayName = "Kürbis", displayNameEn = "Pumpkin", value = 260000 },
		GhostMushroom = { displayName = "Geister-Pilz", displayNameEn = "Ghost Mushroom", value = 470000 },
		GummyBatWings = {
			displayName = "Gummi-Fledermausflügel",
			displayNameEn = "Gummy Bat Wings",
			value = 690000,
		},
		-- World 12 (Dino Age, #86).
		FernSpinach = { displayName = "Farn-Spinat", displayNameEn = "Fern Spinach", value = 1400000 },
		PrehistoricEgg = { displayName = "Urzeit-Ei", displayNameEn = "Prehistoric Egg", value = 2500000 },
		AmberHoney = { displayName = "Bernstein-Honig", displayNameEn = "Amber Honey", value = 3700000 },
		-- World 13 (Crystal Cave, #87).
		CrystalSalt = { displayName = "Kristall-Salz", displayNameEn = "Crystal Salt", value = 6600000 },
		GlowMushroom = { displayName = "Leucht-Pilz", displayNameEn = "Glow Mushroom", value = 12000000 },
		AmethystOlive = { displayName = "Amethyst-Olive", displayNameEn = "Amethyst Olive", value = 17000000 },
		-- World 14 (Cloud City, #88).
		CloudMozzarella = { displayName = "Wolken-Mozzarella", displayNameEn = "Cloud Mozzarella", value = 120000000 },
		SunflowerSeeds = { displayName = "Sonnenblumenkerne", displayNameEn = "Sunflower Seeds", value = 200000000 },
		Starfruit = { displayName = "Sternfrucht", displayNameEn = "Starfruit", value = 290000000 },
		-- World 15 (Pizza Paradise, #89).
		GoldSalami = { displayName = "Gold-Salami", displayNameEn = "Gold Salami", value = 420000000 },
		DiamondCheese = { displayName = "Diamant-Käse", displayNameEn = "Diamond Cheese", value = 730000000 },
		RainbowBasil = { displayName = "Regenbogen-Basilikum", displayNameEn = "Rainbow Basil", value = 1100000000 },
	},

	-- Coin upgrades bought in shops. `levels` are in buy order: price in coins and the
	-- effect at that level (pizza space in toppings, range/magnet radius in studs).
	-- Level 0 is the base value (pizza.startCapacity, collect.range, no magnet).
	-- Levels beyond a shop's maxLevel show up there as "im größeren Shop erhältlich".
	upgrades = {
		PizzaSpace = {
			displayName = "Pizza-Platz",
			displayNameEn = "Pizza Space",
			description = "Mehr Beläge pro Pizza",
			descriptionEn = "More toppings per pizza",
			levels = {
				-- Shop 1 (world 1)
				{ price = 15, value = 3 }, -- first upgrade after ~3 rounds (#23, #108: world 1 values doubled)
				{ price = 26, value = 4 },
				{ price = 48, value = 6 },
				-- Shop 2 (world 4)
				{ price = 1600, value = 8 },
				{ price = 4500, value = 10 },
				{ price = 11000, value = 12 },
				-- Shop 3 (world 7): bought on the way to the first rebirth (below its price).
				{ price = 860000, value = 15 },
				{ price = 2200000, value = 20 },
			},
		},
		CollectRange = {
			displayName = "Reichweite",
			displayNameEn = "Reach",
			description = "Beläge aus größerer Entfernung antippen",
			descriptionEn = "Tap toppings from farther away",
			levels = {
				{ price = 25, value = 14 },
				{ price = 26, value = 18 },
				{ price = 110, value = 22 },
				{ price = 2500, value = 26 },
				{ price = 7300, value = 30 },
				{ price = 15000, value = 35 },
				-- Shop 3 (world 7)
				{ price = 650000, value = 40 },
				{ price = 1500000, value = 45 },
			},
		},
		Magnet = {
			displayName = "Magnet",
			displayNameEn = "Magnet",
			description = "Zieht Beläge beim Auto-Sammeln an",
			descriptionEn = "Pulls in toppings while auto-collecting",
			levels = {
				{ price = 77, value = 12 },
				{ price = 8700, value = 18 },
				{ price = 20000, value = 25 },
				-- Shop 3 (world 7)
				{ price = 750000, value = 32 },
				{ price = 1800000, value = 40 },
			},
		},

		-- Gem counter: same shape, but `currency = "Gems"` (paid with gems). Staged per shop like coin upgrades.
		PetSlots = {
			displayName = "Pet-Plätze",
			displayNameEn = "Pet Slots",
			description = "Mehr Pets gleichzeitig ausrüsten",
			descriptionEn = "Equip more pets at once",
			currency = "Gems",
			levels = {
				-- Shop 1 (world 1)
				{ price = 40, value = 4 },
				{ price = 120, value = 5 },
				-- Shop 2 (world 4)
				{ price = 250, value = 6 },
				{ price = 450, value = 7 },
				-- Shop 3 (world 7)
				{ price = 700, value = 8 },
				-- New levels (#108): world 10, 12 and 15 shops.
				{ price = 750, value = 9 },
				{ price = 950, value = 10 },
				{ price = 1200, value = 11 },
			},
		},
		InventorySpace = {
			displayName = "Inventar",
			displayNameEn = "Inventory",
			description = "Mehr Platz für Pets",
			descriptionEn = "More room for pets",
			currency = "Gems",
			levels = {
				-- Base inventory +50 % (#108): every level 1.5x as before.
				{ price = 30, value = 110 },
				{ price = 100, value = 150 },
				{ price = 300, value = 225 },
				{ price = 800, value = 300 },
				{ price = 1500, value = 450 },
				-- New levels (#108): world 10, 12 and 15 shops.
				{ price = 2200, value = 600 },
				{ price = 3000, value = 750 },
				{ price = 4000, value = 900 },
			},
		},
		WalkSpeed = {
			displayName = "Laufgeschwindigkeit",
			displayNameEn = "Walk Speed",
			description = "Schneller laufen",
			descriptionEn = "Walk faster",
			currency = "Gems",
			levels = {
				{ price = 40, value = 19 },
				{ price = 120, value = 22 },
				{ price = 350, value = 25 },
				{ price = 900, value = 28 },
				{ price = 2000, value = 32 },
			},
		},
		TripleOpen = {
			displayName = "3 Eier auf einmal",
			displayNameEn = "3 Eggs at Once",
			description = "Schaltet „3 öffnen“ an jedem Ei frei",
			descriptionEn = "Unlocks “Open 3” at every egg",
			currency = "Gems",
			-- value = eggs per press.
			levels = {
				{ price = 150, value = 3 },
			},
		},
		-- Golden toppings (#94): value = chance that a topping is golden for the player
		-- (level 0 = goldenToppings.chance). Hidden and not sold while the feature is off.
		GoldLuck = {
			displayName = "Gold-Glück",
			displayNameEn = "Gold Luck",
			description = "Mehr goldene Beläge (10-facher Wert)",
			descriptionEn = "More golden toppings (10x value)",
			currency = "Gems",
			feature = "goldenToppings",
			levels = {
				-- Shop 1 (world 1)
				{ price = 60, value = 0.012 },
				{ price = 180, value = 0.014 },
				-- Shop 2 (world 4)
				{ price = 450, value = 0.016 },
				{ price = 1100, value = 0.018 },
				-- Shop 3 (world 7)
				{ price = 2500, value = 0.02 },
			},
		},
	},

	petSlots = {
		-- Pets a new player can equip at the same time.
		start = 3,
	},

	inventory = {
		-- Pets a new player can own. A full inventory blocks opening eggs. +50 % in #108.
		start = 75,
	},

	movement = {
		-- Walk speed (studs/s) before the WalkSpeed gem upgrade (Roblox default).
		walkSpeed = 16,
	},

	-- Second currency. Target (#72, #108): about 20-40 gems per hour from regular sources
	-- (gem toppings, deliveries, play time gifts, calendar), plus quests (~45 a day), wheel
	-- and hidden chests once a day. Measured by tools/BalanceSim (docs/balancing.md).
	gems = {
		-- Id of the gem topping in a ToppingField (not a config.toppings entry: it never goes on the pizza).
		toppingId = "Gem",
		-- Chance that a spawning topping is a gem topping instead, and how many gems it gives.
		toppingChance = 1 / 600,
		toppingMin = 1,
		toppingMax = 3,
	},

	-- Golden toppings (#94): every normal topping has `chance` to be golden for a player
	-- (raised by the GoldLuck gem upgrade and gold-chance potions, never by weather) and
	-- then sells for `valueMultiplier` x its value. Kept separate from normal toppings in
	-- the rules (collect result `golden`, pizza `pizzaGolden`) for the index and quests.
	goldenToppings = {
		chance = 0.01,
		valueMultiplier = 10,
	},

	-- New HUD buttons that pulse (with a short explanation) until the player opened them
	-- once; remembered per player (GameRules.markHintSeen): play time gifts (#36) and the
	-- rebirth button (#35, pulses the first time a rebirth is affordable). Also one-time
	-- windows: "WhatsNew1" = the "What's new" window of the MEGA UPDATE (#106).
	-- Feature hints (#113, client FeatureHints, switch features.featureHints): "Merge"
	-- (first time 5 equal pets), "Quests", "Wheel" (first free spin), "Index", "Settings".
	hints = { "Gifts", "Rebirth", "WhatsNew1", "Merge", "Quests", "Wheel", "Index", "Settings" },

	-- Spawn island as a marketplace (#106): "Neu im Update!" board and "What's new"
	-- window (shown once per player: the hint `whatsNewHint` is remembered when the
	-- player closes it), and the Christmas countdown sign. The countdown counts German
	-- calendar days until `countdownTo` (GameRules.christmasCountdown) and is hidden from
	-- that day on (the event itself is a later update).
	spawnMarket = {
		whatsNewHint = "WhatsNew1",
		countdownTo = { year = 2026, month = 12, day = 18 },
		-- Seconds between countdown sign updates on the server.
		countdownRefreshSeconds = 60,
	},

	-- Income estimate (GameRules.incomePerMinute): average topping value of the highest
	-- unlocked world x pizza space x rounds per minute x coin multiplier (pets, rebirths).
	income = {
		-- Assumed rounds per minute (collect a full pizza and sell it).
		roundsPerMinute = 2,
	},

	-- Codes (#99, feature "codes"): typed in the settings menu, once per player, case does not
	-- matter. Key = code in upper case; `expires` = last valid minute in German time
	-- (optional); rewards like gifts, a potion reward with `potionId` pays that potion.
	codes = {
		WELCOME = {
			rewards = { { kind = "Gems", amount = 50 } },
			expires = { year = 2026, month = 12, day = 31, hour = 23, minute = 59 },
		},
		PIZZA = {
			rewards = { { kind = "Potion", amount = 2, potionId = "Luck" } },
			expires = { year = 2026, month = 12, day = 31, hour = 23, minute = 59 },
		},
	},

	-- Lucky wheel (#98, feature "luckyWheel"): 1 free spin per German day + 1 more after
	-- bonusSpinMinutes of play time that day, further spins for spinPrice gems. The server
	-- draws the field by weight (sum 100 = percent). "Coins" pays `minutes` of the player's
	-- income (rules.incomePerMinute, at least minCoins); potions are random ones like gifts.
	-- Travelling merchant (#107, feature "travelingMerchant"): stand on the reserved spot of
	-- the spawn island (Anchors.MerchantAnchor). Comes every periodSeconds (counted from the
	-- clock in UTC, so at even UTC hours on every server) for durationSeconds, announced
	-- announceSeconds before. Pays in gems; `limit` = buys per visit and player.
	-- Pet: on about `chance` of the visits (fixed per visit number, the same everywhere).
	travelingMerchant = {
		periodSeconds = 2 * 3600,
		durationSeconds = 600,
		announceSeconds = 120,
		potion = { potionId = "Mega", priceFactor = 0.5, limit = 3 },
		-- The first egg of the player's best unlocked world, x10 Secret chance.
		egg = { price = 60, secretMultiplier = 10, limit = 3 },
		pet = { petId = "MerchantCamel", price = 750, chance = 0.35, limit = 1 },
	},

	-- Hidden chests (#100, feature "hiddenChests"): one hidden chest per listed world (spot =
	-- islands.themes[world].secretChest), `gems` gems once per German day and chest. The
	-- server accepts an opening within `reach` studs; the chest sparkles for players within
	-- `sparkleDistance` studs while it is still closed for them today.
	hiddenChests = {
		-- #108: 5 (was 10), so all five chests add at most 25 gems a day.
		gems = 5,
		reach = 12,
		sparkleDistance = 30,
		worlds = { "Beach", "CandyLand", "JungleTemple", "DinoAge", "PizzaParadise" },
	},
	-- Average per spin: ~5.5 gems + 0.4 potions + ~3 minutes of income, so a paid spin
	-- (25 gems) is a gamble, the two free spins add ~11 gems a day (kept in #108).
	luckyWheel = {
		spinPrice = 25,
		freeSpinsPerDay = 1,
		bonusSpinMinutes = 30,
		minCoins = 50,
		-- Wheel order (clockwise from the top); `color` = field colour on wheel and menu.
		fields = {
			{ id = "Coins5", weight = 24, color = { 255, 200, 40 }, rewards = { { kind = "Coins", minutes = 5 } } },
			{ id = "Gems5", weight = 20, color = { 60, 230, 255 }, rewards = { { kind = "Gems", amount = 5 } } },
			{ id = "Potion1", weight = 15, color = { 170, 110, 230 }, rewards = { { kind = "Potion", amount = 1 } } },
			{ id = "Gems10", weight = 12, color = { 40, 170, 230 }, rewards = { { kind = "Gems", amount = 10 } } },
			{ id = "Coins15", weight = 14, color = { 240, 150, 30 }, rewards = { { kind = "Coins", minutes = 15 } } },
			{ id = "Potion2", weight = 8, color = { 130, 70, 200 }, rewards = { { kind = "Potion", amount = 2 } } },
			{ id = "Gems25", weight = 5, color = { 30, 110, 210 }, rewards = { { kind = "Gems", amount = 25 } } },
			{
				id = "Jackpot",
				weight = 2,
				jackpot = true,
				color = { 230, 70, 50 },
				rewards = { { kind = "Gems", amount = 100 }, { kind = "Potion", amount = 3 } },
			},
		},
	},

	-- Play time gifts: reached after `minutes` of play time on a German day (the day's
	-- play time starts over at midnight German time), each claimable once per day.
	-- Fixed rewards, independent of progress: Gems / Potion (`amount`; a potion is a random
	-- one, like delivery orders). No coins. Gifts give 16 gems a day, the 30-day calendar
	-- about 8 a day on average (#108): with gem toppings and deliveries ~39 gems an hour
	-- for a 60 minute day (20-40 gems/hour target, docs/balancing.md).
	gifts = {
		{ minutes = 5, rewards = { { kind = "Gems", amount = 3 } } },
		{ minutes = 10, rewards = { { kind = "Gems", amount = 4 } } },
		{ minutes = 15, rewards = { { kind = "Potion", amount = 1 } } },
		{ minutes = 25, rewards = { { kind = "Potion", amount = 1 } } },
		{ minutes = 40, rewards = { { kind = "Gems", amount = 4 } } },
		{ minutes = 60, rewards = { { kind = "Gems", amount = 5 }, { kind = "Potion", amount = 1 } } },
	},

	-- Login calendar: one reward per German day (new day at midnight German time). Claimed
	-- on the following day, the series goes on to the next calendar day; a missed day
	-- starts over at day 1, and so does the day after day 7. Fixed gems and potions like
	-- gifts (85 gems a week).
	loginCalendar = {
		{ rewards = { { kind = "Gems", amount = 5 } } },
		{ rewards = { { kind = "Gems", amount = 10 } } },
		{ rewards = { { kind = "Potion", amount = 1 } } },
		{ rewards = { { kind = "Potion", amount = 1 } } },
		{ rewards = { { kind = "Gems", amount = 20 } } },
		{ rewards = { { kind = "Potion", amount = 2 } } },
		{ rewards = { { kind = "Gems", amount = 50 }, { kind = "Potion", amount = 3 } } },
	},

	-- 30-day login calendar (#101, feature loginCalendar30; replaces loginCalendar while on,
	-- same series rules: a missed day starts over at day 1, after day 30 back to day 1).
	-- Big reward days (`big`, highlighted in the menu): 7, 14 and 30; day 30 gives the
	-- exclusive calendar pet (CalendarFox, in no egg). #108: 250 gems in 30 days = ~8.3 a day
	-- (was 384), so the regular gem sources stay below 40 an hour for a 60 minute day.
	loginCalendar30 = {
		{ rewards = { { kind = "Gems", amount = 3 } } }, -- 1
		{ rewards = { { kind = "Gems", amount = 6 } } }, -- 2
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 3
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 4
		{ rewards = { { kind = "Gems", amount = 10 } } }, -- 5
		{ rewards = { { kind = "Potion", amount = 2 } } }, -- 6
		{ big = true, rewards = { { kind = "Gems", amount = 35 }, { kind = "Potion", amount = 3 } } }, -- 7
		{ rewards = { { kind = "Gems", amount = 5 } } }, -- 8
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 9
		{ rewards = { { kind = "Gems", amount = 6 } } }, -- 10
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 11
		{ rewards = { { kind = "Gems", amount = 8 } } }, -- 12
		{ rewards = { { kind = "Potion", amount = 2 } } }, -- 13
		{ big = true, rewards = { { kind = "Gems", amount = 40 }, { kind = "Potion", amount = 3 } } }, -- 14
		{ rewards = { { kind = "Gems", amount = 6 } } }, -- 15
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 16
		{ rewards = { { kind = "Gems", amount = 8 } } }, -- 17
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 18
		{ rewards = { { kind = "Gems", amount = 10 } } }, -- 19
		{ rewards = { { kind = "Potion", amount = 2 } } }, -- 20
		{ rewards = { { kind = "Gems", amount = 13 } } }, -- 21
		{ rewards = { { kind = "Gems", amount = 6 } } }, -- 22
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 23
		{ rewards = { { kind = "Gems", amount = 8 } } }, -- 24
		{ rewards = { { kind = "Potion", amount = 1 } } }, -- 25
		{ rewards = { { kind = "Gems", amount = 10 } } }, -- 26
		{ rewards = { { kind = "Potion", amount = 2 } } }, -- 27
		{ rewards = { { kind = "Gems", amount = 16 } } }, -- 28
		{ rewards = { { kind = "Gems", amount = 10 }, { kind = "Potion", amount = 2 } } }, -- 29
		{
			big = true,
			rewards = {
				{ kind = "Pet", amount = 1, petId = "CalendarFox" },
				{ kind = "Gems", amount = 50 },
				{ kind = "Potion", amount = 3 },
			},
		}, -- 30
	},

	-- Daily and weekly quests (#97, GameRules "Quests"). Daily: `dailyCount` quests per German
	-- day, each paying one of `dailyRewards` (drawn when the quest is made); all of them
	-- done = bonus chest; `freeRerolls` rerolls a day, then `rerollGems` each. Bonus chests
	-- on `streakDays` days in a row = streak chest. Weekly: `weeklyCount` bigger quests,
	-- new ones on Monday 00:00 German time. Gem budget: ~3 x 8 x 1/2 + 20 + 100/7 = ~46 a day
	-- from dailies, ~13 a day from weeklies.
	-- `kinds`: the pool, drawn without repeats inside a set. Goal = base + perWorld x (index
	-- of the highest unlocked world - 1); EarnCoins: `incomeMinutes` x the income per minute
	-- (rules.incomePerMinute). `feature`: only drawn while that switch is on; `minWorld`:
	-- only from that world index on. Kinds whose progress source does not exist yet
	-- (OpenChest #100) are only drawn once GameRules.QUEST_SOURCES lists them.
	quests = {
		dailyCount = 3,
		weeklyCount = 3,
		dailyRewards = {
			{ kind = "Gems", amount = 8, weight = 1 },
			{ kind = "Potion", amount = 1, weight = 1 },
		},
		weeklyRewards = {
			{ kind = "Gems", amount = 30, weight = 1 },
		},
		bonusRewards = { { kind = "Gems", amount = 20 }, { kind = "Potion", amount = 1 } },
		freeRerolls = 1,
		rerollGems = 10,
		streakDays = 7,
		-- `potionId`: that potion (Mega, #96); a random one while it is switched off.
		streakRewards = { { kind = "Gems", amount = 100 }, { kind = "Potion", amount = 1, potionId = "Mega" } },
		kinds = {
			{ id = "CollectToppings", daily = { base = 60, perWorld = 20 }, weekly = { base = 400, perWorld = 120 } },
			{ id = "SellPizzas", daily = { base = 10, perWorld = 2 }, weekly = { base = 60, perWorld = 12 } },
			{ id = "OpenEggs", daily = { base = 3, perWorld = 1 }, weekly = { base = 20, perWorld = 5 } },
			{ id = "Deliveries", daily = { base = 2, perWorld = 0 }, weekly = { base = 10, perWorld = 1 } },
			{ id = "EarnCoins", daily = { incomeMinutes = 10 }, weekly = { incomeMinutes = 60 } },
			{ id = "PlayMinutes", daily = { base = 15, perWorld = 0 }, weekly = { base = 120, perWorld = 0 } },
			{
				id = "MergePets",
				feature = "petMerge",
				daily = { base = 1, perWorld = 0 },
				weekly = { base = 3, perWorld = 0 },
			},
			{
				id = "GoldenToppings",
				feature = "goldenToppings",
				daily = { base = 2, perWorld = 0 },
				weekly = { base = 10, perWorld = 1 },
			},
			{
				id = "SpinWheel",
				feature = "luckyWheel",
				daily = { base = 2, perWorld = 0 },
				weekly = { base = 10, perWorld = 0 },
			},
			{
				id = "OpenChest",
				feature = "hiddenChests",
				minWorld = 3,
				daily = { base = 1, perWorld = 0 },
				weekly = { base = 4, perWorld = 0 },
			},
			-- Daily only, and only while the next world is in reach (rebirths); see rules.
			{ id = "UnlockWorld", daily = { base = 1, perWorld = 0 } },
		},
	},

	-- Potions: bought with gems at a shop's gem counter, kept in the potion inventory and
	-- drunk from there. Each runs `durationSeconds` of play time (it pauses while offline);
	-- drinking the same kind again adds its duration to the time left.
	potions = {
		Coins = {
			displayName = "Münz-Trank",
			displayNameEn = "Coin Potion",
			description = "Doppelte Münzen beim Verkaufen",
			descriptionEn = "Double coins when selling",
			price = 25,
			durationSeconds = 600,
			coinMultiplier = 2,
		},
		Luck = {
			displayName = "Glücks-Trank",
			displayNameEn = "Luck Potion",
			description = "Seltene Pets kommen öfter aus Eiern",
			descriptionEn = "Rare pets hatch more often",
			price = 30,
			durationSeconds = 600,
			-- Egg chances are multiplied per rarity, then scaled back to 100 %.
			rarityWeights = {
				Common = 1,
				Uncommon = 1.2,
				Rare = 1.5,
				Epic = 2,
				Legendary = 2.5,
				Mythic = 3,
				-- Secret pets (#81): not in the chance table, a separate roll (secretPets.chance x 2).
				Secret = 2,
			},
			-- Shiny chance (#80) x2 while it runs (1 in 200 -> 1 in 100).
			shinyChanceMultiplier = 2,
		},
		Speed = {
			displayName = "Speed-Trank",
			displayNameEn = "Speed Potion",
			description = "Schneller laufen",
			descriptionEn = "Walk faster",
			price = 15,
			durationSeconds = 600,
			-- Multiplies the walk speed (including the WalkSpeed upgrade).
			walkSpeedMultiplier = 1.5,
		},
		-- New potions (#96), behind features.newPotions (`feature`). Prices (#108): Shiny and
		-- Gold 35, Mega 90 (a bit cheaper than coin + luck + speed = 70 + the convenience).
		Shiny = {
			displayName = "Shiny-Trank",
			displayNameEn = "Shiny Potion",
			description = "Doppelte Shiny-Chance beim Schlüpfen",
			descriptionEn = "Double shiny chance when hatching",
			price = 35,
			durationSeconds = 600,
			feature = "newPotions",
			-- Shiny chance (#80) x2 while it runs; stacks with the luck potion (1 in 50).
			shinyChanceMultiplier = 2,
		},
		Gold = {
			displayName = "Gold-Trank",
			displayNameEn = "Gold Potion",
			description = "Doppelte Chance auf goldene Beläge",
			descriptionEn = "Double chance of golden toppings",
			price = 35,
			durationSeconds = 600,
			feature = "newPotions",
			-- Golden topping chance (#94) x2 while it runs, on top of Gold Luck.
			goldenChanceMultiplier = 2,
		},
		Mega = {
			displayName = "Mega-Trank",
			displayNameEn = "Mega Potion",
			description = "Münz-, Glücks- und Speed-Trank in einem",
			descriptionEn = "Coin, luck and speed potion in one",
			price = 90,
			durationSeconds = 600,
			feature = "newPotions",
			-- Works like these potions at once (each effect counts once, so Mega + coin
			-- potion is still coins x2).
			includes = { "Coins", "Luck", "Speed" },
			-- Never a random potion reward (gifts, wheel, deliveries ...); only where it is
			-- named (quest streak, merchant).
			randomReward = false,
		},
	},

	-- Delivery service: every world has a phone and a delivery van. The phone rings with
	-- an order (toppings of the highest unlocked world, at most the pizza space); accepted,
	-- it has to be delivered at the van within the time limit. Faster = bigger reward.
	delivery = {
		-- Seconds of quiet phone after an order or call ended (and after joining it rings at once).
		callIntervalSeconds = 150,
		-- Seconds to deliver an accepted order; afterwards it expires (nothing else is lost).
		timeLimitSeconds = 180,
		-- Fewest toppings in an order (never more than the pizza holds).
		minToppings = 2,
		-- Reward x (1 + speedBonus x share of the time left): up to +50 % for instant delivery.
		speedBonus = 0.5,
		-- Coin reward = topping values x pet bonus x coin potion x coinFactor (x speed),
		-- i.e. about 3-4.5 times what selling the same toppings would pay.
		coinFactor = 3,
		-- Gem reward: base drawn from gemsMin..gemsBaseMax, x speed, at most gemsMax (3-10).
		gemsMin = 3,
		gemsBaseMax = 7,
		gemsMax = 10,
		-- Potion reward (a random potion): 1, or 2 when delivered with at least this share of time left.
		fastPotionShare = 0.5,
		-- Chance of each reward kind (relative weights). Gems kept low for the 20-40 gems/hour
		-- target (#108: gems 20 -> 7, potions 15 -> 20).
		rewardWeights = {
			{ reward = "Coins", weight = 73 },
			{ reward = "Gems", weight = 7 },
			{ reward = "Potion", weight = 20 },
		},
	},

	-- Rebirth: pay coins to start over (coins, coin upgrades and worlds are reset) with a
	-- permanently higher coin multiplier for selling and delivery coins (not gems).
	-- Balancing #108 (docs/balancing.md): the price doubles with every rebirth, a world k
	-- costs about 0.8x the rebirth price of the run it is planned for (world 5: 0.25x), so
	-- a run takes ~45-90 min and world 15 comes after ~30 rebirths and ~40 h of play.
	rebirth = {
		-- Price of the first rebirth: about 50 min of play in world 4 (first run ~80 min).
		startPrice = 300000,
		-- Each further rebirth costs this many times the one before.
		priceFactor = 2,
		-- Coin multiplier = 1 + multiplierPerRebirth x rebirths (1 rebirth = x1.25, 4 = x2, ...).
		multiplierPerRebirth = 0.25,
	},

	-- New-player tutorial: collect toppings -> sell -> buy an upgrade -> open an egg.
	tutorial = {
		-- Toppings to collect in the first step (must fit on the starting pizza).
		collectToppings = 2,
	},

	-- Pet rarities. `order` sorts from common (1) to rarest; `color` is RGB 0-255.
	rarities = {
		Common = { displayName = "Gewöhnlich", displayNameEn = "Common", order = 1, color = { 190, 190, 190 } },
		Uncommon = { displayName = "Ungewöhnlich", displayNameEn = "Uncommon", order = 2, color = { 90, 200, 90 } },
		Rare = { displayName = "Selten", displayNameEn = "Rare", order = 3, color = { 70, 150, 255 } },
		Epic = { displayName = "Episch", displayNameEn = "Epic", order = 4, color = { 170, 80, 240 } },
		Legendary = { displayName = "Legendär", displayNameEn = "Legendary", order = 5, color = { 255, 170, 30 } },
		Mythic = { displayName = "Mythisch", displayNameEn = "Mythic", order = 6, color = { 255, 60, 120 } },
		-- One pet per world, never in an egg's chance table (#81, see `secretPets`).
		Secret = { displayName = "Geheim", displayNameEn = "Secret", order = 7, color = { 20, 235, 210 } },
	},

	-- Secret pets (#81): every egg of a world with a `secretPet` first rolls this chance
	-- (per egg, x the luck potion's rarityWeights.Secret); a hit hatches that pet instead
	-- of one from the chance table. A hit is announced on all servers (MessagingService).
	secretPets = {
		chance = 1 / 20000,
		-- Server side throttle of the global announcement: at most this many per window
		-- per server (MessagingService allows ~150 + 60 x players publishes per minute).
		announceMax = 5,
		announceWindowSeconds = 60,
	},

	-- Pet variants (#80): `count` equal pets of the `from` variant merge into one of this
	-- variant (always succeeds). `bonusMultiplier` scales the pet's config bonus
	-- (GameRules.petBonus). Names: Texts "pets.variant.<id>".
	petVariants = {
		order = { "Normal", "Gold", "Rainbow" },
		Normal = { bonusMultiplier = 1 },
		Gold = { from = "Normal", count = 5, bonusMultiplier = 2.5 },
		Rainbow = { from = "Gold", count = 5, bonusMultiplier = 6 },
	},

	-- Shiny pets (#80): every hatched pet rolls this chance (x the `shinyChanceMultiplier`
	-- of running potions); Shiny adds +50 % on top of the variant (also Gold/Rainbow).
	shinyPets = {
		chance = 1 / 200,
		bonusMultiplier = 1.5,
	},

	-- Pet levels (#90): equipped pets gain `xpPerSecond` XP per second of play time.
	-- `xpToNext[n]` = XP from level n to n + 1 (here: seconds of play time, ~5.2 h to
	-- level 10 in total). Every level above 1 adds `bonusPerLevel` to the pet's effective
	-- bonus (x1.02 per level, x1.18 at level 10; GameRules.petBonus). Merging keeps the
	-- highest level of the used pets.
	petLevels = {
		maxLevel = 10,
		bonusPerLevel = 0.02,
		xpPerSecond = 1,
		xpToNext = { 300, 600, 900, 1200, 1800, 2400, 3000, 3600, 4800 },
	},

	-- Pet index (#95, switch features.petIndex): finding every egg pet of a world (Secret
	-- not needed; deleted, auto-deleted and merged pets count) gives a permanent coin
	-- bonus of `worldBonus` per complete world, multiplied into the coin multiplier.
	-- +4 % per world (#108; spec: 3-5 %), +60 % with all 15 worlds. Gold/Rainbow/Shiny stars
	-- and the topping index (features.toppingIndex) give no reward.
	petIndex = { worldBonus = 0.04 },

	-- Friends bonus (#102, switch features.friendsBonus): +perFriend coins per friend on the
	-- same server, at most +max; multiplied into the coin multiplier like the index bonus.
	friendsBonus = { perFriend = 0.1, max = 0.3 },

	-- Pet management (#91): saved pet teams, longest custom pet name (characters, filtered
	-- by TextService on the server) and rarities that can never be auto-deleted.
	petManagement = {
		teams = 3,
		nameMaxLength = 20,
		noAutoDelete = { "Secret" },
	},

	-- Pet id -> display name, rarity and coin bonus (0.1 = +10 % sell value; bonuses add up).
	-- Pet curve (#108, replaces the flat curve of #57): the best pet of a world (both eggs)
	-- gives +55 % in world 1 and x1.25 per world up to +1250 % in world 15; the other pets of
	-- a world are scaled in the same proportion, Secret pets stay at 2x the world's best.
	pets = {
		DoughHamster = {
			displayName = "Teig-Hamster",
			displayNameEn = "Dough Hamster",
			rarity = "Common",
			bonus = 0.02,
		},
		BasilBunny = {
			displayName = "Basilikum-Hase",
			displayNameEn = "Basil Bunny",
			rarity = "Uncommon",
			bonus = 0.04,
		},
		TomatoCat = { displayName = "Tomaten-Katze", displayNameEn = "Tomato Cat", rarity = "Rare", bonus = 0.06 },
		CheeseMouse = { displayName = "Käse-Maus", displayNameEn = "Cheese Mouse", rarity = "Epic", bonus = 0.1 },
		OliveOwl = { displayName = "Oliven-Eule", displayNameEn = "Olive Owl", rarity = "Legendary", bonus = 0.18 },
		PizzaDragon = { displayName = "Pizza-Drache", displayNameEn = "Pizza Dragon", rarity = "Mythic", bonus = 0.37 },
		-- World 2 (Bauernhof)
		FarmChick = { displayName = "Hof-Küken", displayNameEn = "Farm Chick", rarity = "Common", bonus = 0.03 },
		CornPiglet = { displayName = "Mais-Ferkel", displayNameEn = "Corn Piglet", rarity = "Uncommon", bonus = 0.04 },
		PepperGoat = { displayName = "Paprika-Ziege", displayNameEn = "Pepper Goat", rarity = "Rare", bonus = 0.08 },
		OnionCow = { displayName = "Zwiebel-Kuh", displayNameEn = "Onion Cow", rarity = "Epic", bonus = 0.13 },
		HayHorse = { displayName = "Heu-Pferd", displayNameEn = "Hay Horse", rarity = "Legendary", bonus = 0.23 },
		GoldenRooster = {
			displayName = "Goldener Hahn",
			displayNameEn = "Golden Rooster",
			rarity = "Mythic",
			bonus = 0.46,
		},
		-- World 3 (Strand)
		SandCrab = { displayName = "Sand-Krabbe", displayNameEn = "Sand Crab", rarity = "Common", bonus = 0.04 },
		ShellTurtle = {
			displayName = "Muschel-Schildkröte",
			displayNameEn = "Shell Turtle",
			rarity = "Uncommon",
			bonus = 0.06,
		},
		ShrimpSeal = { displayName = "Garnelen-Robbe", displayNameEn = "Shrimp Seal", rarity = "Rare", bonus = 0.1 },
		PineappleParrot = {
			displayName = "Ananas-Papagei",
			displayNameEn = "Pineapple Parrot",
			rarity = "Epic",
			bonus = 0.15,
		},
		TunaDolphin = {
			displayName = "Thunfisch-Delfin",
			displayNameEn = "Tuna Dolphin",
			rarity = "Legendary",
			bonus = 0.28,
		},
		CoralKraken = {
			displayName = "Korallen-Krake",
			displayNameEn = "Coral Kraken",
			rarity = "Mythic",
			bonus = 0.57,
		},
		-- World 4 (Eisberge)
		IcePenguin = { displayName = "Eis-Pinguin", displayNameEn = "Ice Penguin", rarity = "Common", bonus = 0.05 },
		SnowFox = { displayName = "Schnee-Fuchs", displayNameEn = "Snow Fox", rarity = "Uncommon", bonus = 0.07 },
		PeaWalrus = { displayName = "Erbsen-Walross", displayNameEn = "Pea Walrus", rarity = "Rare", bonus = 0.12 },
		SalmonBear = { displayName = "Lachs-Bär", displayNameEn = "Salmon Bear", rarity = "Epic", bonus = 0.19 },
		LettuceYeti = { displayName = "Salat-Yeti", displayNameEn = "Lettuce Yeti", rarity = "Legendary", bonus = 0.36 },
		FrostPhoenix = {
			displayName = "Frost-Phönix",
			displayNameEn = "Frost Phoenix",
			rarity = "Mythic",
			bonus = 0.71,
		},
		-- World 5 (Vulkan)
		LavaLizard = { displayName = "Lava-Echse", displayNameEn = "Lava Lizard", rarity = "Common", bonus = 0.06 },
		ChiliSalamander = {
			displayName = "Chili-Salamander",
			displayNameEn = "Chili Salamander",
			rarity = "Uncommon",
			bonus = 0.09,
		},
		MagmaMole = { displayName = "Magma-Maulwurf", displayNameEn = "Magma Mole", rarity = "Rare", bonus = 0.15 },
		JalapenoGolem = {
			displayName = "Jalapeño-Golem",
			displayNameEn = "Jalapeño Golem",
			rarity = "Epic",
			bonus = 0.24,
		},
		FireWolf = { displayName = "Feuer-Wolf", displayNameEn = "Fire Wolf", rarity = "Legendary", bonus = 0.45 },
		LavaTitan = { displayName = "Lava-Titan", displayNameEn = "Lava Titan", rarity = "Mythic", bonus = 0.89 },
		-- World 6 (Süßigkeitenland)
		GummyWorm = { displayName = "Gummi-Wurm", displayNameEn = "Gummy Worm", rarity = "Common", bonus = 0.08 },
		LollipopPoodle = {
			displayName = "Lolli-Pudel",
			displayNameEn = "Lollipop Poodle",
			rarity = "Uncommon",
			bonus = 0.11,
		},
		MarshmallowSheep = {
			displayName = "Marshmallow-Schaf",
			displayNameEn = "Marshmallow Sheep",
			rarity = "Rare",
			bonus = 0.18,
		},
		ChocoBear = { displayName = "Schoko-Bär", displayNameEn = "Choco Bear", rarity = "Epic", bonus = 0.3 },
		CottonCandyUnicorn = {
			displayName = "Zuckerwatte-Einhorn",
			displayNameEn = "Cotton Candy Unicorn",
			rarity = "Legendary",
			bonus = 0.56,
		},
		CaramelGriffin = {
			displayName = "Karamell-Greif",
			displayNameEn = "Caramel Griffin",
			rarity = "Mythic",
			bonus = 1.12,
		},
		-- World 7 (Weltraum)
		MoonMouse = { displayName = "Mond-Maus", displayNameEn = "Moon Mouse", rarity = "Common", bonus = 0.09 },
		StarCat = { displayName = "Sternen-Katze", displayNameEn = "Star Cat", rarity = "Uncommon", bonus = 0.14 },
		AlienFrog = { displayName = "Alien-Frosch", displayNameEn = "Alien Frog", rarity = "Rare", bonus = 0.23 },
		RocketDog = { displayName = "Raketen-Hund", displayNameEn = "Rocket Dog", rarity = "Epic", bonus = 0.37 },
		CometWhale = { displayName = "Kometen-Wal", displayNameEn = "Comet Whale", rarity = "Legendary", bonus = 0.7 },
		GalaxyDragon = {
			displayName = "Galaxie-Drache",
			displayNameEn = "Galaxy Dragon",
			rarity = "Mythic",
			bonus = 1.4,
		},

		-- World 8 (Atlantis-Ei, #82): one egg; its Mythic pet is the world's best (+620 %,
		-- continuing the flat curve), the others scaled like the Space egg. Bonuses: pet curve of #108 (x1.25 per world).
		-- Models: tools/blender/build_world.py Atlantis (one FBX for the whole world).
		KelpSnail = { displayName = "Seetang-Schnecke", displayNameEn = "Kelp Snail", rarity = "Common", bonus = 0.17 },
		BubblePufferfish = {
			displayName = "Blasen-Kugelfisch",
			displayNameEn = "Bubble Pufferfish",
			rarity = "Uncommon",
			bonus = 0.26,
		},
		CaperClownfish = {
			displayName = "Kapern-Clownfisch",
			displayNameEn = "Caper Clownfish",
			rarity = "Rare",
			bonus = 0.44,
		},
		LanternAnglerfish = {
			displayName = "Laternen-Anglerfisch",
			displayNameEn = "Lantern Anglerfish",
			rarity = "Epic",
			bonus = 0.7,
		},
		PearlMantaRay = {
			displayName = "Perlen-Mantarochen",
			displayNameEn = "Pearl Manta Ray",
			rarity = "Legendary",
			bonus = 1.31,
		},
		PoseidonSeaDragon = {
			displayName = "Poseidon-Seedrache",
			displayNameEn = "Poseidon Sea Dragon",
			rarity = "Mythic",
			bonus = 2.62,
		},

		-- World 9 (Dschungel-Ei, #83): one egg; its Mythic pet is the world's best (+760 %,
		-- continuing the flat curve), the others scaled like the Atlantis egg. Bonuses: pet
		-- curve of #108 (x1.25 per world). Models: tools/blender/build_world.py JungleTemple.
		CocoaFrog = { displayName = "Kakao-Frosch", displayNameEn = "Cocoa Frog", rarity = "Common", bonus = 0.22 },
		MangoToucan = {
			displayName = "Mango-Tukan",
			displayNameEn = "Mango Toucan",
			rarity = "Uncommon",
			bonus = 0.33,
		},
		VineSloth = {
			displayName = "Lianen-Faultier",
			displayNameEn = "Vine Sloth",
			rarity = "Rare",
			bonus = 0.55,
		},
		FireflyChameleon = {
			displayName = "Glühwürmchen-Chamäleon",
			displayNameEn = "Firefly Chameleon",
			rarity = "Epic",
			bonus = 0.88,
		},
		DragonFruitJaguar = {
			displayName = "Drachenfrucht-Jaguar",
			displayNameEn = "Dragon Fruit Jaguar",
			rarity = "Legendary",
			bonus = 1.64,
		},
		JadeTempleSerpent = {
			displayName = "Jade-Tempelschlange",
			displayNameEn = "Jade Temple Serpent",
			rarity = "Mythic",
			bonus = 3.28,
		},

		-- World 10 (Pyramiden-Ei, #84): one egg; the Mythic pet continues the flat curve
		-- (+900 %), the others scaled like the Atlantis egg. Bonuses: pet curve of #108 (x1.25 per world).
		-- Models: tools/blender/build_world.py DesertPyramids.
		DateGecko = { displayName = "Dattel-Gecko", displayNameEn = "Date Gecko", rarity = "Common", bonus = 0.27 },
		SandScarab = {
			displayName = "Sand-Skarabäus",
			displayNameEn = "Sand Scarab",
			rarity = "Uncommon",
			bonus = 0.41,
		},
		CactusFennec = {
			displayName = "Kaktus-Fennek",
			displayNameEn = "Cactus Fennec",
			rarity = "Rare",
			bonus = 0.68,
		},
		OasisCamel = { displayName = "Oasen-Kamel", displayNameEn = "Oasis Camel", rarity = "Epic", bonus = 1.09 },
		PharaohCat = {
			displayName = "Pharaonen-Katze",
			displayNameEn = "Pharaoh Cat",
			rarity = "Legendary",
			bonus = 2.05,
		},
		SunSphinx = { displayName = "Sonnen-Sphinx", displayNameEn = "Sun Sphinx", rarity = "Mythic", bonus = 4.1 },
		-- World 11 (Spuk-Ei, #85): friendly spooky pets; the Mythic one is the world's best
		-- (+1040 %, continuing the flat curve after world 10), the others scaled like the
		-- jungle egg. Bonuses: pet curve of #108 (x1.25 per world). Models: tools/blender/build_world.py HauntedCastle.
		PumpkinKitten = {
			displayName = "Kürbis-Kätzchen",
			displayNameEn = "Pumpkin Kitten",
			rarity = "Common",
			bonus = 0.34,
		},
		GhostPuppy = {
			displayName = "Gespenster-Welpe",
			displayNameEn = "Ghost Puppy",
			rarity = "Uncommon",
			bonus = 0.51,
		},
		GummyBat = {
			displayName = "Gummi-Fledermaus",
			displayNameEn = "Gummy Bat",
			rarity = "Rare",
			bonus = 0.86,
		},
		LanternRaven = {
			displayName = "Laternen-Rabe",
			displayNameEn = "Lantern Raven",
			rarity = "Epic",
			bonus = 1.37,
		},
		MoonlightWolf = {
			displayName = "Mondschein-Wolf",
			displayNameEn = "Moonlight Wolf",
			rarity = "Legendary",
			bonus = 2.56,
		},
		PhantomDragon = {
			displayName = "Phantom-Drache",
			displayNameEn = "Phantom Dragon",
			rarity = "Mythic",
			bonus = 5.12,
		},
		-- World 12 (Fossil-Ei, #86): friendly baby dinos; the Mythic one is the world's best
		-- (+1180 %, the flat curve +140 % per world after world 11), the others scaled like
		-- the spooky egg. Bonuses: pet curve of #108 (x1.25 per world). Models: tools/blender/build_world.py DinoAge.
		FernRaptor = { displayName = "Farn-Raptor", displayNameEn = "Fern Raptor", rarity = "Common", bonus = 0.42 },
		MiniTriceratops = {
			displayName = "Mini-Triceratops",
			displayNameEn = "Mini Triceratops",
			rarity = "Uncommon",
			bonus = 0.64,
		},
		AmberStegosaurus = {
			displayName = "Bernstein-Stegosaurus",
			displayNameEn = "Amber Stegosaurus",
			rarity = "Rare",
			bonus = 1.07,
		},
		VolcanoPterodactyl = {
			displayName = "Vulkan-Flugsaurier",
			displayNameEn = "Volcano Pterodactyl",
			rarity = "Epic",
			bonus = 1.71,
		},
		LavaAnkylosaurus = {
			displayName = "Lava-Ankylosaurus",
			displayNameEn = "Lava Ankylosaurus",
			rarity = "Legendary",
			bonus = 3.2,
		},
		PrimalTRex = {
			displayName = "Urzeit-T-Rex",
			displayNameEn = "Primal T-Rex",
			rarity = "Mythic",
			bonus = 6.4,
		},
		-- World 13 (Kristall-Ei, #87): cave critters with crystals; the Mythic one is the
		-- world's best (+1320 %, the flat curve +140 % per world), the others scaled like the
		-- fossil egg. Bonuses: pet curve of #108 (x1.25 per world). Models: tools/blender/build_world.py CrystalCave.
		CrystalBat = {
			displayName = "Kristall-Fledermaus",
			displayNameEn = "Crystal Bat",
			rarity = "Common",
			bonus = 0.53,
		},
		GlowshroomSnail = {
			displayName = "Leuchtpilz-Schnecke",
			displayNameEn = "Glowshroom Snail",
			rarity = "Uncommon",
			bonus = 0.8,
		},
		AmethystHedgehog = {
			displayName = "Amethyst-Igel",
			displayNameEn = "Amethyst Hedgehog",
			rarity = "Rare",
			bonus = 1.33,
		},
		CaveAxolotl = {
			displayName = "Höhlen-Axolotl",
			displayNameEn = "Cave Axolotl",
			rarity = "Epic",
			bonus = 2.13,
		},
		GeodeGolem = {
			displayName = "Geoden-Golem",
			displayNameEn = "Geode Golem",
			rarity = "Legendary",
			bonus = 4,
		},
		PrismDragon = {
			displayName = "Prisma-Drache",
			displayNameEn = "Prism Dragon",
			rarity = "Mythic",
			bonus = 8,
		},
		-- World 14 (Wolken-Ei, #88): sky critters; the Mythic one is the world's best
		-- (+1460 %, the flat curve +140 % per world), the others scaled like the crystal egg.
		-- Bonuses: pet curve of #108 (x1.25 per world). Models: tools/blender/build_world.py CloudCity.
		CloudLamb = {
			displayName = "Wolken-Lamm",
			displayNameEn = "Cloud Lamb",
			rarity = "Common",
			bonus = 0.66,
		},
		SunflowerFinch = {
			displayName = "Sonnenblumen-Fink",
			displayNameEn = "Sunflower Finch",
			rarity = "Uncommon",
			bonus = 1,
		},
		StarfruitBunny = {
			displayName = "Sternfrucht-Hase",
			displayNameEn = "Starfruit Bunny",
			rarity = "Rare",
			bonus = 1.67,
		},
		RainbowHummingbird = {
			displayName = "Regenbogen-Kolibri",
			displayNameEn = "Rainbow Hummingbird",
			rarity = "Epic",
			bonus = 2.67,
		},
		SkyWhale = {
			displayName = "Himmelswal",
			displayNameEn = "Sky Whale",
			rarity = "Legendary",
			bonus = 5,
		},
		SunPegasus = {
			displayName = "Sonnen-Pegasus",
			displayNameEn = "Sun Pegasus",
			rarity = "Mythic",
			bonus = 10,
		},
		-- World 15 (Götter-Ei, #89): the pizza gods; the Mythic one is the world's best
		-- (+1600 %, the flat curve +140 % per world), the others scaled like the cloud egg.
		-- Bonuses: pet curve of #108 (x1.25 per world). Models: tools/blender/build_world.py PizzaParadise.
		GoldSalamiPiglet = {
			displayName = "Gold-Salami-Ferkel",
			displayNameEn = "Gold Salami Piglet",
			rarity = "Common",
			bonus = 0.82,
		},
		DiamondCheeseMouse = {
			displayName = "Diamant-Käse-Maus",
			displayNameEn = "Diamond Cheese Mouse",
			rarity = "Uncommon",
			bonus = 1.25,
		},
		RainbowBasilChameleon = {
			displayName = "Regenbogen-Chamäleon",
			displayNameEn = "Rainbow Chameleon",
			rarity = "Rare",
			bonus = 2.08,
		},
		PizzaPhoenix = {
			displayName = "Pizza-Phönix",
			displayNameEn = "Pizza Phoenix",
			rarity = "Epic",
			bonus = 3.33,
		},
		OvenTitan = {
			displayName = "Ofen-Titan",
			displayNameEn = "Oven Titan",
			rarity = "Legendary",
			bonus = 6.25,
		},
		OlympusPizzaDragon = {
			displayName = "Olymp-Pizzadrache",
			displayNameEn = "Olympus Pizza Dragon",
			rarity = "Mythic",
			bonus = 12.51,
		},

		-- Second egg per world (#39): Selten to Mythisch only, each about 1.5x the bonus of
		-- the same rarity in the world's first egg. Models: tools/blender/build_pets.py (#40).
		-- World 1 (Steinofen-Ei)
		RucolaHedgehog = {
			displayName = "Rucola-Igel",
			displayNameEn = "Arugula Hedgehog",
			rarity = "Rare",
			bonus = 0.09,
		},
		ParmesanRaccoon = {
			displayName = "Parmesan-Waschbär",
			displayNameEn = "Parmesan Raccoon",
			rarity = "Epic",
			bonus = 0.15,
		},
		TruffleFox = {
			displayName = "Trüffel-Fuchs",
			displayNameEn = "Truffle Fox",
			rarity = "Legendary",
			bonus = 0.28,
		},
		StoneOvenPhoenix = {
			displayName = "Steinofen-Phönix",
			displayNameEn = "Stone Oven Phoenix",
			rarity = "Mythic",
			bonus = 0.55,
		},
		-- World 2 (Scheunen-Ei)
		PumpkinCat = { displayName = "Kürbis-Katze", displayNameEn = "Pumpkin Cat", rarity = "Rare", bonus = 0.11 },
		ButterDonkey = { displayName = "Butter-Esel", displayNameEn = "Butter Donkey", rarity = "Epic", bonus = 0.18 },
		HoneyBear = { displayName = "Honig-Bär", displayNameEn = "Honey Bear", rarity = "Legendary", bonus = 0.34 },
		GoldGrainBull = {
			displayName = "Goldkorn-Stier",
			displayNameEn = "Gold Grain Bull",
			rarity = "Mythic",
			bonus = 0.69,
		},
		-- World 3 (Muschel-Ei)
		CoconutMonkey = { displayName = "Kokos-Affe", displayNameEn = "Coconut Monkey", rarity = "Rare", bonus = 0.15 },
		ShellSeahorse = {
			displayName = "Muschel-Seepferdchen",
			displayNameEn = "Shell Seahorse",
			rarity = "Epic",
			bonus = 0.23,
		},
		SardineShark = {
			displayName = "Sardinen-Hai",
			displayNameEn = "Sardine Shark",
			rarity = "Legendary",
			bonus = 0.43,
		},
		PearlSeaSerpent = {
			displayName = "Perlen-Seeschlange",
			displayNameEn = "Pearl Sea Serpent",
			rarity = "Mythic",
			bonus = 0.86,
		},
		-- World 4 (Gletscher-Ei)
		MintReindeer = { displayName = "Minz-Rentier", displayNameEn = "Mint Reindeer", rarity = "Rare", bonus = 0.18 },
		SundaePolarBear = {
			displayName = "Eisbecher-Eisbär",
			displayNameEn = "Sundae Polar Bear",
			rarity = "Epic",
			bonus = 0.28,
		},
		VanillaMammoth = {
			displayName = "Vanille-Mammut",
			displayNameEn = "Vanilla Mammoth",
			rarity = "Legendary",
			bonus = 0.54,
		},
		SorbetNarwhal = {
			displayName = "Sorbet-Narwal",
			displayNameEn = "Sorbet Narwhal",
			rarity = "Mythic",
			bonus = 1.07,
		},
		-- World 5 (Magma-Ei)
		PepperScorpion = {
			displayName = "Pfeffer-Skorpion",
			displayNameEn = "Pepper Scorpion",
			rarity = "Rare",
			bonus = 0.22,
		},
		HabaneroRhino = {
			displayName = "Habanero-Nashorn",
			displayNameEn = "Habanero Rhino",
			rarity = "Epic",
			bonus = 0.36,
		},
		CurryTiger = { displayName = "Curry-Tiger", displayNameEn = "Curry Tiger", rarity = "Legendary", bonus = 0.67 },
		CalzoneHydra = {
			displayName = "Calzone-Hydra",
			displayNameEn = "Calzone Hydra",
			rarity = "Mythic",
			bonus = 1.34,
		},
		-- World 6 (Bonbon-Ei)
		DonutDachshund = {
			displayName = "Donut-Dackel",
			displayNameEn = "Donut Dachshund",
			rarity = "Rare",
			bonus = 0.28,
		},
		PuddingPanda = { displayName = "Pudding-Panda", displayNameEn = "Pudding Panda", rarity = "Epic", bonus = 0.45 },
		LicoricePanther = {
			displayName = "Lakritz-Panther",
			displayNameEn = "Licorice Panther",
			rarity = "Legendary",
			bonus = 0.84,
		},
		CakePegasus = {
			displayName = "Torten-Pegasus",
			displayNameEn = "Cake Pegasus",
			rarity = "Mythic",
			bonus = 1.68,
		},
		-- World 7 (Nebula-Ei)
		MooncakeBunny = {
			displayName = "Mondkuchen-Hase",
			displayNameEn = "Mooncake Bunny",
			rarity = "Rare",
			bonus = 0.35,
		},
		StarfruitJellyfish = {
			displayName = "Sternfrucht-Qualle",
			displayNameEn = "Starfruit Jellyfish",
			rarity = "Epic",
			bonus = 0.56,
		},
		StardustLion = {
			displayName = "Sternenstaub-Löwe",
			displayNameEn = "Stardust Lion",
			rarity = "Legendary",
			bonus = 1.05,
		},
		GalaxyPizzaLeviathan = {
			displayName = "Galaxie-Pizza-Leviathan",
			displayNameEn = "Galaxy Pizza Leviathan",
			rarity = "Mythic",
			bonus = 2.1,
		},
		-- Secret pets (#81): one per world, twice the bonus of the world's best pet.
		-- Models: tools/blender/build_secret_pets.py.
		MozzarellaGhost = {
			displayName = "Mozzarella-Geist",
			displayNameEn = "Mozzarella Ghost",
			rarity = "Secret",
			bonus = 1.1,
		},
		ScarecrowRaven = {
			displayName = "Vogelscheuchen-Rabe",
			displayNameEn = "Scarecrow Raven",
			rarity = "Secret",
			bonus = 1.38,
		},
		TreasureOctopus = {
			displayName = "Schatz-Oktopus",
			displayNameEn = "Treasure Octopus",
			rarity = "Secret",
			bonus = 1.72,
		},
		AuroraWolf = {
			displayName = "Polarlicht-Wolf",
			displayNameEn = "Aurora Wolf",
			rarity = "Secret",
			bonus = 2.15,
		},
		ObsidianDragon = {
			displayName = "Obsidian-Drache",
			displayNameEn = "Obsidian Dragon",
			rarity = "Secret",
			bonus = 2.69,
		},
		GingerbreadGolem = {
			displayName = "Lebkuchen-Golem",
			displayNameEn = "Gingerbread Golem",
			rarity = "Secret",
			bonus = 3.36,
		},
		BlackHoleCat = {
			displayName = "Schwarzloch-Katze",
			displayNameEn = "Black Hole Cat",
			rarity = "Secret",
			bonus = 4.2,
		},
		-- Login calendar pet (#101): only from day 30 of the 30-day calendar, in no egg (and so
		-- not needed for the pet index). Fixed bonus like the Mythic pets of worlds 4-5.
		CalendarFox = {
			displayName = "Kalender-Fuchs",
			displayNameEn = "Calendar Fox",
			rarity = "Mythic",
			-- #108: like the best egg pets around day 30 (world ~12), so the reward stays useful.
			bonus = 5,
			calendarPet = true,
		},
		-- Travelling merchant pet (#107): only from the merchant on some visits, in no egg
		-- (not needed for the pet index). Model: tools/blender/build_merchant_pet.py.
		MerchantCamel = {
			displayName = "Händler-Kamel",
			displayNameEn = "Merchant Camel",
			rarity = "Mythic",
			bonus = 2,
			merchantPet = true,
		},
		PearlKingOtter = {
			displayName = "Perlenkönig-Otter",
			displayNameEn = "Pearl King Otter",
			rarity = "Secret",
			bonus = 5.25,
		},
		GoldenMonkeyKing = {
			displayName = "Goldener Affenkönig",
			displayNameEn = "Golden Monkey King",
			rarity = "Secret",
			bonus = 6.56,
		},
		ScorpionKing = {
			displayName = "Skorpionkönig",
			displayNameEn = "Scorpion King",
			rarity = "Secret",
			bonus = 8.2,
		},
		CountFangtastic = {
			displayName = "Graf Gruselzahn",
			displayNameEn = "Count Fangtastic",
			rarity = "Secret",
			bonus = 10.24,
		},
		PizzasaurusRex = {
			displayName = "Pizzasaurus Rex",
			displayNameEn = "Pizzasaurus Rex",
			rarity = "Secret",
			bonus = 12.81,
		},
		DiamondMoleKing = {
			displayName = "Diamant-Maulwurfkönig",
			displayNameEn = "Diamond Mole King",
			rarity = "Secret",
			bonus = 16.01,
		},
		CloudKingGriffin = {
			displayName = "Wolkenkönig-Greif",
			displayNameEn = "Cloud King Griffin",
			rarity = "Secret",
			bonus = 20.01,
		},
		PizzaZeus = {
			displayName = "Pizza-Zeus",
			displayNameEn = "Pizza Zeus",
			rarity = "Secret",
			bonus = 25.01,
		},
	},

	-- Egg id -> price in coins and pets with their chance in percent (must add up to 100).
	-- Every world has two eggs: the first with 6 pets (Gewöhnlich to Mythisch) and a
	-- second one (#39, `fancy` look) at about 5x the price with 4 stronger pets (Selten
	-- to Mythisch), open as soon as the world is unlocked.
	-- `look`: colours (hex) and pattern of the egg model (tools/blender/build_eggs.py reads
	-- them from here) and of the placeholder egg. Patterns: Spots, Stripes, Waves, Diamonds,
	-- Cracks, Swirl, Stars, Bubbles, Vines, Zigzag, Bats, Footprints, Crystals, Clouds, Slices. `glow` = accent glows (Neon); `fancy` = showier variant
	-- (gold band and beads, meant for a second egg per world).
	eggs = {
		GardenEgg = {
			displayName = "Garten-Ei",
			displayNameEn = "Garden Egg",
			look = { color = "FFF3DC", accent = "E8452E", pattern = "Spots" },
			price = 25,
			pets = {
				{ pet = "DoughHamster", chance = 50 },
				{ pet = "BasilBunny", chance = 28 },
				{ pet = "TomatoCat", chance = 15 },
				{ pet = "CheeseMouse", chance = 5.5 },
				{ pet = "OliveOwl", chance = 1 },
				{ pet = "PizzaDragon", chance = 0.5 },
			},
		},
		StoneOvenEgg = {
			displayName = "Steinofen-Ei",
			displayNameEn = "Stone Oven Egg",
			look = { color = "C9653A", accent = "FFD27A", pattern = "Cracks", fancy = true },
			price = 130,
			pets = {
				{ pet = "RucolaHedgehog", chance = 68 },
				{ pet = "ParmesanRaccoon", chance = 25 },
				{ pet = "TruffleFox", chance = 6 },
				{ pet = "StoneOvenPhoenix", chance = 1 },
			},
		},
		FarmEgg = {
			displayName = "Bauernhof-Ei",
			displayNameEn = "Farm Egg",
			look = { color = "F2CF6B", accent = "8A5A2B", pattern = "Stripes" },
			price = 48,
			pets = {
				{ pet = "FarmChick", chance = 50 },
				{ pet = "CornPiglet", chance = 28 },
				{ pet = "PepperGoat", chance = 15 },
				{ pet = "OnionCow", chance = 5.5 },
				{ pet = "HayHorse", chance = 1 },
				{ pet = "GoldenRooster", chance = 0.5 },
			},
		},
		BarnEgg = {
			displayName = "Scheunen-Ei",
			displayNameEn = "Barn Egg",
			look = { color = "B8322A", accent = "FFFFFF", pattern = "Diamonds", fancy = true },
			price = 240,
			pets = {
				{ pet = "PumpkinCat", chance = 68 },
				{ pet = "ButterDonkey", chance = 25 },
				{ pet = "HoneyBear", chance = 6 },
				{ pet = "GoldGrainBull", chance = 1 },
			},
		},
		BeachEgg = {
			displayName = "Strand-Ei",
			displayNameEn = "Beach Egg",
			look = { color = "4FCFE0", accent = "FFF1C1", pattern = "Waves" },
			price = 500,
			pets = {
				{ pet = "SandCrab", chance = 50 },
				{ pet = "ShellTurtle", chance = 28 },
				{ pet = "ShrimpSeal", chance = 15 },
				{ pet = "PineappleParrot", chance = 5.5 },
				{ pet = "TunaDolphin", chance = 1 },
				{ pet = "CoralKraken", chance = 0.5 },
			},
		},
		ShellEgg = {
			displayName = "Muschel-Ei",
			displayNameEn = "Shell Egg",
			look = { color = "FFD7C9", accent = "E86F8F", pattern = "Swirl", fancy = true },
			price = 2500,
			pets = {
				{ pet = "CoconutMonkey", chance = 68 },
				{ pet = "ShellSeahorse", chance = 25 },
				{ pet = "SardineShark", chance = 6 },
				{ pet = "PearlSeaSerpent", chance = 1 },
			},
		},
		IceEgg = {
			displayName = "Eis-Ei",
			displayNameEn = "Ice Egg",
			look = { color = "DDF3FF", accent = "3E9BE6", pattern = "Diamonds" },
			price = 3700,
			pets = {
				{ pet = "IcePenguin", chance = 50 },
				{ pet = "SnowFox", chance = 28 },
				{ pet = "PeaWalrus", chance = 15 },
				{ pet = "SalmonBear", chance = 5.5 },
				{ pet = "LettuceYeti", chance = 1 },
				{ pet = "FrostPhoenix", chance = 0.5 },
			},
		},
		GlacierEgg = {
			displayName = "Gletscher-Ei",
			displayNameEn = "Glacier Egg",
			look = { color = "8FD8E8", accent = "FFFFFF", pattern = "Stars", fancy = true },
			price = 19000,
			pets = {
				{ pet = "MintReindeer", chance = 68 },
				{ pet = "SundaePolarBear", chance = 25 },
				{ pet = "VanillaMammoth", chance = 6 },
				{ pet = "SorbetNarwhal", chance = 1 },
			},
		},
		VolcanoEgg = {
			displayName = "Vulkan-Ei",
			displayNameEn = "Volcano Egg",
			look = { color = "5A2A24", accent = "FF7A1A", pattern = "Cracks", glow = true },
			price = 10000,
			pets = {
				{ pet = "LavaLizard", chance = 50 },
				{ pet = "ChiliSalamander", chance = 28 },
				{ pet = "MagmaMole", chance = 15 },
				{ pet = "JalapenoGolem", chance = 5.5 },
				{ pet = "FireWolf", chance = 1 },
				{ pet = "LavaTitan", chance = 0.5 },
			},
		},
		MagmaEgg = {
			displayName = "Magma-Ei",
			displayNameEn = "Magma Egg",
			look = { color = "2A1A1A", accent = "FF3A1A", pattern = "Waves", glow = true, fancy = true },
			price = 52000,
			pets = {
				{ pet = "PepperScorpion", chance = 68 },
				{ pet = "HabaneroRhino", chance = 25 },
				{ pet = "CurryTiger", chance = 6 },
				{ pet = "CalzoneHydra", chance = 1 },
			},
		},
		CandyEgg = {
			displayName = "Süßigkeiten-Ei",
			displayNameEn = "Candy Egg",
			look = { color = "FF8CC6", accent = "FFFFFF", pattern = "Swirl" },
			price = 14000,
			pets = {
				{ pet = "GummyWorm", chance = 50 },
				{ pet = "LollipopPoodle", chance = 28 },
				{ pet = "MarshmallowSheep", chance = 15 },
				{ pet = "ChocoBear", chance = 5.5 },
				{ pet = "CottonCandyUnicorn", chance = 1 },
				{ pet = "CaramelGriffin", chance = 0.5 },
			},
		},
		BonbonEgg = {
			displayName = "Bonbon-Ei",
			displayNameEn = "Sweets Egg",
			look = { color = "9B6BFF", accent = "FFE14A", pattern = "Stripes", fancy = true },
			price = 71000,
			pets = {
				{ pet = "DonutDachshund", chance = 68 },
				{ pet = "PuddingPanda", chance = 25 },
				{ pet = "LicoricePanther", chance = 6 },
				{ pet = "CakePegasus", chance = 1 },
			},
		},
		SpaceEgg = {
			displayName = "Weltraum-Ei",
			displayNameEn = "Space Egg",
			look = { color = "3B2A7A", accent = "FFD84A", pattern = "Stars", glow = true },
			price = 21000,
			pets = {
				{ pet = "MoonMouse", chance = 50 },
				{ pet = "StarCat", chance = 28 },
				{ pet = "AlienFrog", chance = 15 },
				{ pet = "RocketDog", chance = 5.5 },
				{ pet = "CometWhale", chance = 1 },
				{ pet = "GalaxyDragon", chance = 0.5 },
			},
		},
		NebulaEgg = {
			displayName = "Nebula-Ei",
			displayNameEn = "Nebula Egg",
			look = { color = "14163A", accent = "C86BFF", pattern = "Spots", glow = true, fancy = true },
			price = 110000,
			pets = {
				{ pet = "MooncakeBunny", chance = 68 },
				{ pet = "StarfruitJellyfish", chance = 25 },
				{ pet = "StardustLion", chance = 6 },
				{ pet = "GalaxyPizzaLeviathan", chance = 1 },
			},
		},
		-- World 8 (#82): the new worlds have one egg with 6 pets. Price: balancing #108.
		AtlantisEgg = {
			displayName = "Atlantis-Ei",
			displayNameEn = "Atlantis Egg",
			look = { color = "1E8FB8", accent = "FFE9A8", pattern = "Bubbles", glow = true },
			price = 110000,
			pets = {
				{ pet = "KelpSnail", chance = 50 },
				{ pet = "BubblePufferfish", chance = 28 },
				{ pet = "CaperClownfish", chance = 15 },
				{ pet = "LanternAnglerfish", chance = 5.5 },
				{ pet = "PearlMantaRay", chance = 1 },
				{ pet = "PoseidonSeaDragon", chance = 0.5 },
			},
		},
		-- World 9 (#83). Price: balancing #108.
		JungleEgg = {
			displayName = "Dschungel-Ei",
			displayNameEn = "Jungle Egg",
			look = { color = "2E8B3A", accent = "FFC83A", pattern = "Vines", glow = false },
			price = 350000,
			pets = {
				{ pet = "CocoaFrog", chance = 50 },
				{ pet = "MangoToucan", chance = 28 },
				{ pet = "VineSloth", chance = 15 },
				{ pet = "FireflyChameleon", chance = 5.5 },
				{ pet = "DragonFruitJaguar", chance = 1 },
				{ pet = "JadeTempleSerpent", chance = 0.5 },
			},
		},
		-- World 10 (#84): one egg with 6 pets. Price: balancing #108.
		PyramidEgg = {
			displayName = "Pyramiden-Ei",
			displayNameEn = "Pyramid Egg",
			look = { color = "E8B860", accent = "2E6FB0", pattern = "Zigzag", glow = true },
			price = 14000000,
			pets = {
				{ pet = "DateGecko", chance = 50 },
				{ pet = "SandScarab", chance = 28 },
				{ pet = "CactusFennec", chance = 15 },
				{ pet = "OasisCamel", chance = 5.5 },
				{ pet = "PharaohCat", chance = 1 },
				{ pet = "SunSphinx", chance = 0.5 },
			},
		},
		-- World 11 (#85). Price: balancing #108.
		SpookyEgg = {
			displayName = "Spuk-Ei",
			displayNameEn = "Spooky Egg",
			look = { color = "4B2A6E", accent = "FF8A1E", pattern = "Bats", glow = true },
			price = 130000000,
			pets = {
				{ pet = "PumpkinKitten", chance = 50 },
				{ pet = "GhostPuppy", chance = 28 },
				{ pet = "GummyBat", chance = 15 },
				{ pet = "LanternRaven", chance = 5.5 },
				{ pet = "MoonlightWolf", chance = 1 },
				{ pet = "PhantomDragon", chance = 0.5 },
			},
		},
		-- World 12 (#86). Price: balancing #108.
		FossilEgg = {
			displayName = "Fossil-Ei",
			displayNameEn = "Fossil Egg",
			look = { color = "C8A872", accent = "5E4530", pattern = "Footprints" },
			price = 660000000,
			pets = {
				{ pet = "FernRaptor", chance = 50 },
				{ pet = "MiniTriceratops", chance = 28 },
				{ pet = "AmberStegosaurus", chance = 15 },
				{ pet = "VolcanoPterodactyl", chance = 5.5 },
				{ pet = "LavaAnkylosaurus", chance = 1 },
				{ pet = "PrimalTRex", chance = 0.5 },
			},
		},
		-- World 13 (#87). Price: balancing #108.
		CrystalEgg = {
			displayName = "Kristall-Ei",
			displayNameEn = "Crystal Egg",
			look = { color = "5A3C8C", accent = "7FF0FF", pattern = "Crystals", glow = true },
			price = 2800000000,
			pets = {
				{ pet = "CrystalBat", chance = 50 },
				{ pet = "GlowshroomSnail", chance = 28 },
				{ pet = "AmethystHedgehog", chance = 15 },
				{ pet = "CaveAxolotl", chance = 5.5 },
				{ pet = "GeodeGolem", chance = 1 },
				{ pet = "PrismDragon", chance = 0.5 },
			},
		},
		-- World 14 (#88). Price: balancing #108.
		CloudEgg = {
			displayName = "Wolken-Ei",
			displayNameEn = "Cloud Egg",
			look = { color = "9FD4FF", accent = "FFE27A", pattern = "Clouds", glow = true },
			price = 49000000000,
			pets = {
				{ pet = "CloudLamb", chance = 50 },
				{ pet = "SunflowerFinch", chance = 28 },
				{ pet = "StarfruitBunny", chance = 15 },
				{ pet = "RainbowHummingbird", chance = 5.5 },
				{ pet = "SkyWhale", chance = 1 },
				{ pet = "SunPegasus", chance = 0.5 },
			},
		},
		-- World 15 (#89), the golden last world. Price: balancing #108.
		DivineEgg = {
			displayName = "Götter-Ei",
			displayNameEn = "Divine Egg",
			look = { color = "FFD24A", accent = "E8443A", pattern = "Slices", glow = true },
			price = 180000000000,
			pets = {
				{ pet = "GoldSalamiPiglet", chance = 50 },
				{ pet = "DiamondCheeseMouse", chance = 28 },
				{ pet = "RainbowBasilChameleon", chance = 15 },
				{ pet = "PizzaPhoenix", chance = 5.5 },
				{ pet = "OvenTitan", chance = 1 },
				{ pet = "OlympusPizzaDragon", chance = 0.5 },
			},
		},
	},

	-- Shops by id. Each sells its `offers` up to `maxLevel`; bigger shops in later
	-- worlds offer the same upgrades with higher max levels (config only).
	shops = {
		World1Shop = {
			worldId = "PizzeriaGarden",
			displayName = "Pizza-Shop",
			displayNameEn = "Pizza Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 3 },
				{ upgrade = "CollectRange", maxLevel = 3 },
				{ upgrade = "Magnet", maxLevel = 1 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 2 },
				{ upgrade = "InventorySpace", maxLevel = 2 },
				{ upgrade = "WalkSpeed", maxLevel = 2 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 2 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		-- Shop 2: everything from shop 1 plus higher levels, in world 4.
		World4Shop = {
			worldId = "Icebergs",
			displayName = "Großer Pizza-Shop",
			displayNameEn = "Big Pizza Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 6 },
				{ upgrade = "CollectRange", maxLevel = 6 },
				{ upgrade = "Magnet", maxLevel = 3 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 4 },
				{ upgrade = "InventorySpace", maxLevel = 4 },
				{ upgrade = "WalkSpeed", maxLevel = 4 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 4 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		-- Shop 3: the biggest shop with every upgrade up to its last level, in world 7.
		World7Shop = {
			worldId = "Space",
			displayName = "Riesiger Pizza-Shop",
			displayNameEn = "Giant Pizza Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 5 },
				{ upgrade = "InventorySpace", maxLevel = 5 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		-- Every new world (#82-#89) has its own shop with the levels of shop 3; the new pet
		-- slot and inventory levels (#108) come in the shops of worlds 10 (6), 12 (7) and 15 (8).
		-- Pizza space stays at 20: more toppings would not fit into the same round time.
		World8Shop = {
			worldId = "Atlantis",
			displayName = "Atlantis-Shop",
			displayNameEn = "Atlantis Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 5 },
				{ upgrade = "InventorySpace", maxLevel = 5 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World9Shop = {
			worldId = "JungleTemple",
			displayName = "Dschungel-Shop",
			displayNameEn = "Jungle Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 5 },
				{ upgrade = "InventorySpace", maxLevel = 5 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World10Shop = {
			worldId = "DesertPyramids",
			displayName = "Wüsten-Shop",
			displayNameEn = "Desert Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 6 },
				{ upgrade = "InventorySpace", maxLevel = 6 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World11Shop = {
			worldId = "HauntedCastle",
			displayName = "Spuk-Shop",
			displayNameEn = "Spooky Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 6 },
				{ upgrade = "InventorySpace", maxLevel = 6 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World12Shop = {
			worldId = "DinoAge",
			displayName = "Dino-Shop",
			displayNameEn = "Dino Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 7 },
				{ upgrade = "InventorySpace", maxLevel = 7 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World13Shop = {
			worldId = "CrystalCave",
			displayName = "Kristall-Shop",
			displayNameEn = "Crystal Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 7 },
				{ upgrade = "InventorySpace", maxLevel = 7 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World14Shop = {
			worldId = "CloudCity",
			displayName = "Wolken-Shop",
			displayNameEn = "Cloud Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 7 },
				{ upgrade = "InventorySpace", maxLevel = 7 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
		World15Shop = {
			worldId = "PizzaParadise",
			displayName = "Götter-Shop",
			displayNameEn = "Divine Shop",
			offers = {
				{ upgrade = "PizzaSpace", maxLevel = 8 },
				{ upgrade = "CollectRange", maxLevel = 8 },
				{ upgrade = "Magnet", maxLevel = 5 },
				-- Gem counter
				{ upgrade = "PetSlots", maxLevel = 8 },
				{ upgrade = "InventorySpace", maxLevel = 8 },
				{ upgrade = "WalkSpeed", maxLevel = 5 },
				{ upgrade = "TripleOpen", maxLevel = 1 },
				{ upgrade = "GoldLuck", maxLevel = 5 },
			},
			-- Potions sold at the gem counter.
			potions = { "Coins", "Luck", "Speed", "Shiny", "Gold", "Mega" },
		},
	},

	-- Flying islands (#27): spawn island, then world 1, 2, ... in a chain along -Z, all at
	-- the same height, joined by bridges. Geometry is planned by IslandPlan (pure) and
	-- built by the server; local coordinates below: x = right of the main path, z = +front
	-- (where the bridge arrives), studs.
	islands = {
		groundY = 0.1,
		-- World islands are at most this far from their center (topping field unchanged).
		worldHalfSize = 100,
		spawnRadius = 62,
		-- Most parts the spawn island may have (marketplace deco included, #106).
		spawnPartBudget = 1000,
		bridgeLength = 40,
		bridgeWidth = 12,
		-- Invisible collision wall around every island and along every bridge.
		wallHeight = 24,
		-- Below this height a character has fallen off and respawns in its current world.
		fallY = -70,
		-- Main path from the arriving bridge to the field (and from the field to the next bridge).
		pathWidth = 12,
		-- Shared floor plan of every world island. Stations left of the path (x < 0) face
		-- +X, right of it (x > 0) face -X, so the camera stays over the path while using them.
		layout = {
			spawn = { 0, 86 },
			field = { center = { 0, -25 }, size = { 120, 100 } },
			oven = { 31, 84 },
			portal = { -30, 86 },
			shop = { -31, 68 },
			eggs = { { -27, 52 }, { -27, 38 } },
			phone = { 24, 66 },
			van = { 31, 47 },
			landmark = { -48, -86 },
			pond = { 72, 58 },
			-- Raised grass terraces behind the field (x, z, radius, height).
			terraces = { { -48, -86, 15, 4 }, { 50, -84, 13, 3 } },
		},
		-- Spawn island floor plan (bridge to world 1 leaves at -z).
		-- Marketplace (#106): update board and Christmas countdown beside the spawn (facing
		-- it), benches and lanterns around the fountain, and spots kept free for later
		-- tickets (`reserved`: name -> { x, z, clear radius }; the server puts an invisible
		-- anchor part "<name>Anchor" there): the lucky wheel (#98), the merchant stand
		-- (#107) and the two new leaderboards Board4/Board5 (#109) beside the three boards.
		spawnLayout = {
			spawn = { 0, 26 },
			fountain = { 0, 0 },
			portal = { -34, -12 },
			boards = { { -30, 20 }, { 0, 42 }, { 30, 20 } },
			pond = { 38, -8 },
			updateBoard = { -14, 20 },
			countdown = { 14, 20 },
			reserved = {
				Wheel = { 28, -34, 11 },
				Merchant = { -26, -38, 10 },
				Board4 = { -17, 47, 8 },
				Board5 = { 17, 47, 8 },
			},
			-- Benches around the fountain (angle in degrees, x = 0, z = 90) and lanterns
			-- ({ x, z }, at most 6: each lamp has a light).
			benchAngles = { 45, 135, 240, 300 },
			benchRadius = 21.5,
			lanterns = { { -8, -52 }, { 8, -52 }, { -8, -30 }, { 8, -26 }, { -21.5, 0 }, { 21.5, 0 } },
			flowerBeds = { { -40, -36 }, { 44, -30 }, { -46, 6 }, { 48, 30 }, { -22, 32 }, { 22, 32 } },
		},
		-- Look of each island world (others use PizzeriaGarden). Colours are RGB 0-255.
		-- Optional per world (defaults = world 1):
		--   rimStyle     "Hedge" | "Fence" | "Rocks" | "IceEdge" | "Basalt" | "Peppermint" | "Moonbase"
		--                | "CoralReef" (with `corals` = knob colours) | "MossyStones" (with `moss`)
		--                | "Sandstone" | "IronFence" (with `post` stone and `pumpkin` colours)
		--                | "BoneFence" (lava-rock wall with rib bones in `bone`)
		--                | "CrystalRim" (cave-rock wall with crystal spikes in `crystals`)
		--                | "CloudRim" (cloud bank with puffs in `rim`/`cloudShade`, gold sun lamps)
		--                | "GoldCrust" (golden pizza-crust wall in `rim`/`rimDark`, salami knobs in
		--                `salami`, a gold post with a light ball on every fifth piece)
		--                (low visible rim)
		--   landmark     "GiantPizza" | "Windmill" | "Lighthouse" | "IcePeak" | "Volcano" | "Cake"
		--                | "Rocket" | "SunkenTemple" | "SteppedTemple" | "GreatPyramid"
		--                | "HauntedCastle" (back left terrace; the castle uses ruin/ruinDark,
		--                `roof`, `ghost`) | "DinoSkeleton" (fossil in `bone` with an `amber`
		--                stone, two volcanoes in `basalt`/`basaltDark`/`glow` behind it)
		--                | "CrystalGrotto" (rock arch over a glowing lake in `water`, crystal
		--                cluster in `crystals` with an `amethyst` heart crystal)
		--                | "RainbowArch" (rainbow in `rainbow` bands over cloud piles, a `glow` sun)
		--                | "GoldenPizzaStatue" (giant golden pizza in `gold` on a marble `stone`
		--                pedestal, with diamond cheese, rainbow basil and a golden oven beside it)
		--   bridge       "Rope" | "Boardwalk" | "Ice" | "Basalt" | "CandyCane" | "Light": style of
		--                the bridge leading INTO the world
		--   trees        tree models scattered along the rim (ModelLibrary names); false = none
		--   treeScale    size factor for those (default 1: 10-16 studs wide)
		--   accents      { model, width } props along the field's long sides
		--   terraceProps { terrace, model, width, at = { x, z }, yaw?, collide?, lift? } on a
		--                terrace (lift = studs above the terrace top, e.g. a floating planet)
		--   fieldRows    colour of furrows across the topping field
		--   flowerStems  false = flowers are pebbles/shells lying on the ground
		--   cracks       glowing cracks in the ground { x, z, length, yaw (degrees) } in the
		--                colour `glow` (Neon with a small light each, so keep them few)
		--   deco         scripted decoration of the new worlds (#82), no import needed:
		--                { budget = max parts, kits = { { kit, count, size = { min, max },
		--                colors? } } } with kits "Coral", "Column", "Kelp", "Bubbles", "Lamp",
		--                "JungleTree" (trunk, crowns, hanging lianas), "Fern", "Idol" (carved
		--                stone head), "Fireflies" and "Mist" (invisible emitters), "Dune",
		--                "Pyramid", "Oasis", "Cactus",
		--                "SpookyTree" (bare, crooked, sometimes a sleeping bat), "Pumpkin"
		--                (some carved with a glowing face), "Bats" (a small flying flock),
		--                "Bones" (lying bones, rib cages and skulls in `bone`, #86),
		--                "GlowShroom" (glowing mushrooms, caps marked `night`), "Stalagmite"
		--                (rock spikes), "CavePool" (small glowing pool, `night`, #87),
		--                "FloatingIsle" (small hovering island), "CloudPuff" (cloud balls),
		--                "SunOrb" (golden glowing orb on a gold column, #88),
		--                "SalamiHill" (salami mountain with fat spots), "CheeseRiver" (winding
		--                flat cheese stream), "FloatingSlice" (hovering pizza slice, #89),
		--                old worlds (#104): "Lantern" (lamp marked `night` for #105),
		--                "FlowerBed", "FenceRow", "HayStack", "Shell", "Driftwood", "Starfish",
		--                "IceSpike", "SnowPile", "BasaltCluster", "Lolli", "CandyStick",
		--                "Gumdrop", "Crystal", "Crater", emitters "Snowfall", "Embers", "Stars"
		--                (IslandPlan DECO_KITS). Optional bits are hidden on graphics "Low"
		--                (#76); everything is left out when features.worldDeco is off.
		--   ruin, ruinDark, shell  stone colours of the SunkenTemple / lamps, clam shell colour
		--                (the SteppedTemple uses ruin/ruinDark too, `moss` for its moss)
		--   secretChest  { x, z, clear } spot kept for the hidden chest (#100): becomes the
		--                station "SecretChest" (on the terrace top if inside one) and an
		--                invisible anchor part "SecretChestAnchor" (WorldMap)
		--   gold         capstone and obelisk tips of the GreatPyramid
		themes = {
			PizzeriaGarden = {
				grass = { 104, 196, 72 },
				grassLight = { 132, 214, 88 },
				field = { 146, 222, 100 },
				cliff = { 168, 120, 84 },
				cliffDark = { 132, 92, 66 },
				cliffLight = { 196, 150, 104 },
				rim = { 66, 150, 60 },
				path = { 236, 214, 170 },
				pathDark = { 214, 188, 142 },
				water = { 70, 190, 240 },
				wood = { 160, 104, 58 },
				rope = { 222, 196, 140 },
				flowers = { { 255, 110, 150 }, { 255, 220, 70 }, { 160, 130, 255 }, { 255, 255, 255 } },
				-- #104: lanterns along the meadow, flower beds and fireflies.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Fireflies", count = 10, size = { 10, 14 }, colors = { { 220, 255, 120 } } },
						{
							kit = "Lantern",
							count = 8,
							size = { 2.4, 3 },
							colors = { { 255, 226, 150 }, { 70, 64, 60 } },
						},
						{ kit = "FlowerBed", count = 40, size = { 3, 4.5 } },
					},
				},
			},
			-- World 2: meadow with a ploughed field, white fence, windmill and red barn.
			Farm = {
				grass = { 124, 196, 76 },
				grassLight = { 150, 214, 92 },
				field = { 182, 136, 88 },
				fieldRows = { 156, 112, 70 },
				cliff = { 176, 124, 82 },
				cliffDark = { 140, 96, 64 },
				cliffLight = { 214, 176, 128 },
				rim = { 250, 246, 236 },
				rimStyle = "Fence",
				path = { 226, 190, 132 },
				pathDark = { 204, 166, 110 },
				water = { 80, 186, 236 },
				wood = { 168, 110, 62 },
				woodDark = { 128, 82, 48 },
				rope = { 222, 196, 140 },
				flowers = { { 255, 206, 40 }, { 255, 255, 255 }, { 255, 140, 60 }, { 220, 90, 160 } },
				landmark = "Windmill",
				bridge = "Rope",
				trees = { "RoundTree", "Tree" },
				accents = { { model = "HayBale", width = 6 }, { model = "Sunflower", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "Barn", width = 20, at = { 0, -1 }, yaw = 200, collide = true },
				},
				-- #104: short fence pieces, round hay bales, lanterns and fireflies.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Fireflies", count = 8, size = { 10, 14 }, colors = { { 230, 255, 130 } } },
						{ kit = "FenceRow", count = 34, size = { 4.5, 6 } },
						{
							kit = "HayStack",
							count = 44,
							size = { 3, 4 },
							colors = { { 236, 200, 98 }, { 220, 182, 84 } },
						},
						{
							kit = "Lantern",
							count = 6,
							size = { 2.4, 3 },
							colors = { { 255, 220, 140 }, { 128, 82, 48 } },
						},
					},
				},
			},
			-- World 3: sandy island with palms, a turquoise lagoon, boulder rim and lighthouse.
			Beach = {
				grass = { 242, 220, 160 },
				grassLight = { 248, 232, 186 },
				field = { 228, 200, 146 },
				cliff = { 210, 170, 116 },
				cliffDark = { 178, 136, 92 },
				cliffLight = { 232, 200, 146 },
				rim = { 196, 186, 172 },
				rimStyle = "Rocks",
				path = { 214, 168, 112 },
				pathDark = { 188, 140, 90 },
				water = { 50, 206, 220 },
				waterfall = { 150, 236, 245 },
				wood = { 196, 146, 92 },
				woodDark = { 150, 104, 64 },
				rope = { 232, 210, 160 },
				flowers = { { 255, 170, 180 }, { 255, 246, 236 }, { 255, 190, 120 }, { 240, 120, 120 } },
				flowerStems = false,
				landmark = "Lighthouse",
				-- Hidden chest (#100): on the left terrace behind the lighthouse (seen from the path).
				secretChest = { -62, -86, 5 },
				bridge = "Boardwalk",
				trees = { "PalmTree" },
				accents = { { model = "BeachUmbrella", width = 8 }, { model = "BeachRock", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "BeachUmbrella", width = 9, at = { -4, 2 } },
					{ terrace = 2, model = "BeachRock", width = 5, at = { 5, -4 }, collide = true },
				},
				-- #104: shells, driftwood and starfish on the sand.
				deco = {
					budget = 300,
					kits = {
						{
							kit = "Shell",
							count = 40,
							size = { 1.6, 2.4 },
							colors = { { 255, 206, 222 }, { 255, 246, 236 }, { 255, 190, 150 } },
						},
						{
							kit = "Driftwood",
							count = 22,
							size = { 4, 6 },
							colors = { { 196, 176, 150 }, { 170, 150, 126 } },
						},
						{
							kit = "Starfish",
							count = 20,
							size = { 1.6, 2.2 },
							colors = { { 255, 140, 90 }, { 255, 110, 130 }, { 255, 200, 90 } },
						},
					},
				},
			},
			-- World 4: snowy island with pines, ice-block rim, frozen pond and an ice peak.
			Icebergs = {
				grass = { 236, 244, 252 },
				grassLight = { 248, 252, 255 },
				field = { 214, 234, 250 },
				cliff = { 150, 196, 230 },
				cliffDark = { 112, 164, 210 },
				cliffLight = { 196, 226, 248 },
				rim = { 176, 218, 248 },
				rimStyle = "IceEdge",
				path = { 196, 226, 248 },
				pathDark = { 170, 208, 240 },
				water = { 120, 200, 240 },
				waterfall = { 200, 240, 255 },
				wood = { 150, 104, 70 },
				woodDark = { 112, 76, 52 },
				rope = { 220, 236, 248 },
				snow = { 248, 252, 255 },
				ice = { 170, 222, 255 },
				iceDark = { 130, 196, 240 },
				flowers = { { 150, 214, 255 }, { 255, 255, 255 }, { 190, 170, 255 } },
				flowerStems = false,
				landmark = "IcePeak",
				bridge = "Ice",
				trees = { "SnowPine" },
				accents = { { model = "Snowman", width = 4.5 }, { model = "IceCrystal", width = 3.5 } },
				terraceProps = {
					{ terrace = 2, model = "Snowman", width = 5, at = { -3, 1 }, yaw = 160, collide = true },
					{ terrace = 2, model = "IceCrystal", width = 6, at = { 5, -3 }, yaw = 30, collide = true },
				},
				-- #104: ice spikes, snow piles and falling snow.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Snowfall", count = 10, size = { 12, 16 } },
						{ kit = "IceSpike", count = 36, size = { 2.5, 4 } },
						{ kit = "SnowPile", count = 40, size = { 2.5, 4 } },
					},
				},
			},
			-- World 5: warm basalt island with a lava pond, basalt-column rim and a volcano.
			-- Kept light (#24): light ash ground and field, lava only as a few accents.
			Volcano = {
				grass = { 188, 138, 112 },
				grassLight = { 208, 160, 132 },
				field = { 224, 194, 166 },
				cliff = { 150, 108, 92 },
				cliffDark = { 120, 88, 80 },
				cliffLight = { 182, 136, 114 },
				rim = { 120, 98, 94 },
				rimStyle = "Basalt",
				path = { 216, 190, 168 },
				pathDark = { 196, 168, 146 },
				water = { 255, 122, 40 },
				waterfall = { 255, 150, 60 },
				wood = { 132, 100, 88 },
				woodDark = { 104, 80, 74 },
				rope = { 200, 170, 150 },
				glow = { 255, 128, 36 },
				-- Volcano landmark (#47): dark basalt layers and crater rim.
				basalt = { { 62, 54, 56 }, { 76, 66, 66 }, { 50, 45, 48 } },
				basaltDark = { 38, 34, 38 },
				flowers = { { 255, 140, 50 }, { 255, 200, 80 }, { 236, 92, 56 } },
				flowerStems = false,
				landmark = "Volcano",
				bridge = "Basalt",
				trees = { "LavaRock", "DeadTree", "LavaRock" },
				treeScale = 0.75,
				accents = { { model = "LavaRock", width = 5 }, { model = "DeadTree", width = 5 } },
				terraceProps = {
					{ terrace = 2, model = "LavaRock", width = 9, at = { -3, 2 }, yaw = 40, collide = true },
					{ terrace = 2, model = "DeadTree", width = 6, at = { 5, -4 }, yaw = 120 },
				},
				cracks = { { -78, -30, 12, 20 }, { 80, -40, 12, -15 }, { 18, -90, 12, 80 }, { -70, 20, 10, -25 } },
				-- #104: basalt pillar clusters, lava sparks and a bit of ash smoke.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Mist", count = 5, size = { 10, 14 }, colors = { { 150, 140, 140 } } },
						{ kit = "Embers", count = 10, size = { 4, 6 } },
						{ kit = "BasaltCluster", count = 60, size = { 2.5, 4 } },
					},
				},
			},
			-- World 6: pink candy island with a chocolate lake, peppermint rim and a layer cake.
			CandyLand = {
				grass = { 255, 188, 220 },
				grassLight = { 255, 210, 232 },
				field = { 198, 238, 214 },
				cliff = { 218, 156, 102 },
				cliffDark = { 156, 98, 64 },
				cliffLight = { 244, 200, 146 },
				rim = { 232, 42, 62 },
				rimStyle = "Peppermint",
				path = { 156, 98, 64 },
				pathDark = { 132, 82, 54 },
				water = { 124, 74, 46 },
				waterfall = { 150, 94, 60 },
				wood = { 255, 246, 250 },
				woodDark = { 240, 214, 226 },
				rope = { 255, 246, 250 },
				frosting = { 255, 246, 250 },
				candy = { { 255, 92, 162 }, { 120, 200, 242 }, { 255, 220, 70 }, { 150, 220, 110 }, { 190, 140, 255 } },
				flowers = {
					{ 255, 92, 162 },
					{ 120, 200, 242 },
					{ 255, 220, 70 },
					{ 150, 220, 110 },
					{ 190, 140, 255 },
				},
				flowerStems = false,
				landmark = "Cake",
				-- Hidden chest (#100): on the left terrace behind the cake (seen from the path).
				secretChest = { -62, -86, 5 },
				bridge = "CandyCane",
				trees = { "Lollipop" },
				treeScale = 0.55,
				accents = { { model = "Cupcake", width = 5 }, { model = "CandyCane", width = 2.5 } },
				terraceProps = {
					{ terrace = 2, model = "Cupcake", width = 9, at = { -3, 2 }, collide = true },
					{ terrace = 2, model = "Lollipop", width = 5, at = { 6, -3 }, yaw = 30 },
				},
				-- #104: lollipops, candy canes and gumdrops.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Lolli", count = 36, size = { 2, 3 } },
						{
							kit = "CandyStick",
							count = 24,
							size = { 2, 3 },
							colors = { { 232, 42, 62 }, { 255, 246, 250 } },
						},
						{ kit = "Gumdrop", count = 50, size = { 1.2, 2 } },
					},
				},
			},
			-- World 7: moon island at night with a starlight pond, a moon-base rim, a rocket on
			-- its launch pad and a planet floating above the right terrace. Ground kept light;
			-- glowing parts only as small tips (Neon is strong at night).
			Space = {
				grass = { 176, 172, 208 },
				grassLight = { 200, 196, 228 },
				field = { 150, 140, 206 },
				cliff = { 124, 120, 156 },
				cliffDark = { 100, 96, 132 },
				cliffLight = { 156, 152, 186 },
				rim = { 226, 230, 242 },
				rimStyle = "Moonbase",
				path = { 214, 218, 232 },
				pathDark = { 188, 194, 214 },
				water = { 110, 214, 255 },
				waterfall = { 170, 236, 255 },
				wood = { 200, 204, 220 },
				woodDark = { 150, 156, 176 },
				rope = { 226, 230, 242 },
				glow = { 120, 255, 210 },
				flowers = { { 120, 255, 210 }, { 255, 230, 120 }, { 190, 150, 255 } },
				flowerStems = false,
				landmark = "Rocket",
				bridge = "Light",
				trees = { "MoonRock" },
				accents = { { model = "SpaceCrystal", width = 3 }, { model = "MoonRock", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "Planet", width = 12, at = { 0, 0 }, yaw = 20, lift = 14 },
					{ terrace = 2, model = "SpaceCrystal", width = 4, at = { 5, -4 }, yaw = 60 },
				},
				-- #104: crystal clusters, small craters and twinkling stars.
				deco = {
					budget = 300,
					kits = {
						{ kit = "Stars", count = 12, size = { 10, 14 } },
						{
							kit = "Crystal",
							count = 64,
							size = { 1.8, 3 },
							colors = { { 120, 255, 210 }, { 190, 150, 255 }, { 150, 200, 255 } },
						},
						{ kit = "Crater", count = 40, size = { 3, 5 } },
					},
				},
			},
			-- World 8 (#82): sunken island on the sea floor - pale sand, turquoise water,
			-- coral rocks as rim, a glassy sea-glass bridge, ruins of a sunken temple with a
			-- glowing pearl, corals, kelp, ruin columns, rising bubbles and blue lamps
			-- (scripted deco, ~400 parts). The pattern for the worlds of #83-#89.
			Atlantis = {
				grass = { 222, 212, 176 },
				grassLight = { 236, 228, 196 },
				field = { 196, 222, 214 },
				cliff = { 120, 150, 170 },
				cliffDark = { 92, 118, 140 },
				cliffLight = { 158, 186, 200 },
				rim = { 255, 128, 120 },
				rimStyle = "CoralReef",
				corals = { { 255, 128, 120 }, { 190, 120, 255 }, { 255, 200, 100 }, { 80, 220, 210 } },
				path = { 232, 236, 226 },
				pathDark = { 206, 216, 208 },
				water = { 60, 200, 230 },
				waterfall = { 160, 236, 255 },
				wood = { 150, 176, 188 },
				woodDark = { 110, 136, 150 },
				rope = { 230, 240, 236 },
				ice = { 110, 220, 240 },
				iceDark = { 40, 120, 170 },
				snow = { 236, 252, 255 },
				glow = { 120, 220, 255 },
				ruin = { 226, 230, 222 },
				ruinDark = { 180, 194, 196 },
				shell = { 255, 206, 222 },
				flowers = { { 255, 206, 222 }, { 255, 244, 214 }, { 140, 230, 230 }, { 255, 160, 120 } },
				flowerStems = false,
				landmark = "SunkenTemple",
				bridge = "Ice",
				trees = false,
				accents = { { model = "BeachRock", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "IceCrystal", width = 6, at = { -3, 2 }, yaw = 20 },
					{ terrace = 2, model = "BeachRock", width = 5, at = { 5, -4 }, collide = true },
				},
				deco = {
					budget = 400,
					kits = {
						{ kit = "Lamp", count = 4, size = { 2.6, 3 }, colors = { { 90, 190, 255 } } },
						{
							kit = "Column",
							count = 14,
							size = { 7, 12 },
							colors = { { 226, 230, 222 }, { 180, 194, 196 } },
						},
						{
							kit = "Kelp",
							count = 36,
							size = { 6, 11 },
							colors = { { 60, 170, 90 }, { 90, 196, 110 }, { 40, 140, 100 } },
						},
						{
							kit = "Coral",
							count = 42,
							size = { 3.5, 7 },
							colors = {
								{ 255, 110, 130 },
								{ 255, 160, 90 },
								{ 190, 120, 255 },
								{ 80, 220, 210 },
								{ 255, 220, 110 },
							},
						},
						{ kit = "Bubbles", count = 10, size = { 2, 4 }, colors = { { 210, 244, 255 } } },
					},
				},
			},
			-- World 9 (#83): an overgrown temple island in the rainforest - dark lush grass, a
			-- rim of mossy boulders, a vine rope bridge, a stepped stone temple with a glowing
			-- jade gem, jungle trees with hanging lianas, ferns, mossy ruins and stone idols,
			-- fireflies and low mist (scripted deco, ~400 parts). The hidden chest (#100) gets
			-- its spot behind the temple, out of sight from the path.
			JungleTemple = {
				grass = { 64, 140, 58 },
				grassLight = { 88, 164, 70 },
				field = { 118, 168, 78 },
				cliff = { 112, 92, 70 },
				cliffDark = { 84, 68, 52 },
				cliffLight = { 140, 122, 96 },
				rim = { 120, 128, 104 },
				rimStyle = "MossyStones",
				moss = { 92, 150, 60 },
				path = { 178, 164, 132 },
				pathDark = { 150, 136, 108 },
				water = { 54, 164, 140 },
				waterfall = { 170, 232, 214 },
				wood = { 120, 84, 50 },
				woodDark = { 88, 60, 36 },
				rope = { 104, 150, 60 },
				glow = { 120, 255, 150 },
				ruin = { 164, 160, 132 },
				ruinDark = { 120, 118, 98 },
				flowers = { { 255, 80, 110 }, { 255, 160, 40 }, { 250, 220, 60 }, { 200, 90, 220 } },
				landmark = "SteppedTemple",
				bridge = "Rope",
				trees = false,
				accents = { { model = "Bush", width = 5 } },
				terraceProps = {
					{ terrace = 2, model = "PalmTree", width = 11, at = { -3, 2 }, yaw = 40 },
					{ terrace = 2, model = "Bush", width = 6, at = { 5, -4 } },
				},
				secretChest = { -62, -86, 6 },
				deco = {
					budget = 400,
					kits = {
						{ kit = "Lamp", count = 3, size = { 2.6, 3 }, colors = { { 255, 170, 70 } } },
						{
							kit = "JungleTree",
							count = 16,
							size = { 16, 24 },
							colors = { { 52, 128, 48 }, { 72, 150, 56 }, { 40, 110, 52 } },
						},
						{ kit = "Mist", count = 8, size = { 8, 11 }, colors = { { 220, 236, 226 } } },
						{
							kit = "Column",
							count = 10,
							size = { 6, 10 },
							colors = { { 164, 160, 132 }, { 120, 118, 98 } },
						},
						{ kit = "Idol", count = 4, size = { 4, 5.5 }, colors = { { 150, 146, 120 }, { 92, 150, 60 } } },
						{
							kit = "Fern",
							count = 32,
							size = { 3, 5.5 },
							colors = { { 60, 150, 60 }, { 90, 176, 70 }, { 44, 124, 64 } },
						},
						{ kit = "Fireflies", count = 10, size = { 6, 10 }, colors = { { 200, 255, 120 } } },
					},
				},
			},
			-- World 10 (#84): warm desert island - golden sand, a low sandstone wall as rim, a
			-- stone bridge in sandstone colours, a great step pyramid with a glowing capstone,
			-- sand dunes, small pyramids, oases with palms and cacti (scripted deco, ~400 parts).
			DesertPyramids = {
				grass = { 232, 198, 128 },
				grassLight = { 244, 214, 150 },
				field = { 222, 184, 120 },
				cliff = { 196, 140, 84 },
				cliffDark = { 160, 108, 64 },
				cliffLight = { 226, 178, 116 },
				rim = { 214, 168, 104 },
				rimStyle = "Sandstone",
				path = { 238, 222, 186 },
				pathDark = { 214, 196, 156 },
				water = { 70, 190, 210 },
				waterfall = { 150, 226, 240 },
				wood = { 150, 110, 70 },
				woodDark = { 112, 80, 52 },
				rope = { 220, 200, 160 },
				ice = { 120, 210, 230 },
				iceDark = { 60, 140, 170 },
				snow = { 250, 240, 220 },
				glow = { 255, 210, 90 },
				ruin = { 230, 196, 132 },
				ruinDark = { 196, 156, 96 },
				gold = { 255, 200, 70 },
				flowers = { { 255, 120, 160 }, { 255, 200, 80 }, { 240, 90, 90 }, { 255, 250, 230 } },
				flowerStems = false,
				landmark = "GreatPyramid",
				bridge = "Basalt",
				trees = false,
				accents = { { model = "BeachRock", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "PalmTree", width = 11, at = { -3, 2 }, yaw = 120 },
					{ terrace = 2, model = "BeachRock", width = 5, at = { 4, 4 }, collide = true },
				},
				deco = {
					budget = 400,
					kits = {
						{ kit = "Oasis", count = 4, size = { 9, 12 }, colors = { { 80, 170, 70 }, { 50, 130, 60 } } },
						{
							kit = "Pyramid",
							count = 12,
							size = { 6, 10 },
							colors = { { 230, 196, 132 }, { 196, 156, 96 } },
						},
						{
							kit = "Dune",
							count = 40,
							size = { 7, 12 },
							colors = { { 236, 200, 130 }, { 222, 182, 112 }, { 244, 214, 150 } },
						},
						{
							kit = "Cactus",
							count = 80,
							size = { 3.5, 7 },
							colors = { { 80, 150, 80 }, { 60, 130, 70 }, { 110, 170, 90 } },
						},
					},
				},
			},
			-- World 11 (#85): a friendly haunted castle island at dusk - dusky violet-green grass,
			-- a wrought-iron fence with stone posts and little pumpkins, a dark plank bridge,
			-- a castle with four towers, glowing windows, a lantern over the gate and a small
			-- ghost floating above it; spooky bare trees (some with sleeping bats), pumpkins
			-- (a few carved with glowing faces), crumbled wall pieces, orange lanterns, bat
			-- flocks and low violet mist (scripted deco, ~400 parts). Hidden chest (#100)
			-- behind the castle.
			HauntedCastle = {
				grass = { 96, 118, 92 },
				grassLight = { 116, 136, 104 },
				field = { 150, 160, 120 },
				cliff = { 96, 88, 104 },
				cliffDark = { 70, 62, 80 },
				cliffLight = { 128, 120, 136 },
				rim = { 58, 54, 70 },
				rimStyle = "IronFence",
				post = { 124, 118, 128 },
				pumpkin = { 255, 140, 40 },
				path = { 168, 158, 150 },
				pathDark = { 136, 126, 120 },
				water = { 96, 84, 160 },
				waterfall = { 190, 180, 240 },
				wood = { 84, 66, 70 },
				woodDark = { 58, 46, 52 },
				rope = { 110, 96, 90 },
				glow = { 255, 176, 70 },
				ruin = { 132, 126, 140 },
				ruinDark = { 96, 90, 106 },
				roof = { 86, 52, 120 },
				ghost = { 236, 240, 255 },
				flowers = { { 255, 140, 40 }, { 180, 110, 230 }, { 240, 240, 255 }, { 120, 220, 140 } },
				landmark = "HauntedCastle",
				bridge = "Boardwalk",
				trees = false,
				accents = { { model = "Bush", width = 5 } },
				terraceProps = {
					{ terrace = 2, model = "DeadTree", width = 8, at = { -3, 2 }, yaw = 30 },
					{ terrace = 2, model = "MoonRock", width = 5, at = { 5, -4 }, collide = true },
				},
				secretChest = { -62, -86, 5 },
				deco = {
					budget = 400,
					kits = {
						{ kit = "Lamp", count = 3, size = { 2.6, 3 }, colors = { { 255, 150, 50 } } },
						{
							kit = "SpookyTree",
							count = 14,
							size = { 14, 20 },
							colors = { { 70, 56, 66 }, { 58, 50, 64 } },
						},
						{ kit = "Mist", count = 8, size = { 8, 11 }, colors = { { 210, 200, 240 } } },
						{
							kit = "Column",
							count = 8,
							size = { 5, 8 },
							colors = { { 132, 126, 140 }, { 96, 90, 106 } },
						},
						{
							kit = "Pumpkin",
							count = 38,
							size = { 2.2, 4.2 },
							colors = { { 255, 140, 40 }, { 240, 110, 30 }, { 255, 170, 60 } },
						},
						{ kit = "Bats", count = 6, size = { 6, 9 }, colors = { { 52, 44, 66 } } },
					},
				},
			},
			-- World 12 (#86): a prehistoric island - lush fern-green grass, a low wall of dark
			-- lava rock with curved rib bones, a basalt bridge, a big dino fossil skeleton on
			-- the terrace with an amber stone and two smoking volcanoes behind it; ferns,
			-- prehistoric trees, scattered bones and skulls, basalt rocks, amber lanterns
			-- (light up at night, #105) and drifting embers (scripted deco, ~400 parts).
			-- Hidden chest (#100) on the right terrace among the ferns.
			DinoAge = {
				grass = { 112, 150, 62 },
				grassLight = { 134, 168, 78 },
				field = { 160, 176, 104 },
				cliff = { 120, 96, 76 },
				cliffDark = { 88, 70, 58 },
				cliffLight = { 150, 126, 100 },
				rim = { 72, 62, 58 },
				rimStyle = "BoneFence",
				bone = { 236, 224, 196 },
				path = { 176, 150, 112 },
				pathDark = { 146, 122, 92 },
				water = { 84, 150, 130 },
				waterfall = { 180, 230, 210 },
				wood = { 110, 80, 56 },
				woodDark = { 78, 58, 42 },
				rope = { 120, 100, 70 },
				moss = { 90, 130, 50 },
				glow = { 255, 120, 40 },
				amber = { 255, 170, 50 },
				basalt = { { 70, 62, 60 }, { 88, 78, 72 } },
				basaltDark = { 52, 46, 46 },
				ruinDark = { 88, 78, 72 },
				flowers = { { 255, 170, 50 }, { 230, 90, 60 }, { 250, 230, 140 }, { 140, 200, 90 } },
				landmark = "DinoSkeleton",
				bridge = "Basalt",
				trees = false,
				accents = { { model = "Bush", width = 5 } },
				terraceProps = {
					{ terrace = 2, model = "LavaRock", width = 7, at = { -6, 4 }, collide = true },
				},
				secretChest = { 54, -88, 5 },
				deco = {
					budget = 400,
					kits = {
						{
							kit = "Lantern",
							count = 4,
							size = { 2.6, 3 },
							colors = { { 255, 170, 50 }, { 78, 58, 42 } },
						},
						{
							kit = "JungleTree",
							count = 8,
							size = { 14, 18 },
							colors = { { 70, 120, 50 }, { 96, 140, 56 } },
						},
						{
							kit = "Fern",
							count = 30,
							size = { 4, 7 },
							colors = { { 70, 130, 50 }, { 96, 156, 60 }, { 60, 110, 44 } },
						},
						{ kit = "Bones", count = 14, size = { 3.5, 5.5 }, colors = { { 236, 224, 196 } } },
						{
							kit = "BasaltCluster",
							count = 6,
							size = { 3, 5 },
							colors = { { 70, 62, 60 }, { 88, 78, 72 } },
						},
						{ kit = "Embers", count = 3, size = { 10, 14 }, colors = { { 255, 120, 40 } } },
					},
				},
			},
			-- World 13 (#87): a crystal cave island - violet-grey cave floor, a low rim of cave
			-- rock with glowing crystal spikes, an amethyst glass bridge, a crystal grotto on the
			-- terrace (rock arch with stalactites over a glowing underground lake, a big
			-- crystal cluster with a heart crystal); crystal clusters, glowing mushrooms,
			-- stalagmites, small glowing pools, light motes and cave mist (scripted deco,
			-- ~400 parts). Mushroom caps, pools, lake and heart crystal light up at night (#105).
			-- Hidden chest (#100) on the right terrace.
			CrystalCave = {
				grass = { 112, 100, 140 },
				grassLight = { 130, 118, 160 },
				field = { 150, 138, 178 },
				cliff = { 92, 82, 116 },
				cliffDark = { 64, 58, 84 },
				cliffLight = { 132, 120, 156 },
				rim = { 76, 70, 100 },
				rimStyle = "CrystalRim",
				crystals = { { 170, 120, 255 }, { 110, 230, 255 }, { 255, 150, 230 } },
				path = { 176, 166, 196 },
				pathDark = { 146, 136, 168 },
				water = { 70, 190, 240 },
				waterfall = { 160, 236, 255 },
				wood = { 96, 86, 116 },
				woodDark = { 70, 62, 88 },
				rope = { 190, 180, 210 },
				ice = { 180, 140, 255 },
				iceDark = { 100, 70, 180 },
				snow = { 230, 240, 255 },
				glow = { 120, 240, 255 },
				amethyst = { 170, 110, 255 },
				flowers = { { 170, 120, 255 }, { 110, 230, 255 }, { 255, 150, 230 }, { 230, 240, 255 } },
				flowerStems = false,
				landmark = "CrystalGrotto",
				bridge = "Ice",
				trees = false,
				accents = { { model = "SpaceCrystal", width = 3 } },
				terraceProps = {
					{ terrace = 2, model = "SpaceCrystal", width = 7, at = { -6, 4 }, yaw = 15 },
				},
				secretChest = { 54, -88, 5 },
				deco = {
					budget = 400,
					kits = {
						{
							kit = "Crystal",
							count = 30,
							size = { 3, 5.5 },
							colors = { { 170, 120, 255 }, { 110, 230, 255 }, { 255, 150, 230 } },
						},
						{
							kit = "GlowShroom",
							count = 22,
							size = { 2.5, 5 },
							colors = { { 110, 230, 255 }, { 200, 130, 255 }, { 120, 255, 190 } },
						},
						{
							kit = "Stalagmite",
							count = 22,
							size = { 4, 8 },
							colors = { { 92, 82, 116 }, { 118, 106, 146 } },
						},
						{ kit = "CavePool", count = 5, size = { 6, 9 }, colors = { { 70, 200, 245 } } },
						{ kit = "Fireflies", count = 3, size = { 14, 18 }, colors = { { 170, 240, 255 } } },
						{ kit = "Mist", count = 3, size = { 12, 16 }, colors = { { 200, 190, 240 } } },
					},
				},
			},
			-- World 14 (#88): a cloud city in the sky - pale golden-green meadow, a rim of
			-- white cloud banks with gold sun lamps, a glowing light bridge, a rainbow arch over
			-- cloud piles with a golden sun on the terrace; small floating islands hover around,
			-- cloud puffs, golden sun orbs, light motes and soft mist (scripted deco, ~400
			-- parts). Nothing is marked `night` here.
			-- Hidden chest (#100) on the right terrace.
			CloudCity = {
				grass = { 196, 226, 160 },
				grassLight = { 216, 238, 180 },
				field = { 240, 232, 200 },
				cliff = { 200, 196, 220 },
				cliffDark = { 160, 156, 186 },
				cliffLight = { 226, 222, 240 },
				rim = { 250, 250, 255 },
				cloudShade = { 226, 232, 248 },
				rimStyle = "CloudRim",
				gold = { 255, 200, 80 },
				glow = { 255, 226, 130 },
				rainbow = {
					{ 255, 90, 90 },
					{ 255, 160, 70 },
					{ 255, 220, 80 },
					{ 110, 220, 110 },
					{ 90, 160, 255 },
					{ 170, 110, 255 },
				},
				path = { 255, 236, 180 },
				pathDark = { 230, 206, 150 },
				water = { 150, 210, 255 },
				waterfall = { 220, 240, 255 },
				wood = { 210, 170, 110 },
				woodDark = { 170, 130, 80 },
				rope = { 255, 220, 140 },
				ice = { 255, 230, 150 },
				iceDark = { 230, 190, 90 },
				snow = { 250, 250, 255 },
				flowers = { { 255, 220, 80 }, { 255, 160, 200 }, { 170, 200, 255 }, { 255, 255, 255 } },
				landmark = "RainbowArch",
				bridge = "Light",
				trees = false,
				accents = { { model = "Sunflower", width = 4 } },
				terraceProps = {
					{ terrace = 2, model = "RoundTree", width = 7, at = { -6, 4 } },
				},
				secretChest = { 54, -88, 5 },
				deco = {
					budget = 400,
					kits = {
						{
							kit = "FloatingIsle",
							count = 22,
							size = { 5, 9 },
							colors = { { 190, 225, 150 }, { 200, 196, 220 }, { 150, 210, 120 } },
						},
						{
							kit = "CloudPuff",
							count = 50,
							size = { 4, 8 },
							colors = { { 250, 250, 255 }, { 232, 238, 252 }, { 255, 244, 220 } },
						},
						{ kit = "SunOrb", count = 14, size = { 3, 4.5 }, colors = { { 255, 226, 130 } } },
						{ kit = "Fireflies", count = 3, size = { 14, 18 }, colors = { { 255, 230, 150 } } },
						{ kit = "Mist", count = 3, size = { 12, 16 }, colors = { { 250, 250, 255 } } },
					},
				},
			},
			-- World 15 (#89), the golden last world: a pizza paradise of the pizza gods - golden
			-- crust ground, a golden crust wall with salami knobs, a glowing light bridge, a giant
			-- golden pizza statue on a marble pedestal with a golden oven beside it on the
			-- terrace; salami mountains, winding cheese rivers, floating pizza slices, golden
			-- orbs and sparkles (scripted deco, ~400 parts). The pond and its stream are cheese.
			-- Hidden chest (#100) on the right terrace.
			PizzaParadise = {
				grass = { 236, 196, 104 },
				grassLight = { 248, 214, 128 },
				field = { 255, 230, 160 },
				cliff = { 196, 124, 64 },
				cliffDark = { 156, 92, 46 },
				cliffLight = { 224, 164, 96 },
				rim = { 232, 172, 76 },
				rimDark = { 192, 128, 52 },
				salami = { 178, 40, 52 },
				rimStyle = "GoldCrust",
				gold = { 255, 196, 56 },
				glow = { 255, 226, 120 },
				stone = { 246, 240, 228 },
				diamond = { 200, 240, 255 },
				rainbow = {
					{ 255, 90, 90 },
					{ 255, 160, 70 },
					{ 255, 220, 80 },
					{ 110, 220, 110 },
					{ 90, 160, 255 },
					{ 170, 110, 255 },
				},
				path = { 252, 238, 206 },
				pathDark = { 228, 202, 150 },
				water = { 255, 204, 70 },
				waterfall = { 255, 216, 100 },
				wood = { 196, 136, 70 },
				woodDark = { 150, 96, 48 },
				rope = { 255, 214, 120 },
				ice = { 255, 220, 120 },
				iceDark = { 230, 176, 70 },
				snow = { 255, 248, 230 },
				flowers = { { 255, 200, 60 }, { 230, 60, 60 }, { 90, 190, 90 }, { 255, 255, 255 } },
				landmark = "GoldenPizzaStatue",
				bridge = "Light",
				trees = false,
				accents = { { model = "Bush", width = 5 } },
				terraceProps = {
					{ terrace = 2, model = "Cupcake", width = 7, at = { -6, 4 }, collide = true },
				},
				secretChest = { 54, -88, 5 },
				deco = {
					budget = 400,
					kits = {
						{ kit = "Fireflies", count = 3, size = { 14, 18 }, colors = { { 255, 220, 120 } } },
						{
							kit = "SalamiHill",
							count = 18,
							size = { 9, 15 },
							colors = { { 178, 40, 52 }, { 250, 226, 214 } },
						},
						{ kit = "CheeseRiver", count = 12, size = { 10, 16 }, colors = { { 255, 206, 70 } } },
						{
							kit = "FloatingSlice",
							count = 40,
							size = { 4, 7 },
							colors = { { 214, 150, 70 }, { 255, 214, 92 }, { 178, 40, 52 } },
						},
						{ kit = "SunOrb", count = 14, size = { 3, 4.5 }, colors = { { 255, 226, 120 } } },
					},
				},
			},
		},
	},

	-- Weather (#105, switch features.weather): every world with a `weather` gets it every
	-- `periodSeconds` for `durationSeconds`, from the clock (Shared.Weather: each world has
	-- its own offset, so not all worlds rain at once). While it lasts, empty topping slots
	-- refill with +`spawnBonus` speed (+20 % toppings); the golden chance stays untouched.
	weather = { periodSeconds = 900, durationSeconds = 120, spawnBonus = 0.2 },

	-- Day and night (#105, switch features.dayNight): the shared light cycles every
	-- `cycleSeconds` (from the clock, the same on all servers). Night runs from
	-- `nightStarts` to `nightEnds` (Lighting clock hours): lanterns (tag NightLight, #104)
	-- light up and fireflies come out. Players standing in `skipWorlds` keep the fixed look.
	-- All islands are visible at once, so a skipped world makes the whole sky jump when a
	-- player crosses its bridge (seen at worlds 14/15, #116): no world is skipped.
	dayNight = {
		cycleSeconds = 1200,
		nightStarts = 19.5,
		nightEnds = 5.5,
		skipWorlds = {},
	},

	-- Weather kinds (#72, #105); worlds pick theirs with `weather = "<id>"`. `particles`:
	-- colours (RGB) of the weather particles; `style`: how they move (client/WeatherFx):
	-- "rain" (fast streaks), "snow" (slow flakes), "dust" (drifting sideways),
	-- "bubbles" (rising), "sparkle" (twinkling in the air).
	-- AshRain is used by world 12 (#86), CrystalGlitter by world 13 (#87), RainbowSky by
	-- world 14 (#88), CheeseRain by world 15 (#89).
	weathers = {
		Rain = {
			displayName = "Regen",
			displayNameEn = "Rain",
			particles = { { 175, 200, 225 }, { 215, 230, 245 } },
			style = "rain",
		},
		Snow = {
			displayName = "Schneefall",
			displayNameEn = "Snowfall",
			particles = { { 255, 255, 255 }, { 220, 235, 255 } },
			style = "snow",
		},
		AshCloud = {
			displayName = "Aschewolke",
			displayNameEn = "Ash Cloud",
			particles = { { 90, 85, 85 }, { 150, 140, 135 } },
			style = "dust",
		},
		CandyRain = {
			displayName = "Zuckerregen",
			displayNameEn = "Candy Rain",
			particles = { { 255, 120, 190 }, { 120, 220, 255 }, { 255, 230, 90 } },
			style = "snow",
		},
		SummerRain = {
			displayName = "Sommerregen",
			displayNameEn = "Summer Rain",
			particles = { { 190, 225, 240 }, { 240, 250, 255 } },
			style = "rain",
		},
		MeteorShower = {
			displayName = "Sternschnuppen",
			displayNameEn = "Meteor Shower",
			particles = { { 255, 240, 180 }, { 190, 160, 255 } },
			style = "rain",
		},
		AshRain = {
			displayName = "Ascheregen",
			displayNameEn = "Ash Rain",
			particles = { { 70, 65, 65 }, { 255, 120, 50 } },
			style = "snow",
		},
		CrystalGlitter = {
			displayName = "Kristall-Glitzern",
			displayNameEn = "Crystal Glitter",
			particles = { { 170, 240, 255 }, { 230, 180, 255 } },
			style = "sparkle",
		},
		RainbowSky = {
			displayName = "Regenbogen",
			displayNameEn = "Rainbow",
			particles = { { 255, 90, 90 }, { 255, 210, 70 }, { 110, 220, 110 }, { 90, 160, 255 } },
			style = "sparkle",
		},
		CheeseRain = {
			displayName = "Käseregen",
			displayNameEn = "Cheese Rain",
			particles = { { 255, 210, 80 }, { 250, 180, 50 } },
			style = "snow",
		},
		BubbleStorm = {
			displayName = "Blasen-Sturm",
			displayNameEn = "Bubble Storm",
			particles = { { 200, 240, 255 }, { 150, 220, 255 } },
			style = "bubbles",
		},
		TropicalRain = {
			displayName = "Tropenregen",
			displayNameEn = "Tropical Rain",
			particles = { { 170, 210, 230 }, { 220, 240, 255 } },
			style = "rain",
		},
		Sandstorm = {
			displayName = "Sandsturm",
			displayNameEn = "Sandstorm",
			particles = { { 236, 200, 130 }, { 210, 168, 100 } },
			style = "dust",
		},
		-- World 11 (#85). `lightning`: the effect (#105) adds lightning flashes, but only
		-- when the player's setting "screen flashes" (#76, Settings.screenFlashes()) is on;
		-- rain and thunder rumble stay either way.
		Thunderstorm = {
			displayName = "Gewitter",
			displayNameEn = "Thunderstorm",
			particles = { { 160, 170, 200 }, { 210, 215, 240 } },
			style = "rain",
			lightning = true,
		},
	},

	-- Event islands (#77), prepared for event updates (e.g. Christmas); none in this update.
	-- They stand outside the world order: no coin price, no rebirth tier. The portal sends
	-- players there while the event runs (startsAt <= now < endsAt, Unix seconds); toppings
	-- with a `currency` (in `toppings`) pay that event currency instead of coins, at their
	-- plain value (no pet/rebirth/potion multiplier). The island sits beside the spawn
	-- island (IslandPlan.eventCenter) and uses `islands.themes[id]` like a world.
	-- Entry: { id, displayName, displayNameEn, currency, startsAt, endsAt, color,
	--          toppingSpawns = { { topping, weight } }, eggs = { ... }? }
	eventWorlds = {},
	-- Event currency id -> { displayName, displayNameEn }; kept through rebirths.
	eventCurrencies = {},

	-- First visit of a world (#79, switch features.worldIntro): length of the camera flight
	-- over the island in seconds (3-4 s, skippable by a tap). The start world has none.
	worldIntro = { seconds = 3.5 },

	-- Worlds in unlock order. `unlockPrice` is paid once per player at the barrier in
	-- front of the world (0 = open from the start). `toppingSpawns` weights are relative chances.
	-- Unlock, shop and rebirth prices are tuned with `lune run balance` (#41, docs/balancing.md)
	-- to about 6/9/12/16/20/25 min of play in worlds 1-6 and 32 min in world 7 (#57).
	-- Optional `requiredRebirths` (default 0, #43): rebirths needed besides the price.
	-- Rebirth tiers of the 15 worlds (#72, #77): worlds 1-4: 0, 5-6: 1, 7-8: 2, 9-10: 3,
	-- 11-12: 5, 13-14: 7, 15: 10 (order and tiers checked in tests/GameConfig.spec.luau).
	-- A new world = one entry here (+ toppings, eggs, pets, island theme); no new map code.
	worlds = {
		{
			id = "PizzeriaGarden",
			displayName = "Pizzeria-Garten",
			displayNameEn = "Pizzeria Garden",
			unlockPrice = 0,
			-- World colour (RGB 0-255), e.g. the glowing face of the world's portal.
			color = { 255, 150, 60 },
			toppingSpawns = {
				{ topping = "Salami", weight = 60 },
				{ topping = "Mushroom", weight = 30 },
				{ topping = "Mozzarella", weight = 10 },
			},
			-- Eggs standing in this world: first egg, then the pricier second egg (#39).
			eggs = { "GardenEgg", "StoneOvenEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "MozzarellaGhost",
			weather = "Rain",
		},
		{
			id = "Farm",
			displayName = "Bauernhof",
			displayNameEn = "Farm",
			unlockPrice = 75,
			color = { 250, 210, 70 },
			toppingSpawns = {
				{ topping = "Onion", weight = 45 },
				{ topping = "BellPepper", weight = 30 },
				{ topping = "Corn", weight = 17 },
				{ topping = "Ham", weight = 8 },
			},
			eggs = { "FarmEgg", "BarnEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "ScarecrowRaven",
			weather = "Rain",
		},
		{
			id = "Beach",
			displayName = "Strand",
			displayNameEn = "Beach",
			unlockPrice = 690,
			color = { 60, 200, 230 },
			toppingSpawns = {
				{ topping = "Tuna", weight = 55 },
				{ topping = "Shrimp", weight = 30 },
				{ topping = "Pineapple", weight = 15 },
			},
			eggs = { "BeachEgg", "ShellEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "TreasureOctopus",
			weather = "SummerRain",
		},
		{
			id = "Icebergs",
			displayName = "Eisberge",
			displayNameEn = "Icebergs",
			unlockPrice = 12000,
			color = { 150, 225, 255 },
			toppingSpawns = {
				{ topping = "FrozenPeas", weight = 55 },
				{ topping = "Salmon", weight = 30 },
				{ topping = "IcebergLettuce", weight = 15 },
			},
			eggs = { "IceEgg", "GlacierEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "AuroraWolf",
			weather = "Snow",
		},
		{
			id = "Volcano",
			requiredRebirths = 1,
			displayName = "Vulkan",
			displayNameEn = "Volcano",
			unlockPrice = 150000,
			color = { 255, 80, 30 },
			toppingSpawns = {
				{ topping = "Chili", weight = 55 },
				{ topping = "Pepperoni", weight = 30 },
				{ topping = "Jalapeno", weight = 15 },
			},
			eggs = { "VolcanoEgg", "MagmaEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "ObsidianDragon",
			weather = "AshCloud",
		},
		{
			id = "CandyLand",
			requiredRebirths = 1,
			displayName = "Süßigkeitenland",
			displayNameEn = "Candy Land",
			unlockPrice = 1900000,
			color = { 255, 110, 200 },
			toppingSpawns = {
				{ topping = "ChocolateChips", weight = 55 },
				{ topping = "GummyBears", weight = 30 },
				{ topping = "Marshmallow", weight = 15 },
			},
			eggs = { "CandyEgg", "BonbonEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "GingerbreadGolem",
			weather = "CandyRain",
		},
		{
			id = "Space",
			requiredRebirths = 2,
			displayName = "Weltraum",
			displayNameEn = "Space",
			unlockPrice = 7700000,
			color = { 150, 100, 255 },
			toppingSpawns = {
				{ topping = "MoonCheese", weight = 55 },
				{ topping = "StarOlives", weight = 30 },
				{ topping = "AlienMushroom", weight = 15 },
			},
			eggs = { "SpaceEgg", "NebulaEgg" },
			-- Secret pet of this world (#81): a separate 1 in 20,000 roll per egg.
			secretPet = "BlackHoleCat",
			weather = "MeteorShower",
		},
		-- World 8 (#82), the pattern for worlds 9-15: toppings, one egg with 6 pets, a Secret
		-- pet, a shop (shops.World8Shop), weather, island theme (islands.themes.Atlantis,
		-- incl. scripted `deco`), look and music (WorldLooks), models in one FBX per world
		-- (tools/blender/build_world.py). Price: balancing #108.
		{
			id = "Atlantis",
			requiredRebirths = 2,
			displayName = "Atlantis",
			displayNameEn = "Atlantis",
			unlockPrice = 31000000,
			color = { 40, 170, 230 },
			toppingSpawns = {
				{ topping = "Seaweed", weight = 55 },
				{ topping = "PearlCapers", weight = 30 },
				{ topping = "SquidRings", weight = 15 },
			},
			eggs = { "AtlantisEgg" },
			secretPet = "PearlKingOtter",
			weather = "BubbleStorm",
		},
		-- World 9 (#83), built after the pattern of world 8. Price: balancing #108.
		{
			id = "JungleTemple",
			requiredRebirths = 3,
			displayName = "Dschungel-Tempel",
			displayNameEn = "Jungle Temple",
			unlockPrice = 120000000,
			color = { 60, 160, 70 },
			toppingSpawns = {
				{ topping = "Mango", weight = 55 },
				{ topping = "CocoaBean", weight = 30 },
				{ topping = "DragonFruit", weight = 15 },
			},
			eggs = { "JungleEgg" },
			secretPet = "GoldenMonkeyKing",
			weather = "TropicalRain",
		},
		-- World 10 (#84), after world 9 (#83): same pattern as Atlantis. Price: balancing #108.
		{
			id = "DesertPyramids",
			requiredRebirths = 3,
			displayName = "Wüsten-Pyramiden",
			displayNameEn = "Desert Pyramids",
			unlockPrice = 980000000,
			color = { 232, 184, 96 },
			toppingSpawns = {
				{ topping = "Date", weight = 55 },
				{ topping = "PricklyPear", weight = 30 },
				{ topping = "DesertTruffle", weight = 15 },
			},
			eggs = { "PyramidEgg" },
			secretPet = "ScorpionKing",
			weather = "Sandstorm",
		},
		-- World 11 (#85), after world 10 (#84). 5 rebirths (spec #72). Price: balancing #108.
		{
			id = "HauntedCastle",
			requiredRebirths = 5,
			displayName = "Spukschloss",
			displayNameEn = "Haunted Castle",
			unlockPrice = 7900000000,
			color = { 140, 80, 190 },
			toppingSpawns = {
				{ topping = "Pumpkin", weight = 55 },
				{ topping = "GhostMushroom", weight = 30 },
				{ topping = "GummyBatWings", weight = 15 },
			},
			eggs = { "SpookyEgg" },
			secretPet = "CountFangtastic",
			weather = "Thunderstorm",
		},
		-- World 12 (#86), after world 11 (#85). 5 rebirths (spec #72). Price: balancing #108.
		{
			id = "DinoAge",
			requiredRebirths = 5,
			displayName = "Dino-Urzeit",
			displayNameEn = "Dino Age",
			unlockPrice = 63000000000,
			color = { 120, 170, 60 },
			toppingSpawns = {
				{ topping = "FernSpinach", weight = 55 },
				{ topping = "PrehistoricEgg", weight = 30 },
				{ topping = "AmberHoney", weight = 15 },
			},
			eggs = { "FossilEgg" },
			secretPet = "PizzasaurusRex",
			weather = "AshRain",
		},
		-- World 13 (#87), after world 12 (#86). 7 rebirths (spec #72). Price: balancing #108.
		{
			id = "CrystalCave",
			requiredRebirths = 7,
			displayName = "Kristallhöhle",
			displayNameEn = "Crystal Cave",
			unlockPrice = 500000000000,
			color = { 150, 100, 230 },
			toppingSpawns = {
				{ topping = "CrystalSalt", weight = 55 },
				{ topping = "GlowMushroom", weight = 30 },
				{ topping = "AmethystOlive", weight = 15 },
			},
			eggs = { "CrystalEgg" },
			secretPet = "DiamondMoleKing",
			weather = "CrystalGlitter",
		},
		-- World 14 (#88), after world 13 (#87). 7 rebirths (spec #72). Price: balancing #108.
		{
			id = "CloudCity",
			requiredRebirths = 7,
			displayName = "Wolkenstadt",
			displayNameEn = "Cloud City",
			unlockPrice = 8100000000000,
			color = { 255, 214, 120 },
			toppingSpawns = {
				{ topping = "CloudMozzarella", weight = 55 },
				{ topping = "SunflowerSeeds", weight = 30 },
				{ topping = "Starfruit", weight = 15 },
			},
			eggs = { "CloudEgg" },
			secretPet = "CloudKingGriffin",
			weather = "RainbowSky",
		},
		-- World 15 (#89), the last world after world 14 (#88). 10 rebirths (spec #72).
		-- Price: balancing #108.
		{
			id = "PizzaParadise",
			requiredRebirths = 10,
			displayName = "Pizza-Paradies",
			displayNameEn = "Pizza Paradise",
			unlockPrice = 260000000000000,
			color = { 255, 196, 56 },
			toppingSpawns = {
				{ topping = "GoldSalami", weight = 55 },
				{ topping = "DiamondCheese", weight = 30 },
				{ topping = "RainbowBasil", weight = 15 },
			},
			eggs = { "DivineEgg" },
			secretPet = "PizzaZeus",
			weather = "CheeseRain",
		},
	},
}

return GameConfig
