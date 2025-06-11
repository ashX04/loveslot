local Effects = {}

function Effects.init()
    Effects.screenShake = {x = 0, y = 0, intensity = 0, duration = 0}
    Effects.particles = {}
end

function Effects.addScreenShake(duration, intensity)
    Effects.screenShake.duration = duration
    Effects.screenShake.maxDuration = duration
    Effects.screenShake.intensity = intensity
end

function Effects.addWinParticles(x, y, count)
    count = count or 30
    for i = 1, count do
        local particle = {
            x = x + (love.math.random() - 0.5) * 200,
            y = y + (love.math.random() - 0.5) * 100,
            vx = (love.math.random() - 0.5) * 400,
            vy = -love.math.random() * 200 - 100,
            r = love.math.random(),
            g = love.math.random(),
            b = love.math.random(),
            alpha = 1,
            size = love.math.random() * 6 + 3,
            life = love.math.random() * 3 + 2,
            maxLife = 0,
            type = "sparkle"
        }
        particle.maxLife = particle.life
        table.insert(Effects.particles, particle)
    end
end

function Effects.addRuneEffect(runeType, x, y)
    local particleCount = 20
    local symbolColors = {
        {0.4, 0.8, 1},   -- Ice
        {1, 0.4, 0.2},   -- Fire
        {0.2, 0.8, 0.3}, -- Earth
        {0.8, 0.8, 0.3}, -- Lightning
        {0.8, 0.3, 1},   -- Shadow
        {1, 0.8, 0.2},   -- Light
        {1, 0.2, 0.8}    -- Chaos
    }
    
    local color = symbolColors[runeType] or {1, 1, 1}
    
    for i = 1, particleCount do
        local particle = {
            x = x + (love.math.random() - 0.5) * 150,
            y = y + (love.math.random() - 0.5) * 75,
            vx = (love.math.random() - 0.5) * 300,
            vy = -love.math.random() * 150 - 75,
            r = color[1],
            g = color[2],
            b = color[3],
            alpha = 1,
            size = love.math.random() * 8 + 4,
            life = love.math.random() * 2.5 + 1.5,
            maxLife = 0,
            type = "rune",
            runeType = runeType
        }
        particle.maxLife = particle.life
        table.insert(Effects.particles, particle)
    end
end

function Effects.update(dt)
    -- Update screen shake
    if Effects.screenShake.duration > 0 then
        Effects.screenShake.duration = Effects.screenShake.duration - dt
        local intensity = Effects.screenShake.intensity * (Effects.screenShake.duration / Effects.screenShake.maxDuration)
        Effects.screenShake.x = (love.math.random() - 0.5) * intensity
        Effects.screenShake.y = (love.math.random() - 0.5) * intensity
    else
        Effects.screenShake.x = 0
        Effects.screenShake.y = 0
    end
    
    -- Update particles with enhanced behavior
    for i = #Effects.particles, 1, -1 do
        local p = Effects.particles[i]
        
        if p.type == "rune" then
            -- Rune particles have special movement
            p.x = p.x + p.vx * dt * 0.8
            p.y = p.y + p.vy * dt * 0.8
            p.vy = p.vy + 150 * dt -- Less gravity for magical effect
            
            -- Add floating effect
            p.x = p.x + math.sin(love.timer.getTime() * 3 + i) * 20 * dt
        else
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.vy = p.vy + 200 * dt -- Normal gravity
        end
        
        p.life = p.life - dt
        p.alpha = p.life / p.maxLife
        
        if p.life <= 0 then
            table.remove(Effects.particles, i)
        end
    end
end

function Effects.preRender()
    love.graphics.push()
    love.graphics.translate(Effects.screenShake.x, Effects.screenShake.y)
end

function Effects.draw()
    -- Draw particles with enhanced effects
    for _, p in ipairs(Effects.particles) do
        if p.type == "rune" then
            -- Rune particles glow
            love.graphics.setColor(p.r, p.g, p.b, p.alpha * 0.3)
            love.graphics.circle("fill", p.x, p.y, p.size * 2)
        end
        
        love.graphics.setColor(p.r, p.g, p.b, p.alpha)
        love.graphics.circle("fill", p.x, p.y, p.size)
        
        -- Add sparkle effect for special particles
        if p.type == "rune" and p.alpha > 0.5 then
            love.graphics.setColor(1, 1, 1, p.alpha * 0.8)
            love.graphics.circle("fill", p.x, p.y, p.size * 0.3)
        end
    end
    
    love.graphics.pop()
end

return Effects
