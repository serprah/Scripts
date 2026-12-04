-- Zeroh Script Hub. Run this standalone script in a Roblox client.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
if not player then
	warn("Zeroh Script Hub needs a Roblox client with a local player.")
	return
end

local playerGui = player:WaitForChild("PlayerGui")
local hubName = "ZerohScriptHub"
local backdropName = "ZerohStartupBackdrop"
for _, child in ipairs(playerGui:GetChildren()) do
	if child:IsA("ScreenGui") and (child.Name == hubName or child.Name == backdropName or child.Name == "ZeroHAnimalSniperOverlay") then
		local cleanup = child:FindFirstChild("Cleanup connected tools")
		if cleanup and cleanup:IsA("BindableFunction") then
			pcall(function() cleanup:Invoke() end)
		end
		child:Destroy()
	end
end

-- BEGIN POPULAR CATALOG
-- Roblox chart snapshot 2026-11-26; supplemental titles are marked in provenance.
local profiles = {
	{ id = "10563114921", universeId = 10563114921, placeId = 107778070777162, name = "Steal An Egg", genre = "Simulation", players = 582338, color = "#384E83" },
	{ id = "994732206", universeId = 994732206, placeId = 2753915549, name = "Blox Fruits", genre = "RPG", players = 189324, color = "#4E3B7F" },
	{ id = "1686885941", universeId = 1686885941, placeId = 4924922222, name = "Brookhaven RP", genre = "Roleplay", players = 169696, color = "#286176" },
	{ id = "383310974", universeId = 383310974, placeId = 920587237, name = "[] Adopt Me!", genre = "Roleplay", players = 159348, color = "#3A536F" },
	{ id = "10766972131", universeId = 10766972131, placeId = 120219252362013, name = "Throw Food For Animals", genre = "Simulation", players = 140472, color = "#384E83" },
	{ id = "7326934954", universeId = 7326934954, placeId = 79546208627805, name = "99 Nights in the Forest", genre = "Survival", players = 131679, color = "#4E3B7F" },
	{ id = "7660436108", universeId = 7660436108, placeId = 107573139811370, name = "[ANNI P2] Anime Crusaders X", genre = "Strategy", players = 101963, color = "#286176" },
	{ id = "6035872082", universeId = 6035872082, placeId = 17625359962, name = "[] RIVALS", genre = "Shooter", players = 95175, color = "#3A536F" },
	{ id = "3317771874", universeId = 3317771874, placeId = 8737899170, name = "[TURKEY] Pet Simulator 99!", genre = "Simulation", players = 94551, color = "#384E83" },
	{ id = "6701277882", universeId = 6701277882, placeId = 121864768012064, name = "[UPD] Fish It!", genre = "Simulation", players = 68139, color = "#4E3B7F" },
	{ id = "3183403065", universeId = 3183403065, placeId = 8304191830, name = "[UPD 21.5] Anime Adventures", genre = "Strategy", players = 66043, color = "#286176" },
	{ id = "66654135", universeId = 66654135, placeId = 142823291, name = "Murder Mystery 2", genre = "Survival", players = 62926, color = "#3A536F" },
	{ id = "5569032992", universeId = 5569032992, placeId = 16116270224, name = "Dandy's World [1.0]", genre = "Survival", players = 58181, color = "#384E83" },
	{ id = "5750914919", universeId = 5750914919, placeId = 16732694052, name = "Fisch [FISCHGIVING]", genre = "Simulation", players = 52971, color = "#4E3B7F" },
	{ id = "10765288803", universeId = 10765288803, placeId = 114326934417838, name = "Break and Steal an Egg", genre = "Simulation", players = 52573, color = "#286176" },
	{ id = "10773618503", universeId = 10773618503, placeId = 101277003916102, name = "Hyper Realistic Ragdoll", genre = "Simulation", players = 46902, color = "#3A536F" },
	{ id = "10778869268", universeId = 10778869268, placeId = 98487757108234, name = "The Great Build", genre = "Entertainment", players = 46304, color = "#384E83" },
	{ id = "10629695169", universeId = 10629695169, placeId = 72858262610964, name = "Tap Simulator REBORN", genre = "Simulation", players = 45863, color = "#4E3B7F" },
	{ id = "601130232", universeId = 601130232, placeId = 1537690962, name = "Bee Swarm Simulator", genre = "Simulation", players = 44598, color = "#286176" },
	{ id = "3508322461", universeId = 3508322461, placeId = 9391468976, name = "[] Jujutsu Shenanigans", genre = "Action", players = 44499, color = "#3A536F" },
	{ id = "2711375305", universeId = 2711375305, placeId = 7041939546, name = "Catalog Avatar Creator", genre = "Shopping", players = 38596, color = "#384E83" },
	{ id = "5361032378", universeId = 5361032378, placeId = 15532962292, name = "Sol's RNG [ Part 2 ]", genre = "Simulation", players = 37746, color = "#4E3B7F" },
	{ id = "4658598196", universeId = 4658598196, placeId = 13379208636, name = "Attack on Titan Revolution", genre = "RPG", players = 35071, color = "#286176" },
	{ id = "6739698191", universeId = 6739698191, placeId = 93978595733734, name = "[WEEK 4 x BUTCHER] Violence District", genre = "Survival", players = 34556, color = "#3A536F" },
	{ id = "5203828273", universeId = 5203828273, placeId = 15101393044, name = "[SALE] Dress To Impress", genre = "Roleplay", players = 33408, color = "#384E83" },
	{ id = "10775182046", universeId = 10775182046, placeId = 129081220403721, name = "Throw a Seed", genre = "Simulation", players = 30051, color = "#4E3B7F" },
	{ id = "3647333358", universeId = 3647333358, placeId = 9872472334, name = "[] Evade", genre = "Survival", players = 29632, color = "#286176" },
	{ id = "3808081382", universeId = 3808081382, placeId = 10449761463, name = "[HALLOWEEN] The Strongest Battlegrounds", genre = "Action", players = 28366, color = "#3A536F" },
	{ id = "1451439645", universeId = 1451439645, placeId = 4520749081, name = "[UPD 11 PART 1] King Legacy", genre = "RPG", players = 28347, color = "#384E83" },
	{ id = "7529591378", universeId = 7529591378, placeId = 80681221431821, name = "[THANKSGIVING] Practical Basketball", genre = "Sports & Racing", players = 27221, color = "#4E3B7F" },
	{ id = "6331902150", universeId = 6331902150, placeId = 18687417158, name = "Forsaken", genre = "Survival", players = 25190, color = "#286176" },
	{ id = "10774784939", universeId = 10774784939, placeId = 128749725449995, name = "[] Shoot Arrows For Animals!", genre = "Simulation", players = 24707, color = "#3A536F" },
	{ id = "10772066587", universeId = 10772066587, placeId = 91246277860636, name = "NIGHT WITH OPAH", genre = "Survival", players = 24126, color = "#384E83" },
	{ id = "4778845442", universeId = 4778845442, placeId = 13775256536, name = "[UTS 3.0] Toilet Tower Defense", genre = "Strategy", players = 23907, color = "#4E3B7F" },
	{ id = "10774071683", universeId = 10774071683, placeId = 90296841634441, name = "[] Fish For Sea Animals", genre = "Simulation", players = 23520, color = "#286176" },
	{ id = "10770526777", universeId = 10770526777, placeId = 95105291546154, name = "100 Miles Down the River", genre = "Survival", players = 23427, color = "#3A536F" },
	{ id = "6931042565", universeId = 6931042565, placeId = 73956553001240, name = "[UPD] Volleyball Legends", genre = "Sports & Racing", players = 22589, color = "#384E83" },
	{ id = "2668101271", universeId = 2668101271, placeId = 6961824067, name = "Fling Things and People", genre = "Simulation", players = 21775, color = "#4E3B7F" },
	{ id = "7709344486", universeId = 7709344486, placeId = 109983668079237, name = "[] Steal a Brainrot", genre = "Simulation", players = 21695, color = "#286176" },
	{ id = "10770604649", universeId = 10770604649, placeId = 83784149502814, name = "BloxNG [CRASH PHYSICS]", genre = "Simulation", players = 19851, color = "#3A536F" },
	{ id = "10770730129", universeId = 10770730129, placeId = 106931373443671, name = "Ragdoll Soccer", genre = "Sports & Racing", players = 19091, color = "#384E83" },
	{ id = "4839802560", universeId = 4839802560, placeId = 13967668166, name = "LifeTogether RP [ STEPS]", genre = "Roleplay", players = 18837, color = "#4E3B7F" },
	{ id = "1202096104", universeId = 1202096104, placeId = 3351674303, name = "Driving Empire [NEW LIMITED ]", genre = "Simulation", players = 18605, color = "#286176" },
	{ id = "8172250815", universeId = 8172250815, placeId = 128828638194450, name = "[UPD 1] STAND OUT", genre = "RPG", players = 18381, color = "#3A536F" },
	{ id = "10773416193", universeId = 10773416193, placeId = 78884249003161, name = "Voxel Wars", genre = "Shooter", players = 18369, color = "#384E83" },
	{ id = "10768905764", universeId = 10768905764, placeId = 80392427444524, name = "Build Your World!", genre = "Simulation", players = 18325, color = "#4E3B7F" },
	{ id = "10155360168", universeId = 10155360168, placeId = 126987974021910, name = "Illegal Soccer", genre = "Sports & Racing", players = 17067, color = "#286176" },
	{ id = "10701622575", universeId = 10701622575, placeId = 133151378618377, name = "Steal an Anime Pack", genre = "Simulation", players = 17008, color = "#3A536F" },
	{ id = "10774051115", universeId = 10774051115, placeId = 126221718321318, name = "Clean The Ballpit!", genre = "Simulation", players = 16215, color = "#384E83" },
	{ id = "8178086002", universeId = 8178086002, placeId = 117713779364528, name = "[UPD] Lethal Ape Experience", genre = "Survival", players = 15932, color = "#4E3B7F" },
	{ id = "10774303559", universeId = 10774303559, placeId = 107192230357786, name = "Fish for Secret Animals!", genre = "Simulation", players = 15746, color = "#286176" },
	{ id = "10762636904", universeId = 10762636904, placeId = 132929771812494, name = "[UPD] Cameraman Tower Defense", genre = "Strategy", players = 15720, color = "#3A536F" },
	{ id = "3240075297", universeId = 3240075297, placeId = 8481844229, name = "Berry Avenue RP", genre = "Roleplay", players = 15364, color = "#384E83" },
	{ id = "703124385", universeId = 703124385, placeId = 1962086868, name = "Tower of Hell", genre = "Obby & Platformer", players = 15204, color = "#4E3B7F" },
	{ id = "7436755782", universeId = 7436755782, placeId = 126884695634066, name = "[] Grow a Garden", genre = "Simulation", players = 14383, color = "#286176" },
	{ id = "9167377564", universeId = 9167377564, placeId = 70411440483149, name = "100 Days at Sea", genre = "Survival", players = 14242, color = "#3A536F" },
	{ id = "2619619496", universeId = 2619619496, placeId = 6872265039, name = "[Cornucopia] BedWars", genre = "Action", players = 13972, color = "#384E83" },
	{ id = "1831550657", universeId = 1831550657, placeId = 5233782396, name = "Creatures of Sonaria Survive Kaiju Animals", genre = "Roleplay", players = 13955, color = "#4E3B7F" },
	{ id = "7671049560", universeId = 7671049560, placeId = 76558904092080, name = "The Forge [x]", genre = "RPG", players = 13856, color = "#286176" },
	{ id = "5995470825", universeId = 5995470825, placeId = 17516596118, name = "[THANKSGIVING] Hypershot", genre = "Shooter", players = 13728, color = "#3A536F" },
	{ id = "10769851460", universeId = 10769851460, placeId = 83048653078891, name = "[HEISTS] Criminal Simulator", genre = "Simulation", players = 13717, color = "#384E83" },
	{ id = "10769671316", universeId = 10769671316, placeId = 77900175935766, name = "[ BOSS] Survive Your Ideas", genre = "Survival", players = 13491, color = "#4E3B7F" },
	{ id = "10773149360", universeId = 10773149360, placeId = 73547227876007, name = "Half Punch", genre = "Action", players = 13401, color = "#286176" },
	{ id = "10772281976", universeId = 10772281976, placeId = 76870565041704, name = "[THROWING DISC!] Unstable SMP FFA", genre = "Action", players = 13317, color = "#3A536F" },
	{ id = "10764627709", universeId = 10764627709, placeId = 107535308163741, name = "[] Huss Valley", genre = "Action", players = 13165, color = "#384E83" },
	{ id = "10771421858", universeId = 10771421858, placeId = 119958473240233, name = "DONT SPLASH", genre = "Obby & Platformer", players = 12513, color = "#4E3B7F" },
	{ id = "7089588429", universeId = 7089588429, placeId = 131378148336503, name = "(TOWING x LIMITED UPDATE ) Drag Drive Simulator", genre = "Simulation", players = 12316, color = "#286176" },
	{ id = "10775759810", universeId = 10775759810, placeId = 131424283721618, name = "Cast For Fish!", genre = "Simulation", players = 11919, color = "#3A536F" },
	{ id = "10774759040", universeId = 10774759040, placeId = 106267220422944, name = "Warnetopia: Internet Cafe", genre = "Simulation", players = 11899, color = "#384E83" },
	{ id = "10740316645", universeId = 10740316645, placeId = 79389059854988, name = "My Anime Mine", genre = "Simulation", players = 11575, color = "#4E3B7F" },
	{ id = "10773487349", universeId = 10773487349, placeId = 123969755970816, name = "[] Ant Evolution", genre = "Survival", players = 11571, color = "#286176" },
	{ id = "10773971368", universeId = 10773971368, placeId = 129516203408961, name = "[] Barber Empire", genre = "Simulation", players = 11419, color = "#3A536F" },
	{ id = "10771053183", universeId = 10771053183, placeId = 93898234979111, name = "[] Net a Fish!", genre = "Simulation", players = 11398, color = "#384E83" },
	{ id = "4777817887", universeId = 4777817887, placeId = 13772394625, name = "Blade Ball", genre = "Action", players = 11031, color = "#4E3B7F" },
	{ id = "9469309118", universeId = 9469309118, placeId = 113450637321433, name = "Build a Bakery", genre = "Simulation", players = 10769, color = "#286176" },
	{ id = "574085635", universeId = 574085635, placeId = 1445389341, name = "Escape Da Cave!", genre = "Obby & Platformer", players = 10702, color = "#3A536F" },
	{ id = "9978329815", universeId = 9978329815, placeId = 74188431054457, name = "Mukbang Game [Testing]!", genre = "Roleplay", players = 10544, color = "#384E83" },
	{ id = "5595353122", universeId = 5595353122, placeId = 16205713724, name = "[UPD + ] Project Slayers 2", genre = "RPG", players = 10307, color = "#4E3B7F" },
	{ id = "10775016983", universeId = 10775016983, placeId = 137036044759831, name = "Mechs vs Kaiju's Ragdoll | [MAJOR UPDATE]", genre = "Action", players = 10251, color = "#286176" },
	{ id = "10774810800", universeId = 10774810800, placeId = 124780003623150, name = "Realistic Ragdoll MMA", genre = "Action", players = 10179, color = "#3A536F" },
	{ id = "2936053166", universeId = 2936053166, placeId = 7554888362, name = "[] Squid Game X", genre = "Party & Casual", players = 10096, color = "#384E83" },
	{ id = "10771533429", universeId = 10771533429, placeId = 93349291960708, name = "Stay the Night", genre = "Survival", players = 9992, color = "#4E3B7F" },
	{ id = "10769941703", universeId = 10769941703, placeId = 134117451433332, name = "13 Days to Escape [ALPHA]", genre = "Survival", players = 9951, color = "#286176" },
	{ id = "7018190066", universeId = 7018190066, placeId = 116495829188952, name = "Dead Rails", genre = "Adventure", players = 9887, color = "#3A536F" },
	{ id = "10771881861", universeId = 10771881861, placeId = 108901361810209, name = "FERAL Animal Survival", genre = "Roleplay", players = 9650, color = "#384E83" },
	{ id = "9584852943", universeId = 9584852943, placeId = 95082159892680, name = "+1 Speed Keyboard Escape | Candy & Chocolate", genre = "Simulation", players = 9576, color = "#4E3B7F" },
	{ id = "4342047058", universeId = 4342047058, placeId = 12334109280, name = "[UPDATE] Guts & Blackpowder", genre = "Shooter", players = 9472, color = "#286176" },
	{ id = "10775160561", universeId = 10775160561, placeId = 76275796126573, name = "My Little Pony Card Opening", genre = "Simulation", players = 9468, color = "#3A536F" },
	{ id = "1176784616", universeId = 1176784616, placeId = 3260590327, name = "Tower Defense Simulator", genre = "Strategy", players = 9303, color = "#384E83" },
	{ id = "10222476236", universeId = 10222476236, placeId = 97577741629233, name = "Catalog Avatar Runway", genre = "Roleplay", players = 9269, color = "#4E3B7F" },
	{ id = "10733617110", universeId = 10733617110, placeId = 93660722909304, name = "[BE THE MONSTER] Fatal Baboons", genre = "Survival", players = 9212, color = "#286176" },
	{ id = "7554119808", universeId = 7554119808, placeId = 75387700043737, name = "My Avatar!", genre = "Shopping", players = 9208, color = "#3A536F" },
	{ id = "10774497765", universeId = 10774497765, placeId = 135753683017288, name = "[] Throw a Friend for Monsters", genre = "Simulation", players = 9059, color = "#384E83" },
	{ id = "10638886777", universeId = 10638886777, placeId = 80959592833753, name = "[] Stack A Butter Squishy [ASMR]", genre = "Simulation", players = 8995, color = "#4E3B7F" },
	{ id = "10004244222", universeId = 10004244222, placeId = 89469502395769, name = "[] Kick a Lucky Block", genre = "Simulation", players = 8873, color = "#286176" },
	{ id = "6765805766", universeId = 6765805766, placeId = 104715542330896, name = "BlockSpin", genre = "Action", players = 8854, color = "#3A536F" },
	{ id = "9796898051", universeId = 9796898051, placeId = 101906032112547, name = "[] Drill to Earths Core", genre = "Adventure", players = 8824, color = "#384E83" },
	{ id = "3310460039", universeId = 3310460039, placeId = 8712817601, name = "BARRY'S PRISON RUN! (OBBY)", genre = "Obby & Platformer", players = 8718, color = "#4E3B7F" },
	{ id = "88070565", universeId = 88070565, placeId = 185655149, name = "[] Welcome to Bloxburg", genre = "Town and City", players = 8727, color = "#286176" },
	{ id = "65241", universeId = 65241, placeId = 189707, name = "Natural Disaster Survival", genre = "Other", players = 4655, color = "#3A536F" },
}
-- END POPULAR CATALOG

local catalogCount = #profiles
local miningProfile = {
	id = "10776342404", universeId = 10776342404, placeId = 132307073778878,
	name = "Eternal Mining Incremental", genre = "Simulation", players = 1531, color = "#3E5970",
}
local miningGameUrl = "https://www.roblox.com/games/" .. miningProfile.placeId .. "/Eternal-Mining-Incremental"
-- These are verified game profiles. Saved files do not supply code to the hub.
local verifiedProfiles = {
    { id = "10776692342", universeId = 10776692342, placeId = 134649509355224, name = "Snipe For Animals", genre = "Simulation", players = 0, color = "#286176" },
    { id = "10780094796", universeId = 10780094796, placeId = 129433518977297, name = "Ragdoll Soccer [ BETA + BUGFIXXES ]", genre = "Sports & Racing", players = 0, color = "#55405D" },
	{ id = "10773229738", universeId = 10773229738, placeId = 134954408729617, name = "Basketball Duels", genre = "Sports & Racing", players = 0, color = "#55405D" },
	{ id = "10765771014", universeId = 10765771014, placeId = 140004623583233, name = "Magic Ascension", genre = "RPG", players = 4, color = "#4E3B7F" },
	{ id = "10626746750", universeId = 10626746750, placeId = 110434609045277, name = "The Creator-God Sim", genre = "Simulation", players = 21, color = "#286176" },
	{ id = "10495391267", universeId = 10495391267, placeId = 110527353762049, name = "Roblox Stock Exchange 2", genre = "Simulation", players = 238, color = "#3A536F" },
	{ id = "10741302505", universeId = 10741302505, placeId = 133363783004873, name = "Collect And Flex!", genre = "Simulation", players = 59, color = "#4E3B7F" },
	{ id = "10268960646", universeId = 10268960646, placeId = 93844268955707, name = "Untitled Wheelie Game", genre = "Simulation", players = 555, color = "#384E83" },
}
local catalogUniverses = {}
-- Supported means the audit verified a matching saved file for this universe.
local supportByUniverse = {}
for _, profile in ipairs(profiles) do
	catalogUniverses[profile.universeId] = true
end
for _, profile in ipairs(verifiedProfiles) do
	supportByUniverse[profile.universeId] = "Supported"
	if not catalogUniverses[profile.universeId] then
		table.insert(profiles, profile)
		catalogUniverses[profile.universeId] = true
	end
end
for index, profile in ipairs(profiles) do
	if profile.universeId == miningProfile.universeId then
		miningProfile.players = profile.players
		profiles[index] = miningProfile
		break
	end
end
if not catalogUniverses[miningProfile.universeId] then
	table.insert(profiles, miningProfile)
end
supportByUniverse[miningProfile.universeId] = "Companion"
local supportStyles = {
	Companion = { detail = "Mining companion available", ink = "#AFF1CF", fill = "#23443D" },
	Unsupported = { detail = "Game unsupported", ink = "#F5B7B8", fill = "#432D3A" },
	Supported = { detail = "Game supported", ink = "#AFF1CF", fill = "#23443D" },
	["Coming soon"] = { detail = "Game support coming soon", ink = "#FFDA9F", fill = "#493B31" },
}

local function supportStatus(profile)
	return supportByUniverse[profile.universeId] or "Unsupported"
end

local basketballControl
local basketballFeedback
local basketballPageConnections = {}
local animalControl
local soccerControl
local scriptLaunchers = {}

