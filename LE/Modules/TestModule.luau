local LE = require(script.Parent.Parent.src.Main)

local Main = LE.Modules:init()

function Main:Test()
    if game:GetService("RunService"):IsServer() then
        print("Module Test run on server successfully!")
    else
        print("Module Test run on client successfully! client name: " .. game.Players.LocalPlayer.Name)
    end
end

return Main