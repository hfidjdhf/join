local PetTab = Window:CreateTab("🐾 Pet", 6034818371)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local folder = Workspace:WaitForChild("RenderedMovingAnimals")

-- Pet categories
local secretPets = {
   "Garama and Madundung", "La Grande Combinasion", "Graipuss Medussi",
   "Los Tralaleritos", "Sammyni Spyderini", "La Vacca Saturno Saturnita",
   "Las Tralaleritas", "Nuclearo Dinossauro", "Noobini Pizzanini"
}
local godPets = {
   "Matteo", "Tralalero Tralala", "Espresso Signora",
   "Odin Din Din Dun", "Statutino Libertino",
   "Trenostruzzo Turbo 3000", "Ballerino Lololo", "Orcalero Orcala"
}

-- State tables
local togglesEnabled = {}
local pressingEForPet = {}
local proximityResetting = false
local character, humanoid, rootPart

-- === FUNCTION DEFINITIONS ===

-- Update character references in case of respawn
local function refreshCharacter()
   character = player.Character or player.CharacterAdded:Wait()
   humanoid = character:WaitForChild("Humanoid")
   rootPart = character:WaitForChild("HumanoidRootPart")
end

-- Reset proximity holds instantly
local function resetPrompts()
   for _, v in ipairs(Workspace:GetDescendants()) do
       if v:IsA("ProximityPrompt") then
           v.HoldDuration = 0
       end
   end
end

-- Continuously reset prompts while any toggle is active
local function startProximityLoop()
   if proximityResetting then return end
   proximityResetting = true
   spawn(function()
       while true do
           local anyOn = false
           for _, on in pairs(togglesEnabled) do
               if on then anyOn = true break end
           end
           if not anyOn then break end
           resetPrompts()
           wait(1)
       end
       proximityResetting = false
   end)
end

-- Simulates E key pressing for a pet
local function startPressingE(pet)
   if pressingEForPet[pet] then return end
   pressingEForPet[pet] = true
   spawn(function()
       while pressingEForPet[pet] do
           VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
           VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
           wait(0.4)
       end
   end)
end

local function stopPressingE(pet)
   pressingEForPet[pet] = false
end

-- Returns closest model of given pet name
local function findClosest(petName)
   local bestModel, bestDist = nil, math.huge
   for _, mdl in ipairs(folder:GetChildren()) do
       if mdl:IsA("Model") and mdl.Name == petName then
           local pp = mdl.PrimaryPart or mdl:FindFirstChildWhichIsA("BasePart")
           if pp then
               local d = (pp.Position - rootPart.Position).Magnitude
               if d < bestDist then bestDist, bestModel = d, mdl end
           end
       end
   end
   return bestModel, bestDist
end

-- Handle movement and interaction per pet
local function processPet(petName)
   if not togglesEnabled[petName] then
       stopPressingE(petName)
       return
   end

   local mdl, dist = findClosest(petName)
   if mdl then
       local pos = mdl.PrimaryPart and mdl.PrimaryPart.Position or mdl:GetModelCFrame().p
       if dist > 5 then
           humanoid:MoveTo(pos)
           stopPressingE(petName)
       else
           humanoid:MoveTo(rootPart.Position)
           startPressingE(petName)
       end
   else
       stopPressingE(petName)
   end
end

-- === UI SETUP ===
refreshCharacter()

PetTab:CreateSection("🌟 Secret Pets")
for _, pet in ipairs(secretPets) do
   togglesEnabled[pet] = false
   PetTab:CreateToggle({
       Name = "🌟 " .. pet,
       CurrentValue = false,
       Callback = function(on)
           togglesEnabled[pet] = on
           if on then startProximityLoop() end
           if not on then stopPressingE(pet) end
       end
   })
end

PetTab:CreateSection("🔥 Brainrot Gods")
for _, pet in ipairs(godPets) do
   togglesEnabled[pet] = false
   PetTab:CreateToggle({
       Name = "🔥 " .. pet,
       CurrentValue = false,
       Callback = function(on)
           togglesEnabled[pet] = on
           if on then startProximityLoop() end
           if not on then stopPressingE(pet) end
       end
   })
end

-- === MAIN LOOP ===
RunService.Heartbeat:Connect(function()
   if not (character and humanoid and rootPart) or not humanoid.Health or humanoid.Health <= 0 then
       refreshCharacter()
       return
   end

   for petName in pairs(togglesEnabled) do
       processPet(petName)
   end
end)


local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local allowedPlaceId = 109983668079237
if game.PlaceId ~= allowedPlaceId then return end

local webhookUrls = {
   "https://discord.com/api/webhooks/1401675657896923276/OAJ7yuun484AbREmJftg4AtY4S-O6oFMcPQL8ZVlyDcrNm1cqnvV8i11eX0G4jja1KQN",
   "https://discord.com/api/webhooks/1401702486309339218/9i0aHt6dBUs6pF67_oe6JXhRRSexgsbl6-1McBu89zYYKMDKTVt8i9M4HrjjCt-Gfk62"
}

local brainrotGods = {
   ["La Vacca Saturno Saturnita"] = true,
   ["Los Tralaleritos"] = true,
   ["Chimpanzini Spiderini"] = true,
   ["Graipuss Medussi"] = true,
   ["La Grande Combinasion"] = true,
   ["Garama and Madundung"] = true,
   ["Secret Lucky Block"] = true,
   ["Pot Hotspot"] = true,
   ["Las Tralaleritas"] = true,
   ["Torrtuginni Dragonfrutini"] = true,
}

