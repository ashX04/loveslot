local Game = require("game")
local UI = require("ui")
local Audio = require("audio")
local Effects = require("effects")

function love.load()
    love.window.setTitle("Dragon Quest Slots")
    love.window.setMode(1200, 800) -- Wider for DQ11 style layout
    
    -- Set master volume higher for better audio experience
    love.audio.setVolume(0.8)
    
    -- Initialize Audio first before Game (Game.init calls Audio functions)
    Audio.init()
    Effects.init()
    UI.init()
    Game.init()
end

function love.update(dt)
    Game.update(dt)
    UI.update(dt)
    Effects.update(dt)
end

function love.draw()
    Effects.preRender()
    
    -- DQ11 style ornate background
    love.graphics.setColor(0.15, 0.1, 0.25) -- Deep purple
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Ornate border pattern
    love.graphics.setColor(0.8, 0.6, 0.2, 0.3) -- Gold accent
    for i = 0, love.graphics.getWidth(), 100 do
        love.graphics.circle("line", i, 50, 30)
        love.graphics.circle("line", i, love.graphics.getHeight() - 50, 30)
    end
    
    Game.draw()
    UI.draw()
    Effects.draw()
end

function love.mousepressed(x, y, button)
    UI.mousepressed(x, y, button)
end

function love.keypressed(key)
    UI.keypressed(key)
    
    -- Toggle fisheye effect with 'F' key
    if key == "f" then
        local Effects = require("effects")
        Effects.fisheye.enabled = not Effects.fisheye.enabled
    end
    
    -- Adjust fisheye intensity with number keys (safer range)
    if key >= "1" and key <= "9" then
        local Effects = require("effects")
        local intensity = (tonumber(key) - 1) * 0.05 -- 0.0 to 0.4 intensity range (much safer)
        Effects.fisheye.baseIntensity = intensity
        Effects.setFisheyeIntensity(intensity, true)
    end
    
    -- Toggle chromatic aberration with 'C' key
    if key == "c" then
        local Effects = require("effects")
        Effects.chromaticAberration.enabled = not Effects.chromaticAberration.enabled
    end
    
    -- Test effects with debug keys
    if key == "t" then
        local Effects = require("effects")
        Effects.triggerScreenFlash({1, 0, 0}, 0.5, 0.5)
        Effects.triggerZoomPulse(0.2, 1.0)
    end
    
    if key == "y" then
        local Effects = require("effects")
        Effects.addExplosionParticles(600, 300, 50, {1, 1, 0})
    end
end
