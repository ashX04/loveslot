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
    
    -- Progressive Jackpot System
    Game.progressiveJackpot = 15000
    Game.jackpotContribution = 0.05 -- 5% of each bet goes to jackpot
    Game.jackpotChance = 0.001 -- 0.1% chance per spin
    
    -- Auto-spin features
    Game.autoSpin = {
        enabled = false,
        spinsLeft = 0,
        stopOnWin = false,
        stopOnBonus = true,
        maxSpins = 100
    }
    
    -- Statistics tracking
    Game.stats = {
        totalSpins = 0,
        totalWins = 0,
        totalWinAmount = 0,
        biggestWin = 0,
        sessionStart = Game.balance
    }
    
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
    
    -- Enhanced win tier thresholds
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
        payoutTableY = 150,
        jackpotX = 900,
        jackpotY = 50,
        statsX = 900,
        statsY = 150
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
    -- Apply subtle fisheye to the entire slot machine area
    local slotMachineX = Game.ui.reelStartX - 50
    local slotMachineY = Game.ui.reelStartY - 50
    local slotMachineWidth = Game.reelCount * Game.reelWidth + 100
    local slotMachineHeight = Game.reelHeight + 100
    
    -- Draw ornate frame with gentle fisheye
    love.graphics.setColor(0.8, 0.6, 0.2)
    Effects.drawWithFisheye(function(x, y)
        Game.drawOrnateFrame(x, y, slotMachineWidth, slotMachineHeight)
    end, slotMachineX, slotMachineY)
    
    -- Game title with gentle fisheye
    love.graphics.setColor(1, 0.8, 0.2, 0.5)
    love.graphics.setFont(love.graphics.newFont(32))
    Effects.drawWithFisheye(function(x, y)
        love.graphics.print("Rune Spins", x, y)
    end, 520, 60)
    
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.setFont(love.graphics.newFont(28))
    Effects.drawWithFisheye(function(x, y)
        love.graphics.print("Rune Spins", x, y)
    end, 522, 62)
    
    -- Draw payout table, jackpot, and stats WITHOUT fisheye for stability
    Game.drawPayoutTable()
    Game.drawJackpotDisplay()
    Game.drawStatsPanel()
    
    -- Slot machine background with conservative fisheye
    love.graphics.setColor(0.2, 0.15, 0.3)
    Effects.drawWithFisheye(function(x, y, w, h)
        love.graphics.rectangle("fill", x, y, w, h)
    end, Game.ui.reelStartX - 20, Game.ui.reelStartY - 20,
        Game.reelCount * Game.reelWidth + 40, Game.reelHeight + 40)
    
    -- Draw reels with conservative fisheye effect
    for i = 1, Game.reelCount do
        local reel = Game.reels[i]
        local x = Game.ui.reelStartX + (i - 1) * Game.reelWidth
        local y = Game.ui.reelStartY
        
        -- Only apply fisheye to reel backgrounds, not the symbols themselves
        Effects.drawWithFisheye(function(reelX, reelY)
            -- Draw reel background
            love.graphics.setColor(0.1, 0.1, 0.2)
            love.graphics.rectangle("fill", reelX, reelY, Game.reelWidth - 10, Game.reelHeight)
            love.graphics.setColor(0.2, 0.2, 0.3)
            love.graphics.rectangle("fill", reelX + 5, reelY + 5, Game.reelWidth - 20, Game.reelHeight - 10)
        end, x, y)
        
        -- Draw symbols normally to prevent distortion
        reel:draw(x, y, Game.reelWidth - 10, Game.reelHeight)
    end
    
    -- Win line indicators with gentle fisheye
    love.graphics.setColor(1, 1, 1, 0.3)
    for line = 1, 3 do
        local lineY = Game.ui.reelStartY + (line - 1) * (Game.reelHeight / 3) + Game.reelHeight / 6
        local startX = Game.ui.reelStartX
        local endX = Game.ui.reelStartX + Game.reelCount * (Game.reelWidth - 10)
        
        -- Apply gentle fisheye to line endpoints
        local fishStartX, fishStartY = Effects.applyFisheyeTransform(startX, lineY)
        local fishEndX, fishEndY = Effects.applyFisheyeTransform(endX, lineY)
        
        love.graphics.line(fishStartX, fishStartY, fishEndX, fishEndY)
    end
    
    -- Spinning anticipation effects with controlled fisheye
    if Game.state == "spinning" and Game.anticipationBuildup > 0.5 then
        local pulse = math.sin(love.timer.getTime() * 12) * 0.4 + 0.6
        love.graphics.setColor(1, 1, 0, Game.anticipationBuildup * pulse * 0.4)
        
        -- Only slightly increase fisheye intensity during spinning
        local originalIntensity = Effects.fisheye.intensity
        Effects.fisheye.intensity = math.min(originalIntensity * (1 + Game.anticipationBuildup * 0.2), Effects.fisheye.maxIntensity)
        
        Effects.drawWithFisheye(function(x, y, w, h)
            Game.drawOrnateFrame(x, y, w, h)
        end, Game.ui.reelStartX - 30, Game.ui.reelStartY - 30,
            Game.reelCount * Game.reelWidth + 60, Game.reelHeight + 60)
        
        -- Restore original intensity
        Effects.fisheye.intensity = originalIntensity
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

