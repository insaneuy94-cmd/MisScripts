local Modulo = {}

function Modulo.op(usuario)
    print("Iniciando MMV WAZIN para: " .. tostring(usuario))

    -- CONFIGURACIONES
    local ID_MUSICA = 1839246711
    local ID_SKYBOX = "rbxassetid://94922414175823"
    local ID_DECAL_SUELO = "rbxassetid://116123070394324"
    local ID_PARTICULAS = "rbxassetid://121489158549150"
    local SPAWN_POS = Vector3.new(18.836573, 417.802216, 146.699478)

    local sistemaActivo = false
    local rotando = false
    local particulasExageradas = false

    -- 1. Crear el ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MenuParticulasLocas"
    screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    screenGui.ResetOnSpawn = false

    -- 2. Marco Principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 180, 0, 230)
    mainFrame.Position = UDim2.new(0.5, -90, 0.5, -115)
    mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    mainFrame.Parent = screenGui
    Instance.new("UICorner").Parent = mainFrame

    local uiList = Instance.new("UIListLayout")
    uiList.Parent = mainFrame
    uiList.Padding = UDim.new(0, 8)
    uiList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    uiList.VerticalAlignment = Enum.VerticalAlignment.Center

    -- Función para crear botones
    local function crearBoton(texto, color)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 150, 0, 32)
        btn.Text = texto
        btn.BackgroundColor3 = color
        btn.TextColor3 = Color3.new(1,1,1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.Parent = mainFrame
        Instance.new("UICorner").Parent = btn
        return btn
    end

    -- 3. Botones
    local musicBtn = crearBoton("MÚSICA", Color3.fromRGB(40, 40, 40))
    local skyBtn = crearBoton("SKYBOX 360°", Color3.fromRGB(70, 0, 130))
    local partBtn = crearBoton("PARTÍCULAS EXAGERADAS", Color3.fromRGB(200, 0, 100))
    local mapBtn = crearBoton("BORRAR Y RAMPA", Color3.fromRGB(150, 0, 0))

    -- 4. Lógica de Música
    local sound = Instance.new("Sound", game.Workspace)
    sound.SoundId = "rbxassetid://" .. ID_MUSICA
    sound.Looped = true

    musicBtn.MouseButton1Click:Connect(function()
        if sound.IsPlaying then
            sound:Stop()
            musicBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        else
            sound:Play()
            musicBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
        end
    end)

    -- 5. Lógica de Skybox
    skyBtn.MouseButton1Click:Connect(function()
        local lighting = game:GetService("Lighting")
        rotando = not rotando
        for _, obj in pairs(lighting:GetChildren()) do if obj:IsA("Sky") then obj:Destroy() end end
        local newSky = Instance.new("Sky")
        newSky.SkyboxBk = ID_SKYBOX; newSky.SkyboxDn = ID_SKYBOX; newSky.SkyboxFt = ID_SKYBOX
        newSky.SkyboxLf = ID_SKYBOX; newSky.SkyboxRt = ID_SKYBOX; newSky.SkyboxUp = ID_SKYBOX
        newSky.Parent = lighting
        if rotando then
            skyBtn.Text = "GIRO: ON"
            task.spawn(function()
                local angulo = 0
                while rotando do
                    angulo = (angulo + 0.5) % 360
                    lighting.GeographicLatitude = angulo
                    lighting.ClockTime = (lighting.ClockTime + 0.01) % 24
                    task.wait(0.01)
                end
            end)
        else
            skyBtn.Text = "SKYBOX 360°"
        end
    end)

    -- 6. Lógica de PARTÍCULAS
    partBtn.MouseButton1Click:Connect(function()
        particulasExageradas = not particulasExageradas
        if particulasExageradas then
            partBtn.Text = "MODO: EXPLOSIÓN"
            partBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            local function darEfectoLoco(obj)
                if not obj:FindFirstChild("EfectoExagerado") then
                    local em = Instance.new("ParticleEmitter")
                    em.Name = "EfectoExagerado"
                    em.Texture = ID_PARTICULAS
                    em.Rate = 500
                    em.Speed = NumberRange.new(20, 50)
                    em.Lifetime = NumberRange.new(3, 5)
                    em.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 10)})
                    em.SpreadAngle = Vector2.new(360, 360)
                    em.Parent = obj
                end
            end
            for _, p in pairs(game.Players:GetPlayers()) do
                if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then darEfectoLoco(p.Character.HumanoidRootPart) end
            end
        else
            partBtn.Text = "PARTÍCULAS EXAGERADAS"
            partBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 100)
            for _, obj in pairs(game.Workspace:GetDescendants()) do
                if obj.Name == "EfectoExagerado" then obj:Destroy() end
            end
        end
    end)

    -- 7. Lógica de Rampa
    mapBtn.MouseButton1Click:Connect(function()
        sistemaActivo = true
        for _, obj in pairs(game.Workspace:GetChildren()) do
            if (obj:IsA("BasePart") or obj:IsA("Model")) and not game.Players:GetPlayerFromCharacter(obj) and obj.Name ~= "Terrain" and obj.Name ~= "Camera" then
                obj:Destroy()
            end
        end
        local rampa = Instance.new("Part")
        rampa.Name = "PlataformaDeslizante"
        rampa.Size = Vector3.new(800, 15, 1600)
        rampa.Material = Enum.Material.Slate; rampa.Color = Color3.fromRGB(45, 45, 45)
        rampa.Anchored = true; rampa.Parent = game.Workspace
        rampa.CFrame = CFrame.new(SPAWN_POS - Vector3.new(0, 25, 0)) * CFrame.Angles(math.rad(-25), 0, 0)
        local decal = Instance.new("Decal", rampa)
        decal.Texture = ID_DECAL_SUELO; decal.Face = Enum.NormalId.Top
        if game.Players.LocalPlayer.Character then game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(SPAWN_POS) end
        mapBtn.Text = "MAPA LISTO"
    end)

    -- Arrastrar Menú
    local UIS = game:GetService("UserInputService")
    local dragStart, startPos, dragging
    mainFrame.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = input.Position; startPos = mainFrame.Position end end)
    UIS.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then local delta = input.Position - dragStart; mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)
    UIS.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
end

return Modulo
