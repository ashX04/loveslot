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
end