function Game.spin()
    if Game.balance < Game.bet or (Game.state ~= "idle" and not Game.autoSpin.enabled) then
        return
    end
    
    -- Update jackpot
    local jackpotContrib = Game.bet * Game.jackpotContribution
    Game.progressiveJackpot = Game.progressiveJackpot + jackpotContrib
    
    Game.balance = Game.balance - Game.bet
    Game.state = "spinning"
    Game.winAmount = 0
    Game.message = ""
    Game.spinStartTime = 0
    Game.anticipationBuildup = 0
    
    -- Update statistics
    Game.stats.totalSpins = Game.stats.totalSpins + 1
    
    -- Check for progressive jackpot trigger
    if love.math.random() < Game.jackpotChance then
        Game.triggerProgressiveJackpot()
        return
    end
    
    -- Enhanced effects for spinning
    Effects.addScreenShake(0.3, 5)
    Effects.boostFisheyeForSpin()
    Effects.triggerScreenFlash({0.8, 0.9, 1}, 0.2, 0.1)
    Effects.triggerZoomPulse(0.05, 0.3)
    
    -- Start spinning all reels with staggered timing
    for i = 1, Game.reelCount do
        Game.reels[i]:startSpin(i * 0.1)
    end
    
    -- Play spin sound
    Audio.playSpinSound()
    
    -- Handle auto-spin
    if Game.autoSpin.enabled then
        Game.autoSpin.spinsLeft = Game.autoSpin.spinsLeft - 1
        if Game.autoSpin.spinsLeft <= 0 then
            Game.autoSpin.enabled = false
        end
    end
end

