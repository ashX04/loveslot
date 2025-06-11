local Game = require("game")
local Audio = require("audio")
local Effects = require("effects")

local UI = {}

local buttonHover = {}
local buttonPress = {}

function UI.init()
    -- Initialize button states
    buttonHover = {}
    buttonPress = {}
end

function UI.update(dt)
    -- Update button animations
    for k, v in pairs(buttonPress) do
        buttonPress[k] = math.max(0, v - dt * 8)
    end
    
    -- Check mouse hover for buttons - Fixed coordinates to match actual button positions
    local mx, my = love.mouse.getPosition()
    buttonHover = {}
    
    local gameUI = Game.getUI()
    local buttons = {
        {id = "spin", x = 500, y = gameUI.buttonY, w = 120, h = 50},    -- Updated to match drawButton call
        {id = "betplus", x = 640, y = gameUI.buttonY, w = 80, h = 50},  -- Updated to match drawButton call
        {id = "betminus", x = 730, y = gameUI.buttonY, w = 80, h = 50}, -- Updated to match drawButton call
        {id = "maxbet", x = 820, y = gameUI.buttonY, w = 100, h = 50}   -- Updated to match drawButton call
    }
    
    for _, btn in ipairs(buttons) do
        if UI.isInButton(mx, my, btn.x, btn.y, btn.w, btn.h) then
            buttonHover[btn.id] = true
        end
    end
end

function UI.draw()
    local gameUI = Game.getUI()
    
    -- DQ11 style UI panels (NO fisheye for readability and stability)
    love.graphics.setFont(love.graphics.newFont(22))
    
    -- Main info panel (enhanced for bonus mode) - NO FISHEYE
    local panelColor = Game.getBonusMode() and {0.2, 0.1, 0.1, 0.9} or {0.1, 0.1, 0.2, 0.9}
    local borderColor = Game.getBonusMode() and {1, 0.4, 0.2} or {0.8, 0.6, 0.2}
    
    love.graphics.setColor(panelColor)
    love.graphics.rectangle("fill", gameUI.balanceX - 10, gameUI.balanceY - 10, 350, 150)
    love.graphics.setColor(borderColor)
    love.graphics.rectangle("line", gameUI.balanceX - 10, gameUI.balanceY - 10, 350, 150)
    
    -- Tokens
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.print("Tokens: " .. Game.getBalance(), gameUI.balanceX, gameUI.balanceY)
    
    -- Bet amount
    love.graphics.setColor(0.8, 1, 0.8)
    love.graphics.print("Bet: " .. Game.getBet(), gameUI.betX, gameUI.betY + 30)
    
    -- Bonus mode indicator
    if Game.getBonusMode() then
        love.graphics.setColor(1, 0.4, 0.2)
        love.graphics.setFont(love.graphics.newFont(18))
        love.graphics.print("BONUS MODE: " .. Game.getBonusSpinsLeft() .. " spins left", 
                           gameUI.betX, gameUI.betY + 60)
    end
    
    -- Win streak and multiplier
    if Game.getWinStreak() > 0 then
        love.graphics.setColor(1, 0.8, 0.2)
        love.graphics.setFont(love.graphics.newFont(16))
        love.graphics.print("Win Streak: " .. Game.getWinStreak(), gameUI.betX, gameUI.betY + 85)
        
        if Game.getMegaMultiplier() > 1 then
            love.graphics.print("Multiplier: x" .. Game.getMegaMultiplier(), gameUI.betX, gameUI.betY + 105)
        end
    end
    
    -- Enhanced win amount display with GENTLE fisheye only for big wins
    if Game.getWinAmount() > 0 then
        local pulse = math.sin(love.timer.getTime() * 12) * 0.4 + 0.6
        local winTier = Game.getWinTier(Game.getWinAmount())
        local winColor = UI.getWinTierColor(winTier.name)
        
        -- Only apply fisheye for MEGA and LEGENDARY wins
        if string.find(winTier.name, "MEGA") or string.find(winTier.name, "LEGENDARY") then
            Effects.drawWithFisheye(function(x, y)
                love.graphics.setColor(winColor[1] * 0.3, winColor[2] * 0.3, winColor[3] * 0.3, 0.9)
                love.graphics.rectangle("fill", x - 150, y + 50, 300, 80)
                love.graphics.setColor(winColor)
                love.graphics.rectangle("line", x - 150, y + 50, 300, 80)
                
                love.graphics.setColor(winColor[1], winColor[2], winColor[3], pulse)
                love.graphics.setFont(love.graphics.newFont(20))
                love.graphics.printf("Congratulations!\n" .. Game.getLastWinType() .. 
                                    "\nYou win " .. Game.getWinAmount() .. " tokens!", 
                                    x - 140, y + 55, 280, "center")
            end, gameUI.messageX, gameUI.messageY)
        else
            -- Draw normally for smaller wins
            love.graphics.setColor(winColor[1] * 0.3, winColor[2] * 0.3, winColor[3] * 0.3, 0.9)
            love.graphics.rectangle("fill", gameUI.messageX - 150, gameUI.messageY + 50, 300, 80)
            love.graphics.setColor(winColor)
            love.graphics.rectangle("line", gameUI.messageX - 150, gameUI.messageY + 50, 300, 80)
            
            love.graphics.setColor(winColor[1], winColor[2], winColor[3], pulse)
            love.graphics.setFont(love.graphics.newFont(20))
            love.graphics.printf("Congratulations!\n" .. Game.getLastWinType() .. 
                                "\nYou win " .. Game.getWinAmount() .. " tokens!", 
                                gameUI.messageX - 140, gameUI.messageY + 55, 280, "center")
        end
    end
    
    -- Main message with gentle fisheye only for special messages
    local message = Game.getMessage()
    if message ~= "" then
        if string.find(message, "JACKPOT") or string.find(message, "BONUS") then
            Effects.drawWithFisheye(function(x, y)
                love.graphics.setColor(0.1, 0.1, 0.2, 0.9)
                love.graphics.rectangle("fill", x - 120, y - 10, 240, 50)
                love.graphics.setColor(0.8, 0.6, 0.2)
                love.graphics.rectangle("line", x - 120, y - 10, 240, 50)
                
                local messageColor, fontSize, bounce = UI.getMessageStyle(message)
                
                love.graphics.setColor(messageColor)
                love.graphics.setFont(love.graphics.newFont(fontSize))
                love.graphics.printf(message, x - 100, y + bounce, 200, "center")
            end, gameUI.messageX, gameUI.messageY)
        else
            -- Draw normally for regular messages
            love.graphics.setColor(0.1, 0.1, 0.2, 0.9)
            love.graphics.rectangle("fill", gameUI.messageX - 120, gameUI.messageY - 10, 240, 50)
            love.graphics.setColor(0.8, 0.6, 0.2)
            love.graphics.rectangle("line", gameUI.messageX - 120, gameUI.messageY - 10, 240, 50)
            
            local messageColor, fontSize, bounce = UI.getMessageStyle(message)
            
            love.graphics.setColor(messageColor)
            love.graphics.setFont(love.graphics.newFont(fontSize))
            love.graphics.printf(message, gameUI.messageX - 100, gameUI.messageY + bounce, 200, "center")
        end
    end
    
    -- Buttons drawn normally for usability - NO FISHEYE
    local buttonStyle = Game.getBonusMode() and "bonus" or "normal"
    
    UI.drawButton("SPIN", 500, gameUI.buttonY, 120, 50, 
                  Game.getState() == "idle" and Game.getBalance() >= Game.getBet(), "spin", buttonStyle)
    UI.drawButton("BET +", 640, gameUI.buttonY, 80, 50, Game.getBet() < Game.getMaxBet(), "betplus", buttonStyle)
    UI.drawButton("BET -", 730, gameUI.buttonY, 80, 50, Game.getBet() > Game.getMinBet(), "betminus", buttonStyle)
    UI.drawButton("MAX BET", 820, gameUI.buttonY, 100, 50, Game.getBet() < Game.getMaxBet(), "maxbet", buttonStyle)
