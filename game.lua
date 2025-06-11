local Reel = require("reel")
local Audio = require("audio")
local Effects = require("effects")

local Game = {}

function Game.init()
    -- Game state
    Game.state = "idle"
    Game.balance = 10000
    Game.bet = 50
    Game.minBet = 10
    Game.maxBet = 500
    Game.winAmount = 0
    Game.message = ""
    Game.messageTimer = 0
    Game.spinStartTime = 0
    Game.anticipationBuildup = 0
    
    -- Enhanced win system
    Game.bonusMode = false
    Game.bonusSpinsLeft = 0
    Game.megaWinMultiplier = 1
    Game.consecutiveWins = 0
    Game.winStreak = 0
    Game.lastWinType = ""
    
    -- DQ11 style reel configuration - 5 reels
    Game.reels = {}
    Game.reelCount = 5
    Game.reelWidth = 140
    Game.reelHeight = 350
    Game.symbolSize = 70
    
    -- Enhanced payout system with win tiers
    Game.payouts = {
        [1] = {x2=1, x3=3, x4=8, x5=15},      -- Ice Rune - Common
        [2] = {x2=2, x3=5, x4=12, x5=25},     -- Fire Rune - Common
        [3] = {x2=3, x3=8, x4=15, x5=35},     -- Earth Rune - Uncommon
        [4] = {x2=5, x3=12, x4=25, x5=50},    -- Lightning Rune - Uncommon
        [5] = {x2=8, x3=20, x4=40, x5=80},    -- Shadow Rune - Rare
        [6] = {x2=15, x3=35, x4=75, x5=150},  -- Light Rune - Very Rare
        [7] = {x2=25, x3=75, x4=200, x5=500}, -- Chaos Rune - Legendary
    }
    
    -- Win tier thresholds
    Game.winTiers = {
        small = {min = 1, max = 100, name = "Small Win"},
        medium = {min = 101, max = 500, name = "Good Win"},
        big = {min = 501, max = 1500, name = "Big Win"},
        huge = {min = 1501, max = 5000, name = "Huge Win"},
        mega = {min = 5001, max = 15000, name = "MEGA WIN"},
        legendary = {min = 15001, max = math.huge, name = "LEGENDARY WIN"}
    }
    
    -- Initialize reels
    for i = 1, Game.reelCount do
        Game.reels[i] = Reel.new(i, Game.symbolSize)
    end
    
    -- UI positions
    Game.ui = {
        reelStartX = 300,
        reelStartY = 150,
        buttonY = 650,
        balanceX = 50,
        balanceY = 50,
        betX = 50,
        betY = 80,
        messageX = 600,
        messageY = 550,
        payoutTableX = 50,
        payoutTableY = 150
    }
    
    -- Start ambient music
    Audio.playAmbientMusic()
end

function Game.update(dt)
    -- Update message timer
    if Game.messageTimer > 0 then
        Game.messageTimer = Game.messageTimer - dt
        if Game.messageTimer <= 0 then
            Game.message = ""
        end
    end
    
    -- Update spinning reels
    if Game.state == "spinning" then
        Game.spinStartTime = Game.spinStartTime + dt
        Game.anticipationBuildup = math.min(Game.anticipationBuildup + dt * 2, 1)
        
        local allStopped = true
        
        for i = 1, Game.reelCount do
            local reel = Game.reels[i]
            if reel:isSpinning() then
                reel:update(dt, i)
                allStopped = false
            end
        end
        
        if allStopped then
            Game.state = "stopped"
            Game.checkWin()
        end
    end
end

function Game.draw()
    -- Ornate frame around the entire slot machine (like DQ11)
    love.graphics.setColor(0.8, 0.6, 0.2) -- Gold
    Game.drawOrnateFrame(250, 100, Game.reelCount * Game.reelWidth + 100, Game.reelHeight + 100)
    
    -- Game title with ornate styling
    love.graphics.setColor(1, 0.8, 0.2, 0.5)
    love.graphics.setFont(love.graphics.newFont(32))
    love.graphics.print("Silver Spins", 520, 60)
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.setFont(love.graphics.newFont(28))
    love.graphics.print("Silver Spins", 522, 62)
    
    -- Draw payout table (like in DQ11 image)
    Game.drawPayoutTable()
    
    -- Ornate slot machine background
    love.graphics.setColor(0.2, 0.15, 0.3)
    love.graphics.rectangle("fill", Game.ui.reelStartX - 20, Game.ui.reelStartY - 20,
                           Game.reelCount * Game.reelWidth + 40, Game.reelHeight + 40)
    
    -- Draw reels
    for i = 1, Game.reelCount do
        local reel = Game.reels[i]
        local x = Game.ui.reelStartX + (i - 1) * Game.reelWidth
        local y = Game.ui.reelStartY
        
        reel:draw(x, y, Game.reelWidth - 10, Game.reelHeight)
    end
    
    -- Win line indicators (3 lines like DQ11)
    love.graphics.setColor(1, 1, 1, 0.3)
    for line = 1, 3 do
        local lineY = Game.ui.reelStartY + (line - 1) * (Game.reelHeight / 3) + Game.reelHeight / 6
        love.graphics.line(Game.ui.reelStartX, lineY, 
                          Game.ui.reelStartX + Game.reelCount * (Game.reelWidth - 10), lineY)
    end
    
    -- Spinning anticipation effects
    if Game.state == "spinning" and Game.anticipationBuildup > 0.5 then
        local pulse = math.sin(love.timer.getTime() * 12) * 0.4 + 0.6
        love.graphics.setColor(1, 1, 0, Game.anticipationBuildup * pulse * 0.4)
        Game.drawOrnateFrame(Game.ui.reelStartX - 30, Game.ui.reelStartY - 30,
                            Game.reelCount * Game.reelWidth + 60, Game.reelHeight + 60)
    end
