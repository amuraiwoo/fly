-- LocalScript (StarterGui内)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- GUI作成
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0, 50, 0, 50)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Parent = screenGui

-- FLYボタン
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 100, 0, 50)
flyButton.Position = UDim2.new(0, 100, 0, 20)
flyButton.Text = "FLY"
flyButton.Parent = frame

-- スピード調整
local speedValue = Instance.new("IntValue")
speedValue.Value = 50
speedValue.Name = "SpeedValue"
speedValue.Parent = frame

local speedUp = Instance.new("TextButton")
speedUp.Size = UDim2.new(0, 40, 0, 20)
speedUp.Position = UDim2.new(0, 10, 0, 10)
speedUp.Text = "+"
speedUp.Parent = frame

local speedDown = Instance.new("TextButton")
speedDown.Size = UDim2.new(0, 40, 0, 20)
speedDown.Position = UDim2.new(0, 10, 0, 40)
speedDown.Text = "-"
speedDown.Parent = frame

speedUp.MouseButton1Click:Connect(function()
    speedValue.Value = speedValue.Value + 10
end)
speedDown.MouseButton1Click:Connect(function()
    speedValue.Value = math.max(10, speedValue.Value - 10)
end)

-- Noclipボタン
local noclipButton = Instance.new("TextButton")
noclipButton.Size = UDim2.new(0, 80, 0, 30)
noclipButton.Position = UDim2.new(0, 10, 0, 80)
noclipButton.Text = "Noclip"
noclipButton.Parent = frame

local noclipEnabled = false
noclipButton.MouseButton1Click:Connect(function()
    noclipEnabled = not noclipEnabled
    noclipButton.TextColor3 = noclipEnabled and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,255,255)
end)

-- 飛行制御
local flying = false
local bodyVelocity = nil
local bodyGyro = nil

flyButton.MouseButton1Click:Connect(function()
    flying = not flying

    if flying then
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(400000, 400000, 400000)
        bodyVelocity.Velocity = Vector3.new(0,0,0)
        bodyVelocity.Parent = hrp

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
        bodyGyro.CFrame = hrp.CFrame
        bodyGyro.Parent = hrp
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end)

-- 飛行操作
local moveDirection = Vector3.new()
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.W then moveDirection = Vector3.new(0,0,-1) end
    if input.KeyCode == Enum.KeyCode.S then moveDirection = Vector3.new(0,0,1) end
    if input.KeyCode == Enum.KeyCode.A then moveDirection = Vector3.new(-1,0,0) end
    if input.KeyCode == Enum.KeyCode.D then moveDirection = Vector3.new(1,0,0) end
    if input.KeyCode == Enum.KeyCode.Space then moveDirection = Vector3.new(0,1,0) end
    if input.KeyCode == Enum.KeyCode.LeftShift then moveDirection = Vector3.new(0,-1,0) end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.S or
       input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.D or
       input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftShift then
        moveDirection = Vector3.new(0,0,0)
    end
end)

-- GUIドラッグ機能（画面外制限付き）
local dragging = false
local dragInput, mousePos, framePos
local guiSize = frame.AbsoluteSize

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		mousePos = input.Position
		framePos = frame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - mousePos
		local newX = framePos.X.Offset + delta.X
		local newY = framePos.Y.Offset + delta.Y

		local screenX = workspace.CurrentCamera.ViewportSize.X
		local screenY = workspace.CurrentCamera.ViewportSize.Y
		newX = math.clamp(newX, 0, screenX - guiSize.X)
		newY = math.clamp(newY, 0, screenY - guiSize.Y)

		frame.Position = UDim2.new(framePos.X.Scale, newX, framePos.Y.Scale, newY)
	end
end)

-- 毎フレーム更新
RunService.RenderStepped:Connect(function()
    if flying and bodyVelocity and bodyGyro then
        local cam = workspace.CurrentCamera
        local direction = (cam.CFrame:VectorToWorldSpace(moveDirection)).Unit
        bodyVelocity.Velocity = direction * speedValue.Value
        bodyGyro.CFrame = CFrame.new(hrp.Position, hrp.Position + cam.CFrame.LookVector)
    end

    -- noclip
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = not noclipEnabled
        end
    end
end)
