local Symbol = {}

local symbolColors = {
    {0.4, 0.8, 1},   -- Ice Rune - Cyan
    {1, 0.4, 0.2},   -- Fire Rune - Orange-Red
    {0.2, 0.8, 0.3}, -- Earth Rune - Green
    {0.8, 0.8, 0.3}, -- Lightning Rune - Yellow
    {0.8, 0.3, 1},   -- Shadow Rune - Purple
    {1, 0.8, 0.2},   -- Light Rune - Gold
    {1, 0.2, 0.8}    -- Chaos Rune - Magenta
}

local runeNames = {
    "Ice", "Fire", "Earth", "Lightning", "Shadow", "Light", "Chaos"
}

function Symbol.draw(symbolIndex, x, y, symbolSize)
    local color = symbolColors[symbolIndex]
    local size = symbolSize * 0.9
    
    -- Enhanced drop shadow with magical glow
    for i = 1, 4 do
        love.graphics.setColor(0, 0, 0, 0.15 - i * 0.03)
        local shadowOffset = 2 + i
        Symbol.drawRuneShape(symbolIndex, x + shadowOffset, y + shadowOffset, size, {0, 0, 0, 0.15 - i * 0.03})
    end
    
    -- Magical aura effect
    love.graphics.setColor(color[1], color[2], color[3], 0.2)
    Symbol.drawRuneShape(symbolIndex, x, y, size * 1.2, {color[1], color[2], color[3], 0.2})
    
    -- Main rune
    Symbol.drawRuneShape(symbolIndex, x, y, size, color)
    
    -- Add magical effects
    Symbol.addMagicalEffects(symbolIndex, x, y, size)
end

function Symbol.drawRuneShape(symbolIndex, x, y, size, color)
    if symbolIndex == 1 then -- Ice Rune
        Symbol.drawIceRune(x, y, size, color)
    elseif symbolIndex == 2 then -- Fire Rune
        Symbol.drawFireRune(x, y, size, color)
    elseif symbolIndex == 3 then -- Earth Rune
        Symbol.drawEarthRune(x, y, size, color)
    elseif symbolIndex == 4 then -- Lightning Rune
        Symbol.drawLightningRune(x, y, size, color)
    elseif symbolIndex == 5 then -- Shadow Rune
        Symbol.drawShadowRune(x, y, size, color)
    elseif symbolIndex == 6 then -- Light Rune
        Symbol.drawLightRune(x, y, size, color)
    elseif symbolIndex == 7 then -- Chaos Rune
        Symbol.drawChaosRune(x, y, size, color)
    end
end

function Symbol.drawIceRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Hexagonal crystal base
    local points = {}
    for i = 0, 5 do
        local angle = i * math.pi / 3
        table.insert(points, x + math.cos(angle) * size/3)
        table.insert(points, y + math.sin(angle) * size/3)
    end
    love.graphics.polygon("fill", points)
    
    if color[4] and color[4] > 0.3 then -- Not shadow
        -- Inner crystal lines
        love.graphics.setColor(1, 1, 1, 0.8)
        love.graphics.setLineWidth(2)
        for i = 0, 5 do
            local angle = i * math.pi / 3
            love.graphics.line(x, y, x + math.cos(angle) * size/4, y + math.sin(angle) * size/4)
        end
        
        -- Ice spikes
        love.graphics.setColor(color[1] * 1.2, color[2] * 1.2, color[3] * 1.2, 0.9)
        for i = 0, 2 do
            local angle = i * math.pi * 2 / 3
            local spikeTip = {x + math.cos(angle) * size/2, y + math.sin(angle) * size/2}
            love.graphics.polygon("fill", x, y, spikeTip[1], spikeTip[2], 
                                 x + math.cos(angle + 0.3) * size/4, y + math.sin(angle + 0.3) * size/4)
        end
        love.graphics.setLineWidth(1)
    end
end

