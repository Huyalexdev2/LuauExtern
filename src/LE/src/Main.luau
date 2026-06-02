local Dependencies = script.Parent.Parent.Dependencies


local function findModule(instance: Instance, name: string): ModuleScript | number
    for _, child in instance:GetChildren() do
        if child:IsA("ModuleScript") and child.Name == name then
            return child
        end
    end
    return 1
end

local lockFolder = {
    "src",
    "Libs",
    "Packages"
}

local Main = {}

Main.Handler = {}
type Handler = typeof(Main.Handler)

--[=[
    exemple:
    ``lua
        LE.Handler:Check("Test", function()
            return LE.array:forEach(arr, function(index: number, value: any)
                print("index: " .. tostring(index) .. " Value: " .. tostring(value))
            end)
        end)
    ```

    if unexpected problem then it will be return 1
    if 1 then output warning!
]=]
function Main.Handler.Check(self: Handler, TaskName: string, callback: () -> number | any)
    local ran = callback()
    if typeof(ran) ~= "number" then return end
    if ran > 0 then
        warn(`Unexpected thing found in task: {TaskName}`)
    end
end

Main.array = {} :: Arr
type Arr = typeof(Main.array)

function Main.array.forEach(self: Arr, Array: { any } , callback: (index: string | number | nil | boolean, value: any) -> ()): number
    if typeof(Array) ~= "table" then
        warn(`Expected forEach to be called with a table, got {typeof(Array)}`)
        return 1
    end

    for i, v in Array do
        callback(i, v)
    end
    return 0
end

function Main.array.remove(self: Arr, Array: { any }, position: number): number
    if typeof(Array) ~= "table" then
        warn(`Expected remove to be called with a table, got {typeof(Array)}`)
        return 1
    end

    table.remove(Array, position + 1)
    return 0
end

function Main.array.find(self: Arr, Array: { any }, value: any): number
    if typeof(Array) ~= "table" then
        warn(`Expected find to be called with a table, got {typeof(Array)}`)
        return 1
    end

    for i, v in Array do
        if table.find(Array, value) or Array[i] == value then
            return 0
        end
    end
    return 1
end

function Main.array.get(self: Arr, Array: { any }, position: number): number | any
    if typeof(Array) ~= "table" then
        warn(`Expected get to be called with a table, got {typeof(Array)}`)
        return 1
    end

    return Array[position + 1]
end

function Main.array.length(self: Arr, Array: { any }): number | string
    if typeof(Array) ~= "table" then
        warn(`Expected length to be called with a table, got {typeof(Array)}`)
        return 1
    end

    return tostring(#Array)
end

function Main.array.clean(self: Arr, Array: { any }): number
    if typeof(Array) ~= "table" then
        warn(`Expected clean to be called with a table, got {typeof(Array)}`)
        return 1
    end

    for i in #Array, 1, -1 do
        if Array[i] == nil then
            table.remove(Array, i)
        end
    end
    return 0
end

Main.dependency = {}
type dependency = typeof(Main.dependency)

function Main.dependency.import(self: dependency, path: string): number | any
    local split = string.split(path, "/")

    local DependencyName = string.sub(Main.array:get(split, 0), 2)
    if not Dependencies:FindFirstChild(DependencyName) then
        warn(`Not found dependency: {DependencyName} in path: {path}`)
        return 1
    end

    local DependencyFolder = Dependencies:FindFirstChild(DependencyName)
    local PathLength
    if typeof(Main.array:length(split)) == "string" then
        PathLength = tonumber(Main.array:length(split))
    else
        print(`Unexpected type for path length: {typeof(Main.array:length(split))} in path: {path}`)
        return 1
    end


    if PathLength == 2 then
        if Main.array:find(lockFolder, Main.array:get(split, 1)) == 0 then
            warn(`Cannot import from locked folder: {Main.array:get(split, 1)} in dependency: {DependencyName} in path: {path}`)
            return 1
        end
        if not DependencyFolder:FindFirstChild(Main.array:get(split, 1)) then
            warn(`Not found child: {Main.array:get(split, 1)} in dependency: {DependencyName} in path: {path}`)
            return 1
        end

        if not DependencyFolder:FindFirstChild(Main.array:get(split, 1)):FindFirstChild("Main") then
            warn(`Not found Main file in child: {Main.array:get(split, 1)} in dependency: {DependencyName} in path: {path}`)
            return 1
        end

        return require(DependencyFolder:FindFirstChild(Main.array:get(split, 1)):FindFirstChild("Main"))
    elseif PathLength == 1 then
        if not DependencyFolder:FindFirstChild("Main") then
            warn(`Not found Main file in Dependency: {DependencyName} in path: {path}`)
            return 1
        end

        if DependencyFolder:FindFirstChild("Main"):IsA("ModuleScript") then
            return require(DependencyFolder:FindFirstChild("Main"))
        else
            warn(`Main file in Dependency: {DependencyName} is not a ModuleScript in path: {path}`)
            return 1
        end
    elseif PathLength > 2 then
        warn(`Invalid path: {path}. Path should be in the format "DependencyName/ChildName" or "DependencyName"`)
        return 1
    else
        warn(`Invalid path: {path}. Path should be in the format "DependencyName/ChildName" or "DependencyName"`)
        return 1
    end
end

return Main