end

-- Regular button drawing function (was drawButtonWithoutFisheye)
function UI.drawButton(text, x, y, width, height, enabled, id, style)
    local hover = buttonHover[id] or false
    local press = buttonPress[id] or 0
    
    -- Enhanced button styling based on mode
    local buttonColor, borderColor
    if style == "bonus" then
        if enabled then
            buttonColor = hover and {0.5, 0.2, 0.2} or {0.4, 0.15, 0.15}
            borderColor = {1, 0.4, 0.2}
        else
            buttonColor = {0.2, 0.2, 0.2}
            borderColor = {0.5, 0.5, 0.5}
        end
    else
        if enabled then
            buttonColor = hover and {0.3, 0.2, 0.5} or {0.2, 0.15, 0.4}
            borderColor = {0.8, 0.6, 0.2}
        else
            buttonColor = {0.2, 0.2, 0.2}
            borderColor = {0.5, 0.5, 0.5}
        end
    end
    
    local pressOffset = press * 3
    love.graphics.setColor(buttonColor)
    love.graphics.rectangle("fill", x + pressOffset, y + pressOffset, width, height)
    
    -- Enhanced border with glow effect for bonus mode
    love.graphics.setColor(borderColor)
    love.graphics.setLineWidth(hover and 3 or 2)
    love.graphics.rectangle("line", x + pressOffset, y + pressOffset, width, height)
    
    if style == "bonus" and enabled then
        -- Bonus mode glow
        love.graphics.setColor(1, 0.4, 0.2, 0.3)
        love.graphics.rectangle("line", x + pressOffset - 2, y + pressOffset - 2, width + 4, height + 4)
    end
    
    -- Corner decorations
    if enabled then
        love.graphics.setColor(borderColor[1], borderColor[2], borderColor[3], 0.8)
        love.graphics.circle("line", x + pressOffset + 10, y + pressOffset + 10, 5)
        love.graphics.circle("line", x + pressOffset + width - 10, y + pressOffset + 10, 5)
        love.graphics.circle("line", x + pressOffset + 10, y + pressOffset + height - 10, 5)
        love.graphics.circle("line", x + pressOffset + width - 10, y + pressOffset + height - 10, 5)
    end
    
    love.graphics.setLineWidth(1)
    
    -- Button text
    love.graphics.setColor(enabled and {1, 1, 0.8} or {0.5, 0.5, 0.5})
    love.graphics.setFont(love.graphics.newFont(18))
    love.graphics.printf(text, x + pressOffset, y + height / 2 - 9 + pressOffset, width, "center")
    
    -- Special effects for spin button
    if id == "spin" and enabled and hover then
        local glowColor = style == "bonus" and {1, 0.4, 0.2, 0.4} or {1, 1, 0, 0.4}
        love.graphics.setColor(glowColor)
        love.graphics.rectangle("line", x - 3, y - 3, width + 6, height + 6)
    end
