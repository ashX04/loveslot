local Effects = {}

function Effects.init()
    Effects.screenShake = {x = 0, y = 0, intensity = 0, duration = 0}
    Effects.particles = {}
    
    -- Reduced fisheye effect properties for better control
    Effects.fisheye = {
        enabled = true,
        baseIntensity = 0.08, -- Much smaller base intensity
        currentIntensity = 0.08,
        targetIntensity = 0.08,
        pulseIntensity = 0.03, -- Smaller pulse
        spinBoost = 0.15, -- Smaller boost during spinning
        winBoost = 0.25, -- Smaller boost during wins
        centerX = 0,
        centerY = 0,
        animationTime = 0,
        maxIntensity = 0.4 -- Hard cap on intensity
    }
    
    -- Chromatic aberration effect
    Effects.chromaticAberration = {
        enabled = true,
        intensity = 2.0,
        maxIntensity = 8.0
    }
    
    -- Screen flash effects
    Effects.screenFlash = {
        active = false,
        intensity = 0,
        duration = 0,
        color = {1, 1, 1}
    }
    
    -- Zoom pulse effect
    Effects.zoomPulse = {
        enabled = false,
        intensity = 0,
        duration = 0,
        baseScale = 1.0,
        currentScale = 1.0
    }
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
    -- Update fisheye animation
    Effects.fisheye.animationTime = Effects.fisheye.animationTime + dt
    
    -- Smooth fisheye intensity transitions
    local intensityDiff = Effects.fisheye.targetIntensity - Effects.fisheye.currentIntensity
    Effects.fisheye.currentIntensity = Effects.fisheye.currentIntensity + intensityDiff * dt * 5
    
    -- Add constant pulsing to fisheye
    local pulse = math.sin(Effects.fisheye.animationTime * 4) * Effects.fisheye.pulseIntensity
    Effects.fisheye.intensity = Effects.fisheye.currentIntensity + pulse
    
    -- Update screen shake
    if Effects.screenShake.duration > 0 then
        Effects.screenShake.duration = Effects.screenShake.duration - dt
        local intensity = Effects.screenShake.intensity * (Effects.screenShake.duration / Effects.screenShake.maxDuration)
        
        -- More dramatic screen shake with rotation
        Effects.screenShake.x = (love.math.random() - 0.5) * intensity
        Effects.screenShake.y = (love.math.random() - 0.5) * intensity
        Effects.screenShake.rotation = (love.math.random() - 0.5) * intensity * 0.02
    else
        Effects.screenShake.x = 0
        Effects.screenShake.y = 0
        Effects.screenShake.rotation = 0
    end
    
    -- Update screen flash
    if Effects.screenFlash.active then
        Effects.screenFlash.duration = Effects.screenFlash.duration - dt
        Effects.screenFlash.intensity = math.max(0, Effects.screenFlash.intensity - dt * 3)
        if Effects.screenFlash.duration <= 0 then
            Effects.screenFlash.active = false
        end
    end
    
    -- Update zoom pulse
    if Effects.zoomPulse.enabled then
        Effects.zoomPulse.duration = Effects.zoomPulse.duration - dt
        local progress = 1 - (Effects.zoomPulse.duration / Effects.zoomPulse.maxDuration)
        local easeOut = 1 - math.pow(1 - progress, 3)
        Effects.zoomPulse.currentScale = Effects.zoomPulse.baseScale + 
            (Effects.zoomPulse.intensity * math.sin(progress * math.pi) * (1 - easeOut))
        
        if Effects.zoomPulse.duration <= 0 then
            Effects.zoomPulse.enabled = false
            Effects.zoomPulse.currentScale = Effects.zoomPulse.baseScale
        end
    end
    
    -- Update particles with enhanced behavior
    for i = #Effects.particles, 1, -1 do
        local p = Effects.particles[i]
        
        if p.type == "rune" then
            -- Rune particles have special movement with fisheye interaction
            p.x = p.x + p.vx * dt * 0.8
            p.y = p.y + p.vy * dt * 0.8
            p.vy = p.vy + 150 * dt
            
            -- Particles swirl around screen center when fisheye is strong
            if Effects.fisheye.intensity > 0.3 then
                local centerX = Effects.fisheye.centerX
                local centerY = Effects.fisheye.centerY
                local angle = math.atan2(p.y - centerY, p.x - centerX)
                local swirl = Effects.fisheye.intensity * 50 * dt
                p.x = p.x + math.cos(angle + swirl) * 20 * dt
                p.y = p.y + math.sin(angle + swirl) * 20 * dt
            end
        elseif p.type == "explosion" then
            -- Explosion particles expand outward
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.size = p.size + p.growthRate * dt
        else
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.vy = p.vy + 200 * dt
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
    
    -- Apply zoom pulse
    if Effects.zoomPulse.enabled then
        local centerX = love.graphics.getWidth() / 2
        local centerY = love.graphics.getHeight() / 2
        love.graphics.translate(centerX, centerY)
        love.graphics.scale(Effects.zoomPulse.currentScale)
        love.graphics.translate(-centerX, -centerY)
    end
    
    -- Apply screen shake with rotation
    love.graphics.translate(Effects.screenShake.x, Effects.screenShake.y)
    if Effects.screenShake.rotation then
        local centerX = love.graphics.getWidth() / 2
        local centerY = love.graphics.getHeight() / 2
        love.graphics.translate(centerX, centerY)
        love.graphics.rotate(Effects.screenShake.rotation or 0)
        love.graphics.translate(-centerX, -centerY)
    end
    
    -- Update fisheye center
    Effects.fisheye.centerX = love.graphics.getWidth() / 2
    Effects.fisheye.centerY = love.graphics.getHeight() / 2