function Game.triggerProgressiveJackpot()
    Game.winAmount = Game.progressiveJackpot
    Game.balance = Game.balance + Game.progressiveJackpot
    Game.message = "PROGRESSIVE JACKPOT!!!"
    Game.messageTimer = 8
    Game.lastWinType = "PROGRESSIVE JACKPOT"
    
    -- Update stats
    Game.stats.totalWins = Game.stats.totalWins + 1
    Game.stats.totalWinAmount = Game.stats.totalWinAmount + Game.progressiveJackpot
    Game.stats.biggestWin = math.max(Game.stats.biggestWin, Game.progressiveJackpot)
    
    -- Reset jackpot to base amount
    Game.progressiveJackpot = 15000
    
    -- MASSIVE JUICE for jackpot
    Effects.addScreenShake(3.0, 50)
    Effects.setFisheyeIntensity(2.0, false) -- Extreme fisheye
    Effects.triggerScreenFlash({1, 0.8, 0.2}, 0.8, 1.0)
    Effects.triggerZoomPulse(0.3, 2.0)
    Effects.addExplosionParticles(600, 300, 100, {1, 0.8, 0.2})
    Effects.addWinParticles(600, 300, 300)
    Audio.playJackpotSound()
    
    -- Reset effects after celebration
    love.timer.sleep(0.1)
    Effects.resetFisheyeIntensity()
    
    Game.state = "idle"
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
    if matchCount >= 2 then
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
        
        -- Trigger bonus mode with MASSIVE effects
        if chaosCount >= 3 and not Game.bonusMode then
            Game.bonusMode = true
            Game.bonusSpinsLeft = 5 + chaosCount
            Game.message = "BONUS MODE ACTIVATED!"
            Game.messageTimer = 4
            
            -- Bonus activation effects
            Effects.addScreenShake(1.5, 25)
            Effects.setFisheyeIntensity(1.5, false)
            Effects.triggerScreenFlash({1, 0.4, 0.2}, 0.6, 0.8)
            Effects.triggerZoomPulse(0.2, 1.5)
            Effects.addExplosionParticles(600, 300, 80, {1, 0.2, 0.8})
            
            Audio.playBonusSound()
            
            -- Auto-spin stops on bonus if enabled
            if Game.autoSpin.enabled and Game.autoSpin.stopOnBonus then
                Game.autoSpin.enabled = false
            end
        end
    end
    
    if hasWin then
        Game.winAmount = totalWin
        Game.balance = Game.balance + totalWin
        Game.consecutiveWins = Game.consecutiveWins + 1
        Game.winStreak = Game.winStreak + 1
        
        -- Update statistics
        Game.stats.totalWins = Game.stats.totalWins + 1
        Game.stats.totalWinAmount = Game.stats.totalWinAmount + totalWin
        Game.stats.biggestWin = math.max(Game.stats.biggestWin, totalWin)
        
        -- Determine win tier and message
        local winTier = Game.getWinTier(totalWin)
        Game.lastWinType = winTier.name
        Game.message = winTier.name .. "!"
        Game.messageTimer = 4
        
        -- Update mega win multiplier for streaks
        if Game.consecutiveWins >= 3 then
            Game.megaWinMultiplier = math.min(Game.megaWinMultiplier + 0.5, 5)
        end
        
        -- Enhanced effects based on win tier with MORE JUICE
        local shakeIntensity = math.min(totalWin / 50, 40) -- Doubled intensity
        local shakeDuration = math.min(totalWin / 1000 + 0.5, 2.0) -- Longer shake
        local particleCount = math.min(totalWin / 25, 200) -- More particles
        
        -- Tier-specific effects
        if winTier.name == "LEGENDARY WIN" then
            Effects.addScreenShake(shakeDuration * 2, shakeIntensity * 2)
            Effects.setFisheyeIntensity(2.5, false)
            Effects.triggerScreenFlash({1, 0.2, 0.8}, 1.0, 1.5)
            Effects.triggerZoomPulse(0.4, 2.5)
            Effects.addExplosionParticles(600, 300, particleCount, {1, 0.2, 0.8})
        elseif winTier.name == "MEGA WIN" then
            Effects.addScreenShake(shakeDuration * 1.5, shakeIntensity * 1.5)
            Effects.setFisheyeIntensity(2.0, false)
            Effects.triggerScreenFlash({1, 0.8, 0.2}, 0.8, 1.2)
            Effects.triggerZoomPulse(0.3, 2.0)
            Effects.addExplosionParticles(600, 300, particleCount, {1, 0.8, 0.2})
        elseif string.find(winTier.name, "Win") then
            Effects.addScreenShake(shakeDuration, shakeIntensity)
            Effects.boostFisheyeForWin(winTier.name)
            Effects.triggerScreenFlash({0.2, 1, 0.2}, 0.4, 0.6)
            Effects.triggerZoomPulse(0.15, 1.0)
            Effects.addExplosionParticles(600, 300, particleCount / 2, {0.2, 1, 0.2})
        end
        
        Effects.addWinParticles(600, 300, particleCount)
        Effects.addRuneEffect(winSymbol, 600, 300)
        
        -- Enhanced audio based on win tier
        Audio.playWinSound(winSymbol, winTier.name)
        
        -- Auto-spin stops on big win if enabled
        if Game.autoSpin.enabled and Game.autoSpin.stopOnWin and totalWin >= Game.bet * 10 then
            Game.autoSpin.enabled = false
        end
        
    else
        Game.message = "Try Again!"
        Game.messageTimer = 2
        Game.consecutiveWins = 0
        Game.megaWinMultiplier = 1
        
        -- Reset fisheye on loss
        Effects.resetFisheyeIntensity()
        
        Audio.playLoseSound()
    end
    
    -- Handle bonus mode
    if Game.bonusMode then
        Game.bonusSpinsLeft = Game.bonusSpinsLeft - 1
        if Game.bonusSpinsLeft <= 0 then
            Game.bonusMode = false
            Game.message = "BONUS MODE COMPLETE!"
            Game.messageTimer = 3
            
            -- Bonus end effects
            Effects.addScreenShake(0.8, 15)
            Effects.resetFisheyeIntensity()
            Effects.triggerScreenFlash({0.2, 0.2, 1}, 0.3, 0.5)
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

