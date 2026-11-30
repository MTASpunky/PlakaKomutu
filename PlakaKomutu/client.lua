local plateTexture = nil
local showPlates = false
local screenWidth, screenHeight = guiGetScreenSize()

-- Plaka ayarları
local MAX_DISTANCE = 50 -- Maximum görüş mesafesi (metre)
local BASE_WIDTH = 80   -- Temel plaka genişliği
local BASE_HEIGHT = 20  -- Temel plaka yüksekliği

-- Plaka şablonunu yükle
function loadPlateTexture()
    plateTexture = dxCreateTexture("plaka.png", "argb", true, "clamp")
    if not plateTexture then
        outputChatBox("[PLAKA] plaka.png şablonu yüklenemedi!", 255, 0, 0)
        return false
    end
    return true
end

-- Tüm araç plakalarını render et
function renderAllPlates()
    if not showPlates or not plateTexture then return end
    
    local cameraX, cameraY, cameraZ = getCameraMatrix()
    local vehicles = getElementsByType("vehicle")
    
    for _, vehicle in ipairs(vehicles) do
        if isElement(vehicle) and isElementOnScreen(vehicle) then
            renderVehiclePlate(vehicle, cameraX, cameraY, cameraZ)
        end
    end
end

-- Tek bir aracın plakasını render et
function renderVehiclePlate(vehicle, camX, camY, camZ)
    local plateText = getVehiclePlateText(vehicle)
    if not plateText or plateText == "" then return end
    
    -- Aracın pozisyonu
    local vehX, vehY, vehZ = getElementPosition(vehicle)
    
    -- Kameraya olan uzaklık
    local distance = getDistanceBetweenPoints3D(camX, camY, camZ, vehX, vehY, vehZ)
    if distance > MAX_DISTANCE then return end
    
    -- Uzaklığa göre ölçeklendirme (uzak araçlar için küçük plakalar)
    local scale = 1 - (distance / MAX_DISTANCE) * 0.7
    scale = math.max(0.3, scale) -- Minimum ölçek
    
    local width = BASE_WIDTH * scale
    local height = BASE_HEIGHT * scale
    
    -- Plaka pozisyonu (aracın üstü)
    local plateZ = vehZ + 1.0 * scale -- Ölçeğe göre yükseklik
    local sx, sy = getScreenFromWorldPosition(vehX, vehY, plateZ)
    
    if sx and sy then
        -- Plaka şablonunu çiz
        dxDrawImage(sx - width/2, sy - height/2, width, height, plateTexture)
        
        -- Yazı boyutunu ölçeğe göre ayarla
        local fontSize = 0.8 * scale
        fontSize = math.max(0.5, fontSize) -- Minimum yazı boyutu
        
        -- Plaka metnini çiz (siyah, ortalanmış)
        dxDrawText(plateText, 
                  sx - width/2, sy - height/2, 
                  sx + width/2, sy + height/2, 
                  tocolor(0, 0, 0, 255), 
                  fontSize, "default-bold", "center", "center", 
                  false, false, false, true)
    end
end

-- /plaka komutu
function togglePlates()
    showPlates = not showPlates
    
    if showPlates then
        addEventHandler("onClientRender", root, renderAllPlates)
        outputChatBox("[PLAKA] Tüm araç plakaları gösteriliyor.", 0, 255, 0)
    else
        removeEventHandler("onClientRender", root, renderAllPlates)
        outputChatBox("[PLAKA] Plaka gösterimi kapatıldı.", 255, 0, 0)
    end
end
addCommandHandler("plaka", togglePlates)

-- Resource başladığında
addEventHandler("onClientResourceStart", resourceRoot, function()
    if loadPlateTexture() then
        outputChatBox("[PLAKA] Sistem hazır! /plaka komutu ile plakaları gösterip gizleyebilirsiniz.", 0, 255, 0)
    else
        outputChatBox("[PLAKA] Hata: plaka.png yüklenemedi!", 255, 0, 0)
    end
end)

-- Resource durdurulduğunda
addEventHandler("onClientResourceStop", resourceRoot, function()
    if isElement(plateTexture) then
        destroyElement(plateTexture)
    end
    removeEventHandler("onClientRender", root, renderAllPlates)
end)