end

function Effects.postRender()
    love.graphics.pop()
end

function Effects.applyFisheyeTransform(x, y)
    if not Effects.fisheye.enabled then
        return x, y
    end
    
    local centerX = Effects.fisheye.centerX
    local centerY = Effects.fisheye.centerY
    local intensity = math.min(Effects.fisheye.intensity, Effects.fisheye.maxIntensity) -- Cap intensity
    
    -- Calculate distance from center
    local dx = x - centerX
    local dy = y - centerY
    local distance = math.sqrt(dx * dx + dy * dy)
    
    -- Maximum distance (from center to corner)
    local maxDistance = math.sqrt(centerX * centerX + centerY * centerY)
    
    -- Normalize distance
    local normalizedDistance = distance / maxDistance
    
    -- Much gentler fisheye distortion
    local distortionFactor = 1 + intensity * normalizedDistance * normalizedDistance
    local distortedDistance = distance * distortionFactor
    
    -- Calculate new position
    local newX, newY = x, y
    if distance > 0 then
        local scale = distortedDistance / distance
        newX = centerX + dx * scale
        newY = centerY + dy * scale
        
        -- Clamp to screen bounds with padding
        local padding = 50
        newX = math.max(padding, math.min(love.graphics.getWidth() - padding, newX))
        newY = math.max(padding, math.min(love.graphics.getHeight() - padding, newY))
    end
    
    return newX, newY
end

function Effects.drawWithFisheye(drawFunction, x, y, ...)
    if Effects.fisheye.enabled then
        local fishX, fishY = Effects.applyFisheyeTransform(x, y)
        
        -- Only apply fisheye if the distortion isn't too extreme
        local maxOffset = 100 -- Maximum allowed offset
        local offsetX = fishX - x
        local offsetY = fishY - y
        
        if math.abs(offsetX) > maxOffset then
            offsetX = offsetX > 0 and maxOffset or -maxOffset
        end
        if math.abs(offsetY) > maxOffset then
            offsetY = offsetY > 0 and maxOffset or -maxOffset
        end
        
        love.graphics.push()
        love.graphics.translate(offsetX, offsetY)
        
        -- Reduced chromatic aberration
        if Effects.chromaticAberration.enabled then
            local aberration = math.min(Effects.chromaticAberration.intensity * Effects.fisheye.intensity, 3.0)
            
            -- Draw red channel slightly offset
            love.graphics.push()
            love.graphics.translate(-aberration, 0)
            love.graphics.setColorMask(true, false, false, true)
            drawFunction(x, y, ...)
            love.graphics.pop()
            
            -- Draw green channel normally
            love.graphics.setColorMask(false, true, false, true)
            drawFunction(x, y, ...)
            
            -- Draw blue channel slightly offset
            love.graphics.push()
            love.graphics.translate(aberration, 0)
            love.graphics.setColorMask(false, false, true, true)
            drawFunction(x, y, ...)
            love.graphics.pop()
            
            -- Reset color mask
            love.graphics.setColorMask(true, true, true, true)
        else
            drawFunction(x, y, ...)
        end
        
        love.graphics.pop()
    else
        drawFunction(x, y, ...)
    end
end

function Effects.setFisheyeIntensity(intensity, immediate)
    -- Cap the intensity to prevent extreme distortion
    Effects.fisheye.targetIntensity = math.min(intensity, Effects.fisheye.maxIntensity)
    if immediate then
        Effects.fisheye.currentIntensity = Effects.fisheye.targetIntensity
    end
end

function Effects.boostFisheyeForSpin()
    Effects.setFisheyeIntensity(Effects.fisheye.baseIntensity + Effects.fisheye.spinBoost)
end

function Effects.boostFisheyeForWin(winTier)
    local boost = Effects.fisheye.winBoost
    if string.find(winTier, "MEGA") or string.find(winTier, "LEGENDARY") then
        boost = boost * 2
    end
    Effects.setFisheyeIntensity(Effects.fisheye.baseIntensity + boost)
end

