local StateManager = {}

function StateManager.init()
    StateManager.debugMode = false
    StateManager.paused = false
    StateManager.pauseMenuOpen = false
    StateManager.gameTime = 0
end

function StateManager.update(dt)
    if not StateManager.paused then
        StateManager.gameTime = StateManager.gameTime + dt
    end
end

function StateManager.isDebugMode()
    return StateManager.debugMode
end

function StateManager.toggleDebugMode()
    StateManager.debugMode = not StateManager.debugMode
end

function StateManager.pauseGame()
    StateManager.paused = true
end

function StateManager.resumeGame()
    StateManager.paused = false
end

function StateManager.togglePauseMenu()
    StateManager.pauseMenuOpen = not StateManager.pauseMenuOpen
    if StateManager.pauseMenuOpen then
        StateManager.pauseGame()
    else
        StateManager.resumeGame()
    end
end

function StateManager.isPaused()
    return StateManager.paused
end

return StateManager
