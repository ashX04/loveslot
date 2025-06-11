local Audio = {}

function Audio.init()
    -- Pre-generate sounds for better performance
    Audio.sounds = {}
    Audio.masterVolume = 1.0
end

function Audio.playSpinSound()
    local sound = love.audio.newSource(Audio.generateSpinSound(), "static")
    sound:setVolume(0.9 * Audio.masterVolume)
    sound:play()
end

function Audio.playWinSound(symbolIndex, winTier)
    local sound
    
    if winTier == "LEGENDARY WIN" then
        sound = love.audio.newSource(Audio.generateLegendaryWinSound(), "static")
        sound:setVolume(1.2 * Audio.masterVolume)
    elseif winTier == "MEGA WIN" then
        sound = love.audio.newSource(Audio.generateMegaWinSound(), "static")
        sound:setVolume(1.1 * Audio.masterVolume)
    elseif string.find(winTier, "WIN") then
        sound = love.audio.newSource(Audio.generateWinSound(symbolIndex), "static")
        sound:setVolume(1.0 * Audio.masterVolume)
    else
        sound = love.audio.newSource(Audio.generateSmallWinSound(), "static")
        sound:setVolume(0.8 * Audio.masterVolume)
    end
    
    sound:play()
end

function Audio.playLoseSound()
    local sound = love.audio.newSource(Audio.generateLoseSound(), "static")
    sound:setVolume(0.6 * Audio.masterVolume)
    sound:play()
end

function Audio.playButtonSound()
    local sound = love.audio.newSource(Audio.generateButtonSound(), "static")
    sound:setVolume(0.5 * Audio.masterVolume)
    sound:play()
end

function Audio.playBonusSound()
    local sound = love.audio.newSource(Audio.generateBonusSound(), "static")
    sound:setVolume(1.1 * Audio.masterVolume)
    sound:play()
end

function Audio.playJackpotSound()
    local sound = love.audio.newSource(Audio.generateJackpotSound(), "static")
    sound:setVolume(1.5 * Audio.masterVolume)
    sound:play()
end