function Game.drawJackpotDisplay()
    local x = Game.ui.jackpotX
    local y = Game.ui.jackpotY
    
    -- Jackpot panel with pulsing glow
    local pulse = math.sin(love.timer.getTime() * 3) * 0.2 + 0.8
    love.graphics.setColor(0.2, 0.1, 0.1, 0.9)
    love.graphics.rectangle("fill", x - 10, y - 10, 250, 80)
    love.graphics.setColor(1, 0.8, 0.2, pulse)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", x - 10, y - 10, 250, 80)
    love.graphics.setLineWidth(1)
    
    -- Jackpot title
    love.graphics.setColor(1, 0.8, 0.2)
    love.graphics.setFont(love.graphics.newFont(18))
    love.graphics.print("PROGRESSIVE JACKPOT", x, y)
    
    -- Jackpot amount with animation
    love.graphics.setColor(1, 1, 0.3, pulse)
    love.graphics.setFont(love.graphics.newFont(24))
    love.graphics.print(Game.progressiveJackpot .. " TOKENS", x, y + 25)
    
    -- Jackpot chance indicator
    love.graphics.setColor(0.8, 0.8, 0.8)
    love.graphics.setFont(love.graphics.newFont(12))
    love.graphics.print("Every spin has a chance!", x, y + 50)
end

function Game.drawStatsPanel()
    local x = Game.ui.statsX
    local y = Game.ui.statsY
    
    -- Stats panel
    love.graphics.setColor(0.1, 0.1, 0.2, 0.9)
    love.graphics.rectangle("fill", x - 10, y - 10, 250, 200)
    love.graphics.setColor(0.8, 0.6, 0.2)
    love.graphics.rectangle("line", x - 10, y - 10, 250, 200)
    
    -- Stats title
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.setFont(love.graphics.newFont(16))
    love.graphics.print("SESSION STATS", x, y)
    
    -- Stats content
    love.graphics.setFont(love.graphics.newFont(12))
    love.graphics.setColor(0.9, 0.9, 0.9)
    love.graphics.print("Total Spins: " .. Game.stats.totalSpins, x, y + 25)
    love.graphics.print("Total Wins: " .. Game.stats.totalWins, x, y + 40)
    
    local winRate = Game.stats.totalSpins > 0 and (Game.stats.totalWins / Game.stats.totalSpins * 100) or 0
    love.graphics.print("Win Rate: " .. string.format("%.1f", winRate) .. "%", x, y + 55)
    
    love.graphics.print("Win Amount: " .. Game.stats.totalWinAmount, x, y + 70)
    love.graphics.print("Biggest Win: " .. Game.stats.biggestWin, x, y + 85)
    
    local profit = Game.balance - Game.stats.sessionStart
    local profitColor = profit >= 0 and {0.2, 1, 0.2} or {1, 0.2, 0.2}
    love.graphics.setColor(profitColor)
    love.graphics.print("Session P/L: " .. (profit >= 0 and "+" or "") .. profit, x, y + 100)
    
    -- Current streak
    if Game.winStreak > 0 then
        love.graphics.setColor(1, 0.8, 0.2)
        love.graphics.print("Win Streak: " .. Game.winStreak, x, y + 115)
    end
    
    -- Auto-spin status
    if Game.autoSpin.enabled then
        love.graphics.setColor(0.2, 1, 0.2)
        love.graphics.print("Auto-Spin: " .. Game.autoSpin.spinsLeft .. " left", x, y + 130)
    end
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
function Game.getProgressiveJackpot() return Game.progressiveJackpot end
function Game.getAutoSpinStatus() return Game.autoSpin end
function Game.getStats() return Game.stats end

