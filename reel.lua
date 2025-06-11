local Symbol = require("symbol")

local Reel = {}
Reel.__index = Reel

function Reel.new(id, symbolSize)
    local reel = setmetatable({}, Reel)
    
    reel.id = id
    reel.symbols = {}
    reel.symbolSize = symbolSize
    reel.currentPosition = 0
    reel.speed = 0
    reel.spinning = false
    reel.spinDelay = 0
    reel.isWinning = false
    reel.winPulse = 0
    reel.visibleSymbols = 5 -- DQ11 shows 5 symbols per reel
    
    -- Rune symbol distribution (weighted for rarity)
    local symbolWeights = {
        {1, 40}, -- Ice Rune - common
        {2, 35}, -- Fire Rune - common
        {3, 25}, -- Earth Rune - uncommon
        {4, 20}, -- Lightning Rune - uncommon
        {5, 15}, -- Shadow Rune - rare
        {6, 8},  -- Light Rune - very rare
        {7, 5}   -- Chaos Rune - legendary
    }
    
    -- Fill reel with weighted random symbols
    for j = 1, 12 do -- More symbols for smooth scrolling
        local symbol = reel.getWeightedSymbol(symbolWeights)
        table.insert(reel.symbols, symbol)
    end
    
    return reel
end

function Reel.getWeightedSymbol(weights)
    local totalWeight = 0
    for _, weight in ipairs(weights) do
        totalWeight = totalWeight + weight[2]
    end
    
    local random = love.math.random(1, totalWeight)
    local currentWeight = 0
    
    for _, weight in ipairs(weights) do
        currentWeight = currentWeight + weight[2]
        if random <= currentWeight then
            return weight[1]
        end
    end
    
    return 1 -- Default to slime
end

function Reel:startSpin(delay)
    self.spinDelay = delay or 0
    self.spinning = true
    self.speed = 1000 + love.math.random(200, 600)
    self.isWinning = false
end

function Reel:update(dt, reelIndex)
    if self.spinDelay > 0 then
        self.spinDelay = self.spinDelay - dt
        return
    end
    
    if self.spinning then
        -- Deceleration with minimum speed based on reel position
        local minSpeed = 150 + reelIndex * 100
        self.speed = self.speed - 400 * dt
        
        if self.speed <= minSpeed then
            self.spinning = false
            self.speed = 0
            -- Snap to nearest symbol position with easing
            local targetPos = math.floor(self.currentPosition / self.symbolSize) * self.symbolSize
            self.currentPosition = targetPos
        else
            self.currentPosition = self.currentPosition + self.speed * dt
            if self.currentPosition >= self.symbolSize then
                self.currentPosition = self.currentPosition - self.symbolSize
                -- Shift symbols
                local firstSymbol = table.remove(self.symbols, 1)
                table.insert(self.symbols, firstSymbol)
            end
        end
    end
    
    -- Update win animation
    if self.isWinning then
        self.winPulse = self.winPulse + dt * 6
    end
end

function Reel:draw(x, y, width, height)
    -- DQ11 style reel background with gradient
    love.graphics.setColor(0.1, 0.1, 0.2)
    love.graphics.rectangle("fill", x, y, width, height)
    
    -- Inner gradient
    love.graphics.setColor(0.2, 0.2, 0.3)
    love.graphics.rectangle("fill", x + 5, y + 5, width - 10, height - 10)
    
    -- Draw symbols with clipping
    love.graphics.stencil(function()
        love.graphics.rectangle("fill", x, y, width, height)
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    
    for j = 1, #self.symbols do
        local symbolY = y + (j - 1) * self.symbolSize - self.currentPosition
        if symbolY > y - self.symbolSize and symbolY < y + height then
            -- Win highlight effect
            if self.isWinning and self:isSymbolInWinZone(j) then
                local pulse = math.sin(self.winPulse) * 0.3 + 0.7
                love.graphics.setColor(1, 1, 0, pulse * 0.4)
                love.graphics.rectangle("fill", x, symbolY, width, self.symbolSize)
            end
            
            Symbol.draw(self.symbols[j], x + width / 2, symbolY + self.symbolSize / 2, self.symbolSize)
        end
    end
    
    love.graphics.setStencilTest()
    
    -- DQ11 style reel separators
    love.graphics.setColor(0.3, 0.3, 0.4)
    for line = 1, self.visibleSymbols - 1 do
        local lineY = y + line * self.symbolSize
        love.graphics.line(x + 5, lineY, x + width - 5, lineY)
    end
    
    -- Spinning effect
    if self.spinning and self.speed > 500 then
        love.graphics.setColor(1, 1, 1, 0.1)
        for i = 1, 5 do
            love.graphics.rectangle("fill", x, y + i * 30, width, 3)
        end
    end
end

function Reel:getSymbolAt(position)
    -- Get symbol at specific position (1 = top, 2 = middle, etc.)
    local index = math.floor(self.currentPosition / self.symbolSize) + position
    return self.symbols[((index - 1) % #self.symbols) + 1]
end

function Reel:hasBonus()
    -- Check if any visible symbol is a chaos rune (bonus trigger)
    for i = 1, self.visibleSymbols do
        if self:getSymbolAt(i) == 7 then -- Chaos rune
            return true
        end
    end
    return false
end

function Reel:isSymbolInWinZone(symbolIndex)
    -- Check if symbol is in the visible win area
    local visibleStart = math.floor(self.currentPosition / self.symbolSize) + 1
    local visibleEnd = visibleStart + self.visibleSymbols - 1
    return symbolIndex >= visibleStart and symbolIndex <= visibleEnd
end

function Reel:isSpinning()
    return self.spinning or self.spinDelay > 0
end

function Reel:getVisibleSymbol()
    return self.symbols[2] -- Middle symbol
end

function Reel:setWinning(winning)
    self.isWinning = winning
    self.winPulse = 0
end

return Reel
