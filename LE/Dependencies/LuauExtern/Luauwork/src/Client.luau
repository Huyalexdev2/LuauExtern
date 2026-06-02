local ControllersPath: Instance? = nil

type ControllerF = {
    IsController: boolean
}

local Client = {}

function Client.AddControllers(self: Client, path: Instance?)
    if ControllersPath ~= nil then
        warn("The path of controllers already exist!")
        return
    end
    if not path then
        warn("Have no path input!")
        return
    end

    ControllersPath=path
    print("the path of controllers set")
end

function Client.GetController(self: Client, ControllerName: string): ControllerF?
    if ControllersPath == nil then
        warn("The path of controller not exist, can't Get Controller!")
        return
    end
    if ControllersPath:FindFirstChild(ControllerName) then
        local Child = ControllersPath:FindFirstChild(ControllerName)
        if Child:IsA("ModuleScript") then
            local required = require(Child)
            if type(required) == "table" and required.IsController then
                return required
            end
        end
    else
        warn("not found the Controller!")
    end
    return
end

function Client.CreateController(self: Client): ControllerF
    local Returned = {
        IsController = true
    } :: ControllerF
    return Returned
end

function Client.Run(self: Client)
    if ControllersPath == nil then
        warn("The Controllers Path is not exist! can't be Run!")
        return
    end
    for _, child in ControllersPath:GetChildren() do
        if child:IsA("ModuleScript") then
            local required = require(child)
            if type(required) == "table" and required.IsController then
                if required.onRun then
                    required:onRun()
                end
            end
        end
    end
end

type Client = typeof(Client)
return Client :: Client