function Symbol.drawFireRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Flame shape
    local flamePoints = {
        x, y + size/2,
        x - size/3, y + size/4,
        x - size/4, y,
        x - size/6, y - size/3,
        x, y - size/2,
        x + size/6, y - size/3,
        x + size/4, y,
        x + size/3, y + size/4
    }
    love.graphics.polygon("fill", flamePoints)
    
    if color[4] and color[4] > 0.3 then
        -- Inner flames
        love.graphics.setColor(1, 1, 0.3, 0.8)
        local innerFlame = {
            x, y + size/3,
            x - size/6, y + size/8,
            x - size/8, y - size/8,
            x, y - size/3,
            x + size/8, y - size/8,
            x + size/6, y + size/8
        }
        love.graphics.polygon("fill", innerFlame)
        
        -- Fire core
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.circle("fill", x, y - size/8, size/12)
    end
end

function Symbol.drawEarthRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Square with diamond inside (earth stability)
    love.graphics.rectangle("fill", x - size/3, y - size/3, size/1.5, size/1.5)
    
    if color[4] and color[4] > 0.3 then
        -- Inner diamond
        love.graphics.setColor(0.6, 0.4, 0.2)
        love.graphics.polygon("fill", x, y - size/4, x + size/4, y, x, y + size/4, x - size/4, y)
        
        -- Earth lines (like mountain ranges)
        love.graphics.setColor(0.4, 0.3, 0.1)
        love.graphics.setLineWidth(3)
        for i = -1, 1 do
            love.graphics.line(x - size/3, y + i * size/8, x + size/3, y + i * size/8)
        end
        love.graphics.setLineWidth(1)
        
        -- Corner dots (earth power points)
        love.graphics.setColor(0.8, 0.6, 0.3)
        love.graphics.circle("fill", x - size/4, y - size/4, size/20)
        love.graphics.circle("fill", x + size/4, y - size/4, size/20)
        love.graphics.circle("fill", x - size/4, y + size/4, size/20)
        love.graphics.circle("fill", x + size/4, y + size/4, size/20)
    end
end

function Symbol.drawLightningRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Lightning bolt shape
    local boltPoints = {
        x - size/6, y - size/2,
        x + size/8, y - size/2,
        x - size/8, y - size/8,
        x + size/4, y - size/8,
        x - size/4, y + size/2,
        x - size/8, y + size/8,
        x - size/3, y + size/8
    }
    love.graphics.polygon("fill", boltPoints)
    
    if color[4] and color[4] > 0.3 then
        -- Electric core
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.setLineWidth(3)
        love.graphics.line(x - size/8, y - size/3, x + size/12, y, x - size/6, y + size/3)
        love.graphics.setLineWidth(1)
        
        -- Electric sparks
        love.graphics.setColor(1, 1, 0.8, 0.7)
        for i = 1, 6 do
            local angle = (i - 1) * math.pi / 3
            local sparkSize = size/8
            love.graphics.line(
                x + math.cos(angle) * size/4,
                y + math.sin(angle) * size/4,
                x + math.cos(angle) * (size/4 + sparkSize),
                y + math.sin(angle) * (size/4 + sparkSize)
            )
        end
    end
end

function Symbol.drawShadowRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Crescent moon shape
    love.graphics.circle("fill", x, y, size/3)
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.circle("fill", x + size/8, y - size/8, size/3)
    
    if color[4] and color[4] > 0.3 then
        -- Shadow wisps
        love.graphics.setColor(color[1], color[2], color[3], 0.6)
        for i = 1, 5 do
            local angle = (i - 1) * math.pi * 2 / 5 + love.timer.getTime()
            local wispX = x + math.cos(angle) * size/2
            local wispY = y + math.sin(angle) * size/2
            love.graphics.circle("fill", wispX, wispY, size/20)
        end
        
        -- Dark energy core
        love.graphics.setColor(0.5, 0.2, 0.8, 0.8)
        love.graphics.circle("fill", x - size/8, y + size/8, size/12)
    end
