local SaveSystem = {}

function SaveSystem.saveGame(gameData)
    local saveData = {
        balance = gameData.balance,
        stats = gameData.stats,
        achievements = gameData.achievements,
        settings = gameData.settings or {},
        version = "2.0"
    }
    
    local success, error = pcall(function()
        local serialized = love.filesystem.write("mysticslots_save.dat", 
                                                love.data.encode("string", "base64", 
                                                love.data.compress("string", "gzip", 
                                                love.filesystem.newFileData(love.data.encode("string", "base64", 
                                                require("json").encode(saveData)), "save"))))
    end)
    
    if not success then
        print("Save failed: " .. tostring(error))
    end
end

function SaveSystem.loadGame(gameData)
    if not love.filesystem.getInfo("mysticslots_save.dat") then
        return false
    end
    
    local success, saveData = pcall(function()
        local compressed = love.filesystem.read("mysticslots_save.dat")
        local decompressed = love.data.decompress("string", "gzip", 
                           love.data.decode("string", "base64", compressed))
        return require("json").decode(love.data.decode("string", "base64", decompressed))
    end)
    
    if success and saveData then
        gameData.balance = saveData.balance or gameData.balance
        gameData.stats = saveData.stats or gameData.stats
        gameData.achievements = saveData.achievements or gameData.achievements
        return true
    end
    
    return false
end

return SaveSystem
