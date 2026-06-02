local RunService = game:GetService("RunService")

local ReturnValue

if RunService:IsServer() then
    ReturnValue = require "./src/Server"
elseif RunService:IsClient() then
    ReturnValue = require "./src/Client"
end

return ReturnValue