-- BEGIN ANIMAL SNIPER CONTROLLER
scriptLaunchers[10776692342] = function(preferences)
    assert(game.GameId == 10776692342, "Join Snipe For Animals to use these controls.")
    local storage = game:GetService("ReplicatedStorage")
    local collection = game:GetService("CollectionService")
    local shared = storage:WaitForChild("Shared", 10)
    local remotes = storage:WaitForChild("Remotes", 10)
    local client = player.PlayerScripts:WaitForChild("Client", 10)
    assert(shared and remotes and client, "Waiting for Snipe For Animals modules")
    local function module(parent, name)
        local object = parent:WaitForChild(name, 10)
        assert(object and object:IsA("ModuleScript"), name .. " module unavailable")
        return require(object :: any)
    end
    local Eggs = module(shared, "Eggs")
    local Herd = module(shared, "Herd")
    local Reach = module(shared, "ScopeReach")
    local GunShop = module(shared, "GunShop")
    local Afk = module(shared, "AfkStation")
    local Farm = module(shared, "Farm")
    local Inventory = module(client, "Inventory")
    local Scope = module(client, "Scope")
    local Travel = module(client, "Travel")
    local Cutscene = module(client, "ShotCutscene")
    local ScreenFade = module(client, "ScreenFade")
    local Takeover = module(client, "Takeover")
    local control: any = { active = true, status = "Ready", shots = 0, catches = 0, boosts = 0, purchases = 0, sold = 0 }
    local Quests = module(shared, "Quests")
    local sessionAt, pointsAt = os.clock(), player:GetAttribute("ScopePoints") or 0
    local questState, pendingReward, nextReward = nil, nil, 0
    local knownSpecies = {}
    local connections, entries, cooldowns = {}, {}, {}
    local worker, listingTask
    local phase, phaseAt = "Train", os.clock()
    local phaseStarted = false
    local lastMove, nextBoost, nextShot, nextList, nextEquip, nextPurchase = 0, 0, 0, 0, 0, 0
    local pending, targetId, targetUntil
    local entryWaitUntil, settleUntil, manualUntil = 0, 0, 0
    local nextContinue, spaceHeld = 0, false
    local pendingSale, nextSale = nil, 0
    local equipRequest, confirmedEquipment = nil, nil
    local gameFire, gameAim, resolveAt = nil, nil, 0
    local ownedScope, ownedTraining = false, false
    local gui = Instance.new("ScreenGui")
    gui.Name = "ZeroHAnimalSniperOverlay"
    gui:SetAttribute("UiRole", "Always")
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 60
    gui.Parent = playerGui
    local hud = Instance.new("TextLabel")
    hud.Name = "Automation status"
    hud.Position = UDim2.new(0.5, -260, 0, 8)
    hud.Size = UDim2.fromOffset(520, 44)
    hud.BackgroundColor3 = Color3.fromRGB(21, 23, 39)
    hud.BackgroundTransparency = 0.15
    hud.TextColor3 = Color3.fromRGB(241, 243, 255)
    hud.Font = Enum.Font.GothamMedium
    hud.TextSize = 14
    hud.TextWrapped = true
    hud.Parent = gui
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
    end
    local function readQuests()
        local raw = player:GetAttribute(Quests.Attribute)
        local ok, value = pcall(function() return game:GetService("HttpService"):JSONDecode(raw or "") end)
        questState = ok and type(value) == "table" and value or nil
        if pendingReward and questState and questState.Day == pendingReward.day
            and (questState.Claimed or 0) >= pendingReward.index then
            control.rewards = (control.rewards or 0) + 1
            pendingReward = nil
        end
    end
    local function readSpecies()
        table.clear(knownSpecies)
        for name in string.gmatch(player:GetAttribute("UnlockedAnimals") or "", "[^,]+") do knownSpecies[name] = true end
    end
    readQuests()
    readSpecies()
    connect(player:GetAttributeChangedSignal(Quests.Attribute), readQuests)
    connect(player:GetAttributeChangedSignal("UnlockedAnimals"), readSpecies)
    function control.resetStats()
        sessionAt, pointsAt = os.clock(), player:GetAttribute("ScopePoints") or 0
        control.shots, control.catches, control.boosts, control.purchases, control.sold, control.rewards = 0, 0, 0, 0, 0, 0
    end
    local function claimRewards()
        if not preferences.autoRewards or os.clock() < nextReward then return end
        nextReward = os.clock() + 2
        if pendingReward then
            if os.clock() - pendingReward.at < 8 then return end
            pendingReward = nil
            nextReward = os.clock() + 15
            return
        end
        local remote = remotes:FindFirstChild("Bounty")
        if not remote or not remote:IsA("RemoteEvent") or not questState or type(questState.Slots) ~= "table" then return end
        if (player:GetAttribute("ReachStage") or 0) < Quests.UnlockStage then return end
        local completed = 0
        for _, quest in ipairs(questState.Slots) do
            if type(quest.Got) == "number" and type(quest.Goal) == "number" and quest.Got >= quest.Goal then completed += 1 end
        end
        local index = (questState.Claimed or 0) + 1
        if index > completed or not Quests.Rewards[index] then return end
        pendingReward = {day = questState.Day, index = index, at = os.clock()}
        remote:FireServer("Reward", index)
    end

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
            manualUntil = os.clock() + 1.25
        end
    end)
    local function resolveShotCallbacks()
        if gameFire and gameAim then return true end
        if os.clock() < resolveAt then return false end
        resolveAt = os.clock() + 5
        if type(filtergc) ~= "function" then return false end
        local hunt = client:FindFirstChild("Hunt")
        for _, name in ipairs({"fire", "aim"}) do
            for _, fn in ipairs(filtergc("function", {Name = name}, false)) do
                local ok, environment = pcall(getfenv, fn)
                if ok and environment.script == hunt then
                    if name == "fire" then gameFire = fn else gameAim = fn end
                    break
                end
            end
        end
        return gameFire ~= nil and gameAim ~= nil
    end

    local function equipmentSignature(state)
        local parts = { tostring(state.MaxEquipped or 0) }
        local pets = {}
        for _, pet in ipairs(state.Pets or {}) do
            table.insert(pets, table.concat({tostring(pet.Id), tostring(pet.Cash), tostring(pet.Boost), tostring(pet.NoSell), tostring(pet.Equipped)}, ":"))
        end
        table.sort(pets)
        table.insert(parts, table.concat(pets, ","))
        local equipped = {}
        for _, id in ipairs(state.Equipped or {}) do table.insert(equipped, tostring(id)) end
        table.sort(equipped)
        table.insert(parts, table.concat(equipped, ","))
        return table.concat(parts, "|")
    end
    connect(remotes.EggState.OnClientEvent, function(state)
        if type(state) ~= "table" then return end
        local signature = equipmentSignature(state)
        if equipRequest then
            confirmedEquipment = signature
            equipRequest = nil
        elseif confirmedEquipment ~= signature then
            confirmedEquipment = nil
        end
    end)

    connect(remotes.HerdSpawn.OnClientEvent, function(entry)
        if type(entry) == "table" and entry.Id then entries[entry.Id] = entry end
    end)
    connect(remotes.HerdKill.OnClientEvent, function(id, userId)
        entries[id] = nil
        cooldowns[id] = nil
        local automatic = id == targetId
        if automatic then targetId = nil end
        if userId == player.UserId then
            if automatic then control.catches += 1 end
            settleUntil = os.clock() + 0.5
            nextEquip = 0
        end
    end)
    local function station()
        local folder = workspace:FindFirstChild("AfkStations")
        return folder and folder:FindFirstChild(tostring(player.UserId))
    end
    local function rootPart()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return nil end
        return character:FindFirstChild("HumanoidRootPart")
    end
    local function standAt(cf)
        if os.clock() - lastMove < 2 then return false end
        lastMove = os.clock()
        Travel.free()
        if not control.active then return false end
        return Travel.stand(cf)
    end
    local function stationFrame()
        local model = station()
        local cf = model and model:GetAttribute("Origin")
        return typeof(cf) == "CFrame" and cf or nil
    end
    local function stageNumber()
        local stages = workspace:FindFirstChild("Stages")
        local best = nil
        if not stages then return nil end
        for _, stage in ipairs(stages:GetChildren()) do
            local index = tonumber(stage.Name:match("^Stage(%d+)$"))
            local z = stage:GetAttribute("LaneZ")
            local selected = preferences.zone == "Best reachable" or preferences.zone == stage:GetAttribute("StageName")
            if index and selected and Reach.isOpen(stage) and type(z) == "number" and Reach.canShoot(player, z) then
                if not best or index > best then best = index end
            end
        end
        return best
    end
    local function refreshEntries(stage)
        if listingTask or os.clock() < nextList then return end
        nextList = os.clock() + 3
        listingTask = task.spawn(function()
            local ok, list = pcall(function() return remotes.HerdList:InvokeServer(stage) end)
            if control.active and ok and type(list) == "table" then
                for _, entry in ipairs(list) do if entry.Id then entries[entry.Id] = entry end end
            end
            listingTask = nil
        end)
    end
    local function bestTarget(stage)
        local best, bestCash, bestOdds
        local now = workspace:GetServerTimeNow()
        for id, entry in pairs(entries) do
            local pose = Herd.pose(entry, now)
            if not pose then
                entries[id] = nil
                cooldowns[id] = nil
            elseif entry.Stage == stage and (cooldowns[id] or 0) <= os.clock() and Reach.canShoot(player, pose.Position.Z) then
                local cash = Eggs.petCash(entry.Name)
                local odds = Herd.catchOdds(entry.Name)
                local superior = not best
                if best then
                    if preferences.priority == "Uncaught species" and knownSpecies[entry.Name] ~= knownSpecies[best.Name] then
                        superior = not knownSpecies[entry.Name]
                    elseif preferences.priority == "Rarest" then superior = odds > bestOdds or (odds == bestOdds and cash > bestCash)
                    else superior = cash > bestCash or (cash == bestCash and odds > bestOdds) end
                end
                if cash >= preferences.minimumIncome and superior then best, bestCash, bestOdds = entry, cash, odds end
            end
        end
        return best, bestCash, bestOdds
    end
    control.bestTarget = bestTarget
    local function bestGun()
        local owned = GunShop.owned(player)
        local best
        for id in pairs(owned) do
            local gun = GunShop.ById[id]
            if gun and (not best or gun.Price > best.Price) then best = gun end
        end
        return best
    end


    local function equipmentReady()
        local state = Inventory.state
        local worst
        for _, pet in ipairs(state.Pets or {}) do
            if pet.Animal and not pet.NoSell and not pet.Boost and not pet.Equipped
                and not table.find(state.Equipped or {}, pet.Id) then
                local cash = pet.Cash or Eggs.petCash(pet.Animal)
                if not worst or cash < (worst.Cash or Eggs.petCash(worst.Animal)) then worst = pet end
            end
        end
        local ready = #(state.Pets or {}) == 0 or confirmedEquipment == equipmentSignature(state)
        return ready, worst
    end

    local function equipBest()
        if os.clock() < nextEquip then return end

        nextEquip = os.clock() + (preferences.autoSell and 1 or 4)
        if equipRequest and os.clock() - equipRequest > 3 then equipRequest = nil end
        if preferences.autoEquip or preferences.autoSell then
            if not equipmentReady() and not equipRequest then
                equipRequest = os.clock()
                Inventory.send("EquipBest")
            end
        end
        if preferences.autoEquipGun then
            local gun = bestGun()
            if gun and player:GetAttribute("GunId") ~= gun.Id then
                remotes.GunShopEquip:FireServer(gun.Id)
            end
        end
    end

    local function sellUnequipped()
        if pendingSale then
            local found = false
            for _, pet in ipairs(Inventory.state.Pets or {}) do if pet.Id == pendingSale.id then found = true; break end end
            if not found then
                control.sold += 1
                pendingSale = nil
                nextSale = os.clock() + 0.8
            elseif os.clock() < pendingSale.deadline then
                control.status = "Waiting for sale confirmation"
                return true
            else
                pendingSale = nil
                nextSale = os.clock() + 10
                control.status = "Sale was not confirmed"
                return true
            end
        end
        if not preferences.autoSell or os.clock() < nextSale then return false end
        local ready, worst = equipmentReady()
        if not ready then return false end
        if not worst then return false end
        if worst.NoSell or worst.Boost or worst.Equipped or table.find(Inventory.state.Equipped or {}, worst.Id) then return false end
        pendingSale = { id = worst.Id, deadline = os.clock() + 3 }
        gui:SetAttribute("LastSaleId", worst.Id)
        Inventory.send("Sell", worst.Id)
        control.status = "Selling unequipped " .. tostring(worst.Animal)
        return true
    end

    local function upgradeCandidate(kind)
        local money = math.max((player:GetAttribute("Money") or 0) - preferences.reserve, 0)
        if kind == "Dummy" and preferences.autoBuyDummy then
            local level = player:GetAttribute("AfkTargetLevel") or 0
            local nextLevel = Afk.Levels[level + 1]
            if nextLevel and nextLevel.Price <= money then return { kind = kind, price = nextLevel.Price, before = level, cf = stationFrame(), remote = remotes.AfkUpgrade } end
        elseif kind == "Slots" and preferences.autoBuySlots then
            local level = player:GetAttribute("FarmLevel") or 1
            local price = Farm.Prices[level + 1]
            local plot = Farm.plotOf(player.UserId)
            local area = plot and plot:GetAttribute("Area")
            if price and price <= money and typeof(area) == "CFrame" then return { kind = kind, price = price, before = level, cf = area, remote = remotes.FarmUpgrade } end
        elseif kind == "Gun" and preferences.autoBuyGun then
            local owned = GunShop.owned(player)
            local bestOwned = bestGun()
            local best
            for _, gun in pairs(GunShop.ById) do
                if not owned[gun.Id] and gun.Price <= money and (not bestOwned or gun.Price > bestOwned.Price) and (not best or gun.Price > best.Price) then best = gun end
            end
            local pads = collection:GetTagged("GunShopPad")
            local pad = pads[1]
            if best and pad and pad:IsA("BasePart") then return { kind = kind, price = best.Price, id = best.Id, cf = pad.CFrame, remote = remotes.GunShopBuy } end
        end
        return nil
    end
    local function purchase()
        local now = os.clock()
        if pending then
            local done = pending.kind == "Gun" and GunShop.owned(player)[pending.id]
                or pending.kind == "Dummy" and (player:GetAttribute("AfkTargetLevel") or 0) > pending.before
                or pending.kind == "Slots" and (player:GetAttribute("FarmLevel") or 1) > pending.before
            if done then
                control.purchases += 1
                pending = nil
                nextEquip = 0
            elseif now < pending.untilTime then
                control.status = "Waiting for purchase confirmation"
                return true
            else
                control.status = "Purchase was not confirmed"
                pending = nil
                nextPurchase = now + 10
            end
        end
        if now < nextPurchase or Cutscene.isPlaying() or ScreenFade.isBlack() or (Takeover.active() and not player:GetAttribute("AfkTraining") and not Scope.isActive()) or now < settleUntil or targetId then return false end
        nextPurchase = now + 3
        local order = preferences.upgradeOrder == "Gun first" and {"Gun", "Dummy", "Slots"}
            or preferences.upgradeOrder == "Slots first" and {"Slots", "Dummy", "Gun"} or {"Dummy", "Gun", "Slots"}
        for _, kind in ipairs(order) do
            local candidate = upgradeCandidate(kind)
            if candidate and candidate.cf then
                if not standAt(candidate.cf) then return false end
                task.wait(0.25)
                if not control.active then return true end
                candidate.untilTime = os.clock() + 3
                pending = candidate
                if candidate.id then candidate.remote:FireServer(candidate.id) else candidate.remote:FireServer() end
                control.status = "Buying " .. kind .. " with cash"
                return true
            end
        end
        return false
    end
    local function train()
        if Scope.isActive() then Scope.exit() end
        if not player:GetAttribute("AfkTraining") then
            local cf = stationFrame()
            if not cf then control.status = "Waiting for your training station"; return end
            if standAt(cf) then ownedTraining = true end
            control.status = "Entering training"
            return
        end
        control.status = "Training on " .. tostring((Afk.Levels[player:GetAttribute("AfkTargetLevel") or 1] or {}).Name or "dummy")
    end
    local function snipe()
        if player:GetAttribute("AfkTraining") then
            remotes.AfkLeave:FireServer()
            control.status = "Leaving training"
            task.wait(0.5)
            return
        end

        if not Scope.isActive() then
            if os.clock() < entryWaitUntil then control.status = "Waiting for normal scope entry"; return end
            local part = collection:GetTagged("ScopeZone")[1]
            if not part or not part:IsA("BasePart") then control.status = "Waiting for shooting line"; return end
            local facing = part:GetAttribute("ScopeFacing")
            if typeof(facing) ~= "Vector3" then facing = part.CFrame.LookVector end
            facing = Vector3.new(facing.X, 0, facing.Z)
            if facing.Magnitude < 0.001 then control.status = "Waiting for shooting direction"; return end
            facing = facing.Unit
            local position = part.Position + Vector3.new(0, part.Size.Y / 2, 0)

            if player:GetAttribute("OnScopeLine") then
                if not standAt(CFrame.lookAt(position - facing * (part.Size.Z / 2 + 5), position + facing)) then return end
                task.wait(0.4)
                if not control.active then return end
                Travel.stand(CFrame.lookAt(position, position + facing))
                ownedScope = true
                entryWaitUntil = os.clock() + 5
            elseif standAt(CFrame.lookAt(position, position + facing)) then
                ownedScope = true
                entryWaitUntil = os.clock() + 5
            end
            control.status = "Entering shooting line"
            return
        end
        local stage = stageNumber()
        local capacity = Eggs.MaxPets or Eggs.BagHolds
        if type(capacity) == "number" and #Inventory.state.Pets >= capacity then control.status = "Animal inventory is full"; return end
        if not stage then control.status = "Selected zone is out of range"; return end
        control.zone = stage
        refreshEntries(stage)
        if Cutscene.isPlaying() then control.status = "Catch animation"; return end
        if os.clock() < manualUntil then control.status = "Manual shooting"; return end
        if targetId and os.clock() < targetUntil then control.status = "Waiting for catch result"; return end
        targetId = nil
        local target, cash = bestTarget(stage)
        if not target then control.status = "Waiting for a suitable animal"; return end
        control.target, control.targetIncome = target.Name, cash
        control.status = "Target " .. target.Name .. " / base $" .. tostring(cash) .. "/s"
        if os.clock() < nextShot then return end
        local pose = Herd.pose(target, workspace:GetServerTimeNow())
        if not pose then return end

        if not resolveShotCallbacks() then control.status = "Auto snipe needs native callback access"; return end
        local view = workspace:FindFirstChild("HerdView")
        local model
        for _, candidate in ipairs(view and view:GetChildren() or {}) do
            if candidate:IsA("Model") and candidate:GetAttribute("HerdId") == target.Id then model = candidate; break end
        end
        if not model then control.status = "Waiting for target model"; return end
        local hitbox = model:FindFirstChild("Hitbox")
        local point = hitbox and hitbox:IsA("BasePart") and hitbox.Position or model:GetPivot().Position
        local camera = workspace.CurrentCamera
        if not camera or (point - camera.CFrame.Position).Magnitude < 0.01 then return end
        local original = camera.CFrame
        local aimed = CFrame.lookAt(original.Position, point)
        camera.CFrame = aimed
        local ok, accepted = pcall(function()
            local aimedModel = gameAim(camera)
            if aimedModel and aimedModel:GetAttribute("HerdId") == target.Id then gameFire(); return true end
            return false
        end)
        if camera.CFrame == aimed then camera.CFrame = original end
        if not ok then error(accepted) end
        if not accepted then
            cooldowns[target.Id] = os.clock() + 1
            control.status = "Waiting for a clear shot"
            return
        end
        settleUntil = os.clock() + 1
        control.shots += 1
        nextShot = os.clock() + math.max(preferences.shotInterval, Herd.ShotCooldown + 0.05)
        cooldowns[target.Id] = os.clock() + 8
        targetId, targetUntil = target.Id, os.clock() + 5
    end

    local function clickBoost()
        local trainingGui = playerGui:FindFirstChild("AfkStation")
        local tap = trainingGui and trainingGui:FindFirstChild("Tap")
        local button = tap and tap:FindFirstChild("Button")
        if not trainingGui or not trainingGui.Enabled or not button or not button:IsA("GuiButton") or not button.Visible or not button.Active then return end
        nextBoost = os.clock() + 0.5
        -- Real can wrap signal callbacks. The named native closure still carries
        -- the current button through its finish callback, so reject expired taps.
        if type(filtergc) == "function" and type(debug.getupvalues) == "function" then
            for _, callback in ipairs(filtergc("function", {Name = "tapped"}, false)) do
                if getfenv(callback).script == client:FindFirstChild("AfkStation") then
                    local current = false
                    for _, value in pairs(debug.getupvalues(callback)) do
                        if type(value) == "function" and debug.info(value, "n") == "finish" then
                            for _, object in pairs(debug.getupvalues(value)) do
                                if object == button then current = true end
                            end
                        end
                    end
                    if current then
                        callback()
                        control.boosts += 1
                        nextBoost = os.clock() + Afk.Boost.Cooldown + 0.1
                        return
                    end
                end
            end
        end
        if type(getconnections) ~= "function" then
            control.status = "Auto boost requires button callback access"
            return
        end
        for _, connection in ipairs(getconnections(button.Activated)) do
            local callback = connection.Function
            if type(callback) == "function" then
                local ok, environment = pcall(getfenv, callback)
                if ok and environment.script == client:FindFirstChild("AfkStation") then
                    callback()
                    control.boosts += 1
                    nextBoost = os.clock() + Afk.Boost.Cooldown + 0.1
                    return
                end
            end
        end
    end
    local promptCallbacks, nextPromptResolve = nil, 0
    local catchStarted, lastCatchProgress = nil, 0
    local function fastCatch()
        if not preferences.fastCatches or (not preferences.autoSnipe and not preferences.autoTrain) or os.clock() < nextContinue then return end
        nextContinue = os.clock() + 0.8
        -- Resolve the game's live input closures from its named prompt builders.
        -- Real can expose signal callbacks as opaque wrappers, so use their prototypes.
        if type(filtergc) == "function" and type(debug.getprotos) == "function"
            and type(debug.getconstants) == "function" and type(debug.getupvalues) == "function" then
            local ok, handled = pcall(function()
                if os.clock() >= nextPromptResolve then
                    nextPromptResolve = os.clock() + 3
                    local found = {}
                    for _, name in ipairs({"clickToContinue", "offerSkip"}) do
                        for _, builder in ipairs(filtergc("function", {Name = name}, false)) do
                            if getfenv(builder).script == client:FindFirstChild("ShotCutscene") then
                                for _, proto in ipairs(debug.getprotos(builder)) do
                                    local constants = debug.getconstants(proto)
                                    if table.find(constants, "KeyCode") and table.find(constants, "MouseButton1") then
                                        table.insert(found, {line = debug.info(proto, "l"), skip = name == "offerSkip"})
                                    end
                                end
                            end
                        end
                    end
                    promptCallbacks = #found > 0 and found or nil
                end
                local accepted = false
                for _, descriptor in ipairs(promptCallbacks or {}) do
                    for _, callback in ipairs(filtergc("function", {StartLine = descriptor.line}, false)) do
                        if getfenv(callback).script == client:FindFirstChild("ShotCutscene") then
                            local before = debug.getupvalues(callback)
                            local live, prompt, flag = false, nil, nil
                            for index, value in pairs(before) do
                                if descriptor.skip then
                                    if type(value) == "table" and typeof(value.prompt) == "Instance"
                                        and value.prompt.Parent and not value.cover then
                                        live, prompt = true, value
                                    end
                                elseif value == false then
                                    -- Finished continue listeners retain true and must not
                                    -- suppress a fresh lookup or native input fallback.
                                    live, flag = true, index
                                end
                            end
                            if live then
                                local called = pcall(callback, {KeyCode = Enum.KeyCode.Space, UserInputType = Enum.UserInputType.Keyboard}, false)
                                local progressed = called and (descriptor.skip and prompt and prompt.cover ~= nil
                                    or not descriptor.skip and flag ~= nil and debug.getupvalues(callback)[flag] == true)
                                if progressed then control.skipState = descriptor.skip and "Skip requested" or "Continue requested" end
                                accepted = progressed or accepted
                            end
                        end
                    end
                end
                return accepted
            end)
            if ok and handled then
                control.continues = (control.continues or 0) + 1
                lastCatchProgress = os.clock()
                -- A state change is useful evidence, but only the game ending the
                -- scene confirms completion. Keep a focused-key watchdog active.
                if not catchStarted or os.clock() - catchStarted < 6 then return end
            end
        end
        if type(keypress) ~= "function" or type(keyrelease) ~= "function" then return end
        if type(isrbxactive) == "function" and not isrbxactive() then return end
        if UserInputService:GetFocusedTextBox() then return end
        if not Cutscene.isPlaying() then return end
        keypress(32)
        control.skipState = "Retrying native continue input"
        control.skipFallbacks = (control.skipFallbacks or 0) + 1
        spaceHeld = true
        task.wait(0.04)
        keyrelease(32)
        spaceHeld = false
    end
    local lighting = game:GetService("Lighting")
    local reduced, renderingOff = false, false
    local changed, effectQueue, effectIndex = {}, {}, 1
    local function restoreEffects()
        for object, properties in pairs(changed) do
            for property, saved in pairs(properties) do
                pcall(function()
                    if object[property] == saved.applied then object[property] = saved.original end
                end)
            end
        end
        table.clear(changed)
        effectQueue, effectIndex = {}, 1
    end
    local function reduceProperty(object, property, value)
        local ok, original = pcall(function() return object[property] end)
        if not ok or original == value then return end
        if pcall(function() object[property] = value end) then
            changed[object] = changed[object] or {}
            changed[object][property] = {original = original, applied = value}
        end
    end
    local function reduceObject(object)
        if object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") or object:IsA("PostEffect") then
            reduceProperty(object, "Enabled", false)
        elseif object:IsA("BasePart") then reduceProperty(object, "CastShadow", false) end
    end
    local function queueEffect(object)
        if reduced then reduceObject(object) end
    end
    connect(workspace.DescendantAdded, queueEffect)
    connect(lighting.DescendantAdded, queueEffect)
    connect(workspace.DescendantRemoving, function(object) changed[object] = nil end)
    connect(lighting.DescendantRemoving, function(object) changed[object] = nil end)
    local function performanceStep()
        if preferences.fpsBoost ~= reduced then
            reduced = preferences.fpsBoost
            if reduced then
                reduceProperty(lighting, "GlobalShadows", false)
                effectQueue = workspace:GetDescendants()
                for _, object in ipairs(lighting:GetDescendants()) do table.insert(effectQueue, object) end
                effectIndex = 1
            else restoreEffects() end
        end
        if reduced then
            for _ = 1, 500 do
                local object = effectQueue[effectIndex]
                if not object then break end
                effectQueue[effectIndex] = false
                effectIndex += 1
                if object.Parent then reduceObject(object) end
            end
            if effectIndex > #effectQueue then effectQueue, effectIndex = {}, 1 end
        end
        if preferences.disable3D ~= renderingOff then
            local ok = pcall(function() RunService:Set3dRenderingEnabled(not preferences.disable3D) end)
            if ok then renderingOff = preferences.disable3D
            else preferences.disable3D = false end
        end
        gui:SetAttribute("FPSBoost", reduced)
        gui:SetAttribute("RenderingDisabled", renderingOff)
    end
    local function step()
        performanceStep()
        if not player:GetAttribute("DataLoaded") or not rootPart() then control.status = "Waiting for character and data"; return end
        if player:GetAttribute("AfkTraining") and preferences.autoBoost and os.clock() >= nextBoost then
            clickBoost()
        end

        if Cutscene.isPlaying() then
            if not catchStarted then
                catchStarted = os.clock(); lastCatchProgress = os.clock()
                control.skipState = "Waiting for skip or continue prompt"
            end
            fastCatch()
        else catchStarted = nil end
        if os.clock() < manualUntil and Scope.isActive() then control.status = "Manual shooting"; return end
        if Cutscene.isPlaying() or ScreenFade.isBlack() or (Takeover.active() and not player:GetAttribute("AfkTraining") and not Scope.isActive()) or os.clock() < settleUntil then
            control.status = Cutscene.isPlaying() and (control.skipState or "Catch animation") or "Waiting for the game to return control"
            return
        end
        equipBest()
        claimRewards()
        if sellUnequipped() then return end
        if purchase() then return end
        if preferences.autoTrain and preferences.autoSnipe then
            local seconds = phase == "Train" and preferences.trainSeconds or preferences.snipeSeconds
            local ready = phase == "Train" and player:GetAttribute("AfkTraining") or phase == "Snipe" and Scope.isActive()
            if not phaseStarted and ready then phaseStarted = true; phaseAt = os.clock() end
            if phaseStarted and os.clock() - phaseAt >= seconds then
                phase = phase == "Train" and "Snipe" or "Train"
                phaseStarted = false
            end
        elseif preferences.autoSnipe then phase = "Snipe"; phaseStarted = false
        elseif preferences.autoTrain then phase = "Train"; phaseStarted = false
        else
            control.status = "Ready"
            ownedScope = false
            if ownedTraining and player:GetAttribute("AfkTraining") then remotes.AfkLeave:FireServer(); ownedTraining = false end
            return
        end
        if phase == "Train" then train() else snipe() end
    end
    function control.cleanup()
        if not control.active then return end
        control.active = false
        if renderingOff then pcall(function() RunService:Set3dRenderingEnabled(true) end) end
        restoreEffects()
        if spaceHeld and type(keyrelease) == "function" then pcall(keyrelease, 32); spaceHeld = false end
        for _, connection in ipairs(connections) do connection:Disconnect() end
        if worker and coroutine.status(worker) ~= "dead" then task.cancel(worker) end
        if listingTask and coroutine.status(listingTask) ~= "dead" then task.cancel(listingTask) end
        ownedScope = false
        if ownedTraining and player:GetAttribute("AfkTraining") then pcall(function() remotes.AfkLeave:FireServer() end) end
        gui:Destroy()
    end
    local cleanupButton = Instance.new("BindableFunction")
    cleanupButton.Name = "Cleanup connected tools"
    cleanupButton.OnInvoke = control.cleanup
    cleanupButton.Parent = gui
    local liveState = getfenv().STATE
    if liveState and type(liveState.onCleanup) == "function" then liveState.onCleanup(control.cleanup) end
    worker = task.spawn(function()
        while control.active do
            local ok, message = pcall(step)
            if not ok then
                control.status = "Retrying / " .. tostring(message)
                warn("ZeroH Animal Sniper: " .. tostring(message))
                task.wait(3)
            end
            if control.active then
                gui:SetAttribute("AutoTrain", preferences.autoTrain)
                gui:SetAttribute("Phase", phase)
                gui:SetAttribute("AutoSnipe", preferences.autoSnipe)
                gui:SetAttribute("FastCatches", preferences.fastCatches)
                gui:SetAttribute("Continues", control.continues or 0)
                gui:SetAttribute("SkipFallbacks", control.skipFallbacks or 0)
                gui:SetAttribute("CatchSeconds", catchStarted and os.clock() - catchStarted or 0)
                gui:SetAttribute("SkipIdleSeconds", catchStarted and os.clock() - lastCatchProgress or 0)
                gui:SetAttribute("SkipState", control.skipState or "")
                gui:SetAttribute("Status", control.status)
                gui:SetAttribute("Shots", control.shots)
                gui:SetAttribute("Catches", control.catches)
                gui:SetAttribute("Boosts", control.boosts)
                gui:SetAttribute("Purchases", control.purchases)
                gui:SetAttribute("Sold", control.sold)
                local minutes = math.max((os.clock() - sessionAt) / 60, 1 / 60)
                local gained = math.max((player:GetAttribute("ScopePoints") or pointsAt) - pointsAt, 0)
                gui:SetAttribute("Rewards", control.rewards or 0)
                gui:SetAttribute("SessionPoints", gained)
                gui:SetAttribute("CatchesPerMinute", control.catches / minutes)
                gui:SetAttribute("Target", control.target or "")
                gui:SetAttribute("TargetPriority", preferences.priority)
                hud.Text = preferences.sessionStats and string.format("%s\n%d catches / %d sold / +%d points / %.1f catches per minute", control.status, control.catches, control.sold, gained, control.catches / minutes) or control.status
                hud.Visible = preferences.showHUD
            end
            task.wait(0.2)
        end
    end)
    return control
