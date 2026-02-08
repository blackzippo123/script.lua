--[[
    RUFOCHECK v4.0 - BLOX STRIKE FORCE EDITION
    Özellikler: Force Hitbox (Asla küçülmez), Live Distance, Smart Team Colors
    Oyun: Blox Strike
    Hazırlayan: Gemini
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- AYARLAR
local Settings = {
    MenuOpen = true,
    ESP = {
        Enabled = true,
        Box = true,
        Text = true,      
        Charms = true,    
    },
    Hitbox = {
        Enabled = true,
        Size = 5,         -- SABİT BOYUT 5
        Transparency = 0.6
    },
    Colors = {
        Enemy = Color3.fromRGB(170, 0, 255),   -- KOYU MOR (Düşman)
        Team = Color3.fromRGB(0, 255, 0),      -- YEŞİL (Dost)
        Neutral = Color3.fromRGB(255, 255, 255)
    }
}

-- GÜVENLİ GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RufoBloxV4"
if pcall(function() ScreenGui.Parent = CoreGui end) then else ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
MainFrame.BorderColor3 = Color3.fromRGB(0, 170, 255)
MainFrame.BorderSizePixel = 2
MainFrame.Position = UDim2.new(0.1, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 230, 0, 250)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = Settings.MenuOpen

-- Başlık
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Font = Enum.Font.GothamBlack
Title.Text = "RUFOCHECK v4 (FORCE)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14

-- Scroll
local Container = Instance.new("ScrollingFrame")
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 0, 0, 35)
Container.Size = UDim2.new(1, 0, 1, -35)
Container.ScrollBarThickness = 3

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = Container
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Buton Fonksiyonu
local function CreateButton(text, category, setting)
    local Btn = Instance.new("TextButton")
    Btn.Parent = Container
    Btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    Btn.BorderColor3 = Color3.fromRGB(60, 60, 60)
    Btn.Size = UDim2.new(1, -10, 0, 35)
    Btn.Font = Enum.Font.GothamBold
    Btn.Text = text .. ": AÇIK"
    Btn.TextColor3 = Color3.fromRGB(0, 255, 100)
    Btn.TextSize = 13

    if not Settings[category][setting] then
        Btn.Text = text .. ": KAPALI"
        Btn.TextColor3 = Color3.fromRGB(255, 50, 50)
    end

    Btn.MouseButton1Click:Connect(function()
        Settings[category][setting] = not Settings[category][setting]
        if Settings[category][setting] then
            Btn.Text = text .. ": AÇIK"
            Btn.TextColor3 = Color3.fromRGB(0, 255, 100)
        else
            Btn.Text = text .. ": KAPALI"
            Btn.TextColor3 = Color3.fromRGB(255, 50, 50)
        end
    end)
end

CreateButton("ESP Aktif", "ESP", "Enabled")
CreateButton("Charms (Mor/Yeşil)", "ESP", "Charms")
CreateButton("Kutu & Bilgi", "ESP", "Box")
local Spacer = Instance.new("Frame", Container); Spacer.Size = UDim2.new(1,0,0,10); Spacer.BackgroundTransparency = 1
CreateButton("Force Hitbox (Kafa: 5)", "Hitbox", "Enabled")

-- Menü Tuşu
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftAlt then
        Settings.MenuOpen = not Settings.MenuOpen
        MainFrame.Visible = Settings.MenuOpen
    end
end)

--------------------------------------------------------------------------------
-- GÜÇLENDİRİLMİŞ MANTIK (HEARTBEAT LOOP)
--------------------------------------------------------------------------------

local function GetTargetColor(player)
    if player == LocalPlayer then return Settings.Colors.Neutral end
    -- Blox Strike için TeamColor kontrolü daha sağlıklıdır
    if player.TeamColor == LocalPlayer.TeamColor then
        return Settings.Colors.Team -- Yeşil
    else
        return Settings.Colors.Enemy -- Mor
    end
end

-- Bu döngü fizik motoruyla birlikte çalışır (En hızlı döngü)
RunService.Heartbeat:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local head = char:FindFirstChild("Head")
            local root = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChild("Humanoid")

            -- Karakter canlı mı kontrol et
            if head and root and hum and hum.Health > 0 then
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local dist = 0
                if myRoot then
                    dist = math.floor((myRoot.Position - root.Position).Magnitude)
                end
                
                local teamColor = GetTargetColor(player)
                local isEnemy = (teamColor == Settings.Colors.Enemy)

                -- ============================
                -- 1. HITBOX (ZORLA BÜYÜTME)
                -- ============================
                if Settings.Hitbox.Enabled and isEnemy then
                    -- Oyun küçültmeye çalışsa bile biz burada zorla 5 yapıyoruz
                    head.Size = Vector3.new(Settings.Hitbox.Size, Settings.Hitbox.Size, Settings.Hitbox.Size)
                    head.Transparency = Settings.Hitbox.Transparency
                    head.CanCollide = false
                elseif not Settings.Hitbox.Enabled or not isEnemy then
                    -- Kapalıysa veya takımsa normal boyut (1.2 standarttır)
                    head.Size = Vector3.new(1.2, 1.2, 1.2)
                    head.Transparency = 0
                    head.CanCollide = true
                end

                -- ============================
                -- 2. ESP GÖRSELLEŞTİRME
                -- ============================
                if Settings.ESP.Enabled then
                    -- Highlight (Charms)
                    local hl = char:FindFirstChild("RufoCharms")
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "RufoCharms"
                        hl.Parent = char
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    end

                    if Settings.ESP.Charms then
                        hl.Enabled = true
                        hl.FillColor = teamColor
                        hl.OutlineColor = Color3.fromRGB(255,255,255)
                        hl.FillTransparency = 0.5
                    else
                        hl.Enabled = false
                    end

                    -- BillboardGui (Text & Box)
                    local bg = root:FindFirstChild("RufoInfo")
                    if not bg then
                        bg = Instance.new("BillboardGui")
                        bg.Name = "RufoInfo"
                        bg.Adornee = root
                        bg.Size = UDim2.new(0, 200, 0, 50)
                        bg.StudsOffset = Vector3.new(0, 4, 0)
                        bg.AlwaysOnTop = true
                        bg.Parent = root
                        
                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "InfoLabel"
                        lbl.Parent = bg
                        lbl.BackgroundTransparency = 1
                        lbl.Size = UDim2.new(1,0,1,0)
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 12
                        lbl.TextStrokeTransparency = 0
                    end
                    
                    local txtLbl = bg:FindFirstChild("InfoLabel")
                    if txtLbl then
                        if Settings.ESP.Box then -- Box ve Text aynı butonda
                            txtLbl.Visible = true
                            txtLbl.TextColor3 = teamColor
                            -- MESAFE BURADA HER KAREDE GÜNCELLENİR:
                            txtLbl.Text = string.format("%s\n[ %d ]\n%d m", player.Name, math.floor(hum.Health), dist)
                            txtLbl.BorderSizePixel = 1
                            txtLbl.BorderColor3 = teamColor
                        else
                            txtLbl.Visible = false
                        end
                    end
                else
                    -- ESP Kapalıysa Temizle
                    if char:FindFirstChild("RufoCharms") then char.RufoCharms:Destroy() end
                    if root:FindFirstChild("RufoInfo") then root.RufoInfo:Destroy() end
                end
            end
        end
    end
end)

-- Açılış Mesajı
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Rufocheck v4.0 FORCE";
    Text = "Blox Strike için Hazır!";
    Duration = 3;
})