function Audio.generateSpinSound()
    local sampleRate = 44100
    local duration = 2.5
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Base mechanical spinning sound with multiple harmonics
        local baseFreq = 80 + math.sin(t * 8) * 30
        local mechanical = math.sin(2 * math.pi * baseFreq * t) * 0.4
        
        -- Add clicking sound for reel teeth
        local clickFreq = 12 + t * 8
        local click = math.sin(2 * math.pi * clickFreq * t) * math.sin(2 * math.pi * 800 * t) * 0.3
        
        -- Wind-up orchestral flourish (like DQ11)
        local orchestralFreq = 220 + t * 100
        local orchestral = math.sin(2 * math.pi * orchestralFreq * t) * math.sin(2 * math.pi * orchestralFreq * 1.5 * t) * 0.2
        
        -- Dramatic build with brass-like harmonics
        local brassFreq = 110 + math.sin(t * 4) * 20
        local brass = (math.sin(2 * math.pi * brassFreq * t) + 
                      math.sin(2 * math.pi * brassFreq * 2 * t) * 0.5 +
                      math.sin(2 * math.pi * brassFreq * 3 * t) * 0.25) * 0.15
        
        -- Envelope with dramatic crescendo
        local envelope = math.min(1, t * 3) * (1 - math.pow(t / duration, 3))
        local dramaticEnv = 1 + math.sin(t * 6) * 0.3 * envelope
        
        -- White noise for texture
        local noise = (love.math.random() - 0.5) * 0.08 * envelope
        
        local sample = (mechanical + click + orchestral + brass + noise) * envelope * dramaticEnv * 0.7
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateWinSound(symbolIndex)
    local sampleRate = 44100
    local duration = 3.0
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    -- Base frequency depends on symbol rarity (higher = rarer)
    local baseFreq = 200 + symbolIndex * 30
    local isJackpot = symbolIndex >= 6 -- Diamond and Seven are jackpots
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Main melody line (DQ11 style victory fanfare)
        local melody1 = math.sin(2 * math.pi * baseFreq * t)
        local melody2 = math.sin(2 * math.pi * (baseFreq * 1.25) * t) * 0.7
        local melody3 = math.sin(2 * math.pi * (baseFreq * 1.5) * t) * 0.5
        
        -- Orchestral harmonies
        local harmony1 = math.sin(2 * math.pi * (baseFreq * 0.75) * t) * 0.6
        local harmony2 = math.sin(2 * math.pi * (baseFreq * 0.5) * t) * 0.4
        
        -- Brass section with rich harmonics
        local brassBase = baseFreq * 1.33
        local brass = (math.sin(2 * math.pi * brassBase * t) +
                      math.sin(2 * math.pi * brassBase * 2 * t) * 0.5 +
                      math.sin(2 * math.pi * brassBase * 3 * t) * 0.25 +
                      math.sin(2 * math.pi * brassBase * 4 * t) * 0.125) * 0.3
        
        -- Timpani-like percussion for drama
        local timpaniFreq = 50 + math.sin(t * 2) * 10
        local timpani = math.sin(2 * math.pi * timpaniFreq * t) * math.exp(-t * 2) * 0.4
        
        -- Choir-like pad (multiple sine waves for richness)
        local choir = 0
        for j = 1, 5 do
            local choirFreq = baseFreq * (0.8 + j * 0.1)
            choir = choir + math.sin(2 * math.pi * choirFreq * t + j) * (0.8 / j)
        end
        choir = choir * 0.15
        
        -- Bell-like sparkle for jackpots
        local bell = 0
        if isJackpot then
            local bellFreq = baseFreq * 4 + math.sin(t * 12) * 100
            bell = math.sin(2 * math.pi * bellFreq * t) * math.exp(-t * 4) * 0.3
        end
        
        -- Dynamic envelope with orchestral swells
        local attack = math.min(1, t * 8)
        local sustain = 1
        local release = math.max(0, 1 - math.pow((t - 2) / 1, 2))
        local envelope = attack * sustain * release
        
        -- Add dramatic swells
        local swell = 1 + math.sin(t * 3) * 0.4 * envelope
        
        -- Combine all elements
        local sample = (melody1 + melody2 + melody3 + harmony1 + harmony2 + 
                       brass + timpani + choir + bell) * envelope * swell * 0.4
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateMegaWinSound()
    local sampleRate = 44100
    local duration = 4.0
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Epic orchestral buildup
        local baseFreq = 200 + t * 50
        local melody = math.sin(2 * math.pi * baseFreq * t) * math.sin(2 * math.pi * baseFreq * 1.5 * t)
        
        -- Triumphant brass
        local brass = 0
        for j = 1, 5 do
            brass = brass + math.sin(2 * math.pi * baseFreq * j * t) * (0.8 / j)
        end
        brass = brass * 0.4
        
        -- Epic drums
        local drumFreq = 60 + math.sin(t * 4) * 20
        local drums = math.sin(2 * math.pi * drumFreq * t) * math.exp(-math.fmod(t, 0.5) * 8) * 0.5
        
        -- Magical chimes
        local chimes = 0
        for j = 1, 3 do
            local chimeFreq = 800 + j * 200
            chimes = chimes + math.sin(2 * math.pi * chimeFreq * t) * math.exp(-t * j) * 0.3
        end
        
        local envelope = 1 + math.sin(t * 2) * 0.5
        local sample = (melody + brass + drums + chimes) * envelope * 0.5
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateLegendaryWinSound()
    local sampleRate = 44100
    local duration = 5.0
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Divine chorus
        local chorus = 0
        for j = 1, 8 do
            local chorusFreq = 220 * math.pow(2, (j-1)/12)
            chorus = chorus + math.sin(2 * math.pi * chorusFreq * t + j) * (0.9 / j)
        end
        chorus = chorus * 0.3
        
        -- Celestial bells
        local bells = 0
        for j = 1, 6 do
            local bellFreq = 880 + j * 110
            bells = bells + math.sin(2 * math.pi * bellFreq * t) * math.exp(-t * j * 0.5) * 0.4
        end
        
        -- Epic orchestration
        local orchestra = math.sin(2 * math.pi * 440 * t) * math.sin(2 * math.pi * 440 * 1.5 * t) * 0.5
        
        -- Reality warping effect
        local warp = math.sin(2 * math.pi * (100 + t * 200) * t) * 0.2
        
        local envelope = 1 + math.sin(t * 1.5) * 0.7
        local sample = (chorus + bells + orchestra + warp) * envelope * 0.4
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateLoseSound()
    local sampleRate = 44100
    local duration = 2.0
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Descending dramatic phrase (like DQ11 defeat)
        local baseFreq = 300 - t * 150
        local melody = math.sin(2 * math.pi * baseFreq * t)
        
        -- Minor chord progression for sadness
        local minor1 = math.sin(2 * math.pi * (baseFreq * 0.8) * t) * 0.7
        local minor2 = math.sin(2 * math.pi * (baseFreq * 0.6) * t) * 0.5
        
        -- Dramatic string section
        local strings = 0
        for j = 1, 4 do
            local stringFreq = baseFreq * (0.7 + j * 0.1)
            strings = strings + math.sin(2 * math.pi * stringFreq * t) * (0.6 / j)
        end
        strings = strings * 0.2
        
        -- Low brass for dramatic weight
        local brass = math.sin(2 * math.pi * (baseFreq * 0.5) * t) * 0.4
        
        -- Envelope with dramatic fade
        local envelope = math.exp(-t * 1.5) * math.sin(t * 4 + math.pi)
        envelope = math.max(0, envelope)
        
        local sample = (melody + minor1 + minor2 + strings + brass) * envelope * 0.5
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateButtonSound()
    local sampleRate = 44100
    local duration = 0.2
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Crisp digital chime (DQ11 menu style)
        local freq1 = 1200
        local freq2 = 1600
        local chime1 = math.sin(2 * math.pi * freq1 * t)
        local chime2 = math.sin(2 * math.pi * freq2 * t) * 0.6
        
        -- Harmonic overtones for richness
        local overtone1 = math.sin(2 * math.pi * freq1 * 2 * t) * 0.3
        local overtone2 = math.sin(2 * math.pi * freq1 * 3 * t) * 0.15
        
        -- Bell-like decay
        local envelope = math.exp(-t * 15) * (1 + math.sin(t * 20) * 0.1)
        
        local sample = (chime1 + chime2 + overtone1 + overtone2) * envelope * 0.4
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateSmallWinSound()
    local sampleRate = 44100
    local duration = 1.0
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Gentle success chime
        local chime = math.sin(2 * math.pi * 800 * t) + math.sin(2 * math.pi * 1000 * t) * 0.7
        local envelope = math.exp(-t * 4)
        local sample = chime * envelope * 0.4
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

