local Game = {}

function love.load()
    love.window.setTitle("Love Slots")
    love.window.setMode(800, 600)
    
    -- Game state
    Game.state = "idle" -- idle, spinning, stopped
    Game.balance = 1000
    Game.bet = 10
    Game.minBet = 5
    Game.maxBet = 100
    Game.winAmount = 0
    Game.message = ""
    Game.messageTimer = 0
    
    -- Reel configuration
    Game.reels = {}
    Game.reelCount = 3
    Game.symbolsPerReel = 5
    Game.reelWidth = 120
    Game.reelHeight = 400
    Game.symbolSize = 80
    
    -- Symbols (using numbers for simplicity)
    Game.symbols = {"🍒", "🍋", "🍊", "🍇", "⭐", "💎", "7️⃣"}
    Game.symbolColors = {
        {1, 0.2, 0.2}, -- Cherry - Red
        {1, 1, 0.2},   -- Lemon - Yellow
        {1, 0.6, 0.2}, -- Orange - Orange
        {0.6, 0.2, 1}, -- Grape - Purple
        {1, 1, 0.5},   -- Star - Gold
        {0.5, 0.8, 1}, -- Diamond - Light Blue
        {1, 0.8, 0.2}  -- Seven - Gold
    }
    
    -- Payouts (for 3 matches)
    Game.payouts = {15, 20, 25, 30, 50, 100, 200}
    
    -- Initialize reels
    for i = 1, Game.reelCount do
        Game.reels[i] = {
            symbols = {},
            targetPosition = 0,
            currentPosition = 0,
            speed = 0,
            spinning = false
        }
        
        -- Fill reel with random symbols
        for j = 1, Game.symbolsPerReel + 3 do -- Extra symbols for smooth scrolling
            table.insert(Game.reels[i].symbols, love.math.random(1, #Game.symbols))
        end
    end
    
    -- UI positions
    Game.ui = {
        reelStartX = 200,
        reelStartY = 100,
        buttonY = 520,
        balanceX = 50,
        balanceY = 50,
        betX = 50,
        betY = 80,
        messageX = 400,
        messageY = 30
    }
end

function love.update(dt)
    -- Update message timer
    if Game.messageTimer > 0 then
        Game.messageTimer = Game.messageTimer - dt
        if Game.messageTimer <= 0 then
            Game.message = ""
        end
    end
    
    -- Update spinning reels
    if Game.state == "spinning" then
        local allStopped = true
        
        for i = 1, Game.reelCount do
            local reel = Game.reels[i]
            if reel.spinning then
                reel.speed = reel.speed - 800 * dt -- Deceleration
                if reel.speed <= 100 + i * 50 then -- Stop reels sequentially
                    reel.spinning = false
                    reel.speed = 0
                    -- Snap to nearest symbol position
                    reel.currentPosition = math.floor(reel.currentPosition / Game.symbolSize) * Game.symbolSize
                else
                    reel.currentPosition = reel.currentPosition + reel.speed * dt
                    if reel.currentPosition >= Game.symbolSize then
                        reel.currentPosition = reel.currentPosition - Game.symbolSize
                        -- Shift symbols
                        local firstSymbol = table.remove(reel.symbols, 1)
                        table.insert(reel.symbols, firstSymbol)
                    end
                    allStopped = false
                end
            end
        end
        
        if allStopped then
            Game.state = "stopped"
            checkWin()
        end
    end
end

function love.draw()
    -- Background
    love.graphics.setColor(0.1, 0.3, 0.1)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Game title
    love.graphics.setColor(1, 1, 0.5)
    love.graphics.setFont(love.graphics.newFont(24))
    love.graphics.print("LOVE SLOTS", 300, 10)
    
    -- Draw slot machine frame
    love.graphics.setColor(0.4, 0.3, 0.2)
    love.graphics.rectangle("fill", Game.ui.reelStartX - 20, Game.ui.reelStartY - 20, 
                           Game.reelCount * Game.reelWidth + 40, Game.reelHeight + 40)
    
    -- Draw reels
    for i = 1, Game.reelCount do
        local reel = Game.reels[i]
        local x = Game.ui.reelStartX + (i - 1) * Game.reelWidth
        local y = Game.ui.reelStartY
        
        -- Reel background
        love.graphics.setColor(0.9, 0.9, 0.9)
        love.graphics.rectangle("fill", x, y, Game.reelWidth - 10, Game.reelHeight)
        
        -- Draw symbols
        love.graphics.stencil(function()
            love.graphics.rectangle("fill", x, y, Game.reelWidth - 10, Game.reelHeight)
        end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        
        for j = 1, #reel.symbols do
            local symbolY = y + (j - 1) * Game.symbolSize - reel.currentPosition
            if symbolY > y - Game.symbolSize and symbolY < y + Game.reelHeight then
                drawSymbol(reel.symbols[j], x + (Game.reelWidth - 10) / 2, symbolY + Game.symbolSize / 2)
            end
        end
        
        love.graphics.setStencilTest()
        
        -- Winning line indicators
        love.graphics.setColor(1, 1, 1, 0.3)
        for line = 1, 3 do
            local lineY = y + (line - 1) * Game.symbolSize + Game.symbolSize / 2 + Game.symbolSize
            love.graphics.line(x, lineY, x + Game.reelWidth - 10, lineY)
        end
    end
    
    -- UI Elements
    love.graphics.setFont(love.graphics.newFont(18))
    
    -- Balance
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Balance: $" .. Game.balance, Game.ui.balanceX, Game.ui.balanceY)
    
    -- Bet
    love.graphics.print("Bet: $" .. Game.bet, Game.ui.betX, Game.ui.betY)
    
    -- Win amount
    if Game.winAmount > 0 then
        love.graphics.setColor(0.5, 1, 0.5)
        love.graphics.print("WIN: $" .. Game.winAmount, Game.ui.betX, Game.ui.betY + 30)
    end
    
    -- Message
    if Game.message ~= "" then
        love.graphics.setColor(1, 1, 0.5)
        love.graphics.setFont(love.graphics.newFont(20))
        love.graphics.printf(Game.message, Game.ui.messageX - 100, Game.ui.messageY, 200, "center")
    end
    
    -- Buttons
    drawButton("SPIN", 300, Game.ui.buttonY, 100, 40, Game.state == "idle" and Game.balance >= Game.bet)
    drawButton("BET +", 420, Game.ui.buttonY, 60, 40, Game.bet < Game.maxBet)
    drawButton("BET -", 490, Game.ui.buttonY, 60, 40, Game.bet > Game.minBet)
    drawButton("MAX BET", 560, Game.ui.buttonY, 80, 40, Game.bet < Game.maxBet)
end

function drawSymbol(symbolIndex, x, y)
    local color = Game.symbolColors[symbolIndex]
    love.graphics.setColor(color)
    
    local size = Game.symbolSize * 0.6
    
    if symbolIndex == 1 then -- Cherry
        love.graphics.circle("fill", x, y, size / 3)
        love.graphics.setColor(0.2, 0.8, 0.2)
        love.graphics.rectangle("fill", x - 2, y - size / 3, 4, size / 6)
    elseif symbolIndex == 2 then -- Lemon
        love.graphics.ellipse("fill", x, y, size / 2.5, size / 2)
    elseif symbolIndex == 3 then -- Orange
        love.graphics.circle("fill", x, y, size / 3)
    elseif symbolIndex == 4 then -- Grape
        for i = 0, 2 do
            for j = 0, 1 do
                love.graphics.circle("fill", x - 10 + j * 10 + i * 5, y - 15 + i * 8, 6)
            end
        end
    elseif symbolIndex == 5 then -- Star
        drawStar(x, y, size / 3, 5)
    elseif symbolIndex == 6 then -- Diamond
        love.graphics.polygon("fill", x, y - size / 3, x + size / 4, y, x, y + size / 3, x - size / 4, y)
    elseif symbolIndex == 7 then -- Seven
        love.graphics.setFont(love.graphics.newFont(size / 2))
        love.graphics.printf("7", x - size / 4, y - size / 4, size / 2, "center")
    end
end

function drawStar(x, y, radius, points)
    local angle = -math.pi / 2
    local vertices = {}
    
    for i = 1, points * 2 do
        local r = (i % 2 == 1) and radius or radius / 2
        table.insert(vertices, x + math.cos(angle) * r)
        table.insert(vertices, y + math.sin(angle) * r)
        angle = angle + math.pi / points
    end
    
    love.graphics.polygon("fill", vertices)
end

function drawButton(text, x, y, width, height, enabled)
    if enabled then
        love.graphics.setColor(0.2, 0.6, 0.2)
    else
        love.graphics.setColor(0.3, 0.3, 0.3)
    end
    
    love.graphics.rectangle("fill", x, y, width, height)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", x, y, width, height)
    
    if enabled then
        love.graphics.setColor(1, 1, 1)
    else
        love.graphics.setColor(0.6, 0.6, 0.6)
    end
    
    love.graphics.setFont(love.graphics.newFont(16))
    love.graphics.printf(text, x, y + height / 2 - 8, width, "center")
end

function love.mousepressed(x, y, button)
    if button == 1 then -- Left click
        -- Spin button
        if isInButton(x, y, 300, Game.ui.buttonY, 100, 40) and Game.state == "idle" and Game.balance >= Game.bet then
            spin()
        end
        
        -- Bet + button
        if isInButton(x, y, 420, Game.ui.buttonY, 60, 40) and Game.bet < Game.maxBet then
            Game.bet = math.min(Game.bet + 5, Game.maxBet)
        end
        
        -- Bet - button
        if isInButton(x, y, 490, Game.ui.buttonY, 60, 40) and Game.bet > Game.minBet then
            Game.bet = math.max(Game.bet - 5, Game.minBet)
        end
        
        -- Max bet button
        if isInButton(x, y, 560, Game.ui.buttonY, 80, 40) and Game.bet < Game.maxBet then
            Game.bet = Game.maxBet
        end
    end
end

function isInButton(x, y, bx, by, width, height)
    return x >= bx and x <= bx + width and y >= by and y <= by + height
end

function spin()
    if Game.balance < Game.bet then
        return
    end
    
    Game.balance = Game.balance - Game.bet
    Game.state = "spinning"
    Game.winAmount = 0
    Game.message = ""
    
    -- Start spinning all reels
    for i = 1, Game.reelCount do
        Game.reels[i].spinning = true
        Game.reels[i].speed = 800 + love.math.random(200, 400)
    end
end

function checkWin()
    -- Get visible symbols (middle row)
    local visibleSymbols = {}
    for i = 1, Game.reelCount do
        visibleSymbols[i] = Game.reels[i].symbols[2] -- Middle symbol
    end
    
    -- Check for winning combinations
    local isWin = true
    for i = 2, Game.reelCount do
        if visibleSymbols[i] ~= visibleSymbols[1] then
            isWin = false
            break
        end
    end
    
    if isWin then
        local symbolIndex = visibleSymbols[1]
        Game.winAmount = Game.bet * (Game.payouts[symbolIndex] / 10)
        Game.balance = Game.balance + Game.winAmount
        Game.message = "WIN!"
        Game.messageTimer = 3
        
        -- Generate win sound
        local sound = love.audio.newSource(generateWinSound(), "static")
        sound:play()
    else
        Game.message = "Try Again!"
        Game.messageTimer = 2
    end
    
    Game.state = "idle"
end

function generateWinSound()
    local sampleRate = 44100
    local duration = 0.5
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        local frequency = 440 + math.sin(t * 10) * 200
        local sample = math.sin(2 * math.pi * frequency * t) * 0.3 * (1 - t / duration)
        soundData:setSample(i, sample)
    end
    
    return soundData
end

function love.keypressed(key)
    if key == "space" and Game.state == "idle" and Game.balance >= Game.bet then
        spin()
    elseif key == "up" and Game.bet < Game.maxBet then
        Game.bet = math.min(Game.bet + 5, Game.maxBet)
    elseif key == "down" and Game.bet > Game.minBet then
        Game.bet = math.max(Game.bet - 5, Game.minBet)
    end
end
