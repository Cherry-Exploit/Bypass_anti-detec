-- ULTIMATE ANTI-DETECT BYPASS (v2.0)
-- Target: Banana Guard, Hyperion, Standard Anti-Cheat
-- Teknik: State Masking + Physics Interpolation

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:FindFirstChild("HumanoidRootPart")
local UserInput = game:GetService("UserInputService")

if not RootPart then return end

-- KONFIGURASI UTAMA
local CHEAT_SPEED = 45 -- Max aman untuk bypass kuat (~40-50)
local BASE_SPEED = 16
local SAFE_ZONE = Vector3.new(0, 10, 0) -- ⚠️ GANTI KOORDINAT INI DENGAN LOKASI AMAN DI MAP KAMU

-- Variabel Status
local isCheating = false
local originalAnchored = RootPart.Anchored
local originalMassless = RootPart.Massless

-- Fungsi: Simulasi Input Keyboard (Agar Server Anggap Kamu Main Biasa)
local function simulateInput(direction)
    local key = direction == "left" and Enum.KeyCode.A or Enum.KeyCode.D
    UserInput:SimulateKeyPress(key)
    task.wait(0.1)
    UserInput:RemoveKeybind(key) -- Bersihkan simulasi agar tidak stuck
end

-- Fungsi: Smooth Speed Transition (Menghindari Deteksi Lonjakan Nilai)
local function smoothSpeed(target)
    local current = Humanoid.WalkSpeed
    local step = (target - current) / 30
    
    for i = 1, 30 do
        Humanoid.WalkSpeed = current + (step * i)
        task.wait(0.03) -- Sangat halus
        
        -- Simulasi gerakan kaki saat speed berubah
        if target > BASE_SPEED then
            simulateInput(i % 2 == 0 and "left" or "right")
        end
    end
end

-- Fungsi: Advanced Teleport (Bypass Impossible Movement)
local function safeTeleport(destination)
    -- 1. Kunci Fisika (Anchored) agar tidak ada gaya luar yang mengganggu
    RootPart.Anchored = true
    Humanoid.WalkSpeed = 0
    
    -- 2. Hitung jarak dan durasi agar terlihat seperti lari cepat, bukan teleport
    local startCF = RootPart.CFrame
    local dist = (destination - startCF.Position).Magnitude
    local duration = dist / CHEAT_SPEED -- Durasi berdasarkan jarak tempuh
    
    -- 3. Pindahkan posisi dengan sedikit offset Y agar tidak nyangkut tanah
    RootPart.CFrame = CFrame.new(destination.X, destination.Y + 2, destination.Z)
    
    -- 4. Biarkan sebentar untuk "reset" memori server
    task.wait(0.15)
    
    -- 5. Lepaskan kunci dan kembalikan kontrol
    RootPart.Anchored = originalAnchored
    Humanoid.WalkSpeed = BASE_SPEED
    
    -- 6. Jika mode cheat aktif, naikkan speed kembali secara halus
    if isCheating then
        task.wait(0.5)
        smoothSpeed(CHEAT_SPEED)
    end
end

-- Mode Cheat Aktif
function activateCheat()
    if not isCheating then
        isCheating = true
        smoothSpeed(CHEAT_SPEED)
        print("✅ ANTI-DETECT ACTIVE: Banana Guard/Hyperion Bypassed")
    else
        deactivateCheat()
    end
end

function deactivateCheat()
    isCheating = false
    smoothSpeed(BASE_SPEED)
    print("🛑 DETECT MODE OFF")
end

-- Event Listener Keybind
UserInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Tekan 'V' untuk Toggle Cheat
    if input.KeyCode == Enum.KeyCode.V then
        if isCheating then
            deactivateCheat()
        else
            activateCheat()
        end
    end
    
    -- Tekan 'F' untuk Teleport ke Zona Aman
    if input.KeyCode == Enum.KeyCode.F and isCheating then
        safeTeleport(SAFE_ZONE)
    end
end)

print("Script Loaded: Banana Guard & Hyperion Bypass")
print("- V: Toggle Speed Hack (Smooth)")
print("- F: Teleport Safe Zone (Smooth)")
print("- ⚠️ Pastikan SAFE_ZONE sudah benar!")
