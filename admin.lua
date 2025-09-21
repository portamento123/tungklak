-- PublicPrank_Client_GUI (loadstring)
loadstring([[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local EVENT_NAME = "PublicPrankEvent"
local OPT_NAME = "PublicPrankOptOut"

local remote = ReplicatedStorage:WaitForChild(EVENT_NAME, 10)
local optRemote = ReplicatedStorage:WaitForChild(OPT_NAME, 10)

-- create simple GUI in PlayerGui
local existing = LocalPlayer:FindFirstChildOfClass("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("PublicPrankPanel")
if existing then existing:Destroy() end

local screenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
screenGui.Name = "PublicPrankPanel"

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0,360,0,240)
frame.Position = UDim2.new(0,12,0,80)
frame.BackgroundColor3 = Color3.fromRGB(245,245,245)
frame.BorderSizePixel = 0

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,28)
title.Position = UDim2.new(0,0,0,0)
title.Text = "Public Prank"
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextScaled = true

local targetBox = Instance.new("TextBox", frame)
targetBox.Size = UDim2.new(0.95,0,0,28)
targetBox.Position = UDim2.new(0.025,0,0,36)
targetBox.PlaceholderText = "Masukkan nama pemain atau userId"
targetBox.ClearTextOnFocus = false

local prankBox = Instance.new("TextBox", frame)
prankBox.Size = UDim2.new(0.95,0,0,28)
prankBox.Position = UDim2.new(0.025,0,0,72)
prankBox.PlaceholderText = "Tipe prank: jail / dance / outfit"

local durBox = Instance.new("TextBox", frame)
durBox.Size = UDim2.new(0.95,0,0,28)
durBox.Position = UDim2.new(0.025,0,0,108)
durBox.PlaceholderText = "Durasi (detik, optional)"

local sendBtn = Instance.new("TextButton", frame)
sendBtn.Size = UDim2.new(0.95,0,0,36)
sendBtn.Position = UDim2.new(0.025,0,0,148)
sendBtn.Text = "KIRIM PRANK (Show to All)"
sendBtn.BackgroundColor3 = Color3.fromRGB(80,160,70)
sendBtn.TextColor3 = Color3.fromRGB(255,255,255)

local info = Instance.new("TextLabel", frame)
info.Size = UDim2.new(0.95,0,0,18)
info.Position = UDim2.new(0.025,0,0,192)
info.Text = "Note: target bisa opt-out. Gunakan sopan."
info.BackgroundTransparency = 1
info.TextScaled = true

-- opt-out toggle area (so players can opt-out)
local optFrame = Instance.new("Frame", screenGui)
optFrame.Size = UDim2.new(0,200,0,54)
optFrame.Position = UDim2.new(1,-220,0,80)
optFrame.BackgroundColor3 = Color3.fromRGB(240,240,240)
optFrame.BorderSizePixel = 0

local optLabel = Instance.new("TextLabel", optFrame)
optLabel.Size = UDim2.new(1,0,0,24)
optLabel.Position = UDim2.new(0,0,0,0)
optLabel.Text = "Prank Opt-Out"
optLabel.BackgroundTransparency = 1
optLabel.TextScaled = true

local optBtn = Instance.new("TextButton", optFrame)
optBtn.Size = UDim2.new(0.95,0,0,26)
optBtn.Position = UDim2.new(0.025,0,0,26)
optBtn.Text = "Toggle Opt-Out"
optBtn.BackgroundColor3 = Color3.fromRGB(200,80,80)
optBtn.TextColor3 = Color3.new(1,1,1)

local function sendPrank(identifier, prank, duration)
    -- confirm locally
    local ok = true
    if ok then
        local suc, err = pcall(function()
            remote:FireServer(identifier, prank, duration)
        end)
        if suc then
            info.Text = "Prank request dikirim: "..tostring(prank).." -> "..tostring(identifier)
        else
            info.Text = "Gagal mengirim: "..tostring(err)
        end
    end
end

sendBtn.MouseButton1Click:Connect(function()
    local t = targetBox.Text
    if not t or t == "" then info.Text = "Isi target dulu"; return end
    local prank = (prankBox.Text or ""):lower()
    if prank ~= "jail" and prank ~= "dance" and prank ~= "outfit" then info.Text = "Tipe prank invalid"; return end
    local dur = tonumber(durBox.Text)
    local ident = tonumber(t) or t
    -- simple local confirm
    local confirm = true
    if confirm then sendPrank(ident, prank, dur) end
end)

optBtn.MouseButton1Click:Connect(function()
    local enabled = false
    -- send toggle to server (server will set/unset optOut)
    -- we cannot know current status here, so toggle: first try enabling
    local suc, err = pcall(function() optRemote:FireServer(true) end)
    if suc then
        -- show message: user opted out (to re-enable, press again and we send false)
        info.Text = "Anda sekarang opt-out (tidak menerima prank dari orang lain). Tekan lagi untuk disable opt-out."
        -- change button to allow revert
        optBtn.Text = "Disable Opt-Out"
        -- next click will disable (we rebind)
        optBtn.MouseButton1Click:Connect(function()
            local ok2, er2 = pcall(function() optRemote:FireServer(false) end)
            if ok2 then
                info.Text = "Opt-out dimatikan."
                optBtn.Text = "Toggle Opt-Out"
            else
                info.Text = "Gagal: "..tostring(er2)
            end
        end)
    else
        info.Text = "Gagal opt-out: "..tostring(err)
    end
end)
]])()