end

function Game.drawOrnateFrame(x, y, width, height)
    -- Main frame
    love.graphics.setLineWidth(4)
    love.graphics.rectangle("line", x, y, width, height)
    
    -- Corner decorations
    local cornerSize = 20
    love.graphics.circle("line", x, y, cornerSize)
    love.graphics.circle("line", x + width, y, cornerSize)
    love.graphics.circle("line", x, y + height, cornerSize)
    love.graphics.circle("line", x + width, y + height, cornerSize)
    
    -- Side decorations
    love.graphics.circle("line", x + width/2, y, cornerSize/2)
    love.graphics.circle("line", x + width/2, y + height, cornerSize/2)
    love.graphics.circle("line", x, y + height/2, cornerSize/2)
    love.graphics.circle("line", x + width, y + height/2, cornerSize/2)
    
    love.graphics.setLineWidth(1)
end

function Game.checkWin()
    -- Get all visible symbols for 5 reels
    local visibleSymbols = {}
    for i = 1, Game.reelCount do
        visibleSymbols[i] = Game.reels[i]:getVisibleSymbol()
    end
    
    -- Check for winning combinations
    local matchCount = 1
    local winSymbol = visibleSymbols[1]
    local totalWin = 0
    
    for i = 2, Game.reelCount do
        if visibleSymbols[i] == winSymbol then
            matchCount = matchCount + 1
        else
            break
        end
    end
    
    -- Check for scatter wins (Chaos runes anywhere)
    local chaosCount = 0
    for i = 1, Game.reelCount do
        if visibleSymbols[i] == 7 then -- Chaos rune
            chaosCount = chaosCount + 1
        end
    end
    
    local hasWin = false
    
    -- Regular line wins
    if matchCount >= 2 then -- Allow 2+ matches for runes
        local multiplier = 0
        if matchCount == 2 then
            multiplier = Game.payouts[winSymbol].x2 or 0
        elseif matchCount == 3 then
            multiplier = Game.payouts[winSymbol].x3
        elseif matchCount == 4 then
            multiplier = Game.payouts[winSymbol].x4
        elseif matchCount == 5 then
            multiplier = Game.payouts[winSymbol].x5
        end
        
        local lineWin = Game.bet * multiplier
        
        -- Apply bonus mode multiplier
        if Game.bonusMode then
            lineWin = lineWin * 2
        end
        
        -- Apply mega win multiplier for consecutive wins
        lineWin = lineWin * Game.megaWinMultiplier
        
        totalWin = totalWin + lineWin
        hasWin = true
        
        -- Highlight winning symbols
        for i = 1, matchCount do
            Game.reels[i]:setWinning(true)
        end
    end
    
    -- Scatter wins (Chaos runes)
    if chaosCount >= 3 then
        local scatterWin = Game.bet * chaosCount * 5
        totalWin = totalWin + scatterWin
        hasWin = true
        
        -- Trigger bonus mode
        if chaosCount >= 3 and not Game.bonusMode then
            Game.bonusMode = true
            Game.bonusSpinsLeft = 5 + chaosCount -- 5-8 bonus spins
            Game.message = "BONUS MODE ACTIVATED!"
            Game.messageTimer = 3
            Audio.playBonusSound()
        end
    end
    
    if hasWin then
        Game.winAmount = totalWin
        Game.balance = Game.balance + totalWin
        Game.consecutiveWins = Game.consecutiveWins + 1
        Game.winStreak = Game.winStreak + 1
        
        -- Determine win tier and message
        local winTier = Game.getWinTier(totalWin)
        Game.lastWinType = winTier.name
        Game.message = winTier.name .. "!"
        Game.messageTimer = 4
        
        -- Update mega win multiplier for streaks
        if Game.consecutiveWins >= 3 then
            Game.megaWinMultiplier = math.min(Game.megaWinMultiplier + 0.5, 5)
        end
        
        -- Enhanced effects based on win size
        local shakeIntensity = math.min(totalWin / 100, 20)
        local particleCount = math.min(totalWin / 50, 100)
        
        Effects.addScreenShake(0.8, shakeIntensity)
        Effects.addWinParticles(600, 300, particleCount)
        Effects.addRuneEffect(winSymbol, 600, 300)
        
        -- Enhanced audio based on win tier
        Audio.playWinSound(winSymbol, winTier.name)
        
    else
        Game.message = "Try Again!"
        Game.messageTimer = 2
        Game.consecutiveWins = 0
        Game.megaWinMultiplier = 1
        Audio.playLoseSound()
    end
    
    -- Handle bonus mode
    if Game.bonusMode then
        Game.bonusSpinsLeft = Game.bonusSpinsLeft - 1
        if Game.bonusSpinsLeft <= 0 then
            Game.bonusMode = false
            Game.message = "BONUS MODE COMPLETE!"
            Game.messageTimer = 3
        end
    end
    
    Game.state = "idle"
