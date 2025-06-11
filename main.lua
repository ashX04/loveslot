local Game = require("game")
local UI = require("ui")
local Audio = require("audio")
local Effects = require("effects")
local StateManager = require("statemanager")

function love.load()
    love.window.setTitle("Mystic Rune Slots - Enhanced Edition")
    love.window.setMode(1400, 900) -- Wider for modern aspect ratio
    
    -- Enhanced graphics settings
    love.graphics.setDefaultFilter("linear", "linear")
    love.graphics.setLineStyle("smooth")
    
    -- Audio configuration
    love.audio.setVolume(0.85)
    
    -- Initialize all systems in proper order
    StateManager.init()
    Audio.init()
    Effects.init()
    UI.init()
    Game.init()
    
    -- Performance monitoring
    love.timer.step()
end

function love.update(dt)
    -- Frame rate limiting for consistent experience
    dt = math.min(dt, 1/30)
    
    StateManager.update(dt)
    Game.update(dt)
    UI.update(dt)
    Effects.update(dt)
    Audio.update(dt)
end

function love.draw()
    Effects.preRender()
    
    -- Dynamic background with time-based effects
    local time = love.timer.getTime()
    love.graphics.setColor(0.08 + math.sin(time * 0.3) * 0.02, 
                          0.05 + math.sin(time * 0.4) * 0.02, 
                          0.15 + math.sin(time * 0.2) * 0.03)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Animated background patterns
    Effects.drawBackgroundPattern()
    
    Game.draw()
    UI.draw()
    Effects.draw()
    
    -- Balance the graphics stack
    Effects.postRender()
    
    -- Performance overlay (debug mode)
    if StateManager.isDebugMode() then
        love.graphics.setColor(1, 1, 1, 0.8)
        love.graphics.print("FPS: " .. love.timer.getFPS(), 10, 10)
        love.graphics.print("Particles: " .. Effects.getParticleCount(), 10, 30)
    end
end

function love.mousepressed(x, y, button)
    UI.mousepressed(x, y, button)
end

function love.keypressed(key)
    UI.keypressed(key)
    
    -- Enhanced debug controls
    if key == "f1" then
        StateManager.toggleDebugMode()
    elseif key == "f2" then
        Effects.fisheye.enabled = not Effects.fisheye.enabled
    elseif key == "f3" then
        Effects.toggleParticleSystem()
    elseif key == "f4" then
        Audio.toggleAmbientMode()
    elseif key == "escape" then
        StateManager.togglePauseMenu()
    end
    
    -- Quick intensity adjustment
    if key >= "1" and key <= "5" then
        local intensity = (tonumber(key) - 1) * 0.1
        Effects.setFisheyeIntensity(intensity, true)
    end
end

function love.keyreleased(key)
    UI.keyreleased(key)
end

function love.focus(focused)
    if not focused then
        StateManager.pauseGame()
    else
        StateManager.resumeGame()
    end
end