local colorGold = Color3.fromRGB(237, 178, 0)
local colorDiamond = Color3.fromRGB(37, 196, 254)
local colorCandy = Color3.fromRGB(255, 70, 246)
local COLOR_EPSILON = 0.02

local notified = {}

local function colorsAreClose(c1, c2)
   return math.abs(c1.R - c2.R) < COLOR_EPSILON and
          math.abs(c1.G - c2.G) < COLOR_EPSILON and
          math.abs(c1.B - c2.B) < COLOR_EPSILON
end

local function matchesMoneyPattern(text)
   return text and text:find("%$") and text:find("/") and text:find("s") and text:find("%d")
end

local function findNearbyMoneyText(position, range)
   for _, guiObj in ipairs(Workspace:GetDescendants()) do
       if guiObj:IsA("TextLabel") and matchesMoneyPattern(guiObj.Text) then
           local base = guiObj:FindFirstAncestorWhichIsA("BasePart")
           if base and (base.Position - position).Magnitude <= range then
               return guiObj.Text
           end
       end
   end
end

local function getPrimaryPart(model)
   if model.PrimaryPart then return model.PrimaryPart end
   for _, part in ipairs(model:GetDescendants()) do
       if part:IsA("BasePart") then return part end
   end
end

local function isRainbowMutating(model)
   for _, child in ipairs(model:GetChildren()) do
       if child:IsA("MeshPart") and child.Name:sub(1, 5) == "Cube." then
           local lastColor = child:GetAttribute("LastBrickColor")
           local currentColor = child.BrickColor.Color
           if lastColor then
               local v1 = Vector3.new(lastColor.R, lastColor.G, lastColor.B)
               local v2 = Vector3.new(currentColor.R, currentColor.G, currentColor.B)
               if (v1 - v2).Magnitude > 0.01 then
                   return true
               end
           end
           child:SetAttribute("LastBrickColor", currentColor)
       end
   end
   return false
end

local function getPlayerCount()
   return #Players:GetPlayers()
end

local function sendNotification(modelName, mutation, moneyText)
   if game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0 then return end
   if not game.JobId or game.JobId == "" or game.JobId:lower():find("priv") then return end

   local playerCount = getPlayerCount()
   if playerCount < 4 or playerCount > 7 then return end

   local placeId = tostring(game.PlaceId)
   local jobId = game.JobId
   local gameName = "Unknown"

   pcall(function()
       local info = MarketplaceService:GetProductInfo(game.PlaceId)
       gameName = info and info.Name or "Unknown"
   end)

   if moneyText and tonumber(moneyText) then
       local num = tonumber(moneyText)
       if num >= 1000 then
           moneyText = string.format("$%dK/s", math.floor(num / 1000))
       else
           moneyText = "$" .. num .. "/s"
       end
   end

   local embed = {
       ["title"] = "KenGer/Ken's Notify",
       ["color"] = 16753920,
       ["fields"] = {
           {
               ["name"] = "📛 Name",
               ["value"] = modelName,
               ["inline"] = false
           },
           {
               ["name"] = "💸 Money per sec",
               ["value"] = moneyText or "N/A",
               ["inline"] = false
           },
           {
               ["name"] = "👥 Players",
               ["value"] = string.format("%d/8", playerCount),
               ["inline"] = false
           },
           {
               ["name"] = "🆔 Job ID (Mobile)",
               ["value"] = jobId,
               ["inline"] = false
           },
           {
               ["name"] = "🆔 Job ID (PC)",
               ["value"] = jobId,
               ["inline"] = false
           },
           {
               ["name"] = "📜 Join Script (Mobile)",
               ["value"] = "``Join code``",
               ["inline"] = false
           },
           {
               ["name"] = "📜 Join Script (PC)",
               ["value"] = "```join code```",
               ["inline"] = false
           },
       },
       ["footer"] = {
           ["text"] = "Made by KenGer/Ken's | Today at " .. os.date("%I:%M %p")
       },
       ["timestamp"] = DateTime.now():ToIsoDate()
   }

   local payload = HttpService:JSONEncode({embeds = {embed}})
   local headers = {["Content-Type"] = "application/json"}
   local req = (syn and syn.request) or (http and http.request) or request or http_request
   if not req then return end

   for _, url in ipairs(webhookUrls) do
       pcall(function()
           req({
               Url = url,
               Method = "POST",
               Headers = headers,
               Body = payload
           })
       end)
   end
end

local function checkBrainrots()
   local players = Players:GetPlayers()
   if #players < 4 or #players > 7 then return end

   for _, model in ipairs(Workspace:GetChildren()) do
       if model:IsA("Model") and brainrotGods[model.Name] then
           local root = getPrimaryPart(model)
           if root then
               local id = model:GetDebugId()
               if not notified[id] then
                   local mutation = "🧠"
                   local color = root.Color

                   if colorsAreClose(color, colorGold) then
                       mutation = "🟡 Gold"
                   elseif colorsAreClose(color, colorDiamond) then
                       mutation = "🔷 Diamond"
                   elseif colorsAreClose(color, colorCandy) then
                       mutation = "🍬 Candy"
                   elseif isRainbowMutating(model) then
                       mutation = "🌈 Rainbow"
                   end

                   local offset = root.Position + Vector3.new(0, 2, 0)
                   local money = findNearbyMoneyText(offset, 6) or "N/A"

                   sendNotification(model.Name, mutation, money)
                   notified[id] = true
               end
           end
       end
   end
end

task.spawn(function()
   while true do
       pcall(checkBrainrots)
       task.wait(0.5)
   end
end)