function Game.spin()
    if Game.balance < Game.bet or (Game.state ~= "idle" and not Game.autoSpin.enabled) then
        return
    end
    
    -- Update jackpot
    local jackpotContrib = Game.bet * Game.jackpotContribution
    Game.progressiveJackpot = Game.progressiveJackpot + jackpotContrib
    
    Game.balance = Game.balance - Game.bet
    Game.state = "spinning"
    Game.winAmount = 0
    Game.message = ""
    Game.spinStartTime = 0
    Game.anticipationBuildup = 0
    
    -- Update statistics
    Game.stats.totalSpins = Game.stats.totalSpins + 1
    
    -- Check for progressive jackpot trigger
    if love.math.random() < Game.jackpotChance then
        Game.triggerProgressiveJackpot()
        return
    end
    
    -- Enhanced effects for spinning
    Effects.addScreenShake(0.3, 5)
    Effects.boostFisheyeForSpin()
    Effects.triggerScreenFlash({0.8, 0.9, 1}, 0.2, 0.1)
    Effects.triggerZoomPulse(0.05, 0.3)
    
    -- Start spinning all reels with staggered timing
    for i = 1, Game.reelCount do
        Game.reels[i]:startSpin(i * 0.1)
    end
    
    -- Play spin sound
    Audio.playSpinSound()
    
    -- Handle auto-spin
    if Game.autoSpin.enabled then
        Game.autoSpin.spinsLeft = Game.autoSpin.spinsLeft - 1
        if Game.autoSpin.spinsLeft <= 0 then
            Game.autoSpin.enabled = false
        end
    end
end

