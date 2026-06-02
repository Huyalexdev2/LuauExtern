type ServiceF = {
    IsService: boolean
}

local ServicesPath = nil

local Server = {}

function Server.AddServices(self: Server, path: Instance?)
    if ServicesPath ~= nil then
        warn("Services Path already exist!")
        return   
    end
    if not path then
        warn("no path input, can't be add!")
        return
    end

    ServicesPath=path
end

function Server.GetService(self: Server, serviceName: string): ServiceF?
    if ServicesPath == nil then
        warn("Service path not exist! can't Get Service!")
        return
    end
    if ServicesPath:FindFirstChild(serviceName) then
        local required = require(ServicesPath:FindFirstChild(serviceName)) :: ServiceF
        if type(required) and required.IsService then
            return required
        end
    else
        warn("Not found the Service: "..serviceName)
    end
    return
end

function Server.CreateService(self: Server): ServiceF
    local Returned = {
        IsService = true
    } :: ServiceF
    return Returned
end

function Server.Run(self: Server)
    if ServicesPath == nil then
        warn("the path is not exist, can't run!")
        return
    end
    for _, child in ServicesPath:GetChildren() do
        if child:IsA("ModuleScript") then
            local required = require(child) :: ServiceF
            if required.IsService then
                if required.onRun then
                    required:onRun()
                end
            end
        end
    end
end

type Server = typeof(Server)
return Server :: Server