-- Add ambient background music generation
function Audio.generateAmbientMusic()
    local sampleRate = 44100
    local duration = 30.0 -- 30 second loop
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Base chord progression
        local chord1 = math.sin(2 * math.pi * 130 * t) -- C3
        local chord2 = math.sin(2 * math.pi * 164 * t) -- E3
        local chord3 = math.sin(2 * math.pi * 196 * t) -- G3
        
        -- Gentle orchestral pad
        local pad = (chord1 + chord2 + chord3) * 0.1
        
        -- Soft strings
        local strings = math.sin(2 * math.pi * 260 * t + math.sin(t * 0.5)) * 0.05
        
        -- Very subtle envelope
        local envelope = 0.8 + math.sin(t * 0.2) * 0.2
        
        local sample = (pad + strings) * envelope
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.playAmbientMusic()
    if not Audio.ambientMusic then
        Audio.ambientMusic = love.audio.newSource(Audio.generateAmbientMusic(), "static")
        Audio.ambientMusic:setLooping(true)
        Audio.ambientMusic:setVolume(0.3 * Audio.masterVolume)
    end
    Audio.ambientMusic:play()
end

function Audio.stopAmbientMusic()
    if Audio.ambientMusic then
        Audio.ambientMusic:stop()
    end
end

function Audio.generateJackpotSound()
    local sampleRate = 44100
    local duration = 6.0 -- Extra long for jackpot
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Ultimate divine fanfare
        local baseFreq = 220 + t * 100
        local epicMelody = 0
        for j = 1, 8 do
            epicMelody = epicMelody + math.sin(2 * math.pi * baseFreq * j * t) * (0.9 / j)
        end
        epicMelody = epicMelody * 0.3
        
        -- Massive brass section
        local brass = 0
        for j = 1, 12 do
            brass = brass + math.sin(2 * math.pi * (baseFreq + j * 50) * t) * (0.8 / j)
        end
        brass = brass * 0.4
        
        -- Celestial choir
        local choir = 0
        for j = 1, 16 do
            local choirFreq = 440 * math.pow(2, (j-1)/12)
            choir = choir + math.sin(2 * math.pi * choirFreq * t + j) * (0.7 / j)
        end
        choir = choir * 0.2
        
        -- Epic drums
        local drums = math.sin(2 * math.pi * 60 * t) * math.exp(-math.fmod(t, 0.25) * 12) * 0.6
        
        -- Reality-bending effects
        local warp = math.sin(2 * math.pi * (50 + t * 500) * t) * 0.3
        
        -- Massive envelope with multiple swells
        local envelope = 1 + math.sin(t * 1) * 0.8 + math.sin(t * 3) * 0.4
        local sample = (epicMelody + brass + choir + drums + warp) * envelope * 0.3
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

function Audio.generateBonusSound()
    local sampleRate = 44100
    local duration = 3.5
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)
    
    for i = 0, samples - 1 do
        local t = i / sampleRate
        
        -- Epic bonus activation fanfare
        local baseFreq = 440 + t * 80
        local melody = math.sin(2 * math.pi * baseFreq * t) * math.sin(2 * math.pi * baseFreq * 0.75 * t)
        
        -- Triumphant brass section
        local brass = 0
        for j = 1, 6 do
            brass = brass + math.sin(2 * math.pi * baseFreq * j * 0.5 * t) * (0.7 / j)
        end
        brass = brass * 0.5
        
        -- Magical chimes for bonus excitement
        local chimes = 0
        for j = 1, 4 do
            local chimeFreq = 880 + j * 220
            chimes = chimes + math.sin(2 * math.pi * chimeFreq * t) * math.exp(-t * j * 0.8) * 0.4
        end
        
        -- Dynamic envelope with excitement buildup
        local envelope = math.min(1, t * 4) * (1 + math.sin(t * 6) * 0.3)
        local sample = (melody + brass + chimes) * envelope * 0.6
        
        soundData:setSample(i, math.max(-1, math.min(1, sample)))
    end
    
    return soundData
end

-- Add missing functions
function Audio.update(dt)
    -- Update any ongoing audio effects or fade-outs
    -- This function is called every frame but currently no ongoing audio processing needed
end

function Audio.toggleAmbientMode()
    if Audio.ambientMusic and Audio.ambientMusic:isPlaying() then
        Audio.stopAmbientMusic()
    else
        Audio.playAmbientMusic()
    end
end

return Audio