end

function Symbol.drawLightRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Eight-pointed star (light rays)
    local starPoints = {}
    for i = 0, 15 do
        local angle = i * math.pi / 8
        local radius = (i % 2 == 0) and size/2.5 or size/6
        table.insert(starPoints, x + math.cos(angle) * radius)
        table.insert(starPoints, y + math.sin(angle) * radius)
    end
    love.graphics.polygon("fill", starPoints)
    
    if color[4] and color[4] > 0.3 then
        -- Radiant core
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.circle("fill", x, y, size/8)
        
        -- Light rays
        love.graphics.setColor(1, 1, 0.8, 0.6)
        love.graphics.setLineWidth(2)
        for i = 0, 7 do
            local angle = i * math.pi / 4
            love.graphics.line(x, y, 
                              x + math.cos(angle) * size/1.8, 
                              y + math.sin(angle) * size/1.8)
        end
        love.graphics.setLineWidth(1)
    end
end

function Symbol.drawChaosRune(x, y, size, color)
    love.graphics.setColor(color)
    
    -- Chaotic spiral shape
    local points = {}
    for i = 0, 50 do
        local t = i / 50
        local angle = t * math.pi * 6 + love.timer.getTime() * 2
        local radius = size/3 * (1 - t * 0.8)
        table.insert(points, x + math.cos(angle) * radius)
        table.insert(points, y + math.sin(angle) * radius)
    end
    
    -- Draw spiral as connected lines
    love.graphics.setLineWidth(4)
    for i = 1, #points - 2, 2 do
        if points[i + 2] and points[i + 3] then
            love.graphics.line(points[i], points[i + 1], points[i + 2], points[i + 3])
        end
    end
    love.graphics.setLineWidth(1)
    
    if color[4] and color[4] > 0.3 then
        -- Chaos energy bursts
        love.graphics.setColor(1, 0.5, 1, 0.8)
        for i = 1, 8 do
            local angle = (i - 1) * math.pi / 4 + love.timer.getTime() * 3
            local burstSize = size/6 + math.sin(love.timer.getTime() * 5 + i) * size/12
            love.graphics.circle("fill", 
                                x + math.cos(angle) * size/3, 
                                y + math.sin(angle) * size/3, 
                                burstSize)
        end
    end
end

function Symbol.addMagicalEffects(symbolIndex, x, y, size)
    if symbolIndex == 1 then -- Ice - crystalline sparkles
        love.graphics.setColor(0.8, 0.9, 1, 0.6)
        for i = 1, 3 do
            local sparkleX = x + (love.math.random() - 0.5) * size
            local sparkleY = y + (love.math.random() - 0.5) * size
            love.graphics.circle("fill", sparkleX, sparkleY, 1)
        end
    elseif symbolIndex == 2 then -- Fire - ember particles
        love.graphics.setColor(1, 0.6, 0.2, 0.7)
        for i = 1, 4 do
            local emberX = x + (love.math.random() - 0.5) * size/2
            local emberY = y + (love.math.random() - 0.5) * size/2
            love.graphics.circle("fill", emberX, emberY, 2)
        end
    elseif symbolIndex == 6 then -- Light - radiant glow
        love.graphics.setColor(1, 1, 0.8, 0.3)
        love.graphics.circle("line", x, y, size/1.5)
        love.graphics.circle("line", x, y, size/2)
    elseif symbolIndex == 7 then -- Chaos - reality distortion
        love.graphics.setColor(1, 0.2, 0.8, 0.4)
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", x, y, size/1.3 + math.sin(love.timer.getTime() * 8) * size/8)
        love.graphics.setLineWidth(1)
    end
end

function Symbol.getRuneName(symbolIndex)
    return runeNames[symbolIndex] or "Unknown"
end

return Symbol