end

function UI.getWinTierColor(tierName)
    if tierName == "LEGENDARY WIN" then
        return {1, 0.2, 0.8} -- Magenta
    elseif tierName == "MEGA WIN" then
        return {1, 0.8, 0.2} -- Gold
    elseif tierName == "Huge Win" then
        return {1, 0.4, 0.2} -- Orange
    elseif tierName == "Big Win" then
        return {0.2, 1, 0.2} -- Green
    elseif tierName == "Good Win" then
        return {0.2, 0.8, 1} -- Blue
    else
        return {0.8, 0.8, 0.8} -- Gray
    end
end

function UI.getMessageStyle(message)
    local messageColor, fontSize, bounce
    
    if string.find(message, "LEGENDARY") then
        messageColor = {1, 0.2, 0.8} -- Magenta
        fontSize = 40
        bounce = math.sin(love.timer.getTime() * 25) * 10
    elseif string.find(message, "MEGA") then
        messageColor = {1, 0.8, 0.2} -- Gold
        fontSize = 36
        bounce = math.sin(love.timer.getTime() * 20) * 8
    elseif string.find(message, "BONUS") then
        messageColor = {1, 0.4, 0.2} -- Orange
        fontSize = 32
        bounce = math.sin(love.timer.getTime() * 15) * 6
    elseif string.find(message, "Big Win") or string.find(message, "Huge Win") then
        messageColor = {0.2, 1, 0.2} -- Green
        fontSize = 28
        bounce = math.sin(love.timer.getTime() * 12) * 4
    else
        messageColor = {1, 1, 0.8} -- Light yellow
        fontSize = 24
        bounce = string.find(message, "Win") and math.sin(love.timer.getTime() * 8) * 2 or 0
    end
    
    return messageColor, fontSize, bounce
end

function UI.mousepressed(x, y, button)
    if button == 1 then -- Left click
        local gameUI = Game.getUI()
        
        -- Fixed button coordinates to match actual positions
        -- Spin button
        if UI.isInButton(x, y, 500, gameUI.buttonY, 120, 50) and 
           Game.getState() == "idle" and Game.getBalance() >= Game.getBet() then
            buttonPress["spin"] = 1
            Game.spin()
            Audio.playButtonSound()
        end
        
        -- Bet + button
        if UI.isInButton(x, y, 640, gameUI.buttonY, 80, 50) and Game.getBet() < Game.getMaxBet() then
            buttonPress["betplus"] = 1
            Game.setBet(Game.getBet() + 10) -- Increased increment for DQ11 style
            Audio.playButtonSound()
        end
        
        -- Bet - button
        if UI.isInButton(x, y, 730, gameUI.buttonY, 80, 50) and Game.getBet() > Game.getMinBet() then
            buttonPress["betminus"] = 1
            Game.setBet(Game.getBet() - 10) -- Increased decrement for DQ11 style
            Audio.playButtonSound()
        end
        
        -- Max bet button
        if UI.isInButton(x, y, 820, gameUI.buttonY, 100, 50) and Game.getBet() < Game.getMaxBet() then
            buttonPress["maxbet"] = 1
            Game.setBet(Game.getMaxBet())
            Audio.playButtonSound()
        end
    end
end

function UI.keypressed(key)
    if key == "space" and Game.getState() == "idle" and Game.getBalance() >= Game.getBet() then
        buttonPress["spin"] = 1
        Game.spin()
        Audio.playButtonSound()
    elseif key == "up" and Game.getBet() < Game.getMaxBet() then
        Game.setBet(Game.getBet() + 10) -- Increased increment
        Audio.playButtonSound()
    elseif key == "down" and Game.getBet() > Game.getMinBet() then
        Game.setBet(Game.getBet() - 10) -- Increased decrement
        Audio.playButtonSound()
    end
end

function UI.keyreleased(key)
    -- Handle key release events if needed
    -- Currently no specific key release handling required
end

function UI.isInButton(x, y, bx, by, width, height)
    return x >= bx and x <= bx + width and y >= by and y <= by + height
end

return UI