end
-- END ANIMAL SNIPER CONTROLLER

-- BEGIN SOCCER CONTROLLER
scriptLaunchers[10780094796] = function(preferences)
    assert(game.GameId == 10780094796, "Join Ragdoll Soccer to use these controls.")
    local control: any = { active = true, samples = 0 }
    local gui = Instance.new("ScreenGui")
    gui.Name = "ZeroHSoccerOverlay"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    local hud = Instance.new("TextLabel")
    hud.Name = "Ball status"
    hud.Size = UDim2.fromOffset(420, 38)
    hud.Position = UDim2.new(0.5, -210, 0, 12)
    hud.BackgroundColor3 = Color3.fromRGB(21, 23, 39)
    hud.BackgroundTransparency = 0.15
    hud.TextColor3 = Color3.fromRGB(241, 243, 255)
    hud.Font = Enum.Font.GothamMedium
    hud.TextSize = 14
    hud.Parent = gui
    local highlight = Instance.new("Highlight")
    highlight.Name = "Ball highlight"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.45
    highlight.Parent = gui
    local ball, trail, firstAttachment, secondAttachment
    local camera, originalFov, appliedFov
    local colors = { Peach = Color3.fromRGB(255,194,178), Mint = Color3.fromRGB(175,241,207), Blue = Color3.fromRGB(156,190,255) }
    local function clearBall()
        highlight.Adornee = nil
        if trail then trail:Destroy() end
        if firstAttachment then firstAttachment:Destroy() end
        if secondAttachment then secondAttachment:Destroy() end
        ball, trail, firstAttachment, secondAttachment = nil, nil, nil, nil
    end
    local function restoreCamera()
        if camera and originalFov and math.abs(camera.FieldOfView - appliedFov) < 0.001 then camera.FieldOfView = originalFov end
        camera, originalFov, appliedFov = nil, nil, nil
    end

    local callbacks = {}
    local nextResolve, nextPoke, nextDribble, nextShot = 0, 0, 0, 0
    local chargingAt, chargingCharacter, movingHumanoid
    local direction = "Left"
    local storage = game:GetService("ReplicatedStorage")
    local shared = storage:FindFirstChild("Shared")
    local modules = shared and shared:FindFirstChild("Game")
    local rulesModule = modules and modules:FindFirstChild("SoccerActionRules")
    local rules = rulesModule and require(rulesModule :: any)
    local function resolveCallbacks()
        if type(filtergc) ~= "function" then
            control.status = "Automation requires executor filtergc support"
            return
        end
        local controls = player.PlayerScripts:FindFirstChild("SoccerControls")
        if controls ~= control.controlsScript then
            callbacks = {}
            control.controlsScript = controls
        end
        for _, name in ipairs({ "poke", "kick", "gesture" }) do
            if not callbacks[name] then
                for _, fn in ipairs(filtergc("function", { Name = name }, false)) do
                    local ok, environment = pcall(getfenv, fn)
                    if ok and environment.script == controls then callbacks[name] = fn; break end
                end
            end
        end
        control.status = callbacks.poke and callbacks.kick and callbacks.gesture and "Automation ready" or "Waiting for game controls"
    end

    local contextActions = game:GetService("ContextActionService")
    local shotAction = "ZeroH Soccer Shoot"
    local boundKey, manualCharge, releaseRequested = nil, false, false
    local lastShotNotice, noticeUntil = "", 0
    local function shotNotice(message)
        lastShotNotice, noticeUntil = message, os.clock() + 4
        gui:SetAttribute("ShotFeedback", message)
    end
    local shotModule = modules and modules:FindFirstChild("SoccerShot")
    local shotModel = shotModule and require(shotModule :: any)
    local kickFolder = modules and modules:FindFirstChild("Kick")
    local kickRules = kickFolder and require(kickFolder:FindFirstChild("Rules") :: any)
    local goalModule = modules and modules:FindFirstChild("GoalLine")
    local goalModel = goalModule and require(goalModule :: any)
    local remoteFolder = game.ReplicatedStorage:FindFirstChild("RemoteEvents")
    local shotRemote = remoteFolder and remoteFolder:FindFirstChild("SoccerAction")
    local function planShot(duration)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local field = workspace:FindFirstChild("RabonaField_Roblox")
        local ground = field and field:FindFirstChild("GroundCollider")
        if not ball or not root or not ground or not shotModel or not goalModel or not kickRules then return end
        if ball:GetAttribute("Carrier") ~= character.Name then return end
        local floor = ground.Position.Y + ground.Size.Y / 2
        if ball.Position.Y - floor > 3 then return end
        local side = character:GetAttribute("SoccerSide")
        if side ~= "Red" and side ~= "Blue" then return end
        local goal
        for _, candidate in ipairs(goalModel.goals()) do
            if candidate.side == (side == "Blue" and 1 or -1) then goal = candidate; break end
        end
        if not goal then return end
        local distance = (Vector3.new(goal.lineX, ball.Position.Y, goal.z) - ball.Position).Magnitude
        if distance > preferences.shotRange or distance < 3 then return end
        local keeper
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("SoccerSide") ~= side
                and (model:GetAttribute("Goalkeeper") or model.Name:find("AIGoalie")) then
                local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                if part and math.abs(part.Position.X - goal.lineX) < 40 then keeper = part; break end
            end
        end
        local targetSign = keeper and (keeper.Position.Z > goal.z and -1 or 1) or (ball.Position.Z > goal.z and -1 or 1)
        local target = Vector3.new(goal.lineX, floor + math.clamp(distance * 0.07 + 2.5, 2.5, goal.height - 3), goal.z + targetSign * (goal.halfWidth - 3))
        local power = shotModel.charge(duration)
        local best
        local curves = preferences.autoCurve and { -0.55, 0, 0.55 } or { 0 }
        for _, curve in ipairs(curves) do
            local aim = (target - ball.Position).Unit
            local flightTime, miss
            for _ = 1, 2 do
                local plan = shotModel.plan(root, ball.Position, floor, aim, power, false, curve, false)
                if not plan or plan.family.header or plan.family.bicycle or plan.family.dive then break end
                local flat = Vector3.new(plan.velocity.X, 0, plan.velocity.Z)
                if flat.Magnitude < 1 then break end
                local back = plan.spin:Dot(flat.Unit:Cross(Vector3.yAxis))
                local velocity
                velocity, _, flightTime, miss = shotModel.flight.solve(ball.Position, target, plan.velocity.Magnitude, plan.spin.Y, back, shotModel.flight.params(ball), floor + ball.Size.Y / 2, kickRules.KickButton.MaxLaunch, 0)
                local launch = math.asin(math.clamp(velocity.Unit.Y, -1, 1))
                local baseLaunch = plan.family.launch[1] + (plan.family.launch[2] - plan.family.launch[1]) * power * power
                local horizontal = Vector3.new(velocity.X, 0, velocity.Z).Unit
                aim = horizontal * math.cos(launch - baseLaunch) + Vector3.yAxis * math.sin(launch - baseLaunch)
            end
            if flightTime and flightTime < 4 and miss and miss < 3 then
                local actual = shotModel.plan(root, ball.Position, floor, aim, power, false, curve, false)
                if actual then
                    local trajectory = shotModel.flight.simulate(ball.Position, actual.velocity, actual.spin, 0, shotModel.flight.params(ball), floor + ball.Size.Y / 2, math.min(flightTime + 0.5, 4))
                    local crossing, crossingTime
                    for index = 2, trajectory.n do
                        local first, second = trajectory.pos[index - 1], trajectory.pos[index]
                        if (first.X - goal.lineX) * goal.side <= 0 and (second.X - goal.lineX) * goal.side >= 0 and second.X ~= first.X then
                            local ratio = (goal.lineX - first.X) / (second.X - first.X)
                            crossing = first:Lerp(second, ratio)
                            crossingTime = (index - 2 + ratio) * shotModel.flight.STEP
                            break
                        end
                    end
                    if crossing and math.abs(crossing.Z - goal.z) < goal.halfWidth - 1.5
                        and crossing.Y > floor + ball.Size.Y / 2 and crossing.Y < floor + goal.height - 1.5 then
                        local predictedKeeper = keeper and keeper.Position + keeper.AssemblyLinearVelocity * math.min(crossingTime, 0.3)
                        local separation = predictedKeeper and (crossing - predictedKeeper).Magnitude or 15
                        local score = separation - crossingTime * 2 - (crossing - target).Magnitude
                        if not best or score > best.score then best = { aim = aim, curve = curve, score = score, miss = (crossing - target).Magnitude, time = crossingTime, target = crossing } end
                    end
                end
            end
        end
        return best
    end
    control.planShot = planShot

    local function cancelCharge()
        if chargingAt and shotRemote then pcall(function() shotRemote:FireServer("Cancel") end) end
        manualCharge, releaseRequested = false, false
        chargingAt, chargingCharacter = nil, nil
    end
    local function stopMoving()
        if movingHumanoid and movingHumanoid.Parent then movingHumanoid:Move(Vector3.zero) end
        movingHumanoid = nil
    end
    local function automate()
        local now = os.clock()
        if now >= nextResolve then resolveCallbacks(); nextResolve = now + 5 end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not ball or not root or not humanoid or humanoid.Health <= 0 or not rules
            or not character:GetAttribute("Team") or character:GetAttribute("BodyState") ~= "Animated"
            or UserInputService:GetFocusedTextBox() then
            cancelCharge()
            stopMoving()
            return
        end
        local actions = rules.actions(character, ball, {})
        local carrier = ball:GetAttribute("Carrier")
        local ownsBall = carrier == character.Name
        local distance = (root.Position - ball.Position).Magnitude

        if chargingAt then
            if (not manualCharge and not preferences.autoShoot) or not ownsBall or chargingCharacter ~= character then
                cancelCharge()
            elseif ((manualCharge and releaseRequested) or not manualCharge) and now - chargingAt >= (manualCharge and math.max(kickRules.Charge.FullTime, preferences.chargeTime) or preferences.chargeTime) then
                local solution = planShot(now - chargingAt)
                if solution then
                    shotRemote:FireServer("Kick", solution.aim, "Kick", solution.curve, now - chargingAt, workspace:GetServerTimeNow())
                    control.shots = (control.shots or 0) + 1
                    control.status = string.format("Shot planned / %.2fs / %.1f stud model error", solution.time, solution.miss)

                    gui:SetAttribute("LastShotCurve", solution.curve)
                    gui:SetAttribute("LastShotModelError", solution.miss)
                    shotNotice("Goal shot / curve " .. string.format("%.2f", solution.curve))
                    chargingAt, chargingCharacter, manualCharge, releaseRequested = nil, nil, false, false
                elseif manualCharge then
                    local cameraAim = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.LookVector or root.CFrame.LookVector
                    shotRemote:FireServer("Kick", cameraAim, "Kick", 0, now - chargingAt, workspace:GetServerTimeNow())
                    shotNotice("No goal trajectory / released toward camera")
                    chargingAt, chargingCharacter, manualCharge, releaseRequested = nil, nil, false, false
                else cancelCharge(); control.status = "Holding fire / no goal trajectory" end
                nextShot = now + 1.5
            end
        elseif preferences.autoShoot and ownsBall and actions.Charge and shotRemote and now >= nextShot then
            local solution = planShot(preferences.chargeTime)
            nextShot = now + 1
            if solution then
                shotRemote:FireServer("Charge")
                chargingAt, chargingCharacter = now, character
            else control.status = "Holding fire / out of range or no goal trajectory" end
        end
        local opponent = carrier and workspace:FindFirstChild(carrier)
        local enemy = opponent and opponent ~= character and opponent:GetAttribute("SoccerSide") ~= character:GetAttribute("SoccerSide")
        local canSteal = preferences.autoSteal and enemy and not opponent:GetAttribute("KeeperHolding")
        if canSteal and distance <= preferences.chaseRange and distance > preferences.pokeRange then
            humanoid:MoveTo(ball.Position)
            movingHumanoid = humanoid
        else stopMoving() end
        if not chargingAt and actions.Poke and callbacks.poke and now >= nextPoke and distance <= preferences.pokeRange
            and ((preferences.autoPoke and not ownsBall) or canSteal) then
            local before = character:GetAttribute("LocalPokeAt")
            callbacks.poke(Enum.UserInputState.Begin)
            if character:GetAttribute("LocalPokeAt") ~= before then control.pokes = (control.pokes or 0) + 1 end
            nextPoke = now + 2.1
        end
        if preferences.autoDribble and ownsBall and not chargingAt and actions.Cut and callbacks.gesture and now >= nextDribble then
            callbacks.gesture({ kind = "Flick", dir = direction }, "Keys")
            direction = direction == "Left" and "Right" or "Left"
            nextDribble = now + preferences.dribbleInterval
            control.dribbles = (control.dribbles or 0) + 1
        end
    end


    local function updateBinding()
        if boundKey == preferences.shootKey then return end
        contextActions:UnbindAction(shotAction)
        cancelCharge()
        boundKey = preferences.shootKey
        local key = boundKey == "MouseButton1" and Enum.UserInputType.MouseButton1 or Enum.KeyCode[boundKey]
        if not key then return end

        local function handleShoot(inputState)
            control.shootInputs = (control.shootInputs or 0) + 1
            gui:SetAttribute("ShootInputs", control.shootInputs)
            if UserInputService:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
            local character = player.Character
            if not character or not ball or not shotRemote then return Enum.ContextActionResult.Pass end
            if inputState == Enum.UserInputState.Begin then
                if chargingAt then return Enum.ContextActionResult.Sink end
                if not rules.actions(character, ball, {}).Charge then
                    shotNotice("Cannot charge / ball is carried by another player or action is locked")
                    return Enum.ContextActionResult.Pass
                end
                if preferences.goalAssist and ball:GetAttribute("Carrier") == character.Name then
                    shotRemote:FireServer("Charge")
                    chargingAt, chargingCharacter, manualCharge, releaseRequested = os.clock(), character, true, false
                    shotNotice("Charging goal shot")
                elseif callbacks.kick then
                    callbacks.kick("SoccerStrike", Enum.UserInputState.Begin)
                    shotNotice("Charging camera shot")
                end
            elseif inputState == Enum.UserInputState.End then
                if manualCharge and chargingAt then
                    releaseRequested = true
                    shotNotice("Preparing goal shot")
                elseif callbacks.kick then callbacks.kick("SoccerStrike", Enum.UserInputState.End) end
            elseif inputState == Enum.UserInputState.Cancel then
                cancelCharge()
                if callbacks.kick then callbacks.kick("SoccerStrike", Enum.UserInputState.Cancel) end
            end
            return Enum.ContextActionResult.Sink
        end
        control.shoot = handleShoot
        contextActions:BindActionAtPriority(shotAction, function(_, inputState)
            local ok, result = pcall(control.shoot, inputState)
            if not ok then
                cancelCharge()
                shotNotice("Shoot error / " .. tostring(result))
                warn("ZeroH Soccer shoot: " .. tostring(result))
                return Enum.ContextActionResult.Pass
            end
            return result
        end, false, Enum.ContextActionPriority.High.Value + 20, key)
    end

    local elapsed = 0
    local connection = RunService.Heartbeat:Connect(function(dt)
        if not control.active then return end
        elapsed += dt
        if elapsed < 0.1 then return end
        elapsed = 0
        control.samples += 1
        local candidate = workspace:FindFirstChild("Ball")
        if candidate ~= ball then
            clearBall()
            if candidate and candidate:IsA("BasePart") then
                ball = candidate
                firstAttachment = Instance.new("Attachment")
                firstAttachment.Position = Vector3.new(0, 0.2, 0)
                firstAttachment.Parent = ball
                secondAttachment = Instance.new("Attachment")
                secondAttachment.Position = Vector3.new(0, -0.2, 0)
                secondAttachment.Parent = ball
                trail = Instance.new("Trail")
                trail.Name = "ZeroH ball trail"
                trail.Attachment0, trail.Attachment1 = firstAttachment, secondAttachment
                trail.Lifetime = 0.6
                trail.FaceCamera = true
                trail.Parent = ball
                highlight.Adornee = ball
            end
        end

        updateBinding()
        local ok, message = pcall(automate)
        if not ok then
            control.status = tostring(message)
            preferences.autoPoke, preferences.autoSteal, preferences.autoDribble, preferences.autoShoot = false, false, false, false
            cancelCharge()
            stopMoving()
            warn("ZeroH Soccer automation stopped: " .. tostring(message))
        end
        gui:SetAttribute("AutomationStatus", control.status)
        gui:SetAttribute("Pokes", control.pokes or 0)
        gui:SetAttribute("Dribbles", control.dribbles or 0)
        gui:SetAttribute("Shots", control.shots or 0)
        local tint = colors[preferences.color] or colors.Peach
        highlight.Enabled = preferences.highlight and ball ~= nil
        highlight.FillColor, highlight.OutlineColor = tint, tint
        if trail then
            trail.Enabled = preferences.trail
            trail.Color = ColorSequence.new(tint)
        end
        hud.Visible = preferences.hud or os.clock() < noticeUntil
        if ball then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local distance = root and string.format("%.0f studs", (root.Position - ball.Position).Magnitude) or "Respawning"
            hud.Text = string.format("%s  |  %s  |  %.0f studs/s", tostring(ball:GetAttribute("Carrier") or "Loose ball"), distance, ball.AssemblyLinearVelocity.Magnitude)
        else
            hud.Text = "Waiting for the match ball"
        end
        if os.clock() < noticeUntil then hud.Text = lastShotNotice end
        if camera ~= workspace.CurrentCamera then restoreCamera() end
        if preferences.camera then
            if not camera then camera = workspace.CurrentCamera; originalFov = camera and camera.FieldOfView end
            if camera then appliedFov = preferences.fov; camera.FieldOfView = appliedFov end
        elseif camera then restoreCamera() end
    end)
    function control.cleanup()
        if not control.active then return end
        control.active = false
        connection:Disconnect()
        contextActions:UnbindAction(shotAction)
        cancelCharge()
        stopMoving()
        clearBall()
        restoreCamera()
        gui:Destroy()
    end
    return control