function Effects.resetFisheyeIntensity()
    Effects.setFisheyeIntensity(Effects.fisheye.baseIntensity)
end

-- Enhanced effect functions
function Effects.addExplosionParticles(x, y, count, color)
    count = count or 50
    color = color or {1, 1, 1}
    
    for i = 1, count do
        local angle = (i / count) * math.pi * 2
        local speed = love.math.random(100, 300)
        local particle = {
            x = x,
            y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            r = color[1] + (love.math.random() - 0.5) * 0.3,
            g = color[2] + (love.math.random() - 0.5) * 0.3,
            b = color[3] + (love.math.random() - 0.5) * 0.3,
            alpha = 1,
            size = love.math.random() * 8 + 4,
            growthRate = love.math.random() * 50 + 25,
            life = love.math.random() * 2 + 1,
            maxLife = 0,
            type = "explosion"
        }
        particle.maxLife = particle.life
        table.insert(Effects.particles, particle)
    end
end

function Effects.triggerScreenFlash(color, intensity, duration)
    Effects.screenFlash.active = true
    Effects.screenFlash.color = color or {1, 1, 1}
    Effects.screenFlash.intensity = intensity or 0.5
    Effects.screenFlash.duration = duration or 0.3
end

function Effects.triggerZoomPulse(intensity, duration)
    Effects.zoomPulse.enabled = true
    Effects.zoomPulse.intensity = intensity or 0.1
    Effects.zoomPulse.duration = duration or 0.8
    Effects.zoomPulse.maxDuration = duration or 0.8
end

-- Add missing functions
function Effects.drawBackgroundPattern()
    local time = love.timer.getTime()
    
    -- Subtle animated background pattern
    love.graphics.setColor(0.1, 0.08, 0.2, 0.3)
    for i = 0, 20 do
        local x = (i * 70 + math.sin(time * 0.5 + i) * 20) % (love.graphics.getWidth() + 70)
        local y = math.sin(time * 0.3 + i * 0.5) * 30 + love.graphics.getHeight() / 2
        love.graphics.circle("fill", x, y, 15 + math.sin(time * 2 + i) * 5)
    end
    
    -- Mystical rune symbols in background
    love.graphics.setColor(0.15, 0.1, 0.25, 0.2)
    for i = 1, 8 do
        local x = (i * 180 + math.cos(time * 0.2 + i) * 40) % (love.graphics.getWidth() + 180)
        local y = 100 + math.sin(time * 0.25 + i * 0.7) * 50
        local size = 30 + math.sin(time * 1.5 + i) * 10
        
        -- Draw simple rune shape
        love.graphics.push()
        love.graphics.translate(x, y)
        love.graphics.rotate(time * 0.1 + i)
        love.graphics.rectangle("line", -size/2, -size/2, size, size)
        love.graphics.line(-size/2, 0, size/2, 0)
        love.graphics.line(0, -size/2, 0, size/2)
        love.graphics.pop()
    end
end

function Effects.getParticleCount()
    return #Effects.particles
end

function Effects.toggleParticleSystem()
    Effects.particlesEnabled = not Effects.particlesEnabled
end

function Effects.draw()
    -- Draw particles with enhanced effects
    for _, p in ipairs(Effects.particles) do
        if p.type == "rune" then
            -- Rune particles with enhanced glow
            love.graphics.setColor(p.r, p.g, p.b, p.alpha * 0.4)
            love.graphics.circle("fill", p.x, p.y, p.size * 3)
            love.graphics.setColor(p.r, p.g, p.b, p.alpha * 0.2)
            love.graphics.circle("fill", p.x, p.y, p.size * 5)
        elseif p.type == "explosion" then
            -- Explosion particles with fading
            love.graphics.setColor(p.r, p.g, p.b, p.alpha * 0.8)
            love.graphics.circle("fill", p.x, p.y, p.size)
        end
        
        love.graphics.setColor(p.r, p.g, p.b, p.alpha)
        love.graphics.circle("fill", p.x, p.y, p.size)
        
        -- Enhanced sparkle effects
        if p.type == "rune" and p.alpha > 0.5 then
            love.graphics.setColor(1, 1, 1, p.alpha * 0.9)
            love.graphics.circle("fill", p.x, p.y, p.size * 0.3)
            
            -- Add cross sparkle
            love.graphics.setLineWidth(2)
            love.graphics.line(p.x - p.size/2, p.y, p.x + p.size/2, p.y)
            love.graphics.line(p.x, p.y - p.size/2, p.x, p.y + p.size/2)
            love.graphics.setLineWidth(1)
        end
    end
    
    -- Draw screen flash
    if Effects.screenFlash.active then
        love.graphics.setColor(Effects.screenFlash.color[1], Effects.screenFlash.color[2], 
                              Effects.screenFlash.color[3], Effects.screenFlash.intensity)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    end
end

return Effects
