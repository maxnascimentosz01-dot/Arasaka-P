-- teleportes.lua - Arasaka Premium tab file
    function Teleports:Init()
        Utils.PerfBegin("TELEPORTES_UI")
    local teleScroll = Instance.new("ScrollingFrame", tabTeleports)
    teleScroll.Size = UDim2.new(1, -20, 1, -10)
    teleScroll.Position = UDim2.new(0, 10, 0, 5)
    teleScroll.BackgroundTransparency = 1
    teleScroll.ScrollBarThickness = 4
    local teleLayout = Instance.new("UIListLayout", teleScroll)
    teleLayout.Padding = UDim.new(0, 6)
    teleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    teleLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        teleScroll.CanvasSize = UDim2.new(0, 0, 0, teleLayout.AbsoluteContentSize.Y + 20)
    end)
    local locations = {
        {"Ilha Principal", CFrame.new(16, 9, 133)},
        {"Muscle King Academia", nil, "Muscle King"},
        {"Legends Academia", nil, "Legends Gym"},
        {"Jungle Academia", nil, "Jungle Gym"},
        {"Infernal Academia", nil, "Eternal Gym"},
        {"Mythical Academia", nil, "Mythical Gym"},
        {"Frost Academia", nil, "Frost Gym"},
        {"Industrial Academia", nil, "Industrial Gym"},
        {"Glacial Academia (Zero Graus)", nil, "ZeroDegreesGym"}
    }
    for idx, loc in ipairs(locations) do
        local tpBtn = Instance.new("TextButton", teleScroll)
        tpBtn.LayoutOrder = idx
        tpBtn.Size = UDim2.new(1, -6, 0, 34)
        tpBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
        tpBtn.Text = "📌 " .. loc[1]
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 13
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)
        tpBtn.Activated:Connect(function()
            playClickSound()
            if Core.MasteryRunning then return end
                        if loc[3] then
                            task.spawn(function()
                                local ok, err = pcall(function()
                                    local circles = workspace:FindFirstChild("areaCircles")
                                    local circle
                                    if circles then
                                        for _, candidate in ipairs(circles:GetChildren()) do
                                            local areaName = candidate:FindFirstChild("areaName")
                                            if areaName and areaName.Value == loc[3] and candidate:FindFirstChild("circleInner") then
                                                circle = candidate
                                                break
                                            end
                                        end
                                    end
                                    assert(circle, "Portal não encontrado: " .. tostring(loc[3]))
                                    local character = player.Character
                                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                                    local root = character and character:FindFirstChild("HumanoidRootPart")
                                    assert(humanoid and root and humanoid.Health > 0, "Personagem indisponível")
                                    Core.PortalTravelInProgress=true
local mounted = humanoid.SeatPart ~= nil or character:GetAttribute("MachineStandingMount") == true
                                    local machine = player:FindFirstChild("machineInUse")
                                    mounted = mounted or (machine and machine.Value ~= nil)
                                    humanoid.Sit = false
                                    if mounted then humanoid.Jump = true; task.wait(0.25) end
                                    root.CFrame = circle.circleInner.CFrame + Vector3.new(0, 3, 0)
                                    root.AssemblyLinearVelocity = Vector3.zero
                                    task.wait(0.5)
                                    local result = ReplicatedStorage.rEvents.areaTravelRemote:InvokeServer("travelToArea", circle)
                                    assert(result == true or result == "local", "O jogo recusou a entrada em " .. tostring(loc[1]))
                                end)
                                Core.PortalTravelInProgress=false
                                if not ok then warn("[ARASAKA][TELEPORTES] Falha ao entrar em " .. tostring(loc[1]) .. ":", err) end
                            end)
                        elseif player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                            player.Character.HumanoidRootPart.CFrame = loc[2]
                        end
        end)
    end
        Utils.PerfEnd("TELEPORTES_UI")
    end
    Core:RegisterModule("Teleports", Teleports)
    teleOk, teleErr = Core:StartModule("Teleports")
    if not teleOk then warn("[ARASAKA][MODULE:Teleports] Falha:", teleErr) end

__ARASAKA_CHAIN("pets.lua")