end
-- END SOCCER CONTROLLER
-- BEGIN BASKETBALL CONTROLLER
scriptLaunchers[10773229738] = function()
	-- ZeroH Hub - Basketball Duels, verified against place version 452.
	-- Interface follows the ZeroH universal hub's sunset-glass design system.
	local env = getgenv()
	local STATE = getfenv().STATE
	local saved={}
	if env.ZeroHAutoGreen then
	    for _,key in ipairs({"enabled","usePercentage","percentage","autoBlock","autoSteal","stealInterval","defenseRange","preserveFakes","jumpersOnly","showHUD","timingOffset","autoDribble","dribbleInterval"}) do
	        saved[key]=env.ZeroHAutoGreen[key]
	    end
	end
	if env.ZeroHAutoGreen and env.ZeroHAutoGreen.cleanup then env.ZeroHAutoGreen.cleanup() end
	assert(game.PlaceId == 134954408729617, "ZeroH Hub: join Basketball Duels")
	local control = {
	    enabled=false, usePercentage=false, percentage=100, assisted=0, shots=0,
	    autoBlock=false, autoSteal=false, stealInterval=0.85, defenseRange=6,
	    preserveFakes=true, jumpersOnly=false, showHUD=true, timingOffset=0,
	    autoDribble=false, dribbleInterval=0.65,
	    blocks=0, steals=0, graded=0, greens=0, history={},
	}
	for key,value in pairs(saved) do control[key]=value end
	env.ZeroHAutoGreen = control
	local connections, overrides = {}, {}
	local alive, gui = true, nil
	local pending, latest = nil, nil
	local lastPollAt=nil
	local pollStep=1/60
	local function connect(signal, fn)
	    local c=signal:Connect(fn)
	    table.insert(connections,c)
	    return c
	end
	local function override(object,key,fn)
	    local original=object[key]
	    if STATE and STATE.override then STATE.override(object,key,fn) else object[key]=fn end
	    table.insert(overrides,function() if object[key]==fn then object[key]=original end end)
	end
	function control.cleanup()
	    if not alive then return end
	    alive=false
	    control.enabled=false
	    control.active=false
	    for _,c in ipairs(connections) do c:Disconnect() end
	    for i=#overrides,1,-1 do overrides[i]() end
	    if gui then gui:Destroy() end
	    if env.ZeroHAutoGreen==control then env.ZeroHAutoGreen=nil end
	end
	if STATE and STATE.onCleanup then STATE.onCleanup(control.cleanup) end
	local Iso=game:GetService("ReplicatedStorage"):WaitForChild("Iso",10)
	assert(Iso,"Basketball Duels modules unavailable")
	local Input=require(Iso:FindFirstChild("Input") :: any)
	local FX=require(Iso:FindFirstChild("FX") :: any)
	local Sim=require(Iso:FindFirstChild("Sim") :: any)
	local Config=require(Iso:FindFirstChild("Config") :: any)
	local rng=Random.new()
	-- The live offense closure holds state at upvalue 1 and the local player index at 3.
	-- Validate the layout on each read; an update disables dependent features instead of guessing.
	local function context()
	    local ok,s,p,idx=pcall(function()
	        local offense=debug.getupvalue(Input.verbs.shootDown,1)
	        if type(offense)~="function" then return nil end
	        local state=debug.getupvalue(offense,1)
	        local index=debug.getupvalue(offense,3)
	        if type(state)~="table" or type(state.players)~="table" or type(index)~="number" then return nil end
	        return state,state.players[index],index
	    end)
	    if ok and s and p and type(p.x)=="number" and type(p.y)=="number" then return s,p,idx end
	    return nil
	end
	control.context=context
	local lastBlock,lastSteal=-math.huge,-math.huge
	local function defend(packet,s,p,now)
	    if not s or s.phase~="live" or p.out or p.fall or (p.stumble or 0)>0.2 then return end
	    if (p.z or 0)>0.1 or (p.jumpT or -1)>=0 then return end
	    local b=s.ball
	    local opponent=b and b.state=="held" and s.players[b.owner]
	    if not opponent or opponent.team==p.team or opponent.out then return end
	    local dx,dy=opponent.x-p.x,opponent.y-p.y
	    local distance=math.sqrt(dx*dx+dy*dy)
	    if distance>control.defenseRange then return end
	    local g=opponent.gather
	    local hasJump,hasTap=false,false
	    for _,a in ipairs(packet.actions) do
	        hasJump=hasJump or a.t=="jump"
	        hasTap=hasTap or a.t=="tap"
	    end
	    if control.autoBlock and g and type(g.fill)=="number" and g.fill>0
	        and (g.t or 0)/g.fill>=0.45 and now-lastBlock>=0.75
	        and s.time-(p.landT or -9)>=0.4 and not hasJump then
	        table.insert(packet.actions,{t="jump"})
	        lastBlock=now
	        control.blocks=control.blocks+1
	    elseif control.autoSteal and not g and (p.reachCd or 0)<=0 and not hasTap
	        and (b.secure or 0)<=0 and now-lastSteal>=control.stealInterval then
	        table.insert(packet.actions,{t="tap"})
	        lastSteal=now
	        control.steals=control.steals+1
	    end
	end
	control.defend=defend
	local lastDribble=-math.huge
	local function dribble(packet,s,p,now)
	    if not control.autoDribble or not s or not p or s.phase~="live" then return end
	    if not s.ball or s.ball.state~="held" or s.ball.owner~=p.idx then return end
	    if p.out or p.fall or p.gather or p.move or (p.stumble or 0)>0
	        or (p.z or 0)>0.1 or (p.jumpT or -1)>=0 or (p.moveCd or 0)>0 then return end
	    if Input.holding() or now-lastDribble<control.dribbleInterval then return end
	    -- Manual actions, especially shot starts and passes, take priority this frame.
	    if #packet.actions>0 then return end
	    table.insert(packet.actions,{t="cross",b=1,gap=now-lastDribble<=1 and now-lastDribble or nil})
	    lastDribble=now
	end
	control.dribble=dribble
	local originalPreview=Sim.previewGather
	override(Sim,"previewGather",function(s,p,...)
	    local g=originalPreview(s,p,...)
	    if pending and g and type(g.fill)=="number" then
	        pending.fill=g.fill
	        pending.team=p.team
	        pending.gather=g
	    end
	    return g
	end)
	local originalMeter=FX.meter
	override(FX,"meter",function(p,s,visible,...)
	    local _,own,idx=context()
	    if visible and p and p.gather and own and (p.idx or p.team)==idx then
	        latest={p=p,at=os.clock()}
	    end
	    return originalMeter(p,s,visible,...)
	end)
	local originalFlash=FX.flash
	override(FX,"flash",function(event,...)
	    local _,_,idx=context()
	    if event and idx and (event.pi or event.team)==idx then
	        local now=os.clock()
	        local previous=control.history[1]
	        -- The network client flashes a prediction before the authoritative result.
	        -- A correction within 650 ms replaces that grade instead of counting another shot.
	        local correction=previous and now-previous.at<0.65
	        if correction then
	            if previous.grade=="GREEN" then control.greens=control.greens-1 end
	        else control.graded=control.graded+1 end
	        if event.grade=="GREEN" then control.greens=control.greens+1 end
	        local result={grade=tostring(event.grade or "?"),ms=event.ms,at=correction and previous.at or now}
	        if correction then control.history[1]=result else table.insert(control.history,1,result) end
	        if #control.history>6 then table.remove(control.history) end
	        control.lastResult=result
	    end
	    return originalFlash(event,...)
	end)
	local originalPoll=Input.poll
	override(Input,"poll",function(...)
	    local packet=originalPoll(...)
	    if not alive then return packet end
	    local now=os.clock()
	    if lastPollAt then pollStep=math.clamp(now-lastPollAt,1/240,0.1) end
	    lastPollAt=now
	    local s,own,localIndex=context()
	    defend(packet,s,own,now)
	    dribble(packet,s,own,now)
	    local ended=nil
	    for _,a in ipairs(packet.actions) do
	        if a.t=="holdStart" then
	            latest=nil
	            control.shots=control.shots+1
	            pending={
	                at=a.at or now,
	                selected=control.enabled and (not control.usePercentage or rng:NextNumber(0,100)<control.percentage),
	                released=false,
	            }
	        elseif a.t=="holdEnd" then ended=a end
	    end
	    local shot=pending
	    if not shot then return packet end
	    if not control.enabled or (s and s.phase~="live") then shot.selected=false end
	    if shot.released then
	        for i=#packet.actions,1,-1 do if packet.actions[i].t=="holdEnd" then table.remove(packet.actions,i) end end
	        if now-shot.at>2 then pending=nil end
	        return packet
	    end
	    if not shot.selected then
	        if ended then pending=nil end
	        return packet
	    end
	    local meter=latest and now-latest.at<0.15 and latest.p
	    local g=(own and own.gather) or (meter and meter.gather) or shot.gather
	    if control.jumpersOnly and g and (g.layup or (g.fin and g.fin~="jumper")) then
	        shot.selected=false
	        if ended then pending=nil end
	        return packet
	    end
	    if g and g.oop then shot.selected=false; return packet end
	    if control.preserveFakes and ended and (tonumber(ended.held) or now-shot.at)<0.16 then
	        pending=nil
	        return packet
	    end
	    -- Use current state for shot type, but the shot-start preview for its exact duration.
	    local fillTime=shot.fill or (g and g.fill)
	    local target=type(fillTime)=="number" and math.clamp(fillTime*Config.FE+control.timingOffset/1000,0,fillTime*1.3)
	    if not target then
	        if ended or now-shot.at>1.8 then pending=nil end
	        return packet
	    end
	    for i=#packet.actions,1,-1 do if packet.actions[i].t=="holdEnd" then table.remove(packet.actions,i) end end
	    local elapsed=now-shot.at
	    -- Release on the nearest input frame rather than waiting for a delayed meter tick.
	    local frameLead=math.min(pollStep*0.5,0.012)
	    if elapsed+frameLead>=target or elapsed>1.8 then
	        Input.verbs.shootUp()
	        shot.released=true
	        control.assisted=control.assisted+1
	        control.lastRelease={held=target,fill=fillTime,at=now,elapsed=elapsed,previewFill=shot.fill}
	        local team=localIndex or (own and own.team) or shot.team
	        if team then FX.shown={team=team,t=target,at=now} end
	        shot.releaseAction={t="holdEnd",held=target}
	        shot.target=target
	        table.insert(packet.actions,shot.releaseAction)
	    end
	    return packet
	end)
	
	-- Keep the exact per-shot duration through the controller's final packet processing.
	-- Installation is optional so solo/practice modes keep working without DuelIn.
	local networkOK,network=pcall(function()
	    local packages=game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
	    assert(packages,"Game packages unavailable")
	    local Core=require(packages:FindFirstChild("Core") :: any)
	    return Core.GetService("S_DuelGame").DuelIn
	end)
	if networkOK and type(network)=="table" and type(network.Fire)=="function" then
	    local send=network.Fire
	    override(network,"Fire",function(self,mx,my,actions,...)
	        if alive and pending and pending.released and pending.releaseAction then
	            for _,action in ipairs(actions or {}) do
	                if action==pending.releaseAction and action.t=="holdEnd" then
	                    action.held=pending.target
	                    control.lastRelease.sentHeld=action.held
	                    control.lastRelease.sentAt=os.clock()
	                end
	            end
	        end
	        return send(self,mx,my,actions,...)
	    end)
	end
	control.active = true
	function control.disableAll()
	    control.enabled=false; control.autoBlock=false; control.autoSteal=false; control.autoDribble=false
	    if pending then pending.selected=false end
	end
	function control.resetStats()
	    control.assisted=0; control.shots=0; control.blocks=0; control.steals=0
	    control.greens=0; control.graded=0; control.history={}; control.lastResult=nil
	end
	function control.feedback()
	    local s,p=context()
	    local lines={}
	    if s and p and s.phase=="live" then
	        local ok,window,contest,distance,out=pcall(Sim.greenWindow,s,p)
	        if ok and type(window)=="number" and type(contest)=="number" and type(distance)=="number" then
	            table.insert(lines,string.format("Range: %.1f ft  /  Contest: %.0f%%",distance,contest*100))
	            local g=p.gather
	            if g and type(g.fill)=="number" then
	                local target=math.clamp(g.fill*Config.FE+control.timingOffset/1000,0,g.fill*1.3)
	                table.insert(lines,string.format("Target: %d ms  /  Window: +/- %d ms",target*1000,window*g.fill*1000))
	            else table.insert(lines,"Hold shoot to see the timing window") end
	            if out then table.insert(lines,"OUT OF RANGE") end
	        else table.insert(lines,"Shot info unavailable for this state") end
	    else table.insert(lines,"Waiting for a live game") end
	    table.insert(lines,string.format("Assists: %d  /  Greens: %d of %d",control.assisted,control.greens,control.graded))
	    table.insert(lines,string.format("Defense: %d blocks / %d steals",control.blocks,control.steals))
	    local recent={}
	    for i=1,math.min(3,#control.history) do
	        local result=control.history[i]
	        table.insert(recent,result.grade..(type(result.ms)=="number" and string.format(" (%d ms)",result.ms) or ""))
	    end
	    table.insert(lines,#recent>0 and table.concat(recent," / ") or "No release feedback yet")
	    return table.concat(lines,"\n")
	end
	return control
end
-- END BASKETBALL CONTROLLER

local function findCurrentProfile()
	if game.GameId > 0 then
		for _, profile in ipairs(profiles) do
			if profile.universeId == game.GameId then
				return profile
			end
		end
	end
	if game.PlaceId > 0 then
		for _, profile in ipairs(profiles) do
			if profile.placeId == game.PlaceId then
				return profile
			end
		end
	end
end

local currentProfile = findCurrentProfile()
local currentOutsideCatalog = not currentProfile and game.PlaceId > 0
if currentOutsideCatalog then
	currentProfile = {
		id = game.GameId > 0 and tostring(game.GameId) or ("place:" .. tostring(game.PlaceId)),
		universeId = game.GameId > 0 and game.GameId or nil,
		placeId = game.PlaceId,
		name = "Current game",
		genre = "Other",
		color = "#4E3B7F",
	}
	table.insert(profiles, currentProfile)
end

local genres = { "All genres" }
local seenGenres = {}
for _, profile in ipairs(profiles) do
	profile.name = profile.name:gsub("^%[%s*%]%s*", ""):gsub("%s*%[%s*%]$", "")
	if not seenGenres[profile.genre] then
		seenGenres[profile.genre] = true
		table.insert(genres, profile.genre)
	end
end
table.sort(genres, function(a, b)
	if a == "All genres" then return true end
	if b == "All genres" then return false end
	return a < b
end)

local function color(hex)
	return Color3.fromHex(hex)
end

local theme = {
	panel = color("#252238"),
	deep = color("#151727"),
	surface = color("#262638"),
	border = color("#464258"),
	ink = color("#F1F3FF"),
	muted = color("#9CA9C8"),
	accent = color("#FFC2B2"),
	selected = color("#55405D"),
	sidebar = color("#171624"),
}

local state = {
	page = "Game library",
	genre = "All genres",
	sort = "Popular",
	query = "",
	favorites = {},
	appearance = "Glass",
	reopen = "Last page",
	universal = {
		antiAfk = true,
		walkSpeed = "16",
		jumpPower = "50",
		infiniteJump = false,
	},
	draft = {
		text = "",
		saved = nil,
	},
}


-- Settings are data only: never compile or execute anything read from storage.
local settingsService = game:GetService("HttpService")
local settingsPath = "ZeroH-settings-" .. tostring(player.UserId) .. ".json"
local settingsEnvironment = _G
if type(getgenv) == "function" then
	local ok, environment = pcall(getgenv)
	if ok and type(environment) == "table" then settingsEnvironment = environment end
end
local settingsCacheKey = "ZeroHSettings_" .. tostring(player.UserId)
local settingsStatus = "Session only (executor file API unavailable)"
local settingsCanWrite = type(writefile) == "function" and type(readfile) == "function"
local flushSettings = function() end
local function copySettings(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copySettings(item) end
	return result
end
local function equalSettings(a, b)
	if type(a) ~= type(b) then return false end
	if type(a) ~= "table" then return a == b end
	for key, value in pairs(a) do if not equalSettings(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end
local function finiteSetting(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end
local function mergeSettings(target, saved)
	if type(saved) ~= "table" then return end
	for key, default in pairs(target) do
		local value = saved[key]
		if type(default) == "table" then
			mergeSettings(default, value)
		elseif type(default) == type(value) and (type(value) ~= "number" or finiteSetting(value)) then
			target[key] = value
		end
	end
end
local function readSettings()
	if type(readfile) ~= "function" then return nil end
	for _, path in ipairs({ settingsPath, settingsPath .. ".bak" }) do
		local ok, text = pcall(readfile, path)
		if ok and type(text) == "string" then
			local decoded, data = pcall(settingsService.JSONDecode, settingsService, text)
			if decoded and type(data) == "table" and data.version == 1 and data.userId == player.UserId then
				return data
			end
		end
	end
end
local cachedSettings = settingsEnvironment[settingsCacheKey]
local restoredSettings = type(cachedSettings) == "table" and cachedSettings.version == 1
	and cachedSettings.userId == player.UserId and cachedSettings or readSettings() or {}
mergeSettings(state, restoredSettings.hub)
local allowedPages = {
	["Game library"] = true, Overview = true, Favorites = true, Universal = true,
	["Basketball Duels"] = true, ["Throw Food Tools"] = true, ["Mining tools"] = true,
	Editor = true, Settings = true, ["Ragdoll Soccer"] = true, ["Snipe For Animals"] = true,
}
if not allowedPages[state.page] then state.page = "Game library" end
if state.appearance ~= "Glass" and state.appearance ~= "Solid" then state.appearance = "Glass" end
if state.reopen ~= "Last page" and state.reopen ~= "Game library" and state.reopen ~= "Overview" then state.reopen = "Last page" end
if state.sort ~= "Popular" and state.sort ~= "Name A-Z" and state.sort ~= "Favorites first" then state.sort = "Popular" end
if not table.find(genres, state.genre) then state.genre = "All genres" end
if not table.find({ "8", "16", "24", "32" }, state.universal.walkSpeed) then state.universal.walkSpeed = "16" end
if not table.find({ "25", "50", "75", "100" }, state.universal.jumpPower) then state.universal.jumpPower = "50" end
if type(restoredSettings.hub) == "table" then
	local saved = restoredSettings.hub
	if type(saved.favorites) == "table" then
		for id, favorite in pairs(saved.favorites) do
			if type(id) == "string" and id:match("^%d+$") and type(favorite) == "boolean" then
				state.favorites[id] = favorite
			end
		end
	end
	if type(saved.draft) == "table" and type(saved.draft.saved) == "string" then state.draft.saved = saved.draft.saved end
end

local animalPreferences = {
    autoTrain = false, autoBoost = false, autoSnipe = false,
    autoBuyDummy = false, autoBuyGun = false, autoBuySlots = false,
    autoEquip = false, autoEquipGun = false, autoSell = false, showHUD = true, fastCatches = true,
    fpsBoost = false, disable3D = false,
    autoRewards = false, sessionStats = true,
    priority = "Income", zone = "Best reachable", upgradeOrder = "Dummy first",
    trainSeconds = 30, snipeSeconds = 30, shotInterval = 0.35, minimumIncome = 0, reserve = 0,
}
mergeSettings(animalPreferences, restoredSettings.animals)
for key, bounds in pairs({trainSeconds = {5, 300}, snipeSeconds = {5, 300}, shotInterval = {0.35, 5}, minimumIncome = {0, 1e30}, reserve = {0, 1e30}}) do
    animalPreferences[key] = math.clamp(animalPreferences[key], bounds[1], bounds[2])
end
if not table.find({"Income", "Rarest", "Uncaught species"}, animalPreferences.priority) then animalPreferences.priority = "Income" end
if not table.find({"Dummy first", "Gun first", "Slots first"}, animalPreferences.upgradeOrder) then animalPreferences.upgradeOrder = "Dummy first" end

local soccerPreferences = { highlight = false, hud = false, trail = false, camera = false, fov = 85, color = "Peach", autoPoke = false, autoSteal = false, autoDribble = false, autoShoot = false, pokeRange = 6, chaseRange = 30, dribbleInterval = 1.5, chargeTime = 0.44, shotRange = 150, goalAssist = true, autoCurve = true, shootKey = "MouseButton1" }
mergeSettings(soccerPreferences, restoredSettings.soccer)
for key, bounds in pairs({ pokeRange = {2, 8}, chaseRange = {8, 80}, dribbleInterval = {0.8, 4}, chargeTime = {0.15, 1.5}, shotRange = {20, 200} }) do
    soccerPreferences[key] = math.clamp(soccerPreferences[key], bounds[1], bounds[2])
end
if not table.find({"MouseButton1", "Space", "F", "E", "R", "T"}, soccerPreferences.shootKey) then soccerPreferences.shootKey = "MouseButton1" end
soccerPreferences.fov = math.clamp(soccerPreferences.fov, 60, 110)
if not table.find({ "Peach", "Mint", "Blue" }, soccerPreferences.color) then soccerPreferences.color = "Peach" end
local basketballPreferences = {
	enabled = false, usePercentage = false, percentage = 100, autoBlock = false,
	autoSteal = false, stealInterval = 0.85, defenseRange = 6, preserveFakes = true,
	jumpersOnly = false, showHUD = true, timingOffset = 0, autoDribble = false, dribbleInterval = 0.65,
}
mergeSettings(basketballPreferences, restoredSettings.basketball)
local basketballRanges = {
	percentage = { 0, 100 }, stealInterval = { 0.75, 2 }, defenseRange = { 2, 8 },
	timingOffset = { -100, 100 }, dribbleInterval = { 0.35, 1.5 },
}
for key, bounds in pairs(basketballRanges) do
	basketballPreferences[key] = math.clamp(basketballPreferences[key], bounds[1], bounds[2])
end
if settingsCanWrite then settingsStatus = "Autosave ready" end

local function make(className, parent, properties)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function tween(object, duration, properties, style)
	local motion = TweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties)
	motion:Play()
	return motion
end

local function decorate(object, radius, border)
	make("UICorner", object, { CornerRadius = UDim.new(0, radius) })
	if border then
		make("UIStroke", object, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = border })
	end
	return object
end

local function gradient(object, from, to, rotation)
	make("UIGradient", object, { Color = ColorSequence.new(from, to), Rotation = rotation })
end

local function frame(parent, name, background)
	return make("Frame", parent, {
		Name = name,
		BorderSizePixel = 0,
		BackgroundColor3 = background or Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
	})
end

local function label(parent, text, size, weight, ink)
	return make("TextLabel", parent, {
		Name = text,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = ink or theme.ink,
		FontFace = Font.fromEnum(weight or Enum.Font.GothamMedium),
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

local function button(parent, name, text, callback, selected, quiet)
	local control = decorate(make("TextButton", parent, {
		Name = name,
		Text = text,
		TextColor3 = selected and theme.accent or theme.ink,
		FontFace = Font.fromEnum(Enum.Font.GothamMedium),
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AutoButtonColor = true,
		BackgroundColor3 = selected and theme.selected or theme.surface,
		BorderSizePixel = 0,
	}), 9, not quiet and theme.border or nil)
	control.Activated:Connect(callback)
	local rest = quiet and 1 or 0.14
	control.BackgroundTransparency = rest
	control.AutoButtonColor = not quiet
	control.MouseEnter:Connect(function()
		tween(control, 0.18, { BackgroundTransparency = quiet and 0.65 or 0 })
	end)
	control.MouseLeave:Connect(function()
		tween(control, 0.22, { BackgroundTransparency = rest })
	end)
	return control
end

local function position(object, x, y, width, height)
	object.Position = UDim2.fromOffset(x, y)
	object.Size = UDim2.fromOffset(width, height)
	return object
end

local iconPaths = {
	studio = { { 3, 6, 10, 2, 17, 6, 17, 14, 10, 18, 3, 14, 3, 6, 10, 10, 17, 6 }, { 10, 10, 10, 18 } },
	arena = { { 10, 2, 18, 10, 10, 18, 2, 10, 10, 2 }, { 10, 7, 13, 10, 10, 13, 7, 10, 10, 7 } },
	speedway = { { 3, 15, 12, 5 }, { 8, 16, 17, 6 }, { 2, 10, 6, 6 } },
	harbor = { { 2, 8, 6, 10, 10, 8, 14, 10, 18, 8 }, { 2, 13, 6, 15, 10, 13, 14, 15, 18, 13 } },
	up = { { 6, 12, 10, 8, 14, 12 } },
	down = { { 6, 8, 10, 12, 14, 8 } },
	check = { { 4, 10, 8, 14, 16, 6 } },
	play = { { 6, 4, 15, 10, 6, 16, 6, 4 } },
	search = { { 11, 12, 16, 17 } },
	home = { { 2, 9, 10, 2, 18, 9 }, { 4, 8, 4, 17, 16, 17, 16, 8 }, { 8, 17, 8, 12, 12, 12, 12, 17 } },
	library = { { 3, 4, 8, 4, 8, 9, 3, 9, 3, 4 }, { 12, 4, 17, 4, 17, 9, 12, 9, 12, 4 }, { 3, 12, 8, 12, 8, 17, 3, 17, 3, 12 }, { 12, 12, 17, 12, 17, 17, 12, 17, 12, 12 } },
	sliders = { { 4, 3, 4, 8 }, { 4, 11, 4, 17 }, { 1, 9, 7, 9 }, { 10, 3, 10, 11 }, { 10, 14, 10, 17 }, { 7, 12, 13, 12 }, { 16, 3, 16, 6 }, { 16, 9, 16, 17 }, { 13, 7, 19, 7 } },
	editor = { { 6, 5, 2, 10, 6, 15 }, { 14, 5, 18, 10, 14, 15 }, { 12, 3, 8, 17 } },
	settings = { { 10, 2, 17, 6, 17, 14, 10, 18, 3, 14, 3, 6, 10, 2 }, { 10, 7, 13, 10, 10, 13, 7, 10, 10, 7 } },
	menu = { { 3, 5, 17, 5 }, { 3, 10, 17, 10 }, { 3, 15, 17, 15 } },
	back = { { 13, 4, 7, 10, 13, 16 } },
	hide = { { 4, 10, 16, 10 } },
	star = { { 10, 2, 12.5, 7, 18, 8, 14, 12, 15, 18, 10, 15, 5, 18, 6, 12, 2, 8, 7.5, 7, 10, 2 } },
	key = { { 3, 7, 6, 4, 10, 4, 13, 7, 13, 10, 10, 13, 6, 13, 3, 10, 3, 7 }, { 12, 12, 18, 18, 18, 15 }, { 16, 16, 16, 13 } },
}

local function icon(parent, key, x, y, ink)
	local mark = position(frame(parent, key .. " icon"), x, y, 20, 20)
	for _, path in ipairs(iconPaths[key]) do
		for index = 1, #path - 2, 2 do
			local x1, y1, x2, y2 = path[index], path[index + 1], path[index + 2], path[index + 3]
			local distance = Vector2.new(x2 - x1, y2 - y1).Magnitude
			local stroke = frame(mark, "Stroke", ink or theme.accent)
			stroke.AnchorPoint = Vector2.new(0.5, 0.5)
			position(stroke, (x1 + x2) / 2, (y1 + y2) / 2, distance + 1, 1.5)
			stroke.Rotation = math.deg(math.atan2(y2 - y1, x2 - x1))
		end
	end
	if key == "search" then
		decorate(position(frame(mark, "Lens"), 3, 3, 10, 10), 5, theme.accent)
	end
	return mark
end

local function playCount(count)
	if count >= 1e6 then
		return ("%.1fM playing"):format(count / 1e6)
	elseif count >= 1e3 then
		return ("%.1fK playing"):format(count / 1e3)
	end
	return ("%d playing"):format(count)
end

local function profileIcon(parent, profile, x, y)
	local mark = decorate(frame(parent, "Profile icon", Color3.new(1, 1, 1)), 10)
	position(mark, x, y, 42, 42)
	gradient(mark, color(profile.color), theme.selected, 45)
	icon(mark, iconPaths[profile.id] and profile.id or "studio", 11, 11)
	if profile.universeId or profile.iconAssetId then
		decorate(make("ImageLabel", mark, {
			Name = "Game artwork",
			BackgroundTransparency = 1,
			Image = profile.universeId and ("rbxthumb://type=GameIcon&id=" .. tostring(profile.universeId) .. "&w=150&h=150") or ("rbxassetid://" .. tostring(profile.iconAssetId)),
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Crop,
		}), 10)
	end
	return mark
end

local function vertical(parent, gap)
	return make("UIListLayout", parent, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	})
end

local function pad(parent, inset)
	make("UIPadding", parent, {
		PaddingTop = UDim.new(0, inset),
		PaddingBottom = UDim.new(0, inset),
		PaddingLeft = UDim.new(0, inset),
		PaddingRight = UDim.new(0, inset),
	})
end

local function scroll(parent, name)
	return make("ScrollingFrame", parent, {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = color("#586B9A"),
	})
end

local screen = make("ScreenGui", playerGui, {
	Name = hubName,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
	DisplayOrder = 10,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

if game.GameId == 10776692342 then screen:SetAttribute("UiRole", "Always") end
local runtimeState = getfenv().STATE
if runtimeState and type(runtimeState.onCleanup) == "function" then
    runtimeState.onCleanup(function() if screen.Parent then screen:Destroy() end end)
end
screen:SetAttribute("CatalogCount", catalogCount)
local cleanupTools = make("BindableFunction", screen, { Name = "Cleanup connected tools" })
cleanupTools.OnInvoke = function()
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
    if soccerControl then soccerControl.cleanup(); soccerControl=nil end
    if basketballControl then basketballControl.cleanup(); basketballControl=nil end
end
local function isCurrent()
	return screen.Parent == playerGui
end

local viewport = frame(screen, "Safe area")
viewport.Size = UDim2.fromScale(1, 1)

local panel = decorate(frame(viewport, "Glass hub", Color3.new(1, 1, 1)), 20, color("#55658F"))
panel.Active = true
panel.Visible = false
panel.ClipsDescendants = true
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
gradient(panel, theme.panel, theme.deep, 55)

local savedWindow = type(restoredSettings.window) == "table" and restoredSettings.window or {}
local windowOffset = Vector2.new(
	finiteSetting(savedWindow.x) and math.clamp(savedWindow.x, -10000, 10000) or 0,
	finiteSetting(savedWindow.y) and math.clamp(savedWindow.y, -10000, 10000) or 0
)
local dragInput, dragStart, dragOrigin
local function placeWindow(offset)
	local available = viewport.AbsoluteSize
	local edge = 6
	local limitX = math.max(0, (available.X - panel.Size.X.Offset) * 0.5 - edge)
	local limitY = math.max(0, (available.Y - panel.Size.Y.Offset) * 0.5 - edge)
	windowOffset = Vector2.new(math.clamp(offset.X, -limitX, limitX), math.clamp(offset.Y, -limitY, limitY))
	panel.Position = UDim2.new(0.5, windowOffset.X, 0.5, windowOffset.Y)
end

local header = frame(panel, "Header")
header.ZIndex = 2
local dragHandle = frame(header, "Window drag area")
dragHandle.Active = true
local drawerShade = decorate(make("TextButton", panel, {
	Name = "Dismiss navigation", Text = "", AutoButtonColor = false, Selectable = false,
	BackgroundColor3 = color("#080910"), BackgroundTransparency = 0.42, BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false,
}), 20)
local sidebar = decorate(frame(panel, "Sidebar", theme.sidebar), 20)
sidebar.ZIndex = 4
sidebar.Active = true
local sidebarFill = frame(sidebar, "Square inner edge", theme.sidebar)
sidebarFill.Position = UDim2.fromOffset(20, 0)
sidebarFill.Size = UDim2.new(1, -20, 1, 0)
local navigation = scroll(sidebar, "Navigation")
navigation.ScrollBarThickness = 2
navigation.AutomaticCanvasSize = Enum.AutomaticSize.None
local content = scroll(panel, "Page content")
-- Regular frames keep text at native resolution, including on low graphics settings.
local pageMotion = make("Frame", panel, { Name = "Page transition", BackgroundTransparency = 1, BorderSizePixel = 0 })
content.Parent = pageMotion
local hubScale = make("UIScale", panel, { Scale = 1 })
local brand = decorate(label(sidebar, "Z", 22, Enum.Font.GothamBold, color("#181B3B")), 10)
brand.BackgroundTransparency = 0
brand.BackgroundColor3 = Color3.new(1, 1, 1)
brand.TextXAlignment = Enum.TextXAlignment.Center
gradient(brand, color("#FFD0B5"), color("#BAA5F5"), 45)
local brandTitle = label(sidebar, "Zeroh Script Hub", 14, Enum.Font.GothamBold)
local title = label(dragHandle, "Game library", 24, Enum.Font.GothamBold)
local headerLine = frame(panel, "Header divider", theme.border)
headerLine.ZIndex = 2
local navLine = frame(sidebar, "Navigation divider", theme.border)

local overlay = frame(panel, "Dialog layer", color("#080B16"))
overlay.Size = UDim2.fromScale(1, 1)
overlay.ZIndex = 5
overlay.BackgroundTransparency = 0.26
overlay.Active = true
overlay.Visible = false

local function closeDialog()
	overlay.Visible = false
	overlay:ClearAllChildren()
end

local function dialog(name, description, details, options)
	closeDialog()
	local body = decorate(scroll(overlay, "Dialog"), 14, theme.border)
	body.BackgroundTransparency = 0
	body.BackgroundColor3 = theme.surface
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	local link = options and options.link
	local action = options and options.action
	local secondaryAction = options and options.secondaryAction
	local dialogWidth = math.min(376, panel.AbsoluteSize.X - 24)
	local stacked = (link or action) and dialogWidth < 260
	local height = stacked and 260 or ((link or action) and 218 or (details and 216 or 176))
	if secondaryAction then
		height += 56
	end
	body.Size = UDim2.fromOffset(dialogWidth, math.min(height, panel.AbsoluteSize.Y - 24))
	pad(body, 16)
	vertical(body, 12)
	local heading = label(body, name, 19, Enum.Font.GothamBold)
	heading.Size = UDim2.new(1, 0, 0, 24)
	if details then
		local metadata = label(body, details, 13, Enum.Font.GothamMedium, theme.accent)
		metadata.Size = UDim2.new(1, 0, 0, 18)
		metadata.LayoutOrder = 1
	end
	local message = label(body, description, 14, Enum.Font.GothamMedium, theme.muted)
	message.Size = UDim2.new(1, 0, 0, 20)
	message.AutomaticSize = Enum.AutomaticSize.Y
	message.TextWrapped = true
	message.TextTruncate = Enum.TextTruncate.None
	message.LayoutOrder = 2
	local actions = frame(body, "Dialog actions")
	actions.Size = UDim2.new(1, 0, 0, stacked and 96 or 44)
	actions.LayoutOrder = 4
	local primary
	if link then
		local url = decorate(make("TextBox", body, {
			Name = "Channel URL",
			Text = link,
			TextEditable = false,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 13,
			FontFace = Font.fromEnum(Enum.Font.GothamMedium),
			TextColor3 = theme.ink,
			BackgroundColor3 = theme.deep,
			Size = UDim2.new(1, 0, 0, 42),
			LayoutOrder = 3,
		}), 8, theme.border)
		make("UIPadding", url, { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		primary = button(actions, "Select link", "Select link", function()
			url:CaptureFocus()
			url.CursorPosition = #link + 1
			url.SelectionStart = 1
		end, true)
	elseif action then
		primary = button(actions, action.label, action.label, function()
			action.activate(primary, message)
		end, true)
	end
	if primary then
		primary.Size = UDim2.new(1, stacked and 0 or -74, 0, 44)
		primary.TextSize = 12
	end
	local done = button(actions, "Close dialog", "Close", closeDialog, not primary)
	done.Size = primary and not stacked and UDim2.fromOffset(66, 44) or UDim2.new(1, 0, 0, 44)
	done.AnchorPoint = Vector2.new(1, 0)
	done.Position = UDim2.new(1, 0, 0, stacked and 52 or 0)
	if secondaryAction then
		local secondary
		secondary = button(body, secondaryAction.label, secondaryAction.label, function()
			secondaryAction.activate(secondary, message)
		end)
		secondary.Size = UDim2.new(1, 0, 0, 44)
		secondary.LayoutOrder = 5
	end
	overlay.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = primary or done
	end
end

local openMiningTools
local openFoodMock
local openAnimalTools
local openSoccerTools
local openBasketballTools
local joinPromptOpen = false
local function teleportAction(profile)
	return {
		label = "Teleport to game",
		activate = function(control, message)
			if joinPromptOpen then
				return
			end
			joinPromptOpen = true
			control.Text = "Opening Roblox..."
			local ok = pcall(function()
				TeleportService:PromptExperienceDetailsAsync(player, profile.universeId)
			end)
			joinPromptOpen = false
			if isCurrent() and control:IsDescendantOf(screen) then
				control.Text = "Teleport to game"
				if not ok then
					message.Text = "Roblox couldn't open the join prompt. Try again."
					message.TextColor3 = theme.accent
				end
			end
		end,
	}
end

local function showProfile(profile)
    if profile.universeId == 10776692342 then
        dialog(profile.name, "Training, target selection and cash upgrades.", "Snipe For Animals", {
            action = game.GameId == 10776692342 and {label = "Open Snipe For Animals", activate = function() openAnimalTools(false) end} or teleportAction(profile),
        })
        return
    end
    if profile.universeId == 10780094796 then
        dialog(profile.name, "Ball tracking and camera controls.", "Ragdoll Soccer", {
            action = game.GameId == 10780094796 and { label = "Open Ragdoll Soccer", activate = function() openSoccerTools(false) end } or teleportAction(profile),
        })
        return
    end
    if profile.universeId == 10773229738 then
        dialog(profile.name, "Game controls share your ZeroH workspace.", "Basketball Duels", {
            action = profile == currentProfile and { label = "Open Basketball Duels", activate = function() openBasketballTools(false) end } or teleportAction(profile),
        })
        return
    end
	if profile.id == "10766972131" then
		dialog(profile.name, "Open game-specific controls in this experience.", "Live tools", {
			action = { label = "Open game tools", activate = openFoodMock },
			secondaryAction = profile ~= currentProfile and teleportAction(profile) or nil,
		})
		return
	end
	if profile == miningProfile then
		dialog(profile.name, "Track ore, check upgrade costs, and set a sell threshold.", "Mining companion", {
			action = { label = "Open mining tools", activate = openMiningTools },
		})
		return
	end
	local status = supportStatus(profile)
	local savedMatch = status == "Supported" and "\nSaved script match. Hub launch unavailable." or ""
	if profile == currentProfile then
		dialog(profile.name, "You're in this game." .. savedMatch, supportStyles[status].detail)
		return
	end

	local description = profile.genre .. " / " .. playCount(profile.players) .. savedMatch
	dialog(profile.name, description, supportStyles[status].detail, {
		action = teleportAction(profile),
	})
end

local channelUrl = "https://www.youtube.com/@zeroh.scripts"
local youtubeIconImage = "rbxasset://textures/ui/LuaApp/ExternalSite/youtube.png"
local channel = button(navigation, "YouTube channel", "", function()
	dialog("Zeroh Scripts on YouTube", "Copy the link and open it in your browser.", nil, { link = channelUrl })
end, false, true)
local channelIcon = position(frame(channel, "YouTube icon"), 11, 11, 22, 22)
local fallback = decorate(position(frame(channelIcon, "Play fallback", color("#FF0033")), 0, 3, 22, 16), 5)
icon(fallback, "play", 1, -2, color("#FFFFFF"))
make("ImageLabel", channelIcon, {
	Name = "YouTube logo",
	Image = youtubeIconImage,
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ScaleType = Enum.ScaleType.Fit,
})
position(label(channel, "YouTube", 13, nil, theme.ink), 42, 0, 105, 44)
local setVisible
local hide = button(header, "Hide hub", "", function()
	setVisible(false)
end)
icon(hide, "hide", 12, 12)
local open = button(viewport, "Open hub", "Open Zeroh Hub", function()
	setVisible(true)
end, true)
open.AnchorPoint = Vector2.new(1, 0)
open.Position = UDim2.new(1, -12, 0, 10)
open.Size = UDim2.fromOffset(138, 44)
open.Visible = false

local render
local menu
local compactNavigation = false
local drawerOpen = false
local buttons = {}
local menuButton
local function setDrawer(visible)
	local wasOpen = drawerOpen
	drawerOpen = compactNavigation and visible
	drawerShade.Visible = drawerOpen
	sidebar.Visible = not compactNavigation or drawerOpen
	if wasOpen ~= drawerOpen and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = drawerOpen and buttons[state.page] or (compactNavigation and menuButton or buttons[state.page])
	end
end
menuButton = button(header, "Open navigation", "", function()
	navigation.CanvasPosition = Vector2.zero
	setDrawer(true)
end)
icon(menuButton, "menu", 12, 12)
local drawerClose = button(sidebar, "Close navigation", "", function()
	setDrawer(false)
end, false, true)
icon(drawerClose, "back", 12, 12)
drawerShade.Activated:Connect(function()
	setDrawer(false)
end)

local navItems = {
	{ "Overview", "home" },
	{ "Game library", "library" },
	{ "Favorites", "star" },
	{ "Universal", "sliders" },
	{ "Basketball Duels", "sliders" },
    { "Ragdoll Soccer", "sliders" },
    { "Snipe For Animals", "sliders" },
	{ "Editor", "editor" },
	{ "Settings", "settings" },
}
local browseHeading = label(navigation, "BROWSE", 10, Enum.Font.GothamBold, theme.muted)
local toolsHeading = label(navigation, "TOOLS", 10, Enum.Font.GothamBold, theme.muted)
local shortcut = label(sidebar, "Right Shift to hide", 11, nil, theme.muted)
for _, item in ipairs(navItems) do
	local page = item[1]
	local control = button(navigation, page, "", function()
		setDrawer(false)
		if state.page == page then
			return
		end
		state.page = page
		menu = nil
		render(true)
	end, false, true)
	buttons[page] = control
	local selection = decorate(frame(control, "Selection", theme.selected), 9)
	selection.Size = UDim2.fromScale(1, 1)
	selection.BackgroundTransparency = 0.12
	decorate(position(frame(selection, "Accent", theme.accent), 0, 12, 3, 20), 2)
	icon(control, item[2], 12, 12, theme.muted)
	position(label(control, page, 13, Enum.Font.GothamBold), 40, 0, 112, 44)
end

local function appearance()
	panel.BackgroundTransparency = state.appearance == "Glass" and 0.18 or 0
end

local function addRow(parent, name, height, order)
	local row = frame(parent, name)
	row.Size = UDim2.new(1, 0, 0, height)
	row.LayoutOrder = order
	return row
end

local function matchProfiles(onlyFavorites)
	local results = {}
	local query = string.lower(state.query:match("^%s*(.-)%s*$"))
	for _, profile in ipairs(profiles) do
		local searchable = string.lower(profile.name .. " " .. profile.genre)
		local include
		if onlyFavorites then
			include = state.favorites[profile.id]
		else
			include = (state.genre == "All genres" or state.genre == profile.genre)
				and string.find(searchable, query, 1, true) ~= nil
		end
		if include then
			table.insert(results, profile)
		end
	end
	if onlyFavorites then
		return results
	end
	if state.sort == "Name A-Z" then
		table.sort(results, function(a, b)
			return a.name < b.name
		end)
	elseif state.sort == "Favorites first" then
		table.sort(results, function(a, b)
			local aFavorite = state.favorites[a.id] == true
			local bFavorite = state.favorites[b.id] == true
			if aFavorite ~= bFavorite then
				return aFavorite
			end
			return a.name < b.name
		end)
	end
	-- Keep the current game pinned, then preserve the selected sort in each group.
	local ordered, remaining = {}, {}
	if currentProfile and table.find(results, currentProfile) then
		table.insert(ordered, currentProfile)
	end
	for _, profile in ipairs(results) do
		if profile ~= currentProfile then
			local group = (profile == miningProfile or supportStatus(profile) == "Supported") and ordered or remaining
			table.insert(group, profile)
		end
	end
	table.move(remaining, 1, #remaining, #ordered + 1, ordered)
	return ordered
end

local function cards(container, width, columns, onlyFavorites)
	container:ClearAllChildren()
	vertical(container, 9)
	local results = matchProfiles(onlyFavorites)
	local heading = addRow(container, "Results heading", 22, 1)
	local count = label(heading, ("%d %s"):format(#results, #results == 1 and "game" or "games"), 12, Enum.Font.GothamBold, theme.muted)
	position(count, 0, 0, width, 22)
	if #results == 0 then
		local row = addRow(container, "Empty results", 55, 2)
		local message = label(row, onlyFavorites and "Star a game profile to save it here." or "No profiles match your filters.", 13, nil, theme.muted)
		position(message, 0, 0, width, 44)
		return
	end

	local cardWidth = math.floor((width - 10 * (columns - 1)) / columns)
	local row
	local cardHeight = 90
	for index, profile in ipairs(results) do
		local column = (index - 1) % columns
		local activeGame = profile == currentProfile
		local status = supportStatus(profile)
		local style = supportStyles[status]
		if column == 0 then
			row = addRow(container, "Profile row", cardHeight, math.ceil(index / columns) + 1)
		end
		local card = decorate(frame(row, profile.name, theme.surface), 12, activeGame and theme.accent or theme.border)
		card:SetAttribute("SupportStatus", status)
		card:SetAttribute("CurrentGame", activeGame)
		position(card, column * (cardWidth + 10), 0, cardWidth, cardHeight)
		local details = make("TextButton", card, {
			Name = "View " .. profile.name,
			Text = "",
			BackgroundTransparency = 1,
		})
		position(details, 0, 0, cardWidth - 50, cardHeight)
		details.Activated:Connect(function()
			showProfile(profile)
		end)
		profileIcon(details, profile, 11, 24)
		local textWidth = cardWidth - 118
		local meta = activeGame and "Current game" or (playCount(profile.players) .. "  /  " .. profile.genre)
		position(label(details, profile.name, 14, Enum.Font.GothamBold), 64, 10, textWidth, 22)
		position(label(details, meta, 11, nil, activeGame and theme.accent or theme.muted), 64, 33, textWidth, 16)
		local badge = decorate(label(details, status, 10, Enum.Font.GothamBold, color(style.ink)), 8)
		badge.BackgroundColor3 = color(style.fill)
		badge.BackgroundTransparency = 0
		badge.TextXAlignment = Enum.TextXAlignment.Center
		position(badge, 64, 56, math.min(textWidth, 86), 21)

		if activeGame and profile ~= miningProfile then
			local launcher = scriptLaunchers[profile.universeId]
			local run = decorate(make("TextButton", card, {
				Name = "Execute script",
				Text = "Execute",
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				TextColor3 = launcher and theme.deep or theme.muted,
				BackgroundColor3 = launcher and theme.accent or theme.deep,
				AutoButtonColor = launcher ~= nil,
				Active = launcher ~= nil,
				Selectable = launcher ~= nil,
				Interactable = launcher ~= nil,
			}), 9, theme.border)
			position(run, cardWidth - 59, 44, 54, 44)
			if launcher then
				run.Activated:Connect(function()
					run.Interactable = false
					run.Text = "..."
					local ok, message = pcall(function()
                        if profile.universeId == 10776692342 then return openAnimalTools(true) end
                        if profile.universeId == 10780094796 then return openSoccerTools(true) end
                        return openBasketballTools(true)
                    end)
					if ok then
						run.Text = "Loaded"
					else
						run.Text = "Retry"
						run.Interactable = true
						warn("ZeroH launch failed: " .. tostring(message))
					end
				end)
			end
		end

		local favorite, favoriteIcon
		local function updateFavorite()
			local saved = state.favorites[profile.id]
			favorite.BackgroundColor3 = saved and theme.selected or theme.surface
			favorite:FindFirstChild("Saved").Visible = saved == true
			for _, segment in ipairs(favoriteIcon:GetChildren()) do
				segment.BackgroundColor3 = saved and theme.accent or theme.muted
			end
			favorite.Name = (saved and "Remove favorite " or "Favorite ") .. profile.name
		end
		favorite = button(card, "Favorite", "", function()
			state.favorites[profile.id] = not state.favorites[profile.id]
			if onlyFavorites or state.sort == "Favorites first" then
				cards(container, width, columns, onlyFavorites)
			else
				updateFavorite()
			end
		end, false, true)
		position(favorite, cardWidth - 49, activeGame and 0 or 23, 44, 44)
		local saved = decorate(frame(favorite, "Saved", theme.selected), 9)
		saved.Size = UDim2.fromScale(1, 1)
		favoriteIcon = icon(favorite, "star", 12, 12)
		updateFavorite()
	end
end

local function pageDescription(parent, width, description)
	local height = width < 310 and 34 or 22
	local row = addRow(parent, "Page description", height, 1)
	local subtitle = label(row, description, 13, nil, theme.muted)
	subtitle.TextWrapped = true
	subtitle.TextTruncate = Enum.TextTruncate.None
	subtitle.TextYAlignment = Enum.TextYAlignment.Top
	position(subtitle, 0, 0, width, height)
end

local function featured(parent, width, compact)
	local row = addRow(parent, "Featured profile", compact and 96 or 110, 2)
	row.BackgroundColor3 = Color3.new(1, 1, 1)
	row.BackgroundTransparency = 0
	row.ClipsDescendants = true
	decorate(row, 14, color("#586A9F"))
	gradient(row, color("#28366C"), color("#182443"), 14)
	for index = 1, 3 do
		local ring = decorate(frame(row, "Glass ring"), 160)
		position(ring, width - 170 + 17 * index, -112 + 13 * index, 252 - 22 * index, 252 - 22 * index)
		make("UIStroke", ring, { Color = theme.accent, Transparency = 0.81 })
	end
	position(label(row, "POPULAR GAME PREVIEW", 10, Enum.Font.GothamBold, theme.accent), 13, compact and 22 or 26, 150, 17)
	position(label(row, profiles[1].name, compact and 17 or 25, Enum.Font.GothamBold), 13, compact and 39 or 45, width - 129, 32)
	position(button(row, "View featured profile", "View profile", function()
		showProfile(profiles[1])
	end, true), width - 107, compact and 26 or 33, 94, 44)
end

local function dropdown(parent, id, value, x, y, width)
	local openMenu = menu == id
	local control = position(button(parent, id .. " dropdown", "", function()
		menu = menu ~= id and id or nil
		render(false)
	end, openMenu), x, y, width, 44)
	position(label(control, value, 13, nil, openMenu and theme.accent or theme.ink), 10, 0, width - 35, 44)
	icon(control, openMenu and "up" or "down", width - 27, 12)
	return control
end

local function options(parent, titleText, values, current, onSelect, order)
	local list = addRow(parent, titleText, #values * 44 + (#values - 1) * 4 + 14, order)
	list.BackgroundColor3 = theme.selected
	list.BackgroundTransparency = 0
	decorate(list, 11, color("#52618A"))
	pad(list, 7)
	vertical(list, 4)
	for index, value in ipairs(values) do
		local selected = value == current
		local option = button(list, value, "", function()
			onSelect(value)
			menu = nil
			render(false)
		end, selected)
		option.Size = UDim2.new(1, 0, 0, 44)
		option.LayoutOrder = index
		local caption = label(option, value, 13, nil, selected and theme.accent or theme.ink)
		caption.Position = UDim2.fromOffset(10, 0)
		caption.Size = UDim2.new(1, -44, 1, 0)
		if selected then
			local checkmark = icon(option, "check", 0, 12)
			checkmark.Position = UDim2.new(1, -28, 0, 12)
		end
	end
end

local function library(parent, width, columns)
	pageDescription(parent, width, "Popular games preview. Player counts are snapshots.")

	local stacked = width < 510
	local controls = addRow(parent, "Search and dropdowns", stacked and 96 or 44, 3)
	local searchWidth = stacked and width or width - 276
	local search = decorate(make("TextBox", controls, {
		Name = "Search games",
		Text = state.query,
		PlaceholderText = "Search games",
		PlaceholderColor3 = theme.muted,
		TextColor3 = theme.ink,
		FontFace = Font.fromEnum(Enum.Font.GothamMedium),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundColor3 = theme.deep,
		BorderSizePixel = 0,
	}), 9, theme.border)
	position(search, 0, 0, searchWidth, 44)
	make("UIPadding", search, { PaddingLeft = UDim.new(0, 32), PaddingRight = UDim.new(0, 12) })
	icon(controls, "search", 8, 12)
	local genreWidth = stacked and math.floor((width - 8) / 2) or 128
	dropdown(controls, "Genre", state.genre, stacked and 0 or width - 264, stacked and 52 or 0, genreWidth)
	dropdown(controls, "Sort", state.sort, stacked and genreWidth + 8 or width - 128, stacked and 52 or 0, stacked and width - genreWidth - 8 or 128)
	if menu == "Genre" then
		options(parent, "Genre options", genres, state.genre, function(value)
			state.genre = value
		end, 4)
	elseif menu == "Sort" then
		options(parent, "Sort options", { "Popular", "Name A-Z", "Favorites first" }, state.sort, function(value)
			state.sort = value
		end, 4)
	end
	local results = addRow(parent, "Game profiles", 0, 5)
	results.AutomaticSize = Enum.AutomaticSize.Y
	cards(results, width, columns, false)
	search:GetPropertyChangedSignal("Text"):Connect(function()
		state.query = search.Text
		cards(results, width, columns, false)
		content.CanvasPosition = Vector2.zero
	end)
end

local function preferenceRow(parent, width, order, heading, description, controlWidth)
	local row = addRow(parent, heading, 87, order)
	row.BackgroundColor3 = theme.surface
	row.BackgroundTransparency = 0
	decorate(row, 12, theme.border)
	local title = position(label(row, heading, 14, Enum.Font.GothamBold), 12, 9, width - controlWidth - 36, 44)
	local summary = label(row, description, 12, nil, theme.muted)
	summary.TextWrapped = true
	summary.TextTruncate = Enum.TextTruncate.None
	position(summary, 12, 54, width - 24, 26)
	return row, title, summary
end

local function settings(parent, width)
	pageDescription(parent, width, "Appearance, startup, and script safety")
	local appearanceRow = preferenceRow(parent, width, 2, "Panel appearance", "Set the panel to glass or solid.", 127)
	dropdown(appearanceRow, "Appearance", state.appearance, width - 139, 9, 127)
	if menu == "Appearance" then
		options(parent, "Appearance options", { "Glass", "Solid" }, state.appearance, function(value)
			state.appearance = value
			appearance()
		end, 3)
	end
	local reopenRow = preferenceRow(parent, width, 4, "Reopen to", "Choose the page to show when you reopen the hub.", 127)
	dropdown(reopenRow, "Reopen", state.reopen, width - 139, 9, 127)
	if menu == "Reopen" then
		options(parent, "Reopen options", { "Last page", "Game library", "Overview" }, state.reopen, function(value)
			state.reopen = value
		end, 5)
	end
	preferenceRow(parent, width, 6, "Settings autosave", settingsStatus, 0)
	preferenceRow(parent, width, 7, "Script safety", "Zeroh runs built-in features only and never opens purchase prompts.", 0)
end

local universalControls = {
	{ name = "Anti-AFK", key = "antiAfk", description = "Default-on toggle preview." },
	{ name = "Walk Speed", key = "walkSpeed", description = "Choose a speed preset.", values = { "8", "16", "24", "32" } },
	{ name = "Jump Power", key = "jumpPower", description = "Choose a jump preset.", values = { "25", "50", "75", "100" } },
	{ name = "Infinite Jump", key = "infiniteJump", description = "Toggle preview for repeated jumps." },
}

local function universal(parent, width)
	pageDescription(parent, width, "Preview control preferences save automatically.")
	local controlWidth = 88
	for index, control in ipairs(universalControls) do
		local order = index * 2
		local value = state.universal[control.key]
		local row = preferenceRow(parent, width, order, control.name, control.description, controlWidth)
		local x = width - controlWidth - 12
		if control.values then
			dropdown(row, control.name, value, x, 9, controlWidth)
			if menu == control.name then
				options(parent, control.name .. " options", control.values, value, function(newValue)
					state.universal[control.key] = newValue
				end, order + 1)
			end
		else
			local toggle = button(row, control.name .. " toggle", value and "On" or "Off", function()
				state.universal[control.key] = not state.universal[control.key]
				menu = nil
				render(false)
			end, value)
			position(toggle, x, 9, controlWidth, 44)
		end
	end
end



openAnimalTools = function(minimize)
    if not animalControl or not animalControl.active then animalControl = scriptLaunchers[10776692342](animalPreferences) end
    closeDialog()
    state.page = "Snipe For Animals"
    menu = nil
    screen:SetAttribute("AnimalSniperLoaded", true)
    render(true)
    setVisible(not minimize, true)
    return animalControl
end
local function animalPage(parent, width)
    pageDescription(parent, width, "Training and sniping alternate when both are enabled.")
    local loaded = animalControl and animalControl.active
    local row = preferenceRow(parent, width, 1, "Snipe For Animals", loaded and animalControl.status or "Execute to load the automation controls.", 100)
    local launch = button(row, "Execute Animal Sniper", loaded and "Unload" or "Execute", function()
        if loaded then
            flushSettings()
            animalControl.cleanup()
            animalControl = nil
            screen:SetAttribute("AnimalSniperLoaded", false)
            render(false)
        elseif game.GameId == 10776692342 then openAnimalTools(true)
        else showProfile({universeId = 10776692342, placeId = 134649509355224, name = "Snipe For Animals"}) end
    end, true)
    position(launch, width - 112, 9, 100, 44)
    for index, item in ipairs({
        {"autoTrain", "Auto train", "Enter your own dummy station and resume after respawns."},
        {"autoBoost", "Auto 2x click", "Click each training bonus target through its real button callback."},
        {"autoSnipe", "Auto snipe", "Use normal shots and pause for manual input and catch scenes."},
        {"autoEquip", "Auto equip best pets", "Use the game's Equip Best action after a catch."},
        {"autoSell", "Auto sell unequipped", "Accept the server's Equip Best selection and sell unprotected unequipped pets."},
        {"autoEquipGun", "Auto equip best gun", "Equip the strongest owned cash-shop gun."},
        {"autoBuyDummy", "Auto buy training dummy", "Buy the next affordable dummy upgrade with cash."},
        {"autoBuyGun", "Auto buy best gun", "Buy the best affordable cash-shop gun."},
        {"autoBuySlots", "Auto buy equip slots", "Upgrade your farm to increase animal capacity."},
        {"showHUD", "Automation HUD", "Show activity and target information."},
        {"fastCatches", "Fast catch scenes", "Use native skip and continue callbacks, with focused-key fallback."},
        {"fpsBoost", "FPS boost", "Reduce shadows and visual effects. Restore them on disable or unload."},
        {"disable3D", "Disable 3D rendering", "Hide the 3D scene while farming. UI stays available. Restore on unload."},
        {"autoRewards", "Auto claim daily rewards", "Claim completed bounty rewards in order and confirm the server result."},
        {"sessionStats", "Session statistics", "Show confirmed catches, sales, training gains and catches per minute."},
    }) do
        local key = item[1]
        local preference = preferenceRow(parent, width, index + 1, item[2], item[3], 88)
        local toggle = button(preference, key .. " toggle", animalPreferences[key] and "On" or "Off", function()
            animalPreferences[key] = not animalPreferences[key]
            render(false)
        end, animalPreferences[key])
        position(toggle, width - 100, 9, 88, 44)
    end
    local zones = {"Best reachable"}
    local stages = workspace:FindFirstChild("Stages")
    if game.GameId == 10776692342 and stages then
        local sorted = stages:GetChildren()
        table.sort(sorted, function(a, b) return (a:GetAttribute("StageIndex") or 0) < (b:GetAttribute("StageIndex") or 0) end)
        for _, stage in ipairs(sorted) do
            local name = stage:GetAttribute("StageName")
            if type(name) == "string" then table.insert(zones, name) end
        end
    end
    for index, item in ipairs({
        {"priority", "Target priority", {"Income", "Rarest", "Uncaught species"}, "Uncaught species fills the index, then falls back to base income."},
        {"zone", "Target zone", zones, "Unavailable zones wait until your range reaches them."},
        {"upgradeOrder", "Upgrade priority", {"Dummy first", "Gun first", "Slots first"}, "Purchases are serialized and confirmed before continuing."},
    }) do
        local key, name, values = item[1], item[2], item[3]
        local order = 17 + index * 2
        local settingRow = preferenceRow(parent, width, order, name, item[4], 140)
        dropdown(settingRow, "Animal " .. key, animalPreferences[key], width - 152, 9, 140)
        if menu == "Animal " .. key then
            options(parent, "Animal " .. key .. " options", values, animalPreferences[key], function(value) animalPreferences[key] = value end, order + 1)
        end
    end
    for index, item in ipairs({
        {"trainSeconds", "Training phase seconds", 5, 300},
        {"snipeSeconds", "Sniping phase seconds", 5, 300},
        {"shotInterval", "Shot interval", 0.35, 5},
        {"minimumIncome", "Minimum base income", 0, 1e30},
        {"reserve", "Cash reserve", 0, 1e30},
    }) do
        local key = item[1]
        local settingRow = preferenceRow(parent, width, 24 + index, item[2], "Saved automatically", 110)
        local box = decorate(make("TextBox", settingRow, {Name = "Animal " .. key .. " value", Text = tostring(animalPreferences[key]), ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = theme.ink, BackgroundColor3 = theme.deep}), 9, theme.border)
        position(box, width - 122, 9, 110, 44)
        box.FocusLost:Connect(function()
            local value = tonumber(box.Text)
            if finiteSetting(value) then animalPreferences[key] = math.clamp(value, item[3], item[4]) end
            box.Text = tostring(animalPreferences[key])
        end)
    end
    local statsRow = preferenceRow(parent, width, 30, "Session counters", "Reset displayed statistics without changing your inventory or settings.", 100)
    local resetStats = button(statsRow, "Reset animal session statistics", "Reset", function()
        if animalControl and animalControl.active then animalControl.resetStats() end
    end, false)
    position(resetStats, width - 112, 9, 100, 44)
end

openSoccerTools = function(minimize)
    if not soccerControl or not soccerControl.active then soccerControl = scriptLaunchers[10780094796](soccerPreferences) end
    closeDialog()
    state.page = "Ragdoll Soccer"
    menu = nil
    screen:SetAttribute("SoccerLoaded", true)
    render(true)
    setVisible(not minimize, true)
    return soccerControl
end
local function soccerPage(parent, width)
    pageDescription(parent, width, "Ragdoll Soccer / Ball tracking and camera")
    local loaded = soccerControl and soccerControl.active
    local row = preferenceRow(parent, width, 1, "Ragdoll Soccer", loaded and "Connected to the live match ball." or "Execute to load the match companion.", 100)
    local launch = button(row, "Execute Ragdoll Soccer", loaded and "Unload" or "Execute", function()
        if loaded then
            flushSettings()
            soccerControl.cleanup()
            soccerControl = nil
            screen:SetAttribute("SoccerLoaded", false)
            render(false)
        elseif game.GameId == 10780094796 then openSoccerTools(true)
        else showProfile({ universeId = 10780094796, placeId = 129433518977297, name = "Ragdoll Soccer" }) end
    end, true)
    position(launch, width - 112, 9, 100, 44)
    for index, item in ipairs({
        { "autoPoke", "Auto poke", "Use the normal poke action in range. Keeps the game's two second cooldown." },
        { "autoSteal", "Auto steal", "Approach an opposing carrier within pursuit range, then poke." },
        { "autoDribble", "Auto dribble", "Alternate left and right skill flicks while carrying the ball." },
        { "autoShoot", "Auto shoot", "Shoot when the model finds a goal trajectory within range." },
        { "goalAssist", "Goal aim assist", "Aim bound shots toward a goal corner away from the keeper." },
        { "autoCurve", "Automatic curve", "Compare straight and curved trajectories using game physics." },
        { "highlight", "Ball highlight", "Keep the match ball visible through players." },
        { "hud", "Possession HUD", "Carrier, distance and ball speed in studs per second." },
        { "trail", "Ball trail", "Show the ball's recent movement." },
        { "camera", "Camera FOV", "Apply your saved field of view." },
    }) do
        local key = item[1]
        local preference = preferenceRow(parent, width, index + 1, item[2], item[3], 88)
        local toggle = button(preference, key .. " toggle", soccerPreferences[key] and "On" or "Off", function()
            soccerPreferences[key] = not soccerPreferences[key]
            render(false)
        end, soccerPreferences[key])
        position(toggle, width - 100, 9, 88, 44)
    end

    for index, item in ipairs({
        { "pokeRange", "Poke range", 2, 8 },
        { "chaseRange", "Steal pursuit range", 8, 80 },
        { "dribbleInterval", "Dribble interval", 0.8, 4 },
        { "chargeTime", "Shot charge time", 0.15, 1.5 },
        { "shotRange", "Auto shot maximum range", 20, 200 },
    }) do
        local key = item[1]
        local settingRow = preferenceRow(parent, width, 20 + index, item[2], tostring(item[3]) .. " to " .. tostring(item[4]), 88)
        local box = decorate(make("TextBox", settingRow, {Name = key .. " value", Text = tostring(soccerPreferences[key]), ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = theme.ink, BackgroundColor3 = theme.deep}), 9, theme.border)
        position(box, width - 100, 9, 88, 44)
        box.FocusLost:Connect(function()
            local value = tonumber(box.Text)
            if finiteSetting(value) then soccerPreferences[key] = math.clamp(value, item[3], item[4]) end
            box.Text = tostring(soccerPreferences[key])
        end)
    end

    local keyRow = preferenceRow(parent, width, 16, "Shoot key", "Tap for an assisted shot, or hold to charge. Space uses the shoot action.", 110)
    dropdown(keyRow, "Soccer shoot key", soccerPreferences.shootKey, width - 122, 9, 110)
    if menu == "Soccer shoot key" then
        options(parent, "Soccer shoot key options", {"MouseButton1", "Space", "F", "E", "R", "T"}, soccerPreferences.shootKey, function(value) soccerPreferences.shootKey = value end, 17)
    end
    local fovRow = preferenceRow(parent, width, 12, "Field of view", "60 to 110 degrees", 88)
    local fovBox = decorate(make("TextBox", fovRow, { Name = "Soccer FOV", Text = tostring(soccerPreferences.fov), ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = theme.ink, BackgroundColor3 = theme.deep }), 9, theme.border)
    position(fovBox, width - 100, 9, 88, 44)
    fovBox.FocusLost:Connect(function()
        local value = tonumber(fovBox.Text)
        if finiteSetting(value) then soccerPreferences.fov = math.clamp(value, 60, 110) end
        fovBox.Text = tostring(soccerPreferences.fov)
    end)
    local colorRow = preferenceRow(parent, width, 13, "Ball color", "Highlight and trail color", 88)
    dropdown(colorRow, "Soccer color", soccerPreferences.color, width - 100, 9, 88)
    if menu == "Soccer color" then
        options(parent, "Soccer color options", { "Peach", "Mint", "Blue" }, soccerPreferences.color, function(value) soccerPreferences.color = value end, 14)
    end
end
openBasketballTools = function(minimize)
    assert(game.PlaceId == 134954408729617, "Join Basketball Duels to use these controls.")
    if not basketballControl or not basketballControl.active then
        basketballControl = scriptLaunchers[10773229738]()
        for key, value in pairs(basketballPreferences) do basketballControl[key] = value end
    end
    closeDialog()
    state.page = "Basketball Duels"
    menu = nil
    screen:SetAttribute("BasketballLoaded", true)
    open.Text = "Open Basketball Duels"
    open.Size = UDim2.fromOffset(190, 44)
    render(true)
    setVisible(not minimize, true)
    return basketballControl
end

local function basketballPage(parent, width)
    pageDescription(parent, width, "Basketball Duels / Connected to your ZeroH workspace")
    if not basketballControl or not basketballControl.active then
        local row=preferenceRow(parent,width,2,"Basketball Duels","Execute to load your game controls.",100)
        local canLaunch=game.PlaceId==134954408729617
        local launch=button(row,"Execute Basketball Duels",canLaunch and "Execute" or "Join game",function()
            if canLaunch then
                local ok,message=pcall(openBasketballTools,true)
                if not ok then dialog("Basketball Duels","Could not load controls.",tostring(message)) end
            else showProfile({universeId=10773229738,placeId=134954408729617,name="Basketball Duels"}) end
        end,true)
        position(launch,width-112,9,100,44)
        return
    end
    local control=basketballControl
    local order=1
    local function section(name)
        order+=1
        local row=addRow(parent,name,24,order)
        position(label(row,name,11,Enum.Font.GothamBold,theme.accent),0,0,width,24)
    end
    local function toggle(key,name,description)
        order+=1
        local row=preferenceRow(parent,width,order,name,description,88)
        local value=control[key]
        local switch=button(row,name.." toggle",value and "On" or "Off",function()
            control[key]=not control[key]
            render(false)
        end,value)
        position(switch,width-100,9,88,44)
    end
    local function slider(key,name,description,low,high,step,suffix)
        order+=1
        local row=preferenceRow(parent,width,order,name,description,90)
        row.Size=UDim2.new(1,0,0,106)
        local box=decorate(make("TextBox",row,{
            Name=key.." value",Text="",ClearTextOnFocus=false,
            BackgroundColor3=theme.deep,TextColor3=theme.accent,
            Font=Enum.Font.GothamMedium,TextSize=13,
        }),9,theme.border)
        position(box,width-100,9,88,36)
        local rail=decorate(frame(row,key.." rail",theme.border),3)
        position(rail,20,91,width-40,5)
        local fill=decorate(frame(rail,"Fill",theme.accent),3)
        local knob=decorate(frame(rail,"Thumb",theme.ink),7)
        knob.Size=UDim2.fromOffset(14,14);knob.AnchorPoint=Vector2.new(0.5,0.5)
        local hit=make("TextButton",rail,{Name=key.." slider",Text="",BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10,-10)})
        local function set(value)
            value=math.clamp(math.floor((value-low)/step+0.5)*step+low,low,high)
            control[key]=value
            local ratio=(value-low)/(high-low)
            fill.Size=UDim2.fromScale(ratio,1);knob.Position=UDim2.fromScale(ratio,0.5)
            box.Text=(step<1 and string.format("%.2f",value) or tostring(value))..suffix
        end
        set(control[key])
        box.FocusLost:Connect(function() set(tonumber((box.Text:gsub("[^%d%.%-]",""))) or control[key]) end)
        local dragging
        local function move(x) if rail.AbsoluteSize.X>0 then set(low+(x-rail.AbsolutePosition.X)/rail.AbsoluteSize.X*(high-low)) end end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=input;move(input.Position.X) end
        end)
        table.insert(basketballPageConnections,UserInputService.InputChanged:Connect(function(input)
            if dragging and (input==dragging or input.UserInputType==Enum.UserInputType.MouseMovement) then move(input.Position.X) end
        end))
        table.insert(basketballPageConnections,UserInputService.InputEnded:Connect(function(input)
            if input==dragging or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil end
        end))
    end
    section("SHOOTING")
    toggle("enabled","Auto Green","Hold shoot; release at the green target.")
    toggle("usePercentage","Use Percentage","Use Green Chance instead of assisting every shot.")
    slider("percentage","Green Chance","Chance of assisting each shot.",0,100,1,"%")
    slider("timingOffset","Release Adjustment","Negative values release earlier.",-100,100,5," ms")
    toggle("preserveFakes","Preserve Pump Fakes","Quick taps under 160 ms stay manual.")
    toggle("jumpersOnly","Jump Shots Only","Keep layups and dunks under manual control.")
    section("BALL HANDLING")
    toggle("autoDribble","Auto Dribble","Repeat crossovers; pause for shots and manual actions.")
    slider("dribbleInterval","Dribble Interval","Time between automatic crossovers.",0.35,1.5,0.05," s")
    section("DEFENSE")
    toggle("autoBlock","Auto Block","Block nearby shot gathers.")
    toggle("autoSteal","Auto Steal","Attempt steals near the opposing ball handler.")
    slider("defenseRange","Defense Distance","Range for defensive assistance.",2,8,0.5," ft")
    slider("stealInterval","Steal Interval","Minimum time between steal attempts.",0.75,2,0.05," s")
    section("FEEDBACK")
    toggle("showHUD","Shot Feedback","Show timing, contest and recent releases here.")
    if control.showHUD then
        order+=1
        local row=decorate(addRow(parent,"Shot feedback",156,order),12,theme.border)
        row.BackgroundColor3=theme.surface;row.BackgroundTransparency=0
        basketballFeedback=position(label(row,control.feedback(),12,nil,theme.muted),12,10,width-24,136)
        basketballFeedback.TextYAlignment=Enum.TextYAlignment.Top
        basketballFeedback.TextWrapped=true
        basketballFeedback.TextTruncate=Enum.TextTruncate.None
    end
    local function action(name,callback)
        order+=1
        local row=addRow(parent,name,44,order)
        position(button(row,name,name,callback),0,0,width,44)
    end
    action("Reset Session Stats",function() control.resetStats();render(false) end)
    action("Disable All Automation",function() control.disableAll();render(false) end)
    action("Unload Basketball Duels",function()
        flushSettings()
        control.cleanup();basketballControl=nil
        screen:SetAttribute("BasketballLoaded",false)
        open.Text="Open Zeroh Hub";open.Size=UDim2.fromOffset(138,44)
        render(false)
    end)
end

local feedbackElapsed=0
local basketballHeartbeat=RunService.Heartbeat:Connect(function(dt)
    feedbackElapsed+=dt
    if feedbackElapsed<0.2 then return end
    feedbackElapsed=0
    if basketballControl and basketballControl.active and basketballFeedback and basketballFeedback.Parent and panel.Visible then
        basketballFeedback.Text=basketballControl.feedback()
    end
end)

local foodTools = { enabled = { equip = false, pull = false, throw = false }, message = "Ready", busy = false }
mergeSettings(foodTools.enabled, restoredSettings.food)
local foodToolsReturnPage = "Game library"
local foodPlaceId = 120219252362013

local function foodRemote(name, ...)
	if game.PlaceId ~= foodPlaceId then return false, "Join Throw Food For Animals first" end
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if not remote or not remote:IsA("RemoteFunction") then return false, name .. " unavailable" end
	local ok, result = pcall(remote.InvokeServer, remote, ...)
	if not ok then return false, tostring(result) end
	if result == false then return false, name .. " rejected" end
	return true, tostring(result)
end

local function foodPlot()
	local plots = workspace:FindFirstChild("Plots")
	if not plots then return nil end
	for _, plot in ipairs(plots:GetChildren()) do
		if plot:GetAttribute("OwnerUserId") == player.UserId then return plot end
	end
	return nil
end

local function foodBar()
	local plot = foodPlot()
	return plot and plot:FindFirstChild("PullUpStand", true)
end

local function goToFoodBar()
	local bar = foodBar()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local part = bar and bar:FindFirstChild("Main", true)
	if not root or not part or not part:IsA("BasePart") then return false, "Bar or character unavailable" end
	root.CFrame = part.CFrame * CFrame.new(0, 0, -4)
	return true, "Moved to your pull-up bar"
end

local function foodAction(key)
	if key == "equip" then return foodRemote("Plot_EquipBest") end
	if key == "pull" then
		local ok, message = goToFoodBar()
		if not ok then return ok, message end
		return foodRemote("Training_Start")
	end
	if key == "throw" then return foodRemote("Throw_Start") end
	return false, "Unknown action"
end

local foodControls = {
	{ "Auto Equip Best", "equip", "Refresh your best animals every 10 seconds." },
	{ "Auto Pull-Ups", "pull", "Go to your bar and request training." },
	{ "Auto Throw Food", "throw", "Request a food throw every 5 seconds." },
}

openFoodMock = function()
	closeDialog()
	foodToolsReturnPage = state.page
	state.page = "Throw Food Tools"
	menu = nil
	render(true)
end

local function foodToolsPage(parent, width)
	pageDescription(parent, width, "Controls for Throw Food For Animals. Server responses appear below.")
	local actions = addRow(parent, "Game actions", 44, 2)
	local back = button(actions, "Back from tools", "Back", function()
		foodTools.enabled.pull = false
		foodTools.enabled.throw = false
		foodRemote("Training_Stop")
		state.page = foodToolsReturnPage
		render(true)
	end)
	position(back, 0, 0, 68, 44)
	local stop = button(actions, "Stop training", "Stop training", function()
		foodTools.enabled.pull = false
		local ok, message = foodRemote("Training_Stop")
		foodTools.message = ok and "Training stop accepted" or message
		render(false)
	end)
	position(stop, 76, 0, math.max(130, width - 76), 44)

	local status = addRow(parent, "Live status", 114, 3)
	status.BackgroundColor3 = theme.surface
	status.BackgroundTransparency = 0
	decorate(status, 12, theme.border)
	local metrics = label(status, "", 13, Enum.Font.GothamMedium, theme.ink)
	metrics.TextWrapped = true
	metrics.TextYAlignment = Enum.TextYAlignment.Top
	position(metrics, 12, 9, width - 24, 96)
	local function refresh()
		local stats = player:FindFirstChild("leaderstats")
		local power = stats and stats:FindFirstChild("Throw Power")
		local plot = foodPlot()
		metrics.Text = string.format("Throw power: %s / Plot: %s\nBar: %s\n%s",
			power and tostring(power.Value) or "?", plot and plot.Name or "none",
			foodBar() and tostring(foodBar():GetAttribute("StandName") or "found") or "none",
			foodTools.message)
	end
	for index, control in ipairs(foodControls) do
		local name, key, description = table.unpack(control)
		local row, heading = preferenceRow(parent, width, index + 3, name, description, 58)
		heading.TextWrapped = true
		local toggle
		local function update()
			local enabled = foodTools.enabled[key]
			toggle.Text = enabled and "On" or "Off"
			toggle.BackgroundColor3 = enabled and theme.selected or theme.surface
			toggle.TextColor3 = enabled and theme.accent or theme.ink
		end
		toggle = button(row, name .. " toggle", "", function()
			if game.PlaceId ~= foodPlaceId then
				foodTools.message = "Join Throw Food For Animals first"
				refresh()
				return
			end
			foodTools.enabled[key] = not foodTools.enabled[key]
			if foodTools.enabled[key] then
				local ok, message = foodAction(key)
				foodTools.message = ok and (name .. " requested") or message
				if not ok then foodTools.enabled[key] = false end
			elseif key == "pull" then
				local ok, message = foodRemote("Training_Stop")
				foodTools.message = ok and "Training stopped" or message
			end
			update()
			refresh()
		end)
		position(toggle, width - 70, 9, 58, 44)
		update()
	end
	refresh()
	task.spawn(function()
		local tickCount = 0
		while isCurrent() and status:IsDescendantOf(content) and not open.Visible do
			task.wait(1)
			if not status:IsDescendantOf(content) then break end
			tickCount += 1
			if tickCount % 5 == 0 and foodTools.enabled.throw then
				local ok, message = foodAction("throw")
				foodTools.message = ok and "Throw requested" or message
				if not ok then foodTools.enabled.throw = false end
			end
			if tickCount % 10 == 0 and foodTools.enabled.equip then
				local ok, message = foodAction("equip")
				foodTools.message = ok and "Equip requested" or message
				if not ok then foodTools.enabled.equip = false end
			end
			if tickCount % 10 == 0 and foodTools.enabled.pull then
				local ok, message = foodAction("pull")
				foodTools.message = ok and "Training requested" or message
				if not ok then foodTools.enabled.pull = false end
			end
			refresh()
		end
	end)
end

local miningReturnPage = "Game library"
local miningInputs = { ore = "", threshold = "", balance = "", cost = "" }
mergeSettings(miningInputs, restoredSettings.mining)

openMiningTools = function()
	closeDialog()
	miningReturnPage = state.page
	state.page = "Mining tools"
	menu = nil
	render(true)
end

local function miningTools(parent, width)
	local links = addRow(parent, "Game actions", 44, 1)
	local back = button(links, "Back to games", "Back", function()
		state.page = miningReturnPage
		render(true)
	end)
	position(back, 0, 0, 68, 44)
	local gameLink = button(links, "Roblox game link", "Game link", function()
		dialog(miningProfile.name, "Copy the link and open it in your browser.", nil, { link = miningGameUrl })
	end)
	position(gameLink, 76, 0, width - 76, 44)

	local join = addRow(parent, "Join Eternal Mining Incremental", 44, 2)
	local inGame = currentProfile == miningProfile
	local joinButton = button(join, "Teleport to game", inGame and "Already in this game" or "Teleport to game", function()
		if not inGame then
			dialog(miningProfile.name, "Open the Roblox join prompt.", nil, { action = teleportAction(miningProfile) })
		end
	end, true)
	joinButton.Size = UDim2.fromScale(1, 1)
	joinButton.Interactable = not inGame
	joinButton.Selectable = not inGame

	local function numericInput(section, key, caption, y, update)
		position(label(section, caption, 12, Enum.Font.GothamMedium), 12, y, width - 24, 18)
		local input = decorate(make("TextBox", section, {
			Name = caption,
			Text = miningInputs[key],
			PlaceholderText = "Enter a number",
			PlaceholderColor3 = theme.muted,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = theme.ink,
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			BackgroundColor3 = theme.deep,
		}), 8, theme.border)
		make("UIPadding", input, { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		position(input, 12, y + 20, width - 24, 36)
		input:GetPropertyChangedSignal("Text"):Connect(function()
			miningInputs[key] = input.Text
			update()
		end)
	end

	local function number(key, whole)
		local value = tonumber((miningInputs[key]:gsub(",", "")))
		if value and value >= 0 and value < math.huge and (not whole or value % 1 == 0) then
			return value
		end
	end

	local function section(name, order)
		local card = addRow(parent, name, 221, order)
		card.BackgroundColor3 = theme.surface
		card.BackgroundTransparency = 0
		decorate(card, 12, theme.border)
		position(label(card, name, 15, Enum.Font.GothamBold, theme.accent), 12, 8, width - 24, 26)
		local status = label(card, "", 13, nil, theme.muted)
		status.TextWrapped = true
		status.TextTruncate = Enum.TextTruncate.None
		position(status, 12, 167, width - 24, 44)
		return card, status
	end

	local tracker, reminder = section("Ore tracker and sell reminder", 3)
	local function updateReminder()
		local ore = number("ore", true)
		local threshold = number("threshold", true)
		local ready = ore and threshold and threshold > 0 and ore >= threshold
		reminder.TextColor3 = ready and theme.accent or theme.muted
		if not ore or not threshold or threshold <= 0 then
			reminder.Text = "Enter your ore total and a positive sell threshold (whole numbers)."
		elseif ready then
			reminder.Text = ("Time to sell. %.12g / %.12g ore."):format(ore, threshold)
		else
			reminder.Text = ("%.12g / %.12g ore. %.12g to go."):format(ore, threshold, threshold - ore)
		end
	end
	numericInput(tracker, "ore", "Ore held", 38, updateReminder)
	numericInput(tracker, "threshold", "Remind me at (ore)", 103, updateReminder)
	updateReminder()

	local calculator, result = section("Upgrade calculator", 4)
	local function updateCalculator()
		local balance = number("balance")
		local cost = number("cost")
		if not balance or not cost then
			result.Text = "Enter the balance and upgrade cost in the same currency."
		elseif balance >= cost then
			result.Text = ("Affordable. %.12g left after buying."):format(balance - cost)
		else
			result.Text = ("You need %.12g more."):format(cost - balance)
		end
	end
	numericInput(calculator, "balance", "Current balance", 38, updateCalculator)
	numericInput(calculator, "cost", "Upgrade cost", 103, updateCalculator)
	updateCalculator()
end

local function editor(parent, width)
	pageDescription(parent, width, "Write and save Luau drafts for this session.")
	local surface = addRow(parent, "Editor surface", 252, 2)
	surface.BackgroundColor3 = theme.deep
	surface.BackgroundTransparency = 0
	decorate(surface, 12, theme.border)
	local caption = label(surface, "Luau draft", 12, Enum.Font.GothamBold, theme.accent)
	position(caption, 12, 6, width - 24, 28)
	local lines = scroll(surface, "Draft scroll")
	position(lines, 7, 37, width - 14, 207)
	vertical(lines, 0)
	pad(lines, 6)

	local input = make("TextBox", lines, {
		Name = "Draft text",
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 14,
		TextColor3 = theme.ink,
		PlaceholderText = "-- Write a Luau draft",
		PlaceholderColor3 = theme.muted,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 194),
		Text = state.draft.text,
	})
	input:GetPropertyChangedSignal("Text"):Connect(function()
		state.draft.text = input.Text
	end)

	local commands = addRow(parent, "Draft actions", 44, 3)
	local statusRow = addRow(parent, "Draft status", 34, 4)
	local status = label(statusRow, state.draft.saved and "Draft snapshot saved; changes autosave." or "Draft changes save automatically.", 12, nil, theme.muted)
	status.TextWrapped = true
	status.TextTruncate = Enum.TextTruncate.None
	position(status, 0, 0, width, 34)
	local gap = 7
	local actionWidth = math.floor((width - gap * 2) / 3)
	local save = button(commands, "Save draft", "Save draft", function()
		state.draft.saved = input.Text
		status.Text = "Draft snapshot saved; changes autosave."
	end, true)
	local restore = button(commands, "Restore draft", "Restore", function()
		if state.draft.saved == nil then
			status.Text = "Save a draft before restoring."
			return
		end
		input.Text = state.draft.saved
		status.Text = "Saved draft restored."
	end)
	local selectText = button(commands, "Select draft text", "Select text", function()
		if input.Text == "" then
			status.Text = "Enter some text to select."
			return
		end
		input:CaptureFocus()
		input.CursorPosition = #input.Text + 1
		input.SelectionStart = 1
		status.Text = "Text selected. Use your device's Copy command."
	end)
	for index, control in ipairs({ save, restore, selectText }) do
		position(control, (actionWidth + gap) * (index - 1), 0, actionWidth, 44)
		control.TextSize = width < 255 and 11 or 13
	end
end

local function overview(parent, width, compact)
	featured(parent, width, compact)
	local browse = button(parent, "Browse games", "Browse games", function()
		state.page = "Game library"
		render(true)
	end, true)
	browse.Size = UDim2.fromOffset(132, 44)
	browse.LayoutOrder = 4
end

local function favorites(parent, width, columns)
	local results = addRow(parent, "Saved game profiles", 0, 1)
	results.AutomaticSize = Enum.AutomaticSize.Y
	cards(results, width, columns, true)
end

local function sunsetArtwork(parent)
	local art = decorate(frame(parent, "Sunset city", Color3.new(1, 1, 1)), 17, color("#945A84"))
	art.ClipsDescendants = true
	local sky = make("UIGradient", art, {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color("#21183D")),
			ColorSequenceKeypoint.new(0.48, color("#633B75")),
			ColorSequenceKeypoint.new(0.78, color("#CD6F88")),
			ColorSequenceKeypoint.new(1, color("#EE9F86")),
		}),
		Rotation = 90,
	})
	sky.Name = "Sunset gradient"

	local function round(name, fillColor, x, y, diameter, opacity)
		local disc = decorate(frame(art, name, color(fillColor)), 999)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.Position = UDim2.fromScale(x, y)
		disc.Size = UDim2.new(diameter, 0, diameter, 0)
		disc.BackgroundTransparency = 1 - opacity
		make("UIAspectRatioConstraint", disc, { AspectRatio = 1 })
		return disc
	end

	round("Sun haze", "#FFD2AA", 0.73, 0.51, 0.49, 0.12)
	local sun = round("Sun", "#FFFFFF", 0.73, 0.51, 0.38, 1)
	gradient(sun, color("#FFDAA8"), color("#EE8F8B"), 90)
	for _, star in ipairs({ { 0.12, 0.34 }, { 0.39, 0.28 }, { 0.56, 0.35 }, { 0.82, 0.20 }, { 0.92, 0.32 } }) do
		local spark = frame(art, "Sky light", color("#FFE4D1"))
		spark.Position = UDim2.fromScale(star[1], star[2])
		spark.Size = UDim2.fromOffset(2, 2)
		spark.BackgroundTransparency = 0.38
	end

	local water = frame(art, "Waterfront", Color3.new(1, 1, 1))
	water.Position = UDim2.fromScale(0, 0.73)
	water.Size = UDim2.fromScale(1, 0.28)
	gradient(water, color("#442948"), color("#211B37"), 90)
	local horizon = frame(art, "Horizon", color("#FFAC95"))
	horizon.Position = UDim2.fromScale(0, 0.73)
	horizon.Size = UDim2.new(1, 0, 0, 1)
	horizon.BackgroundTransparency = 0.45

	for index, building in ipairs({
		{ 0.02, 0.07, 0.13 }, { 0.10, 0.10, 0.22 }, { 0.21, 0.07, 0.16 },
		{ 0.29, 0.11, 0.29 }, { 0.41, 0.06, 0.19 }, { 0.48, 0.12, 0.13 },
		{ 0.61, 0.08, 0.22 }, { 0.70, 0.10, 0.29 }, { 0.81, 0.07, 0.17 },
		{ 0.89, 0.09, 0.24 },
	}) do
		local x, width, height = unpack(building)
		local tower = frame(art, "Building " .. index, color(index % 2 == 0 and "#31213D" or "#422A4C"))
		tower.Position = UDim2.fromScale(x, 0.73 - height)
		tower.Size = UDim2.fromScale(width, height)
		if index % 2 == 0 then
			local cap = frame(tower, "Roof", tower.BackgroundColor3)
			cap.Position = UDim2.fromScale(0.22, -0.13)
			cap.Size = UDim2.fromScale(0.56, 0.15)
		end
		for floor = 1, 3 do
			local window = frame(tower, "Window", color("#E9A28A"))
			window.Position = UDim2.fromScale(0.24 + (floor % 2) * 0.31, floor * 0.21)
			window.Size = UDim2.new(0.22, 0, 0, 2)
			window.BackgroundTransparency = 0.38
		end
	end

	for index = 1, 5 do
		local reflection = frame(art, "Light reflection", color("#F69E94"))
		reflection.AnchorPoint = Vector2.new(0.5, 0)
		reflection.Position = UDim2.fromScale(0.73 + (index % 2) * 0.05, 0.75 + index * 0.032)
		reflection.Size = UDim2.new(0.22 - index * 0.025, 0, 0, 1)
		reflection.BackgroundTransparency = 0.55 + index * 0.07
	end

	local mark = decorate(label(art, "Z", 19, Enum.Font.GothamBold, color("#341C41")), 8)
	mark.BackgroundTransparency = 0
	mark.BackgroundColor3 = color("#FFD0B5")
	mark.TextXAlignment = Enum.TextXAlignment.Center
	position(mark, 18, 17, 33, 33)
	local heading = label(art, "Zeroh Scripts", 32, Enum.Font.GothamBold, color("#FFF0E7"))
	heading.Position = UDim2.fromOffset(18, 57)
	heading.Size = UDim2.new(1, -36, 0, 42)
	return art, heading
end

local function createStartup(parent, onEnter)
	local startup = make("Frame", parent, {
		Name = "Startup", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		Active = true, ZIndex = 9, BorderSizePixel = 0,
	})
	local stage = scroll(startup, "Startup scroll")
	stage.AutomaticCanvasSize = Enum.AutomaticSize.None
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	local shell = decorate(frame(stage, "Startup glass panel", Color3.new(1, 1, 1)), 24, color("#AA809B"))
	shell.BackgroundTransparency = 0.16
	gradient(shell, color("#493349"), color("#182338"), 35)
	local art, artTitle = sunsetArtwork(shell)
	artTitle.Text = "ZEROH"
	local form = frame(shell, "Loading form")
	local eyebrow = label(form, "YOUR NEXT SESSION STARTS HERE", 10, Enum.Font.GothamBold, theme.accent)
	local title = label(form, "Set the atmosphere.", 28, Enum.Font.GothamBold)
	local subtitle = label(form, "Your scripts. Your space. One seamless hub.", 13, nil, theme.muted)
	subtitle.TextWrapped = true
	subtitle.TextTruncate = Enum.TextTruncate.None
	local status = label(form, "Preparing your workspace", 13, nil, theme.ink)
	local percent = label(form, "00%", 12, Enum.Font.GothamBold, theme.accent)
	percent.TextXAlignment = Enum.TextXAlignment.Right
	local track = decorate(frame(form, "Loading track", theme.deep), 999)
	track.ClipsDescendants = true
	local progress = decorate(frame(track, "Loading progress", Color3.new(1, 1, 1)), 999)
	progress.Size = UDim2.fromScale(0, 1)
	gradient(progress, color("#FFA990"), color("#B7A8FF"), 0)
	local sheen = frame(track, "Moving highlight", color("#FFFFFF"))
	sheen.BackgroundTransparency = 0.6
	sheen.Size = UDim2.fromScale(0.15, 1)
	local hint = label(form, "A moment to get everything in place.", 11, nil, theme.muted)
	hint.TextWrapped = true
	hint.TextTruncate = Enum.TextTruncate.None
	local dots = {}
	for i = 1, 3 do
		dots[i] = decorate(frame(form, "Loading dot " .. i, theme.accent), 999)
	end
	-- Animate position rather than scaling or flattening text into a texture.
	shell.Position = UDim2.fromOffset(0, 12)
	local entrance = tween(shell, 0.5, { Position = UDim2.fromOffset(0, 0) })
	local started = os.clock()
	local minimumSeconds = 5
	screen:SetAttribute("LoadingStarted", started)
	screen:SetAttribute("MinimumLoadingSeconds", minimumSeconds)
	screen:SetAttribute("LoadingState", "Loading")
	local pulse, fade
	pulse = RunService.Heartbeat:Connect(function()
		if not isCurrent() or not startup.Parent then
			pulse:Disconnect()
			return
		end
		local elapsed = os.clock() - started
		local fraction = math.clamp(elapsed / minimumSeconds, 0, 1)
		progress.Size = UDim2.fromScale(fraction, 1)
		percent.Text = string.format("%02d%%", math.floor(fraction * 100))
		sheen.Position = UDim2.fromScale((elapsed * 0.45) % 1.3 - 0.15, 0)
		for i, dot in ipairs(dots) do
			dot.BackgroundTransparency = 0.2 + 0.65 * (0.5 + 0.5 * math.sin(elapsed * 4 - i))
		end
		status.Text = fraction < 0.34 and "Preparing your workspace" or fraction < 0.7 and "Arranging your library" or "Finishing touches"
		if elapsed >= minimumSeconds and game:IsLoaded() then
			pulse:Disconnect()
			status.Text = "Everything is ready"
			screen:SetAttribute("LoadingElapsed", elapsed)
			screen:SetAttribute("LoadingState", "Transition")
			fade = tween(shell, 0.25, { Position = UDim2.fromOffset(0, -12) })
			fade.Completed:Once(function(playback)
				fade = nil
				if playback == Enum.PlaybackState.Completed and isCurrent() and startup.Parent then
					onEnter()
				end
			end)
		end
	end)
	local function stop()
		pulse:Disconnect()
		entrance:Cancel()
		if fade then
			fade:Cancel()
			fade = nil
		end
	end
	startup.Destroying:Connect(stop)
	local function fit()
		if not isCurrent() or not startup.Parent then
			return
		end
		local size = parent.AbsoluteSize
		if size.X < 250 or size.Y < 145 then return end
		local width = math.min(900, size.X - 24)
		local compact = width < 670
		local height = compact and 510 or 460
		stage.Size = UDim2.fromOffset(width, math.min(height, size.Y - 24))
		stage.CanvasSize = UDim2.fromOffset(0, height)
		shell.Size = UDim2.fromOffset(width, height)
		local artWidth = compact and width - 16 or math.floor(width * 0.53) - 8
		local artHeight = compact and 220 or height - 16
		position(art, 8, 8, artWidth, artHeight)
		local x = compact and 22 or artWidth + 32
		local y = compact and 251 or 104
		local w = width - x - 24
		position(form, x, y, w, 235)
		position(eyebrow, 0, 0, w, 20)
		position(title, 0, 30, w, 40)
		title.TextSize = compact and 24 or 28
		position(subtitle, 0, 77, w, 38)
		position(status, 0, 138, w - 48, 24)
		position(percent, w - 48, 138, 48, 24)
		position(track, 0, 176, w, 5)
		position(hint, 0, 195, w - 52, 32)
		for i, dot in ipairs(dots) do position(dot, w - 40 + (i - 1) * 14, 208, 5, 5) end
	end
	return startup, fit, stop
end

local previousWidth, previousHeight
local renderedPage
local pageTween
local visibilityVersion = 0
render = function(resetScroll)
	if not isCurrent() then
		return
	end
	local available = viewport.AbsoluteSize
	if available.X < 250 or available.Y < 145 then
		return
	end
	local width = math.min(1060, math.floor(available.X) - 24)
	local height = math.min(660, math.floor(available.Y) - 24)
	local compact = width < 750 or height < 385
	local headerHeight = compact and 60 or 74
	local sidebarWidth = 202
	local contentX = compact and 0 or sidebarWidth
	local inset = compact and 12 or 24
	local oldScroll = content.CanvasPosition
	previousWidth, previousHeight = available.X, available.Y

	panel.Size = UDim2.fromOffset(width, height)
	placeWindow(windowOffset)
	appearance()
	local contentWidth = width - contentX
	position(header, contentX, 0, contentWidth, headerHeight)
	position(menuButton, 10, 8, 44, 44)
	menuButton.Visible = compact
	local titleX = compact and 64 or inset
	local titleWidth = contentWidth - titleX - (compact and 60 or 76)
	position(dragHandle, titleX, 0, titleWidth, headerHeight)
	title.Size = UDim2.fromScale(1, 1)
	title.Text = state.page
	title.TextSize = compact and 21 or 27
	position(hide, contentWidth - (compact and 54 or 68), (headerHeight - 44) / 2, 44, 44)
	position(headerLine, contentX + inset, headerHeight, contentWidth - inset * 2, 1)

	if compactNavigation ~= compact then
		compactNavigation = compact
		setDrawer(false)
	end
	position(sidebar, 0, 0, sidebarWidth, height)
	position(brand, 15, 17, 38, 38)
	position(brandTitle, 63, 17, compact and 100 or 126, 38)
	brandTitle.Text = compact and "Zeroh Hub" or "Zeroh Script Hub"
	position(drawerClose, sidebarWidth - 46, 14, 44, 44)
	drawerClose.Visible = compact
	position(navLine, sidebarWidth - 1, 0, 1, height)
	local navHeight = math.max(1, height - 72 - (compact and 4 or 46))
	position(navigation, 0, 72, sidebarWidth - 2, navHeight)
	local channelY = math.max(428, navHeight - 48)
	navigation.CanvasSize = UDim2.fromOffset(0, channelY + 44)
	position(channel, 10, channelY, sidebarWidth - 22, 44)
	position(browseHeading, 22, 4, 135, 22)
	position(toolsHeading, 22, 176, 135, 22)
	position(shortcut, 22, height - 37, sidebarWidth - 44, 22)
	shortcut.Visible = not compact
	for index, item in ipairs(navItems) do
		local page = item[1]
		local control = buttons[page]
		local selected = page == state.page
		local rowY = index < 4 and 30 + (index - 1) * 46 or 202 + (index - 4) * 46
		position(control, 10, rowY, sidebarWidth - 22, 44)
		control:FindFirstChild("Selection").Visible = selected
		control:FindFirstChildOfClass("TextLabel").TextColor3 = selected and theme.accent or theme.ink
		for _, stroke in ipairs(control:FindFirstChild(item[2] .. " icon"):GetChildren()) do
			stroke.BackgroundColor3 = selected and theme.accent or theme.muted
		end
	end

	local contentTop = headerHeight + 1
	local pagePosition = UDim2.fromOffset(contentX, contentTop)
	if pageTween then pageTween:Cancel() end
	pageMotion.Position = pagePosition
	pageMotion.Size = UDim2.fromOffset(contentWidth, math.max(1, height - contentTop))
	content.Size = UDim2.fromScale(1, 1)
	local changingPage = renderedPage ~= state.page
	local innerWidth = contentWidth - inset * 2 - content.ScrollBarThickness
	local columns = innerWidth >= 540 and 2 or 1
	for _,connection in ipairs(basketballPageConnections) do connection:Disconnect() end
    table.clear(basketballPageConnections)
    basketballFeedback=nil
    content:ClearAllChildren()
	pad(content, inset)
	vertical(content, compact and 12 or 16)
	if state.page == "Game library" then
		library(content, innerWidth, columns)
	elseif state.page == "Overview" then
		overview(content, innerWidth, compact)
	elseif state.page == "Favorites" then
		favorites(content, innerWidth, columns)
	elseif state.page == "Snipe For Animals" then
        animalPage(content, innerWidth)
    elseif state.page == "Ragdoll Soccer" then
        soccerPage(content, innerWidth)
    elseif state.page == "Basketball Duels" then
        basketballPage(content, innerWidth)
	elseif state.page == "Universal" then
		universal(content, innerWidth)
	elseif state.page == "Mining tools" then
		miningTools(content, innerWidth)
	elseif state.page == "Throw Food Tools" then
		foodToolsPage(content, innerWidth)
	elseif state.page == "Editor" then
		editor(content, innerWidth)
	else
		settings(content, innerWidth)
	end
	content.CanvasPosition = resetScroll and Vector2.zero or oldScroll
	if changingPage then
		pageMotion.Position = pagePosition + UDim2.fromOffset(18, 0)
		pageTween = tween(pageMotion, 0.32, { Position = pagePosition })
	end
	renderedPage = state.page
	screen:SetAttribute("CurrentPage", state.page)
end

local startup, fitStartup, stopStartup
local resumeBasketball = false
setVisible = function(visible, keepPage)
	if not isCurrent() or startup then
		return
	end
	dragInput = nil
	if visible and not keepPage and not resumeBasketball and state.reopen ~= "Last page" then
		state.page = state.reopen
	end
	if visible then resumeBasketball=false else resumeBasketball=state.page=="Basketball Duels" end
	menu = nil
	setDrawer(false)
	closeDialog()
	screen:SetAttribute("Minimized", not visible)
	visibilityVersion += 1
	local version = visibilityVersion
	open.Visible = not visible
	if visible then
		panel.Visible = true
		hubScale.Scale = 0.96
		render(true)
		tween(hubScale, 0.42, { Scale = 1 })
	else
		tween(hubScale, 0.18, { Scale = 0.96 }).Completed:Once(function(playback)
			if playback == Enum.PlaybackState.Completed and isCurrent() and visibilityVersion == version then
				panel.Visible = false
			end
		end)
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = visible and (compactNavigation and menuButton or buttons[state.page]) or open
	end
end

local startupBackdrop = make("ScreenGui", playerGui, {
	Name = backdropName,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.None,
	ClipToDeviceSafeArea = false,
	SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
	DisplayOrder = screen.DisplayOrder - 1,
})
local wash = frame(startupBackdrop, "Sunset backdrop", Color3.new(1, 1, 1))
wash.Size = UDim2.fromScale(1, 1)
wash.BackgroundTransparency = 0.28
gradient(wash, color("#382343"), color("#10192C"), 32)

startup, fitStartup, stopStartup = createStartup(viewport, function()
	startup:Destroy()
	startup = nil
	tween(wash, 0.6, { BackgroundTransparency = 1 }).Completed:Once(function() startupBackdrop:Destroy() end)
	screen:SetAttribute("LoadingState", "Ready")
	setVisible(true)
end)

dragHandle.InputBegan:Connect(function(input)
	if dragInput or not isCurrent() or not panel.Visible or open.Visible or overlay.Visible or drawerOpen then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		dragOrigin = windowOffset
	end
end)

local dragMoveConnection = UserInputService.InputChanged:Connect(function(input)
	if not dragInput or not isCurrent() then
		return
	end
	local mouseDrag = dragInput.UserInputType == Enum.UserInputType.MouseButton1
	if (mouseDrag and input.UserInputType == Enum.UserInputType.MouseMovement) or (not mouseDrag and input == dragInput) then
		local pointer = Vector2.new(input.Position.X, input.Position.Y)
		placeWindow(dragOrigin + pointer - dragStart)
	end
end)
local dragEndConnection = UserInputService.InputEnded:Connect(function(input)
	if dragInput and (input == dragInput or (
		dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
	)) then
		dragInput = nil
	end
end)
local dragFocusConnection = UserInputService.WindowFocusReleased:Connect(function()
	dragInput = nil
end)

local shortcutConnection = UserInputService.InputBegan:Connect(function(input, handled)
	if not isCurrent() or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setVisible(not panel.Visible)
    elseif handled then
        return
	elseif input.KeyCode == Enum.KeyCode.Escape and overlay.Visible then
		closeDialog()
	elseif input.KeyCode == Enum.KeyCode.Escape and drawerOpen then
		setDrawer(false)
	end
end)

-- Poll only the small preference snapshot, never live instances, stats or hooks.
local function captureSettings()
	if basketballControl then
		for key in pairs(basketballPreferences) do
			local value = basketballControl[key]
			if type(value) == type(basketballPreferences[key]) then basketballPreferences[key] = value end
		end
	end
	return {
		version = 1, userId = player.UserId,
		hub = copySettings(state),
		window = { x = windowOffset.X, y = windowOffset.Y },
		basketball = copySettings(basketballPreferences),
        soccer = copySettings(soccerPreferences),
        animals = copySettings(animalPreferences),
		food = copySettings(foodTools.enabled),
		mining = copySettings(miningInputs),
	}
end
local lastSavedSettings
local lastGoodSettingsText
if restoredSettings.version == 1 then
	local ok, text = pcall(settingsService.JSONEncode, settingsService, restoredSettings)
	if ok then lastGoodSettingsText = text end
end
local nextSettingsWrite = 0
local settingsWarningShown = false
flushSettings = function()
	local snapshot = captureSettings()
	settingsEnvironment[settingsCacheKey] = copySettings(snapshot)
	if not settingsCanWrite or equalSettings(snapshot, lastSavedSettings) then return end
	local encoded, text = pcall(settingsService.JSONEncode, settingsService, snapshot)
	local ok, message = false, text
	if encoded then
		-- Preserve the previous successful save for recovery from a damaged file.
		if lastGoodSettingsText then pcall(writefile, settingsPath .. ".bak", lastGoodSettingsText) end
		ok, message = pcall(writefile, settingsPath, text)
	end
	if ok then
		lastSavedSettings = snapshot
		lastGoodSettingsText = text
		settingsStatus = "All settings saved automatically"
		nextSettingsWrite = os.clock() + 0.75
	else
		settingsStatus = "Saved for this session; file save failed (retrying)"
		nextSettingsWrite = os.clock() + 5
		if not settingsWarningShown then
			settingsWarningShown = true
			warn("ZeroH settings could not be written: " .. tostring(message))
		end
	end
	screen:SetAttribute("SettingsSaveStatus", settingsStatus)
end
local settingsElapsed = 0
local settingsHeartbeat = RunService.Heartbeat:Connect(function(dt)
	settingsElapsed += dt
	if settingsElapsed < 0.25 then return end
	settingsElapsed = 0
	if not isCurrent() then return end
	-- Cache immediately; coalesce slider/typing changes into bounded disk writes.
	settingsEnvironment[settingsCacheKey] = captureSettings()
	if os.clock() >= nextSettingsWrite then flushSettings() end
end)
local settingsTeleport = player.OnTeleport:Connect(function()
	flushSettings()
end)
screen:SetAttribute("SettingsSaveStatus", settingsStatus)

screen.Destroying:Connect(function()
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
    settingsHeartbeat:Disconnect()
    settingsTeleport:Disconnect()
    basketballHeartbeat:Disconnect()
    for _,connection in ipairs(basketballPageConnections) do connection:Disconnect() end
    if soccerControl then soccerControl.cleanup(); soccerControl=nil end
    if basketballControl then basketballControl.cleanup() end
	shortcutConnection:Disconnect()
	dragMoveConnection:Disconnect()
	dragEndConnection:Disconnect()
	dragFocusConnection:Disconnect()
	stopStartup()
	if startupBackdrop.Parent then
		startupBackdrop:Destroy()
	end
end)
viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if not isCurrent() then
		return
	end
	if startup then
		fitStartup()
	end
	if viewport.AbsoluteSize.X ~= previousWidth or viewport.AbsoluteSize.Y ~= previousHeight then
		dragInput = nil
		closeDialog()
		render(false)
	end
end)
task.defer(fitStartup)
task.defer(render, true)

if currentOutsideCatalog then
	task.defer(function()
		local ok, place = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfoAsync(currentProfile.placeId, Enum.InfoType.Asset)
		end)
		if not ok or not isCurrent() or type(place.Name) ~= "string" or place.Name == "" then
			return
		end
		currentProfile.name = place.Name
		if (state.page == "Game library" or state.page == "Favorites") and not UserInputService:GetFocusedTextBox() then
			render(false)
		end
	end)
end

return {
    OpenAnimals = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then openAnimalTools(true) end
        end)
    end,
    OpenSoccer = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then openSoccerTools(true) end
        end)
    end,
    OpenBasketball = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then
                local ok,message=pcall(openBasketballTools,false)
                if not ok then dialog("Basketball Duels","Could not load controls.",tostring(message)) end
            end
        end)
    end,
}