end

function Game.getWinTier(amount)
    for _, tier in pairs(Game.winTiers) do
        if amount >= tier.min and amount <= tier.max then
            return tier
        end
    end
    return Game.winTiers.small
end

function Game.drawPayoutTable()
    local x = Game.ui.payoutTableX
    local y = Game.ui.payoutTableY
    
    -- Enhanced payout table background
    love.graphics.setColor(0.1, 0.1, 0.2, 0.9)
    love.graphics.rectangle("fill", x, y, 220, 400)
    love.graphics.setColor(0.8, 0.6, 0.2)
    love.graphics.rectangle("line", x, y, 220, 400)
    
    -- Title
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.setFont(love.graphics.newFont(16))
    love.graphics.print("RUNE PAYOUTS", x + 10, y + 10)
    
    -- Symbol payouts
    local Symbol = require("symbol")
    local runeNames = {"Ice", "Fire", "Earth", "Lightning", "Shadow", "Light", "Chaos"}
    local symbolColors = {
        {0.4, 0.8, 1},   -- Ice Rune - Cyan
        {1, 0.4, 0.2},   -- Fire Rune - Orange-Red
        {0.2, 0.8, 0.3}, -- Earth Rune - Green
        {0.8, 0.8, 0.3}, -- Lightning Rune - Yellow
        {0.8, 0.3, 1},   -- Shadow Rune - Purple
        {1, 0.8, 0.2},   -- Light Rune - Gold
        {1, 0.2, 0.8}    -- Chaos Rune - Magenta
    }
    love.graphics.setFont(love.graphics.newFont(12))
    
    for i = 1, 7 do
        local symbolY = y + 40 + (i - 1) * 45
        
        -- Draw mini rune symbol
        Symbol.drawRuneShape(i, x + 25, symbolY + 15, 20, symbolColors[i])
        
        -- Rune name
        love.graphics.setColor(0.8, 0.8, 0.8)
        love.graphics.print(runeNames[i], x + 45, symbolY)
        
        -- Payouts
        love.graphics.setColor(1, 1, 0.5)
        if Game.payouts[i] then
            love.graphics.print("x5: " .. Game.payouts[i].x5, x + 45, symbolY + 15)
            love.graphics.print("x4: " .. Game.payouts[i].x4, x + 90, symbolY + 15)
            love.graphics.print("x3: " .. Game.payouts[i].x3, x + 135, symbolY + 15)
            love.graphics.print("x2: " .. Game.payouts[i].x2, x + 180, symbolY + 15)
        end
    end
    
    -- Bonus info
    love.graphics.setColor(1, 0.8, 0.2)
    love.graphics.setFont(love.graphics.newFont(14))
    love.graphics.print("BONUS FEATURES", x + 10, y + 360)
    love.graphics.setFont(love.graphics.newFont(10))
    love.graphics.setColor(0.9, 0.9, 0.9)
    love.graphics.print("3+ Chaos: Bonus Mode", x + 10, y + 375)
    love.graphics.print("Win Streak: Multiplier", x + 10, y + 385)
end

-- Getters for UI
function Game.getState() return Game.state end
function Game.getBalance() return Game.balance end
function Game.getBet() return Game.bet end
function Game.getMinBet() return Game.minBet end
function Game.getMaxBet() return Game.maxBet end
function Game.getWinAmount() return Game.winAmount end
function Game.getMessage() return Game.message end
function Game.getUI() return Game.ui end

-- Setters for UI
function Game.setBet(newBet)
    -- Ensure bet increments are in multiples of 10 for DQ11 style
    newBet = math.floor(newBet / 10) * 10
    Game.bet = math.max(Game.minBet, math.min(newBet, Game.maxBet))
end

-- Add getters for new properties
function Game.getBonusMode() return Game.bonusMode end
function Game.getBonusSpinsLeft() return Game.bonusSpinsLeft end
function Game.getWinStreak() return Game.winStreak end
function Game.getMegaMultiplier() return Game.megaWinMultiplier end
function Game.getLastWinType() return Game.lastWinType end

function Game.spin()
    if Game.balance < Game.bet or Game.state ~= "idle" then
        return
    end
    
    Game.balance = Game.balance - Game.bet
    Game.state = "spinning"
    Game.winAmount = 0
    Game.message = ""
    Game.spinStartTime = 0
    Game.anticipationBuildup = 0
    
    -- Add screen shake
    Effects.addScreenShake(0.2, 3)
    
    -- Start spinning all reels with staggered timing
    for i = 1, Game.reelCount do
        Game.reels[i]:startSpin(i * 0.1)
    end
    
    -- Play spin sound
    Audio.playSpinSound()
end

return Game