function Game.triggerProgressiveJackpot()
    Game.winAmount = Game.progressiveJackpot
    Game.balance = Game.balance + Game.progressiveJackpot
    Game.message = "PROGRESSIVE JACKPOT!!!"
    Game.messageTimer = 8
    Game.lastWinType = "PROGRESSIVE JACKPOT"
    
    -- Update stats
    Game.stats.totalWins = Game.stats.totalWins + 1
    Game.stats.totalWinAmount = Game.stats.totalWinAmount + Game.progressiveJackpot
    Game.stats.biggestWin = math.max(Game.stats.biggestWin, Game.progressiveJackpot)
    
    -- Reset jackpot to base amount
    Game.progressiveJackpot = 15000
    
    -- MASSIVE JUICE for jackpot
    Effects.addScreenShake(3.0, 50)
    Effects.setFisheyeIntensity(2.0, false) -- Extreme fisheye
    Effects.triggerScreenFlash({1, 0.8, 0.2}, 0.8, 1.0)
    Effects.triggerZoomPulse(0.3, 2.0)
    Effects.addExplosionParticles(600, 300, 100, {1, 0.8, 0.2})
    Effects.addWinParticles(600, 300, 300)
    Audio.playJackpotSound()
    
    -- Reset effects after celebration
    love.timer.sleep(0.1)
    Effects.resetFisheyeIntensity()
    
    Game.state = "idle"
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
    if matchCount >= 2 then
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
        
        -- Trigger bonus mode with MASSIVE effects
        if chaosCount >= 3 and not Game.bonusMode then
            Game.bonusMode = true
            Game.bonusSpinsLeft = 5 + chaosCount
            Game.message = "BONUS MODE ACTIVATED!"
            Game.messageTimer = 4
            
            -- Bonus activation effects
            Effects.addScreenShake(1.5, 25)
            Effects.setFisheyeIntensity(1.5, false)
            Effects.triggerScreenFlash({1, 0.4, 0.2}, 0.6, 0.8)
            Effects.triggerZoomPulse(0.2, 1.5)
            Effects.addExplosionParticles(600, 300, 80, {1, 0.2, 0.8})
            
            Audio.playBonusSound()
            
            -- Auto-spin stops on bonus if enabled
            if Game.autoSpin.enabled and Game.autoSpin.stopOnBonus then
                Game.autoSpin.enabled = false
            end
        end
    end
    
    if hasWin then
        Game.winAmount = totalWin
        Game.balance = Game.balance + totalWin
        Game.consecutiveWins = Game.consecutiveWins + 1
        Game.winStreak = Game.winStreak + 1
        
        -- Update statistics
        Game.stats.totalWins = Game.stats.totalWins + 1
        Game.stats.totalWinAmount = Game.stats.totalWinAmount + totalWin
        Game.stats.biggestWin = math.max(Game.stats.biggestWin, totalWin)
        
        -- Determine win tier and message
        local winTier = Game.getWinTier(totalWin)
        Game.lastWinType = winTier.name
        Game.message = winTier.name .. "!"
        Game.messageTimer = 4
        
        -- Update mega win multiplier for streaks
        if Game.consecutiveWins >= 3 then
            Game.megaWinMultiplier = math.min(Game.megaWinMultiplier + 0.5, 5)
        end
        
        -- Enhanced effects based on win tier with MORE JUICE
        local shakeIntensity = math.min(totalWin / 50, 40) -- Doubled intensity
        local shakeDuration = math.min(totalWin / 1000 + 0.5, 2.0) -- Longer shake
        local particleCount = math.min(totalWin / 25, 200) -- More particles
        
        -- Tier-specific effects
        if winTier.name == "LEGENDARY WIN" then
            Effects.addScreenShake(shakeDuration * 2, shakeIntensity * 2)
            Effects.setFisheyeIntensity(2.5, false)
            Effects.triggerScreenFlash({1, 0.2, 0.8}, 1.0, 1.5)
            Effects.triggerZoomPulse(0.4, 2.5)
            Effects.addExplosionParticles(600, 300, particleCount, {1, 0.2, 0.8})
        elseif winTier.name == "MEGA WIN" then
            Effects.addScreenShake(shakeDuration * 1.5, shakeIntensity * 1.5)
            Effects.setFisheyeIntensity(2.0, false)
            Effects.triggerScreenFlash({1, 0.8, 0.2}, 0.8, 1.2)
            Effects.triggerZoomPulse(0.3, 2.0)
            Effects.addExplosionParticles(600, 300, particleCount, {1, 0.8, 0.2})
        elseif string.find(winTier.name, "Win") then
            Effects.addScreenShake(shakeDuration, shakeIntensity)
            Effects.boostFisheyeForWin(winTier.name)
            Effects.triggerScreenFlash({0.2, 1, 0.2}, 0.4, 0.6)
            Effects.triggerZoomPulse(0.15, 1.0)
            Effects.addExplosionParticles(600, 300, particleCount / 2, {0.2, 1, 0.2})
        end
        
        Effects.addWinParticles(600, 300, particleCount)
        Effects.addRuneEffect(winSymbol, 600, 300)
        
        -- Enhanced audio based on win tier
        Audio.playWinSound(winSymbol, winTier.name)
        
        -- Auto-spin stops on big win if enabled
        if Game.autoSpin.enabled and Game.autoSpin.stopOnWin and totalWin >= Game.bet * 10 then
            Game.autoSpin.enabled = false
        end
        
    else
        Game.message = "Try Again!"
        Game.messageTimer = 2
        Game.consecutiveWins = 0
        Game.megaWinMultiplier = 1
        
        -- Reset fisheye on loss
        Effects.resetFisheyeIntensity()
        
        Audio.playLoseSound()
    end
    
    -- Handle bonus mode
    if Game.bonusMode then
        Game.bonusSpinsLeft = Game.bonusSpinsLeft - 1
        if Game.bonusSpinsLeft <= 0 then
            Game.bonusMode = false
            Game.message = "BONUS MODE COMPLETE!"
            Game.messageTimer = 3
            
            -- Bonus end effects
            Effects.addScreenShake(0.8, 15)
            Effects.resetFisheyeIntensity()
            Effects.triggerScreenFlash({0.2, 0.2, 1}, 0.3, 0.5)
        end
    end
    
    Game.state = "idle"
end

return Game
