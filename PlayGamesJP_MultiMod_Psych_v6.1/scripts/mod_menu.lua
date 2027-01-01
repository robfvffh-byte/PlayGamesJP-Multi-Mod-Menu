-- ============================================================================
--  PlayGamesJP - MOD MENU v6.0 ("Community Multi-Mod Edition")
--  Universal: Psych Engine 0.7.2 - 0.7.3 | 1.0-prerelease | 1.0 - 1.0.4
--  8 Klassen (Q / E Navigation) | Echte Pause | Save-Manager (PlayGamesJP_ModMenu)
--  Speicherort: mods/scripts/mod_menu.lua
-- ============================================================================

local SAVE_NAME = 'PlayGamesJP_ModMenu'

-- Automatische Versions-Erkennung (0.7.2 / 0.7.2h / 0.7.3 / 1.0Pr / 1.0 - 1.0.4)
local engineVerStr = tostring(version or '')
local isLegacy07 = (string.sub(engineVerStr, 1, 3) == '0.7')
local isExact100 = (engineVerStr == '1.0' or engineVerStr == '1.0.0')

local menuOpen = false
local activeTab = 1
local selectedIndex = 1
local hoveredTab = 0
local uiReady = false
local resetFeedbackActive = false
local presetFeedbackActive = false
local chaosFeedbackActive = false
local skipFwdFeedback = nil
local skipBackFeedback = nil

-- Panel- & 2x4-Tab-Layout (camOther, 1280x720)
local panelX, panelY, panelW, headerH = 24, 12, 584, 52
local tabBarY1 = panelY + headerH + 6
local tabH = 24
local tabBarY2 = tabBarY1 + tabH + 4
local tabW, tabGap = 138, 4
local tabX, tabY = {}, {}
for t = 1, 8 do
    local col = (t - 1) % 4
    local row = math.floor((t - 1) / 4)
    tabX[t] = panelX + 10 + col * (tabW + tabGap)
    tabY[t] = (row == 0) and tabBarY1 or tabBarY2
end

local maxRows = 11
local listStartY = tabBarY2 + tabH + 8
local rowH, rowStep = 24, 27
local footerY = listStartY + (maxRows * rowStep) + 2
local footerH = 28
local panelH = (footerY + footerH) - panelY
local slideOffset = -55

-- Geschwindigkeiten (NICHT gespeichert -> immer neutral beim Songstart)
local playbackRates = {0.5, 0.75, 1.0, 1.25, 1.5, 2.0}
local playbackLabels = {'0.5x', '0.75x', '1.0x', '1.25x', '1.5x', '2.0x'}
local playbackIndex, playbackModified = 3, false

local arrowSpeedValues = {nil, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0}
local arrowSpeedLabels = {'Standard', '1.5', '2.0', '2.5', '3.0', '3.5', '4.0'}
local arrowSpeedIndex, defaultSongSpeed = 1, 1.0

-- Gespeicherte Regler
local botAccLabels = {'100% Perfekt', '95% Pro', '88% Menschlich'}
local botAccColors = {'39FF14', '00F0FF', 'FFD700'}
local botAccIndex = 1

local drainLabels = {'Aus (0.0)', 'Standard', 'Leicht (0.015)', 'Mittel (0.035)', 'Stark (0.065)', 'Extrem (0.12)'}
local drainValues = {0.0, nil, 0.015, 0.035, 0.065, 0.12}
local drainColors = {'39FF14', '00F0FF', 'FFD700', 'FF9E00', 'FF5533', 'FF2A4B'}
local drainIndex = 2

local minHpLabels = {'Aus (0.0)', '0.1', '0.5', '1.0', '1.5', '2.0'}
local minHpValues = {0.0, 0.1, 0.5, 1.0, 1.5, 2.0}
local minHpColors = {'00F0FF', 'FFD700', '39FF14', '39FF14', '39FF14', '39FF14'}
local minHpIndex = 1

local autoHealLabels = {'Aus', 'Langsam (0.03)', 'Normal (0.05)', 'Schnell (0.08)'}
local autoHealValues = {0.0, 0.03, 0.05, 0.08}
local autoHealColors = {'00F0FF', 'FFD700', '39FF14', '39FF14'}
local autoHealIndex = 1

local charSizeValues = {1.0, 0.5, 1.4}
local charSizeLabels = {'Normal', 'Mini 0.5x', 'Riese 1.4x'}
local charSizeIndex = 1
local origBfScaleX, origBfScaleY, origBfHeight = 1.0, 1.0, 400
local origDadScaleX, origDadScaleY, origDadHeight = 1.0, 1.0, 400
local appliedBfOffsetY, appliedDadOffsetY = 0, 0

local themes = {
    { name = 'Neon-Cyan', primary = '00F0FF', secondary = '9D4EDD', lineR = 'B026FF', tabBg = '1F355E', selBg = '1B2A4A' },
    { name = 'Blut-Rot',  primary = 'FF2A4B', secondary = '990F2B', lineR = 'FF6B35', tabBg = '4A1421', selBg = '3D101B' },
    { name = 'Gift-Grün', primary = '39FF14', secondary = '00A859', lineR = '00F5D4', tabBg = '123D22', selBg = '0F331C' },
    { name = 'Gold',      primary = 'FFD700', secondary = 'D97706', lineR = 'FF9E00', tabBg = '45330D', selBg = '38290A' }
}
local themeIndex = 1

local hitsoundLabels = {'Aus', 'Klick', 'Bestätigen'}
local hitsoundIndex = 1

local presetLabels = {'Keine', 'Chill & Score', 'Hardcore Boss', 'Chaos Modchart'}
local presetIndex = 1

local camZoomLabels = {'Standard', 'Weit 0.55x', 'Sehr Weit 0.4x', 'Nah 1.25x'}
local camZoomValues = {nil, 0.55, 0.4, 1.25}
local camZoomPresetIndex, origDefaultCamZoom = 1, 1.0

local comboBoostLabels = {'Aus', '+100 Combo', '+500 Combo', '+999 Combo'}
local comboBoostValues = {0, 100, 500, 999}
local comboBoostIndex = 1

-- Dauerhaft gespeicherte [AN/AUS]-Schalter
local cheats = {
    godMode = false, botplay = false, scoreBot = false, alwaysSick = false, fcChallenge = false,
    randomizer = false, stealthNotes = false, hideOppStrums = false, mirrorMode = false,
    waveStrums = false, tornadoStrums = false, bassShake = false, middleScroll = false,
    dodgeBoss = false, lifeSteal = false, partyStrobe = false,
    rainbowArrows = false, liveStats = false, lockCam = false, hideHud = false,
    hypnoPendulum = false, inkSabotage = false, indieBlade = false, iceFreeze = false,
    liveScrollFlip = false, camTilt = false, headstand180 = false, playOpponent = false,
    msOffsetDisplay = false
}

-- Pausen- & Laufzeitvariablen
local savedCanPause, savedGeneratedMusic, savedStartedCountdown = true, true, true
local pausedDuringCountdown, pausedSongPos, savedMouseVisible = false, 0, false
local savedCamZooming, lockedCamZoom = true, 1.0
local oppHealthBefore, oppDrainProtected, bassShakeIntensity = nil, false, 0

-- Debug-Hotkey-Sicherung (kompatibel mit 0.7.2 - 1.0.4)
local savedDebugKeysChart, savedDebugKeysCharacter = nil, nil
local debugKeysPatchedChart, debugKeysPatchedChar = false, false

-- Haxe-Auto-Copilot-Status (umgeht 1.0.0 runHaxeCode-Limit & unterstützt 0.7.2-Fallback)
local haxeHelperReady = false

local lastRandTime, usedRandLanes = -999999, {}
local noteColNames = {'purple', 'blue', 'green', 'red'}

local dodgeActive, dodgeTimer = false, 0
local hypnoCyclePrompted, hypnoPressedInCycle, hypnoVeilAlpha = false, false, 0
local indieActive, indieTimer = false, 0
local iceActive, frozenLane, iceHitsLeft = false, 0, 0
local laneKeyNames = {'left', 'down', 'up', 'right'}
local laneLabelsDE = {'LINKS', 'RUNTER', 'HOCH', 'RECHTS'}

local origDownScroll, flippedDownScroll, scrollFlipCurY = false, false, 50
local lastPlayOpponentState = false

local strobeColors = {'00F0FF', 'FF2E93', '39FF14', 'FFD700', 'B026FF'}
local strobeIndex = 0
local rainbowPalette, rainbowTimer = {}, 0
local fpsFrames, fpsTimer, currentFps = 0, 0, 60

local origPlayerStrumX, origPlayerStrumY = {}, {}
local origOppStrumX, origOppStrumY, origOppStrumAlpha = {}, {}, {}
local origHudVisible = { healthBar = true, iconP1 = true, iconP2 = true, scoreTxt = true }

-- ============================================================================
--  8 Klassen / Tabs (Navigation via Q / E oder Mausklick)
-- ============================================================================

local tabs = {
    { title = 'GAMEPLAY', items = {
        { id = 'godMode',     label = 'Gott-Modus',                 kind = 'toggle' },
        { id = 'botplay',     label = 'Normales Botplay',           kind = 'toggle' },
        { id = 'scoreBot',    label = 'Auto-Copilot (+ Score)',     kind = 'toggle' },
        { id = 'botAcc',      label = 'Auto-Copilot Genauigkeit',   kind = 'choice' },
        { id = 'alwaysSick',  label = 'Immer "Sick!" treffen',      kind = 'toggle' },
        { id = 'fcChallenge', label = 'FC-Challenge (1 Miss = Tod)',kind = 'toggle' },
        { id = 'oppDrain',    label = 'Gegner-Health-Drain',        kind = 'choice' },
        { id = 'minHp',       label = 'Min HP Level',               kind = 'choice' },
        { id = 'autoHeal',    label = 'Auto-Heal',                  kind = 'choice' },
        { id = 'restartNow',  label = 'Song sofort neu starten',    kind = 'action' }
    }},
    { title = 'PFEILE', items = {
        { id = 'playback',      label = 'Song-Geschwindigkeit',        kind = 'choice' },
        { id = 'arrowSpeed',    label = 'Pfeil-Geschwindigkeit',       kind = 'choice' },
        { id = 'randomizer',    label = 'Zufalls-Pfeile (Randomizer)', kind = 'toggle' },
        { id = 'stealthNotes',  label = 'Geister-Noten (Stealth)',     kind = 'toggle' },
        { id = 'hideOppStrums', label = 'Gegner-Pfeile ausblenden',    kind = 'toggle' },
        { id = 'mirrorMode',    label = 'Spiegel-Modus (Mirror)',      kind = 'toggle' }
    }},
    { title = 'MODCHARTS', items = {
        { id = 'waveStrums',    label = 'Tanzende Pfeile (Wave)',      kind = 'toggle' },
        { id = 'tornadoStrums', label = 'Wirbelsturm-Pfeile (Tornado)',kind = 'toggle' },
        { id = 'bassShake',     label = 'Erdbeben-Pfeile (Bass Shake)',kind = 'toggle' },
        { id = 'middleScroll',  label = 'Middlescroll erzwingen',      kind = 'toggle' }
    }},
    { title = 'KAMPF / FUN', items = {
        { id = 'dodgeBoss',   label = 'Boss-Ausweich-Angriff (SPACE)', kind = 'toggle' },
        { id = 'lifeSteal',   label = 'Vampir-Heilung (Life Steal)',   kind = 'toggle' },
        { id = 'partyStrobe', label = 'Party-Stroboskop (Beat Flash)', kind = 'toggle' },
        { id = 'charSize',    label = 'Charakter-Größe',               kind = 'choice' }
    }},
    { title = 'OPTIK', items = {
        { id = 'quickPreset',   label = 'Schnell-Presets',             kind = 'choice' },
        { id = 'menuTheme',     label = 'Menü-Farbtheme',              kind = 'choice' },
        { id = 'hitsound',      label = 'Tasten-Hitsound',             kind = 'choice' },
        { id = 'rainbowArrows', label = 'Regenbogen-Pfeile',           kind = 'toggle' },
        { id = 'liveStats',     label = 'Live-Stats HUD',              kind = 'toggle' },
        { id = 'lockCam',       label = 'Kamera-Zoom / Shake sperren', kind = 'toggle' },
        { id = 'hideHud',       label = 'HUD ausblenden',              kind = 'toggle' },
        { id = 'skip10',        label = 'Song +10 Sek. vorspulen',     kind = 'action' },
        { id = 'rewind10',      label = 'Song -10 Sek. zurückspulen',  kind = 'action' },
        { id = 'winSong',       label = 'Song sofort gewinnen',        kind = 'action' },
        { id = 'resetAll',      label = 'Alle Settings zurücksetzen',  kind = 'action' }
    }},
    { title = 'BOSSES', items = {
        { id = 'hypnoPendulum', label = 'Hypno-Pendel (SPACE im Takt)',        kind = 'toggle' },
        { id = 'inkSabotage',   label = 'Tinten-Sabotage (Impostor/Bendy)',    kind = 'toggle' },
        { id = 'indieBlade',    label = 'Indie-Cross Klingen-Angriff (SHIFT)', kind = 'toggle' },
        { id = 'iceFreeze',     label = 'Taste Vereisen (Mash to Break)',      kind = 'toggle' }
    }},
    { title = 'CHAOS / CAM', items = {
        { id = 'liveScrollFlip', label = 'Live Scroll-Flip (Up/Down)',          kind = 'toggle' },
        { id = 'camTilt',        label = 'Kamera-Schaukeln (Cam Tilt)',         kind = 'toggle' },
        { id = 'headstand180',   label = '180°-Kopfstand-Modus',                kind = 'toggle' },
        { id = 'playOpponent',   label = 'Gegner-Seite spielen (Play Opponent)',kind = 'toggle' }
    }},
    { title = 'SANDBOX', items = {
        { id = 'msOffsetDisplay', label = 'Millisekunden-Offset-Anzeige (ms)', kind = 'toggle' },
        { id = 'camZoomPreset',   label = 'Kamera-Zoom-Regler',                kind = 'choice' },
        { id = 'comboBoost',      label = 'Start-Combo Boost',                 kind = 'choice' },
        { id = 'multiModChaos',   label = 'Multi-Mod Chaos-Preset',            kind = 'action' }
    }}
}

local uiElements = {}

-- ============================================================================
--  Universal-Kompatibilitäts-Helfer (0.7.2 - 1.0.4)
-- ============================================================================

local function setSafeObjectCamera(tag, cam)
    if isExact100 then
        local ok = pcall(function()
            setProperty(tag .. '.camera', instanceArg(cam), false, true)
        end)
        if not ok then
            pcall(function() setObjectCamera(tag, cam) end)
        end
    else
        local ok = pcall(function() setObjectCamera(tag, cam) end)
        if not ok then
            pcall(function()
                setProperty(tag .. '.camera', instanceArg(cam), false, true)
            end)
        end
    end
end

local function setDebugHotkeysPaused(paused)
    if paused then
        pcall(function()
            local cKeys = getProperty('debugKeysChart')
            if cKeys ~= nil then
                savedDebugKeysChart = cKeys
                debugKeysPatchedChart = true
                setProperty('debugKeysChart', nil)
            end
        end)
        pcall(function()
            local chKeys = getProperty('debugKeysCharacter')
            if chKeys ~= nil then
                savedDebugKeysCharacter = chKeys
                debugKeysPatchedChar = true
                setProperty('debugKeysCharacter', nil)
            end
        end)
    else
        pcall(function()
            if debugKeysPatchedChart then
                setProperty('debugKeysChart', savedDebugKeysChart)
                debugKeysPatchedChart = false
                savedDebugKeysChart = nil
            end
        end)
        pcall(function()
            if debugKeysPatchedChar then
                setProperty('debugKeysCharacter', savedDebugKeysCharacter)
                debugKeysPatchedChar = false
                savedDebugKeysCharacter = nil
            end
        end)
    end
end

local function initAutoCopilotHaxe()
    local ok = pcall(function()
        runHaxeCode([[
            function pgjpHitNote(idx) {
                if (idx >= 0 && idx < game.notes.length) {
                    var n = game.notes.members[idx];
                    if (n != null && !n.wasGoodHit) {
                        game.goodNoteHit(n);
                        return true;
                    }
                }
                return false;
            }
        ]])
        haxeHelperReady = true
    end)
    if not ok then haxeHelperReady = false end
end

local function triggerAutoCopilotEngineHit(i)
    local prevLen = getProperty('notes.length') or 0
    local hitViaFn = false

    if haxeHelperReady then
        local ok = pcall(function()
            runHaxeFunction('pgjpHitNote', {i})
        end)
        if ok then
            local afterLen = getProperty('notes.length') or 0
            local stillUnhit = (afterLen == prevLen) and (getPropertyFromGroup('notes', i, 'wasGoodHit') == false)
            if not stillUnhit then
                hitViaFn = true
            elseif not isExact100 then
                haxeHelperReady = false
            end
        elseif not isExact100 then
            haxeHelperReady = false
        end
    end

    if not hitViaFn then
        pcall(function()
            runHaxeCode("var idx = " .. i .. "; if (idx >= 0 && idx < game.notes.length) { var n = game.notes.members[idx]; if (n != null && !n.wasGoodHit) game.goodNoteHit(n); }")
        end)
    end
end

local function getMusicLengthMs()
    local len = 0
    pcall(function()
        local mLen = getPropertyFromClass('flixel.FlxG', 'sound.music.length')
        if type(mLen) == 'number' and mLen > 0 then len = mLen end
    end)
    if len <= 0 then
        local sLen = getProperty('songLength')
        if type(sLen) == 'number' and sLen > 0 then len = sLen end
    end
    return len
end

local function isMusicPlayingSafe()
    local playing = false
    pcall(function()
        playing = (getPropertyFromClass('flixel.FlxG', 'sound.music.playing') == true)
    end)
    return playing
end

-- ============================================================================
--  Regenbogen-Palette & Save-Manager
-- ============================================================================

local function buildRainbowPalette()
    for i = 0, 35 do
        local h = (i / 36) * 6
        local s = math.floor(h)
        local f = h - s
        local r, g, b = 1, 1, 1
        if s == 0 then r, g, b = 1, f, 0
        elseif s == 1 then r, g, b = 1 - f, 1, 0
        elseif s == 2 then r, g, b = 0, 1, f
        elseif s == 3 then r, g, b = 0, 1 - f, 1
        elseif s == 4 then r, g, b = f, 0, 1
        else r, g, b = 1, 0, 1 - f end
        table.insert(rainbowPalette, getColorFromHex(string.format('%02X%02X%02X', math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))))
    end
end

local function savePersistentSettings()
    initSaveData(SAVE_NAME)
    for k, v in pairs(cheats) do setDataFromSave(SAVE_NAME, k, v) end
    setDataFromSave(SAVE_NAME, 'botAccIndex', botAccIndex)
    setDataFromSave(SAVE_NAME, 'drainIndex', drainIndex)
    setDataFromSave(SAVE_NAME, 'minHpIndex', minHpIndex)
    setDataFromSave(SAVE_NAME, 'autoHealIndex', autoHealIndex)
    setDataFromSave(SAVE_NAME, 'charSizeIndex', charSizeIndex)
    setDataFromSave(SAVE_NAME, 'themeIndex', themeIndex)
    setDataFromSave(SAVE_NAME, 'hitsoundIndex', hitsoundIndex)
    setDataFromSave(SAVE_NAME, 'presetIndex', presetIndex)
    setDataFromSave(SAVE_NAME, 'camZoomPresetIndex', camZoomPresetIndex)
    setDataFromSave(SAVE_NAME, 'comboBoostIndex', comboBoostIndex)
    flushSaveData(SAVE_NAME)
end

local function loadPersistentSettings()
    initSaveData(SAVE_NAME)
    for k, _ in pairs(cheats) do
        cheats[k] = (getDataFromSave(SAVE_NAME, k, false) == true)
    end
    local function rd(k, d, m)
        local v = getDataFromSave(SAVE_NAME, k, d)
        return (type(v) == 'number' and v >= 1 and v <= m) and math.floor(v) or d
    end
    botAccIndex        = rd('botAccIndex', 1, #botAccLabels)
    drainIndex         = rd('drainIndex', 2, #drainLabels)
    minHpIndex         = rd('minHpIndex', 1, #minHpValues)
    autoHealIndex      = rd('autoHealIndex', 1, #autoHealValues)
    charSizeIndex      = rd('charSizeIndex', 1, #charSizeValues)
    themeIndex         = rd('themeIndex', 1, #themes)
    hitsoundIndex      = rd('hitsoundIndex', 1, #hitsoundLabels)
    presetIndex        = rd('presetIndex', 1, #presetLabels)
    camZoomPresetIndex = rd('camZoomPresetIndex', 1, #camZoomLabels)
    comboBoostIndex    = rd('comboBoostIndex', 1, #comboBoostValues)
    if cheats.scoreBot and cheats.botplay then cheats.botplay = false end
end

-- ============================================================================
--  HP-Schutz & Weekend-1 / Blazin'-Animation-Mapping (Auto-Copilot)
-- ============================================================================

local function enforceMinHp()
    local minHp = minHpValues[minHpIndex] or 0.0
    if minHp > 0.0 and not cheats.godMode then
        local curHp = getHealth()
        if curHp ~= nil and curHp < minHp then
            setHealth(minHp)
        end
    end
end

local function bfHasAnim(animName)
    if getProperty('boyfriend') == nil then return false end
    local ok, res = pcall(function()
        return callMethod('boyfriend.hasAnimation', {animName})
    end)
    if ok and type(res) == 'boolean' then return res end

    local ok2, res2 = pcall(function()
        return callMethod('boyfriend.animOffsets.exists', {animName})
    end)
    if ok2 and type(res2) == 'boolean' then return res2 end

    return (animName == 'idle' or animName == 'singLEFT' or animName == 'singDOWN' or animName == 'singUP' or animName == 'singRIGHT')
end

local function getWeekend1CombatAnim(noteType)
    if noteType == nil or noteType == '' then return nil end
    local anim = nil

    -- BLOCK
    if noteType == 'weekend-1-blockhigh' or noteType == 'weekend-1-blocklow' or noteType == 'weekend-1-block' then
        anim = 'block'
    -- DODGE
    elseif noteType == 'weekend-1-dodgelow' or noteType == 'weekend-1-dodgehigh' or noteType == 'weekend-1-dodge' then
        anim = 'dodge'
    -- PUNCH HIGH
    elseif noteType == 'weekend-1-punchhigh' or noteType == 'weekend-1-punchhighblocked' or noteType == 'weekend-1-punchhighdodged' then
        anim = (math.random(1, 2) == 1) and 'punchHigh1' or 'punchHigh2'
    -- PUNCH LOW
    elseif noteType == 'weekend-1-punchlow' or noteType == 'weekend-1-punchlowdodged' or noteType == 'weekend-1-punchlowblocked' then
        anim = (math.random(1, 2) == 1) and 'punchLow1' or 'punchLow2'
    -- HIT
    elseif noteType == 'weekend-1-hithigh' then
        anim = 'hitHigh'
    elseif noteType == 'weekend-1-hitlow' then
        anim = 'hitLow'
    -- SPIN
    elseif noteType == 'weekend-1-blockspin' or noteType == 'weekend-1-punchhighspin' or noteType == 'weekend-1-punchlowspin' then
        anim = 'hitSpin'
    -- FAKEOUT
    elseif noteType == 'weekend-1-fakeout' then
        anim = 'fakeout'
    -- TAUNT
    elseif noteType == 'weekend-1-taunt' or noteType == 'weekend-1-tauntforce' or noteType == 'weekend-1-cantaunt' then
        anim = 'taunt'
    -- UPPERCUT (PICO)
    elseif noteType == 'weekend-1-picouppercutprep' then
        anim = 'uppercutPrep'
    elseif noteType == 'weekend-1-picouppercut' then
        anim = 'uppercut'
    -- UPPERCUT (DARNELL)
    elseif noteType == 'weekend-1-darnelluppercutprep' then
        anim = 'uppercutPrep'
    elseif noteType == 'weekend-1-darnelluppercut' then
        anim = 'uppercut'
    -- IDLE
    elseif noteType == 'weekend-1-idle' then
        anim = 'idle'
    end

    return anim
end

local function resolveWeekend1Anim(targetAnim)
    if bfHasAnim(targetAnim) then return targetAnim end
    if targetAnim == 'punchHigh2' and bfHasAnim('punchHigh1') then return 'punchHigh1' end
    if targetAnim == 'punchHigh1' and bfHasAnim('punchHigh2') then return 'punchHigh2' end
    if targetAnim == 'punchLow2' and bfHasAnim('punchLow1') then return 'punchLow1' end
    if targetAnim == 'punchLow1' and bfHasAnim('punchLow2') then return 'punchLow2' end
    if targetAnim == 'hitSpin' then
        if bfHasAnim('blockSpin') then return 'blockSpin' end
        if bfHasAnim('blockspin') then return 'blockspin' end
        if bfHasAnim('block') then return 'block' end
    end
    if (targetAnim == 'hitHigh' or targetAnim == 'hitLow') and bfHasAnim('hit') then return 'hit' end
    if targetAnim == 'idle' and bfHasAnim('danceLeft') then return 'danceLeft' end
    return nil
end

-- ============================================================================
--  Pause & Audio-Sync (pcall-geschützt für 0.7.2 - 1.0.4)
-- ============================================================================

local function setCharactersPaused(isPaused)
    for _, ch in ipairs({'boyfriend', 'dad', 'gf'}) do
        pcall(function()
            if getProperty(ch) ~= nil and getProperty(ch .. '.animation.curAnim') ~= nil then
                setProperty(ch .. '.animation.curAnim.paused', isPaused)
            end
        end)
    end
end

local function pauseAudioTracks()
    pcall(function()
        if getPropertyFromClass('flixel.FlxG', 'sound.music') ~= nil then
            callMethodFromClass('flixel.FlxG', 'sound.music.pause', {})
        end
    end)
    pcall(function()
        if getProperty('vocals') ~= nil then
            callMethod('vocals.pause', {})
        end
    end)
    pcall(function()
        if getProperty('opponentVocals') ~= nil then
            callMethod('opponentVocals.pause', {})
        end
    end)
end

local function resumeAudioTracksSynced(targetPos)
    pcall(function()
        setPropertyFromClass('backend.Conductor', 'songPosition', targetPos)
    end)
    pcall(function()
        if getPropertyFromClass('flixel.FlxG', 'sound.music') ~= nil then
            setPropertyFromClass('flixel.FlxG', 'sound.music.time', targetPos)
            callMethodFromClass('flixel.FlxG', 'sound.music.resume', {})
        end
    end)
    for _, vTag in ipairs({'vocals', 'opponentVocals'}) do
        pcall(function()
            if getProperty(vTag) ~= nil then
                local len = getProperty(vTag .. '.length') or 0
                if len > 0 and targetPos <= len then
                    setProperty(vTag .. '.time', targetPos)
                    callMethod(vTag .. '.resume', {})
                end
            end
        end)
    end
    if playbackModified then
        pcall(function() setProperty('playbackRate', playbackRates[playbackIndex]) end)
    end
end

-- ============================================================================
--  Boss- & Effekt-Overlays
-- ============================================================================

local function setBoxVis(prefix, tags, vis)
    for _, s in ipairs(tags) do setProperty(prefix .. s .. '.visible', vis) end
end

local function setHypnoVisible(vis)
    setBoxVis('pgjp_hypno_', {'veil', 'anchor', 'rod', 'ring', 'bob', 'hint'}, vis)
    if not vis then
        hypnoCyclePrompted, hypnoPressedInCycle, hypnoVeilAlpha = false, false, 0
        setProperty('pgjp_hypno_veil.alpha', 0)
    else
        setTextString('pgjp_hypno_hint', 'PENDEL: DRÜCKE [SPACE] ALLE 4 BEATS!')
        setTextColor('pgjp_hypno_hint', 'E9D5FF')
    end
end

local function hideInkSplatters()
    for k = 1, 5 do
        cancelTween('pgjp_ink_fade_' .. k)
        setProperty('pgjp_ink_' .. k .. '.alpha', 0)
        setProperty('pgjp_ink_' .. k .. '.visible', false)
    end
end

local function triggerInkSabotage()
    local inkY = flippedDownScroll and {520, 565, 540, 580, 530} or {25, 65, 40, 75, 35}
    local inkX = {390, 520, 650, 770, 880}
    for k = 1, 5 do
        cancelTween('pgjp_ink_fade_' .. k)
        setProperty('pgjp_ink_' .. k .. '.x', inkX[k] + getRandomInt(-20, 20))
        setProperty('pgjp_ink_' .. k .. '.y', inkY[k] + getRandomInt(-15, 15))
        setProperty('pgjp_ink_' .. k .. '.angle', getRandomInt(-25, 25))
        setProperty('pgjp_ink_' .. k .. '.alpha', 0.92)
        setProperty('pgjp_ink_' .. k .. '.visible', true)
        doTweenAlpha('pgjp_ink_fade_' .. k, 'pgjp_ink_' .. k, 0, 2.5, 'quadIn')
    end
    playSound('cancelMenu', 0.45)
end

local function hideDodgeWarning()
    dodgeActive, dodgeTimer = false, 0
    setBoxVis('pgjp_dodge_', {'border', 'bg', 'barBg', 'bar', 'txt', 'sub'}, false)
end

local function showDodgeWarning()
    dodgeActive, dodgeTimer = true, 0.80
    setProperty('pgjp_dodge_border.color', getColorFromHex('FF1E38'))
    setProperty('pgjp_dodge_bar.color', getColorFromHex('FF2A4B'))
    setProperty('pgjp_dodge_bar.scale.x', 1.0)
    setTextString('pgjp_dodge_txt', '[ ! ] ACHTUNG: DRÜCKE [SPACE] ! [ ! ]')
    setTextColor('pgjp_dodge_txt', 'FFFFFF')
    setTextString('pgjp_dodge_sub', 'BOSS-ANGRIFF! RECHTZEITIG AUSWEICHEN!')
    setTextColor('pgjp_dodge_sub', 'FF99AA')
    setBoxVis('pgjp_dodge_', {'border', 'bg', 'barBg', 'bar', 'txt', 'sub'}, true)
    playSound('cancelMenu', 0.65)
end

local function hideIndieWarning()
    indieActive, indieTimer = false, 0
    setBoxVis('pgjp_indie_', {'border', 'bg', 'blade', 'barBg', 'bar', 'txt', 'sub'}, false)
end

local function showIndieWarning()
    indieActive, indieTimer = true, 0.85
    setProperty('pgjp_indie_border.color', getColorFromHex('FF8C00'))
    setProperty('pgjp_indie_bar.color', getColorFromHex('FFA500'))
    setProperty('pgjp_indie_bar.scale.x', 1.0)
    setTextString('pgjp_indie_txt', 'KLINGEN-ANGRIFF!')
    setTextColor('pgjp_indie_txt', 'FFD700')
    setTextString('pgjp_indie_sub', 'DRÜCKE [SHIFT] ODER [SPACE]!')
    setTextColor('pgjp_indie_sub', 'FFFFFF')
    setBoxVis('pgjp_indie_', {'border', 'bg', 'blade', 'barBg', 'bar', 'txt', 'sub'}, true)
    playSound('scrollMenu', 0.70)
end

local function unfreezeIce()
    iceActive, iceHitsLeft = false, 0
    setBoxVis('pgjp_ice_', {'box', 'txt', 'bannerBg', 'bannerTxt'}, false)
    if not cheats.rainbowArrows then
        setPropertyFromGroup('playerStrums', frozenLane, 'color', getColorFromHex('FFFFFF'))
    end
end

local function triggerIceFreeze()
    iceActive, frozenLane, iceHitsLeft = true, getRandomInt(0, 3), 4
    setBoxVis('pgjp_ice_', {'box', 'txt', 'bannerBg', 'bannerTxt'}, true)
    setTextString('pgjp_ice_txt', '4x')
    setTextString('pgjp_ice_bannerTxt', 'TASTE [' .. laneLabelsDE[frozenLane + 1] .. '] VEREIST! (4x HÄMMERN!)')
    playSound('cancelMenu', 0.55)
end

-- ============================================================================
--  Live-Effekte anwenden
-- ============================================================================

local function applyMenuTheme()
    local th = themes[themeIndex] or themes[1]
    setProperty('pgjp_mm_glowOuter.color', getColorFromHex(th.secondary))
    setProperty('pgjp_mm_borderCyan.color', getColorFromHex(th.primary))
    setProperty('pgjp_mm_headerAccent.color', getColorFromHex(th.primary))
    setProperty('pgjp_mm_headerLineL.color', getColorFromHex(th.primary))
    setProperty('pgjp_mm_headerLineR.color', getColorFromHex(th.lineR))
    setProperty('pgjp_mm_selBg.color', getColorFromHex(th.selBg))
    setProperty('pgjp_mm_selBar.color', getColorFromHex(th.primary))
    setTextColor('pgjp_mm_title', th.primary)
    setTextColor('pgjp_mm_subtitle', th.lineR)
    setTextColor('pgjp_mm_watermark', th.primary)
    setProperty('pgjp_stats_border.color', getColorFromHex(th.primary))
    setTextColor('pgjp_stats_title', th.primary)
end

local function applyHudVisibility()
    for k, orig in pairs(origHudVisible) do
        pcall(function() setProperty(k .. '.visible', (not cheats.hideHud) and orig) end)
    end
end

local function applyLiveStatsVisibility()
    setBoxVis('pgjp_stats_', {'border', 'bg', 'title', 'txt'}, cheats.liveStats)
end

local function applyCharacterSize()
    local mult = charSizeValues[charSizeIndex] or 1.0
    if getProperty('boyfriend') ~= nil then
        setProperty('boyfriend.scale.x', origBfScaleX * mult)
        setProperty('boyfriend.scale.y', origBfScaleY * mult)
        local off = (origBfHeight * 0.5) * (1.0 - mult)
        setProperty('boyfriend.y', ((getProperty('boyfriend.y') or 0) - appliedBfOffsetY) + off)
        appliedBfOffsetY = off
    end
    if getProperty('dad') ~= nil then
        setProperty('dad.scale.x', origDadScaleX * mult)
        setProperty('dad.scale.y', origDadScaleY * mult)
        local off = (origDadHeight * 0.5) * (1.0 - mult)
        setProperty('dad.y', ((getProperty('dad.y') or 0) - appliedDadOffsetY) + off)
        appliedDadOffsetY = off
    end
end

local function applyCamZoomPreset()
    local z = camZoomValues[camZoomPresetIndex] or origDefaultCamZoom
    setProperty('defaultCamZoom', z)
    if cheats.lockCam then
        lockedCamZoom = z
        setProperty('camGame.zoom', z)
    elseif menuOpen then
        setProperty('camGame.zoom', z)
    end
end

local function getBasePlayerStrumX(d)
    local col = cheats.mirrorMode and (3 - d) or d
    if cheats.middleScroll then return 416 + (col * 112) end
    if cheats.playOpponent then return origOppStrumX[col] or (92 + col * 112) end
    return origPlayerStrumX[col] or (732 + col * 112)
end

local function getBaseOppStrumX(d)
    local col = cheats.mirrorMode and (3 - d) or d
    if cheats.playOpponent then return origPlayerStrumX[col] or (732 + col * 112) end
    return origOppStrumX[col] or (92 + col * 112)
end

local function getBasePlayerStrumY(d)
    return cheats.liveScrollFlip and scrollFlipCurY or (origPlayerStrumY[d] or 50)
end

local function getBaseOppStrumY(d)
    return cheats.liveScrollFlip and scrollFlipCurY or (origOppStrumY[d] or 50)
end

local function applyScrollDirectionState(isDown)
    for d = 0, 3 do
        setPropertyFromGroup('playerStrums', d, 'downScroll', isDown)
        setPropertyFromGroup('opponentStrums', d, 'downScroll', isDown)
    end
    local nLen = getProperty('notes.length') or 0
    for i = 0, nLen - 1 do
        if getPropertyFromGroup('notes', i, 'isSustainNote') then
            setPropertyFromGroup('notes', i, 'flipY', isDown)
        end
    end
end

local function syncPlayOpponentNotes()
    if cheats.playOpponent ~= lastPlayOpponentState then
        lastPlayOpponentState = cheats.playOpponent
        local nLen = getProperty('notes.length') or 0
        for i = 0, nLen - 1 do
            setPropertyFromGroup('notes', i, 'mustPress', not getPropertyFromGroup('notes', i, 'mustPress'))
        end
    end
end

local function applyStrumStates()
    local white = getColorFromHex('FFFFFF')
    for d = 0, 3 do
        setPropertyFromGroup('playerStrums', d, 'x', getBasePlayerStrumX(d))
        setPropertyFromGroup('playerStrums', d, 'y', getBasePlayerStrumY(d))
        setPropertyFromGroup('opponentStrums', d, 'x', getBaseOppStrumX(d))
        setPropertyFromGroup('opponentStrums', d, 'y', getBaseOppStrumY(d))

        if cheats.middleScroll or cheats.hideOppStrums then
            setPropertyFromGroup('opponentStrums', d, 'alpha', 0)
        elseif origOppStrumAlpha[d] ~= nil then
            setPropertyFromGroup('opponentStrums', d, 'alpha', origOppStrumAlpha[d])
        end

        if not cheats.rainbowArrows and not (iceActive and d == frozenLane) then
            setPropertyFromGroup('playerStrums', d, 'color', white)
        end
        if not cheats.rainbowArrows then
            setPropertyFromGroup('opponentStrums', d, 'color', white)
        end
    end

    local nLen = getProperty('notes.length') or 0
    for i = 0, nLen - 1 do
        local mp = getPropertyFromGroup('notes', i, 'mustPress')
        if not mp and not cheats.middleScroll and not cheats.hideOppStrums then
            setPropertyFromGroup('notes', i, 'visible', true)
        elseif mp and not cheats.stealthNotes then
            setPropertyFromGroup('notes', i, 'alpha', getPropertyFromGroup('notes', i, 'isSustainNote') and 0.6 or 1.0)
        end
        if not cheats.rainbowArrows then setPropertyFromGroup('notes', i, 'color', white) end
    end
end

local function applyAllVisualStates()
    setProperty('cpuControlled', cheats.botplay)
    pcall(function() setProperty('botplayTxt.visible', cheats.botplay) end)
    if cheats.godMode then
        setProperty('health', 2.0)
    else
        enforceMinHp()
    end
    if not cheats.dodgeBoss then hideDodgeWarning() end
    if not cheats.indieBlade then hideIndieWarning() end
    if not cheats.iceFreeze then unfreezeIce() end
    if not cheats.inkSabotage then hideInkSplatters() end
    setHypnoVisible(cheats.hypnoPendulum)

    if not cheats.partyStrobe then
        cancelTween('pgjp_mm_strobeFade')
        setProperty('pgjp_strobe_flash.alpha', 0)
        setProperty('pgjp_strobe_flash.visible', false)
    end
    if not cheats.msOffsetDisplay then
        cancelTween('pgjp_ms_fade')
        setProperty('pgjp_ms_txt.visible', false)
    end
    if not cheats.liveScrollFlip then
        flippedDownScroll = origDownScroll
        scrollFlipCurY = origDownScroll and 570 or 50
        applyScrollDirectionState(origDownScroll)
    end
    if not cheats.camTilt then
        setProperty('camGame.angle', 0)
        setProperty('camHUD.angle', cheats.headstand180 and 180 or 0)
    end

    applyCamZoomPreset()
    if cheats.lockCam then
        lockedCamZoom = getProperty('defaultCamZoom') or getProperty('camGame.zoom') or 1.0
        setProperty('camZooming', false)
        setProperty('camGame.zoom', lockedCamZoom)
        setProperty('camHUD.zoom', 1.0)
        cameraShake('game', 0, 0)
        cameraShake('hud', 0, 0)
    else
        setProperty('camZooming', savedCamZooming or (pausedSongPos > 0) or ((getSongPosition() or 0) > 0))
    end

    syncPlayOpponentNotes()
    applyHudVisibility()
    applyLiveStatsVisibility()
    applyCharacterSize()
    applyStrumStates()
    applyMenuTheme()
end

local function applyQuickPreset(idx)
    for k, _ in pairs(cheats) do cheats[k] = false end
    botAccIndex, drainIndex, minHpIndex, autoHealIndex = 1, 2, 1, 1
    charSizeIndex, themeIndex, camZoomPresetIndex = 1, 1, 1
    bassShakeIntensity, oppHealthBefore, oppDrainProtected = 0, nil, false

    if idx == 2 then
        cheats.godMode, cheats.scoreBot, cheats.alwaysSick, cheats.lifeSteal = true, true, true, true
        cheats.middleScroll, cheats.rainbowArrows, cheats.liveStats = true, true, true
        drainIndex = 1
    elseif idx == 3 then
        drainIndex, charSizeIndex, themeIndex = 5, 3, 2
        cheats.dodgeBoss, cheats.indieBlade, cheats.bassShake, cheats.liveStats = true, true, true, true
    elseif idx == 4 then
        cheats.godMode, cheats.randomizer, cheats.waveStrums, cheats.tornadoStrums = true, true, true, true
        cheats.bassShake, cheats.partyStrobe, cheats.rainbowArrows, cheats.liveStats = true, true, true, true
        charSizeIndex, themeIndex = 2, 3
    end
    applyAllVisualStates()
    savePersistentSettings()
end

local function triggerMultiModChaosPreset()
    cheats.hypnoPendulum, cheats.inkSabotage, cheats.camTilt, cheats.rainbowArrows = true, true, true, true
    hypnoCyclePrompted, hypnoPressedInCycle, hypnoVeilAlpha = false, false, 0
    applyAllVisualStates()
    savePersistentSettings()
end

local function showMsOffsetPopup(diffMs)
    if not cheats.msOffsetDisplay then return end
    cancelTween('pgjp_ms_fade')
    local txt = (diffMs >= 0) and ('+' .. diffMs .. 'ms') or (diffMs .. 'ms')
    local absD = math.abs(diffMs)
    local col = (absD <= 25) and '39FF14' or ((absD <= 60) and '00F0FF' or 'FFD700')
    setTextString('pgjp_ms_txt', txt)
    setTextColor('pgjp_ms_txt', col)
    setProperty('pgjp_ms_txt.alpha', 1.0)
    setProperty('pgjp_ms_txt.visible', true)
    doTweenAlpha('pgjp_ms_fade', 'pgjp_ms_txt', 0, 0.70, 'quadIn')
end

local function seekSongByOffset(deltaMs, isForward)
    if pausedDuringCountdown or getProperty('startingSong') then
        playSound('cancelMenu', 0.45)
        if isForward then
            skipFwdFeedback = '[WARTE AUF GO!]'
            runTimer('pgjp_mm_skipFwdLabel', 0.9)
        else
            skipBackFeedback = '[WARTE AUF GO!]'
            runTimer('pgjp_mm_skipBackLabel', 0.9)
        end
        return
    end

    local curTime = math.max(0, menuOpen and pausedSongPos or (getSongPosition() or 0))
    local songLen = getMusicLengthMs()
    local targetTime = math.max(0, curTime + deltaMs)
    if songLen > 0 and targetTime >= songLen - 500 then targetTime = math.max(curTime, songLen - 500) end

    oppHealthBefore, oppDrainProtected = nil, false
    if dodgeActive then hideDodgeWarning() end
    if indieActive then hideIndieWarning() end
    if iceActive then unfreezeIce() end

    if isForward then
        pcall(function() callMethod('clearNotesBefore', {targetTime}) end)
    end
    pcall(function() callMethod('setSongTime', {targetTime}) end)

    pcall(function()
        if getPropertyFromClass('flixel.FlxG', 'sound.music') ~= nil then
            setPropertyFromClass('flixel.FlxG', 'sound.music.time', targetTime)
        end
    end)
    for _, vTag in ipairs({'vocals', 'opponentVocals'}) do
        pcall(function()
            if getProperty(vTag) ~= nil then
                local vLen = getProperty(vTag .. '.length') or 0
                if vLen > 0 and targetTime <= vLen then
                    setProperty(vTag .. '.time', targetTime)
                end
            end
        end)
    end
    pcall(function()
        setPropertyFromClass('backend.Conductor', 'songPosition', targetTime)
    end)
    if playbackModified then
        pcall(function() setProperty('playbackRate', playbackRates[playbackIndex]) end)
    end

    if menuOpen then
        pausedSongPos = targetTime
        pauseAudioTracks()
    end

    playSound('confirmMenu', 0.50)
    if isForward then
        skipFwdFeedback = '[+10 SEK!]'
        runTimer('pgjp_mm_skipFwdLabel', 0.8)
    else
        skipBackFeedback = '[-10 SEK!]'
        runTimer('pgjp_mm_skipBackLabel', 0.8)
    end
end

-- ============================================================================
--  UI-Erstellung & updateMenuDisplay()
-- ============================================================================

local function createMenuSprite(tag, x, y, w, h, color, targetAlpha)
    makeLuaSprite(tag, '', x, y)
    makeGraphic(tag, w, h, color)
    setScrollFactor(tag, 0, 0)
    setSafeObjectCamera(tag, 'camOther')
    setProperty(tag .. '.alpha', 0)
    setProperty(tag .. '.visible', false)
    addLuaSprite(tag, true)
    table.insert(uiElements, { tag = tag, homeX = x, targetAlpha = targetAlpha })
end

local function createMenuText(tag, text, width, x, y, size, color, borderSize, borderColor, align, targetAlpha)
    makeLuaText(tag, text, width, x, y)
    setTextSize(tag, size)
    setTextColor(tag, color)
    setTextBorder(tag, borderSize, borderColor)
    setTextAlignment(tag, align)
    setSafeObjectCamera(tag, 'camOther')
    setProperty(tag .. '.alpha', 0)
    setProperty(tag .. '.visible', false)
    addLuaText(tag)
    table.insert(uiElements, { tag = tag, homeX = x, targetAlpha = targetAlpha })
end

function updateMenuDisplay()
    if not uiReady then return end
    local th = themes[themeIndex] or themes[1]

    for t = 1, #tabs do
        local bg, ln, tx = 'pgjp_mm_tabBg_' .. t, 'pgjp_mm_tabLine_' .. t, 'pgjp_mm_tabTxt_' .. t
        if t == activeTab then
            setProperty(bg .. '.color', getColorFromHex(th.tabBg))
            setProperty(ln .. '.color', getColorFromHex(th.primary))
            setTextColor(tx, 'FFFFFF')
        elseif t == hoveredTab then
            setProperty(bg .. '.color', getColorFromHex('18233B'))
            setProperty(ln .. '.color', getColorFromHex(th.lineR))
            setTextColor(tx, 'D2E0FA')
        else
            setProperty(bg .. '.color', getColorFromHex('0F1422'))
            setProperty(ln .. '.color', getColorFromHex('2B3960'))
            setTextColor(tx, '7F8EB2')
        end
    end

    local currentItems = tabs[activeTab].items
    if selectedIndex < 1 then selectedIndex = 1 end
    if selectedIndex > #currentItems then selectedIndex = #currentItems end

    for i = 1, maxRows do
        local lbl, val, item = 'pgjp_mm_label_' .. i, 'pgjp_mm_val_' .. i, currentItems[i]
        if item ~= nil then
            setTextString(lbl, item.label)
            setTextColor(lbl, (i == selectedIndex) and 'FFFFFF' or 'B8C4DB')

            if item.kind == 'toggle' then
                setTextString(val, cheats[item.id] and '[AN]' or '[AUS]')
                setTextColor(val, cheats[item.id] and '39FF14' or 'FF3B5C')
            elseif item.id == 'botAcc' then
                setTextString(val, '< ' .. botAccLabels[botAccIndex] .. ' >')
                setTextColor(val, botAccColors[botAccIndex])
            elseif item.id == 'oppDrain' then
                setTextString(val, '< ' .. drainLabels[drainIndex] .. ' >')
                setTextColor(val, drainColors[drainIndex])
            elseif item.id == 'minHp' then
                setTextString(val, '< ' .. minHpLabels[minHpIndex] .. ' >')
                setTextColor(val, minHpColors[minHpIndex])
            elseif item.id == 'autoHeal' then
                setTextString(val, '< ' .. autoHealLabels[autoHealIndex] .. ' >')
                setTextColor(val, autoHealColors[autoHealIndex])
            elseif item.id == 'playback' then
                setTextString(val, '< ' .. playbackLabels[playbackIndex] .. ' >')
                setTextColor(val, playbackRates[playbackIndex] == 1.0 and '00F0FF' or 'FFD700')
            elseif item.id == 'arrowSpeed' then
                setTextString(val, '< ' .. arrowSpeedLabels[arrowSpeedIndex] .. ' >')
                setTextColor(val, arrowSpeedIndex == 1 and '00F0FF' or 'FFD700')
            elseif item.id == 'charSize' then
                setTextString(val, '< ' .. charSizeLabels[charSizeIndex] .. ' >')
                setTextColor(val, charSizeIndex == 1 and '00F0FF' or 'FFD700')
            elseif item.id == 'camZoomPreset' then
                setTextString(val, '< ' .. camZoomLabels[camZoomPresetIndex] .. ' >')
                setTextColor(val, camZoomPresetIndex == 1 and '00F0FF' or 'FFD700')
            elseif item.id == 'comboBoost' then
                setTextString(val, '< ' .. comboBoostLabels[comboBoostIndex] .. ' >')
                setTextColor(val, comboBoostIndex == 1 and '00F0FF' or 'FFD700')
            elseif item.id == 'quickPreset' then
                setTextString(val, presetFeedbackActive and '[AKTIVIERT!]' or ('< ' .. presetLabels[presetIndex] .. ' >'))
                setTextColor(val, presetFeedbackActive and '39FF14' or (presetIndex == 1 and '00F0FF' or 'FFD700'))
            elseif item.id == 'menuTheme' then
                setTextString(val, '< ' .. th.name .. ' >')
                setTextColor(val, th.primary)
            elseif item.id == 'hitsound' then
                setTextString(val, '< ' .. hitsoundLabels[hitsoundIndex] .. ' >')
                setTextColor(val, hitsoundIndex == 1 and '00F0FF' or 'FFD700')
            elseif item.id == 'skip10' then
                setTextString(val, skipFwdFeedback or '[AUSFÜHREN]')
                setTextColor(val, skipFwdFeedback and (skipFwdFeedback == '[+10 SEK!]' and '39FF14' or 'FF3B5C') or 'FFD700')
            elseif item.id == 'rewind10' then
                setTextString(val, skipBackFeedback or '[AUSFÜHREN]')
                setTextColor(val, skipBackFeedback and (skipBackFeedback == '[-10 SEK!]' and '39FF14' or 'FF3B5C') or 'FFD700')
            elseif item.id == 'multiModChaos' then
                setTextString(val, chaosFeedbackActive and '[CHAOS AKTIV!]' or '[AUSFÜHREN]')
                setTextColor(val, chaosFeedbackActive and '39FF14' or 'FFD700')
            elseif item.id == 'restartNow' or item.id == 'winSong' then
                setTextString(val, '[AUSFÜHREN]')
                setTextColor(val, 'FFD700')
            elseif item.id == 'resetAll' then
                setTextString(val, resetFeedbackActive and '[ZURÜCKGESETZT!]' or '[AUSFÜHREN]')
                setTextColor(val, resetFeedbackActive and '39FF14' or 'FFD700')
            end
        else
            setTextString(lbl, '')
            setTextString(val, '')
        end
    end

    local targetY = listStartY + (selectedIndex - 1) * rowStep
    if menuOpen then
        doTweenY('pgjp_mm_selBgY', 'pgjp_mm_selBg', targetY, 0.08, 'quadOut')
        doTweenY('pgjp_mm_selBarY', 'pgjp_mm_selBar', targetY, 0.08, 'quadOut')
    else
        setProperty('pgjp_mm_selBg.y', targetY)
        setProperty('pgjp_mm_selBar.y', targetY)
    end
end

local function switchTab(newTab)
    if newTab < 1 then newTab = #tabs end
    if newTab > #tabs then newTab = 1 end
    if newTab ~= activeTab then
        activeTab = newTab
        selectedIndex = 1
        playSound('scrollMenu', 0.50)
        updateMenuDisplay()
    end
end

local function setMenuOpen(state)
    if menuOpen == state or not uiReady then return end
    menuOpen = state

    if menuOpen then
        savedCanPause = (getProperty('canPause') ~= false)
        savedGeneratedMusic = (getProperty('generatedMusic') == true)
        savedStartedCountdown = (getProperty('startedCountdown') == true)
        pausedDuringCountdown = (getProperty('startingSong') == true)
        pausedSongPos = getSongPosition() or 0
        savedMouseVisible = (getPropertyFromClass('flixel.FlxG', 'mouse.visible') == true)

        setProperty('canPause', false)
        setProperty('generatedMusic', false)
        setProperty('startedCountdown', false)
        setDebugHotkeysPaused(true)
        setPropertyFromClass('flixel.FlxG', 'mouse.visible', true)
        setCharactersPaused(true)

        if pausedDuringCountdown then
            pcall(function()
                if getProperty('startTimer') ~= nil then setProperty('startTimer.active', false) end
            end)
        else
            pauseAudioTracks()
        end

        if cheats.partyStrobe then
            cancelTween('pgjp_mm_strobeFade')
            setProperty('pgjp_strobe_flash.alpha', 0)
            setProperty('pgjp_strobe_flash.visible', false)
        end

        hoveredTab = 0
        setTextString('pgjp_mm_badge', '[PAUSIERT]')
        setTextColor('pgjp_mm_badge', 'FFD700')
        updateMenuDisplay()
        playSound('confirmMenu', 0.45)

        local wasHidden = not getProperty('pgjp_mm_bg.visible')
        for _, el in ipairs(uiElements) do
            setProperty(el.tag .. '.visible', true)
            if wasHidden then
                setProperty(el.tag .. '.x', el.homeX + slideOffset)
                setProperty(el.tag .. '.alpha', 0)
            end
            doTweenX('pgjp_mm_x_' .. el.tag, el.tag, el.homeX, 0.22, 'quartOut')
            doTweenAlpha('pgjp_mm_a_' .. el.tag, el.tag, el.targetAlpha, 0.20, 'quartOut')
        end
        doTweenAlpha('pgjp_mm_wmAlpha', 'pgjp_mm_watermark', 0, 0.14, 'quadOut')
    else
        setProperty('startedCountdown', savedStartedCountdown)
        setProperty('generatedMusic', savedGeneratedMusic)
        setProperty('canPause', savedCanPause)
        setDebugHotkeysPaused(false)
        setPropertyFromClass('flixel.FlxG', 'mouse.visible', savedMouseVisible)
        setCharactersPaused(false)

        if pausedDuringCountdown then
            pcall(function()
                setPropertyFromClass('backend.Conductor', 'songPosition', pausedSongPos)
            end)
            pcall(function()
                if getProperty('startTimer') ~= nil then setProperty('startTimer.active', true) end
            end)
        else
            resumeAudioTracksSynced(pausedSongPos)
        end

        hoveredTab = 0
        playSound('cancelMenu', 0.45)
        for _, el in ipairs(uiElements) do
            doTweenX('pgjp_mm_x_' .. el.tag, el.tag, el.homeX + slideOffset, 0.16, 'quartIn')
            doTweenAlpha('pgjp_mm_a_' .. el.tag, el.tag, 0, 0.15, 'quadIn')
        end
        doTweenAlpha('pgjp_mm_wmAlpha', 'pgjp_mm_watermark', 0.65, 0.22, 'quadOut')
    end
end

local function cycleIdx(cur, maxVal, dir)
    local nxt = cur + ((dir == -1) and -1 or 1)
    if nxt < 1 then return maxVal end
    if nxt > maxVal then return 1 end
    return nxt
end

local function applyItemChange(dir)
    local item = tabs[activeTab].items[selectedIndex]
    if item == nil then return end

    if item.kind == 'toggle' then
        cheats[item.id] = not cheats[item.id]
        playSound(cheats[item.id] and 'confirmMenu' or 'cancelMenu', 0.45)

        if item.id == 'botplay' and cheats.botplay then cheats.scoreBot = false
        elseif item.id == 'scoreBot' and cheats.scoreBot then cheats.botplay = false
        elseif item.id == 'bassShake' and not cheats.bassShake then bassShakeIntensity = 0 end

        applyAllVisualStates()
        savePersistentSettings()

    elseif item.id == 'botAcc' then
        botAccIndex = cycleIdx(botAccIndex, #botAccLabels, dir)
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'oppDrain' then
        drainIndex = cycleIdx(drainIndex, #drainLabels, dir)
        if drainIndex ~= 1 then oppHealthBefore = nil end
        if drainIndex < 3 then oppDrainProtected = false end
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'minHp' then
        minHpIndex = cycleIdx(minHpIndex, #minHpValues, dir)
        enforceMinHp()
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'autoHeal' then
        autoHealIndex = cycleIdx(autoHealIndex, #autoHealValues, dir)
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'playback' then
        playbackIndex = cycleIdx(playbackIndex, #playbackRates, dir)
        playbackModified = true
        pcall(function() setProperty('playbackRate', playbackRates[playbackIndex]) end)
        playSound('scrollMenu', 0.45)

    elseif item.id == 'arrowSpeed' then
        arrowSpeedIndex = cycleIdx(arrowSpeedIndex, #arrowSpeedValues, dir)
        setProperty('songSpeed', (arrowSpeedIndex == 1) and defaultSongSpeed or arrowSpeedValues[arrowSpeedIndex])
        playSound('scrollMenu', 0.45)

    elseif item.id == 'charSize' then
        charSizeIndex = cycleIdx(charSizeIndex, #charSizeValues, dir)
        applyCharacterSize()
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'camZoomPreset' then
        camZoomPresetIndex = cycleIdx(camZoomPresetIndex, #camZoomLabels, dir)
        applyCamZoomPreset()
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'comboBoost' then
        comboBoostIndex = cycleIdx(comboBoostIndex, #comboBoostValues, dir)
        local bVal = comboBoostValues[comboBoostIndex]
        if bVal > 0 and (getProperty('combo') or 0) < bVal then setProperty('combo', bVal) end
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'quickPreset' then
        if dir == 0 then
            applyQuickPreset(presetIndex)
            playSound('confirmMenu', 0.60)
            presetFeedbackActive = true
            runTimer('pgjp_mm_presetLabel', 0.9)
        else
            presetIndex = cycleIdx(presetIndex, #presetLabels, dir)
            savePersistentSettings()
            playSound('scrollMenu', 0.45)
        end

    elseif item.id == 'menuTheme' then
        themeIndex = cycleIdx(themeIndex, #themes, dir)
        applyMenuTheme()
        savePersistentSettings()
        playSound('scrollMenu', 0.45)

    elseif item.id == 'hitsound' then
        hitsoundIndex = cycleIdx(hitsoundIndex, #hitsoundLabels, dir)
        savePersistentSettings()
        playSound(hitsoundIndex == 2 and 'scrollMenu' or (hitsoundIndex == 3 and 'confirmMenu' or 'cancelMenu'), 0.50)

    elseif item.id == 'multiModChaos' then
        if dir == 0 then
            triggerMultiModChaosPreset()
            playSound('confirmMenu', 0.65)
            chaosFeedbackActive = true
            runTimer('pgjp_mm_chaosLabel', 1.0)
        end

    elseif item.id == 'skip10' then
        if dir == 0 and not getProperty('endingSong') then seekSongByOffset(10000, true) end

    elseif item.id == 'rewind10' then
        if dir == 0 and not getProperty('endingSong') then seekSongByOffset(-10000, false) end

    elseif item.id == 'restartNow' then
        if dir == 0 and not getProperty('endingSong') then
            playSound('confirmMenu', 0.55)
            menuOpen = false
            setProperty('startedCountdown', savedStartedCountdown)
            setProperty('generatedMusic', savedGeneratedMusic)
            setDebugHotkeysPaused(false)
            setPropertyFromClass('flixel.FlxG', 'mouse.visible', savedMouseVisible)
            setCharactersPaused(false)
            for _, el in ipairs(uiElements) do
                setProperty(el.tag .. '.visible', false)
                setProperty(el.tag .. '.alpha', 0)
            end
            setProperty('pgjp_mm_watermark.alpha', 0)
            savePersistentSettings()
            restartSong(false)
            return
        end

    elseif item.id == 'winSong' then
        if dir == 0 and not getProperty('endingSong') then
            playSound('confirmMenu', 0.60)
            menuOpen = false
            setProperty('startedCountdown', savedStartedCountdown)
            setProperty('generatedMusic', savedGeneratedMusic)
            setDebugHotkeysPaused(false)
            setPropertyFromClass('flixel.FlxG', 'mouse.visible', savedMouseVisible)
            setCharactersPaused(false)
            if pausedDuringCountdown then
                pcall(function()
                    if getProperty('startTimer') ~= nil then setProperty('startTimer.active', true) end
                end)
            else
                resumeAudioTracksSynced(pausedSongPos)
            end
            for _, el in ipairs(uiElements) do
                setProperty(el.tag .. '.visible', false)
                setProperty(el.tag .. '.alpha', 0)
            end
            setProperty('pgjp_mm_watermark.alpha', 0)
            endSong()
            if not getProperty('endingSong') then runTimer('pgjp_mm_restorePause', 0.05) end
            return
        end

    elseif item.id == 'resetAll' then
        if dir == 0 then
            for k, _ in pairs(cheats) do cheats[k] = false end
            botAccIndex, drainIndex, minHpIndex, autoHealIndex = 1, 2, 1, 1
            charSizeIndex, themeIndex, hitsoundIndex, presetIndex = 1, 1, 1, 1
            camZoomPresetIndex, comboBoostIndex = 1, 1
            bassShakeIntensity, oppHealthBefore, oppDrainProtected = 0, nil, false
            applyAllVisualStates()
            savePersistentSettings()
            playSound('confirmMenu', 0.55)
            resetFeedbackActive = true
            runTimer('pgjp_mm_resetLabel', 1.0)
        end
    end

    updateMenuDisplay()
end

-- ============================================================================
--  Psych Engine Callbacks
-- ============================================================================

local function makeOverlaySprite(tag, x, y, w, h, color, alpha, vis)
    makeLuaSprite(tag, '', x, y)
    makeGraphic(tag, w, h, color)
    setScrollFactor(tag, 0, 0)
    setSafeObjectCamera(tag, 'camOther')
    setProperty(tag .. '.alpha', alpha)
    setProperty(tag .. '.visible', vis)
    addLuaSprite(tag, true)
end

local function makeOverlayText(tag, txt, w, x, y, sz, col, bSz, bCol, align, vis)
    makeLuaText(tag, txt, w, x, y)
    setTextSize(tag, sz)
    setTextColor(tag, col)
    setTextBorder(tag, bSz, bCol)
    setTextAlignment(tag, align)
    setSafeObjectCamera(tag, 'camOther')
    setProperty(tag .. '.visible', vis)
    addLuaText(tag)
end

function onCreatePost()
    buildRainbowPalette()
    initAutoCopilotHaxe()

    defaultSongSpeed = getProperty('songSpeed') or 1.0
    origDefaultCamZoom = getProperty('defaultCamZoom') or 1.0
    savedCamZooming = (getProperty('camZooming') == true)
    pcall(function()
        origDownScroll = (getPropertyFromClass('backend.ClientPrefs', 'data.downScroll') == true)
    end)
    flippedDownScroll = origDownScroll
    scrollFlipCurY = origDownScroll and 570 or 50
    playbackIndex, playbackModified, arrowSpeedIndex = 3, false, 1

    for k, _ in pairs(origHudVisible) do
        pcall(function()
            origHudVisible[k] = (getProperty(k .. '.visible') ~= false)
        end)
    end
    for d = 0, 3 do
        origPlayerStrumX[d]  = getPropertyFromGroup('playerStrums', d, 'x')
        origPlayerStrumY[d]  = getPropertyFromGroup('playerStrums', d, 'y')
        origOppStrumX[d]     = getPropertyFromGroup('opponentStrums', d, 'x')
        origOppStrumY[d]     = getPropertyFromGroup('opponentStrums', d, 'y')
        origOppStrumAlpha[d] = getPropertyFromGroup('opponentStrums', d, 'alpha')
    end
    if getProperty('boyfriend') ~= nil then
        origBfScaleX = getProperty('boyfriend.scale.x') or 1.0
        origBfScaleY = getProperty('boyfriend.scale.y') or 1.0
        origBfHeight = getProperty('boyfriend.height') or 400
    end
    if getProperty('dad') ~= nil then
        origDadScaleX = getProperty('dad.scale.x') or 1.0
        origDadScaleY = getProperty('dad.scale.y') or 1.0
        origDadHeight = getProperty('dad.height') or 400
    end

    loadPersistentSettings()

    -- Hintergrund-Overlays (hinter dem Menü)
    makeOverlaySprite('pgjp_strobe_flash', 0, 0, 1280, 720, 'FFFFFF', 0, false)
    makeOverlaySprite('pgjp_hypno_veil', 0, 0, 1280, 720, '7E22CE', 0, false)
    for k = 1, 5 do
        makeOverlaySprite('pgjp_ink_' .. k, 500, 50, 145, 130, '050508', 0, false)
    end

    -- Hypno-Pendel oben in der Mitte
    makeOverlaySprite('pgjp_hypno_anchor', 634, 14, 12, 12, 'D8B4FE', 0.95, false)
    makeOverlaySprite('pgjp_hypno_rod', 638, 20, 4, 86, 'E9D5FF', 0.95, false)
    setProperty('pgjp_hypno_rod.origin.x', 2)
    setProperty('pgjp_hypno_rod.origin.y', 0)
    makeOverlaySprite('pgjp_hypno_ring', 620, 90, 40, 40, 'FDE047', 0.95, false)
    makeOverlaySprite('pgjp_hypno_bob', 624, 94, 32, 32, 'A855F7', 1.0, false)
    makeOverlayText('pgjp_hypno_hint', '', 360, 460, 144, 12, 'E9D5FF', 1, '2E0854', 'center', false)

    -- Live-Stats HUD (oben rechts) & Millisekunden-Offset-Anzeige
    makeOverlaySprite('pgjp_stats_border', 972, 14, 294, 90, 'FFFFFF', 0.90, false)
    makeOverlaySprite('pgjp_stats_bg', 974, 16, 290, 86, '0B0E17', 0.85, false)
    makeOverlayText('pgjp_stats_title', 'LIVE STATS', 274, 982, 20, 12, '00F0FF', 1, '05070D', 'left', false)
    makeOverlayText('pgjp_stats_txt', '', 274, 982, 38, 13, 'FFFFFF', 1, '05070D', 'left', false)
    makeOverlayText('pgjp_ms_txt', '0ms', 220, 530, 310, 22, '39FF14', 2, '05070D', 'center', false)

    -- Boss-Ausweich-Warnschild (SPACE)
    makeOverlaySprite('pgjp_dodge_border', 390, 148, 500, 76, 'FFFFFF', 1.0, false)
    makeOverlaySprite('pgjp_dodge_bg', 393, 151, 494, 70, '1A050A', 0.94, false)
    makeOverlaySprite('pgjp_dodge_barBg', 408, 202, 464, 10, '3A0D16', 1.0, false)
    makeOverlaySprite('pgjp_dodge_bar', 408, 202, 464, 10, 'FFFFFF', 1.0, false)
    setProperty('pgjp_dodge_bar.origin.x', 0)
    makeOverlayText('pgjp_dodge_txt', '', 494, 393, 156, 19, 'FFFFFF', 2, '450000', 'center', false)
    makeOverlayText('pgjp_dodge_sub', '', 494, 393, 181, 12, 'FF99AA', 1, '220000', 'center', false)

    -- Indie-Cross Klingen-Angriff (SHIFT / SPACE)
    makeOverlaySprite('pgjp_indie_border', 780, 250, 360, 82, 'FFFFFF', 1.0, false)
    makeOverlaySprite('pgjp_indie_bg', 783, 253, 354, 76, '1E0C00', 0.94, false)
    makeOverlaySprite('pgjp_indie_blade', 796, 263, 14, 36, 'FF3300', 1.0, false)
    setProperty('pgjp_indie_blade.angle', 25)
    makeOverlaySprite('pgjp_indie_barBg', 798, 310, 324, 9, '3D1A00', 1.0, false)
    makeOverlaySprite('pgjp_indie_bar', 798, 310, 324, 9, 'FFFFFF', 1.0, false)
    setProperty('pgjp_indie_bar.origin.x', 0)
    makeOverlayText('pgjp_indie_txt', '', 310, 816, 258, 18, 'FFD700', 2, '441100', 'center', false)
    makeOverlayText('pgjp_indie_sub', '', 310, 816, 282, 12, 'FFFFFF', 1, '220000', 'center', false)

    -- Taste Vereisen (Eis-Box + Banner)
    makeOverlaySprite('pgjp_ice_box', 732, 50, 108, 108, '7DF9FF', 0.55, false)
    makeOverlayText('pgjp_ice_txt', '4x', 108, 732, 86, 24, 'FFFFFF', 2, '003B5C', 'center', false)
    makeOverlaySprite('pgjp_ice_bannerBg', 440, 232, 400, 28, '04293A', 0.90, false)
    makeOverlayText('pgjp_ice_bannerTxt', '', 400, 440, 238, 13, '7DF9FF', 1, '001524', 'center', false)

    -- Hauptmenü-Panel (PlayGamesJP v6.0)
    createMenuSprite('pgjp_mm_glowOuter', panelX - 3, panelY - 3, panelW + 6, panelH + 6, 'FFFFFF', 0.65)
    createMenuSprite('pgjp_mm_borderCyan', panelX - 1, panelY - 1, panelW + 2, panelH + 2, 'FFFFFF', 0.95)
    createMenuSprite('pgjp_mm_bg', panelX, panelY, panelW, panelH, '0B0E17', 0.92)

    createMenuSprite('pgjp_mm_headerBg', panelX, panelY, panelW, headerH, '121829', 0.95)
    createMenuSprite('pgjp_mm_headerAccent', panelX, panelY, 6, headerH, 'FFFFFF', 1.0)
    createMenuSprite('pgjp_mm_headerLineL', panelX, panelY + headerH - 2, panelW / 2, 2, 'FFFFFF', 0.95)
    createMenuSprite('pgjp_mm_headerLineR', panelX + (panelW / 2), panelY + headerH - 2, panelW / 2, 2, 'FFFFFF', 0.95)

    for t = 1, #tabs do
        createMenuSprite('pgjp_mm_tabBg_' .. t, tabX[t], tabY[t], tabW, tabH, 'FFFFFF', 0.95)
        createMenuSprite('pgjp_mm_tabLine_' .. t, tabX[t], tabY[t] + tabH - 3, tabW, 3, 'FFFFFF', 1.0)
        createMenuText('pgjp_mm_tabTxt_' .. t, tabs[t].title, tabW, tabX[t], tabY[t] + 5, 11, 'FFFFFF', 1, '05070D', 'center', 1.0)
    end

    createMenuSprite('pgjp_mm_selBg', panelX + 8, listStartY, panelW - 16, rowH, 'FFFFFF', 0.92)
    createMenuSprite('pgjp_mm_selBar', panelX + 8, listStartY, 4, rowH, 'FFFFFF', 1.0)
    createMenuSprite('pgjp_mm_footerLine', panelX + 12, footerY - 2, panelW - 24, 1, '2B3960', 0.90)
    createMenuSprite('pgjp_mm_footerBg', panelX, footerY, panelW, footerH, '080A12', 0.92)

    createMenuText('pgjp_mm_title', 'PlayGamesJP', panelW - 36, panelX + 18, panelY + 3, 23, '00F0FF', 2, '05070D', 'left', 1.0)
    createMenuText('pgjp_mm_subtitle', 'MOD MENU v6.0  |  COMMUNITY MULTI-MOD EDITION', panelW - 36, panelX + 19, panelY + 31, 11, 'D183FF', 1, '05070D', 'left', 1.0)
    createMenuText('pgjp_mm_badge', '[PAUSIERT]', panelW - 32, panelX + 16, panelY + 10, 12, 'FFD700', 1, '05070D', 'right', 0.95)

    for i = 1, maxRows do
        local rowY = listStartY + (i - 1) * rowStep + 3
        createMenuText('pgjp_mm_label_' .. i, '', 365, panelX + 20, rowY, 14, 'B8C4DB', 1, '05070D', 'left', 1.0)
        createMenuText('pgjp_mm_val_' .. i, '', panelW - 40, panelX + 20, rowY, 14, 'FFFFFF', 1, '05070D', 'right', 1.0)
    end

    createMenuText('pgjp_mm_footerText', '[F2] Menü | [Q / E] Klasse wechseln | [↑↓] Option | [←→ / ENTER] Ändern', panelW - 16, panelX + 8, footerY + 6, 11, '9AA8C7', 1, '05070D', 'center', 1.0)

    makeOverlayText('pgjp_mm_watermark', 'PlayGamesJP [F2]', 300, 14, 10, 13, '00F0FF', 1, '05070D', 'left', true)
    setProperty('pgjp_mm_watermark.alpha', 0.65)

    local boost = comboBoostValues[comboBoostIndex] or 0
    if boost > 0 then setProperty('combo', boost) end

    applyAllVisualStates()
    uiReady = true
    updateMenuDisplay()
end

function onSongStart()
    if playbackModified then
        pcall(function() setProperty('playbackRate', playbackRates[playbackIndex]) end)
    end
end

function onResume()
    if uiReady then
        local nativeBot = (getProperty('cpuControlled') == true)
        if nativeBot then
            cheats.botplay = true
            cheats.scoreBot = false
        else
            cheats.botplay = false
        end
        savePersistentSettings()
        updateMenuDisplay()
    end
end

function onSpawnNote(id, noteData, noteType, isSustainNote, strumTime)
    if cheats.playOpponent then
        setPropertyFromGroup('notes', id, 'mustPress', not getPropertyFromGroup('notes', id, 'mustPress'))
    end
    if cheats.liveScrollFlip and isSustainNote then
        setPropertyFromGroup('notes', id, 'flipY', flippedDownScroll)
    end
    if cheats.randomizer then
        local mp = getPropertyFromGroup('notes', id, 'mustPress')
        local ign = getPropertyFromGroup('notes', id, 'ignoreNote')
        local miss = getPropertyFromGroup('notes', id, 'hitCausesMiss')
        if mp and not ign and not miss then
            local newDir = (noteData or 0) % 4
            if isSustainNote then
                local pDir = getPropertyFromGroup('notes', id, 'prevNote.noteData')
                if pDir ~= nil then newDir = pDir % 4 end
            else
                local sTime = strumTime or getPropertyFromGroup('notes', id, 'strumTime') or 0
                if math.abs(sTime - lastRandTime) >= 5 then
                    lastRandTime = sTime
                    usedRandLanes = {}
                end
                local pool = {}
                for d = 0, 3 do
                    if not usedRandLanes[d] then table.insert(pool, d) end
                end
                if #pool == 0 then pool = {0, 1, 2, 3} end
                newDir = pool[getRandomInt(1, #pool)]
                usedRandLanes[newDir] = true
            end
            setPropertyFromGroup('notes', id, 'noteData', newDir)
            local colName = noteColNames[newDir + 1]
            pcall(function()
                if isSustainNote then
                    local curAnim = getPropertyFromGroup('notes', id, 'animation.curAnim.name') or ''
                    callMethod('notes.members[' .. id .. '].animation.play', {colName .. (string.find(curAnim, 'holdend') and 'holdend' or 'hold'), true})
                else
                    callMethod('notes.members[' .. id .. '].animation.play', {colName .. 'Scroll', true})
                end
            end)
        end
    end
end

function onBeatHit()
    if menuOpen or inGameOver or getProperty('endingSong') then return end

    if cheats.partyStrobe then
        strobeIndex = (strobeIndex % #strobeColors) + 1
        setProperty('pgjp_strobe_flash.visible', true)
        setProperty('pgjp_strobe_flash.color', getColorFromHex(strobeColors[strobeIndex]))
        setProperty('pgjp_strobe_flash.alpha', 0.22)
        doTweenAlpha('pgjp_mm_strobeFade', 'pgjp_strobe_flash', 0, math.max(0.15, (crochet / 1000) * 0.85), 'quadOut')
    end

    if cheats.hypnoPendulum and curBeat > 0 then
        local m = curBeat % 4
        if m == 0 then
            if hypnoCyclePrompted and not hypnoPressedInCycle then
                hypnoVeilAlpha = math.min(0.62, hypnoVeilAlpha + 0.16)
                setProperty('pgjp_hypno_veil.alpha', hypnoVeilAlpha)
                if not cheats.godMode then
                    local minFloor = math.max(0.04, minHpValues[minHpIndex] or 0.0)
                    setHealth(math.max(minFloor, getHealth() - 0.14))
                end
                playSound('cancelMenu', 0.35)
            end
            hypnoCyclePrompted, hypnoPressedInCycle = true, false
            setTextString('pgjp_hypno_hint', 'JETZT [SPACE] IM TAKT DRÜCKEN!')
            setTextColor('pgjp_hypno_hint', 'FDE047')
        elseif m == 2 and hypnoPressedInCycle then
            setTextString('pgjp_hypno_hint', 'PENDEL: DRÜCKE [SPACE] ALLE 4 BEATS!')
            setTextColor('pgjp_hypno_hint', 'E9D5FF')
        end
    end

    if cheats.dodgeBoss and not dodgeActive and curBeat > 0 and (curBeat % 16 == 0) then showDodgeWarning() end
    if cheats.inkSabotage and curBeat > 0 and (curBeat % 16 == 0) then triggerInkSabotage() end
    if cheats.liveScrollFlip and curBeat > 0 and (curBeat % 16 == 0) then
        flippedDownScroll = not flippedDownScroll
        scrollFlipCurY = flippedDownScroll and 570 or 50
        applyScrollDirectionState(flippedDownScroll)
        applyStrumStates()
    end
    if cheats.indieBlade and not indieActive and curBeat > 0 and (curBeat % 20 == 0) then showIndieWarning() end
    if cheats.iceFreeze and not iceActive and curBeat > 0 and (curBeat % 24 == 0) then triggerIceFreeze() end
end

function onEvent(name, value1, value2, strumTime)
    if name == 'Change Character' then
        local t = string.lower(tostring(value1 or ''))
        if (t == 'bf' or t == 'boyfriend' or t == '0') and getProperty('boyfriend') ~= nil then
            origBfScaleX = getProperty('boyfriend.scale.x') or 1.0
            origBfScaleY = getProperty('boyfriend.scale.y') or 1.0
            origBfHeight = getProperty('boyfriend.height') or 400
            appliedBfOffsetY = 0
            applyCharacterSize()
            if menuOpen then setCharactersPaused(true) end
        elseif (t == 'dad' or t == 'opponent' or t == '1') and getProperty('dad') ~= nil then
            origDadScaleX = getProperty('dad.scale.x') or 1.0
            origDadScaleY = getProperty('dad.scale.y') or 1.0
            origDadHeight = getProperty('dad.height') or 400
            appliedDadOffsetY = 0
            applyCharacterSize()
            if menuOpen then setCharactersPaused(true) end
        end
    end
end

function onUpdate(elapsed)
    if inGameOver then return end

    fpsFrames = fpsFrames + 1
    fpsTimer = fpsTimer + elapsed
    if fpsTimer >= 0.25 then
        currentFps = math.floor((fpsFrames / fpsTimer) + 0.5)
        fpsFrames, fpsTimer = 0, 0
    end

    if keyboardJustPressed('F2') or keyboardJustPressed('INSERT') then
        setMenuOpen(not menuOpen)
    elseif menuOpen and keyboardJustPressed('ESCAPE') then
        setMenuOpen(false)
    end

    if not menuOpen then
        if cheats.hypnoPendulum then
            if keyboardJustPressed('SPACE') and hypnoCyclePrompted and not hypnoPressedInCycle then
                hypnoPressedInCycle = true
                hypnoVeilAlpha = math.max(0, hypnoVeilAlpha - 0.18)
                setProperty('pgjp_hypno_veil.alpha', hypnoVeilAlpha)
                setTextString('pgjp_hypno_hint', 'GUT! TAKT GETROFFEN!')
                setTextColor('pgjp_hypno_hint', '39FF14')
                playSound('scrollMenu', 0.35)
            end
            if hypnoVeilAlpha > 0.18 and not cheats.godMode then
                local curH = getHealth()
                local minFloor = math.max(0.04, minHpValues[minHpIndex] or 0.0)
                if curH > minFloor then setHealth(math.max(minFloor, curH - (0.04 * elapsed))) end
            end
        end

        if dodgeActive then
            if keyboardJustPressed('SPACE') then
                dodgeActive = false
                playSound('confirmMenu', 0.65)
                playAnim('boyfriend', 'dodge', true)
                cameraShake('game', 0.005, 0.14)
                setProperty('pgjp_dodge_border.color', getColorFromHex('39FF14'))
                setProperty('pgjp_dodge_bar.color', getColorFromHex('39FF14'))
                setTextString('pgjp_dodge_txt', 'AUSGEWICHEN!')
                setTextColor('pgjp_dodge_txt', '39FF14')
                setTextString('pgjp_dodge_sub', 'SAUBER REAGIERT!')
                setTextColor('pgjp_dodge_sub', 'B5FFAA')
                runTimer('pgjp_mm_hideDodge', 0.45)
            else
                dodgeTimer = dodgeTimer - elapsed
                setProperty('pgjp_dodge_bar.scale.x', math.max(0.01, dodgeTimer / 0.80))
                if dodgeTimer <= 0 then
                    hideDodgeWarning()
                    playSound('cancelMenu', 0.80)
                    cameraShake('game', 0.018, 0.25)
                    cameraFlash('other', 'FF0000', 0.35, true)
                    if not cheats.godMode then
                        addHealth(-1.0)
                        enforceMinHp()
                    end
                end
            end
        end

        if indieActive then
            if keyboardJustPressed('SHIFT') or keyboardJustPressed('SPACE') then
                indieActive = false
                playSound('confirmMenu', 0.65)
                playAnim('boyfriend', 'dodge', true)
                cameraShake('game', 0.006, 0.12)
                setProperty('pgjp_indie_border.color', getColorFromHex('39FF14'))
                setProperty('pgjp_indie_bar.color', getColorFromHex('39FF14'))
                setTextString('pgjp_indie_txt', 'PARIERT!')
                setTextColor('pgjp_indie_txt', '39FF14')
                setTextString('pgjp_indie_sub', 'KLINGE ABGEWEHRT!')
                runTimer('pgjp_mm_hideIndie', 0.45)
            else
                indieTimer = indieTimer - elapsed
                setProperty('pgjp_indie_bar.scale.x', math.max(0.01, indieTimer / 0.85))
                if indieTimer <= 0 then
                    hideIndieWarning()
                    playSound('cancelMenu', 0.80)
                    cameraShake('game', 0.016, 0.22)
                    cameraFlash('other', 'FF5500', 0.32, true)
                    if not cheats.godMode then
                        addHealth(-0.8)
                        enforceMinHp()
                    end
                end
            end
        end

        if iceActive and keyJustPressed(laneKeyNames[frozenLane + 1]) then
            iceHitsLeft = iceHitsLeft - 1
            playSound('scrollMenu', 0.45)
            if iceHitsLeft <= 0 then
                unfreezeIce()
                playSound('confirmMenu', 0.55)
            else
                setTextString('pgjp_ice_txt', tostring(iceHitsLeft) .. 'x')
                setTextString('pgjp_ice_bannerTxt', 'TASTE [' .. laneLabelsDE[frozenLane + 1] .. '] VEREIST! (' .. iceHitsLeft .. 'x HÄMMERN!)')
            end
        end

        -- Passives Auto-Heal (nur wenn Spiel läuft & Gott-Modus aus ist)
        if not cheats.godMode and not getProperty('endingSong') then
            local healSpeed = autoHealValues[autoHealIndex] or 0.0
            if healSpeed > 0.0 then
                local hp = getHealth() or 1.0
                if hp > 0.0 and hp < 2.0 then
                    setHealth(math.min(2.0, hp + (healSpeed * elapsed)))
                end
            end
        end
    else
        -- Spiel während offenem Menü echt pausiert halten
        setProperty('canPause', false)
        setProperty('generatedMusic', false)
        setProperty('startedCountdown', false)
        pcall(function()
            setPropertyFromClass('backend.Conductor', 'songPosition', pausedSongPos)
        end)
        if not pausedDuringCountdown and isMusicPlayingSafe() then
            pauseAudioTracks()
        end

        -- Klassen-Navigation über Q (vorherige) und E (nächste) + TAB
        if keyboardJustPressed('Q') then
            switchTab(activeTab - 1)
        elseif keyboardJustPressed('E') or keyboardJustPressed('TAB') then
            switchTab(activeTab + 1)
        end

        local curItems = tabs[activeTab].items
        if keyboardJustPressed('UP') then
            selectedIndex = (selectedIndex <= 1) and #curItems or (selectedIndex - 1)
            playSound('scrollMenu', 0.45)
            updateMenuDisplay()
        elseif keyboardJustPressed('DOWN') then
            selectedIndex = (selectedIndex >= #curItems) and 1 or (selectedIndex + 1)
            playSound('scrollMenu', 0.45)
            updateMenuDisplay()
        elseif keyboardJustPressed('LEFT') then
            applyItemChange(-1)
        elseif keyboardJustPressed('RIGHT') then
            applyItemChange(1)
        elseif keyboardJustPressed('ENTER') then
            applyItemChange(0)
        end

        local mx, my = getMouseX('other') or 0, getMouseY('other') or 0
        local newHover = 0
        for t = 1, #tabs do
            if mx >= tabX[t] and mx <= (tabX[t] + tabW) and my >= tabY[t] and my <= (tabY[t] + tabH) then
                newHover = t
                if mouseClicked('left') then switchTab(t) end
                break
            end
        end
        if newHover ~= hoveredTab then
            hoveredTab = newHover
            updateMenuDisplay()
        end

        local rX, rW = panelX + 8, panelW - 16
        for i = 1, #curItems do
            local rY = listStartY + (i - 1) * rowStep
            if mx >= rX and mx <= (rX + rW) and my >= rY and my <= (rY + rowH) then
                if mouseClicked('left') then
                    selectedIndex = i
                    applyItemChange(0)
                elseif mouseClicked('right') then
                    selectedIndex = i
                    applyItemChange(-1)
                end
                break
            end
        end
    end

    if cheats.godMode then
        setProperty('health', 2.0)
    else
        enforceMinHp()
    end

    if arrowSpeedIndex > 1 then
        local tSpd = arrowSpeedValues[arrowSpeedIndex]
        if math.abs((getProperty('songSpeed') or 1.0) - tSpd) > 0.001 then setProperty('songSpeed', tSpd) end
    end
end

function onUpdatePost(elapsed)
    if inGameOver then return end

    if menuOpen then
        pcall(function()
            setPropertyFromClass('backend.Conductor', 'songPosition', pausedSongPos)
        end)
        if not pausedDuringCountdown and isMusicPlayingSafe() then
            pauseAudioTracks()
        end
    end

    if drainIndex == 1 and oppHealthBefore ~= nil then
        if getHealth() < oppHealthBefore then setHealth(oppHealthBefore) end
        oppHealthBefore = nil
    elseif drainIndex >= 3 and oppDrainProtected then
        local minClamp = math.max(0.02, minHpValues[minHpIndex] or 0.0)
        if not cheats.godMode and getHealth() < minClamp then setHealth(minClamp) end
        oppDrainProtected = false
    else
        oppHealthBefore, oppDrainProtected = nil, false
    end

    -- ========================================================================
    --  AUTO-COPILOT (+ SCORE) ENGINE + KOMPLETTES WEEKEND-1 / BLAZIN' MAPPING
    -- ========================================================================
    if cheats.scoreBot and not menuOpen and not getProperty('cpuControlled') and not getProperty('endingSong') then
        if botAccIndex == 1 then
            setProperty('ratingPercent', 1)
            setProperty('ratingFC', 'SFC')
        end

        local songPos = getSongPosition()
        local noteCount = getProperty('notes.length') or 0
        local hitNorm = false

        for i = noteCount - 1, 0, -1 do
            local mustPress     = getPropertyFromGroup('notes', i, 'mustPress')
            local tooLate       = getPropertyFromGroup('notes', i, 'tooLate')
            local wasGoodHit    = getPropertyFromGroup('notes', i, 'wasGoodHit')
            local ignoreNote    = getPropertyFromGroup('notes', i, 'ignoreNote')
            local hitCausesMiss = getPropertyFromGroup('notes', i, 'hitCausesMiss')

            if mustPress and not tooLate and not wasGoodHit and not ignoreNote and not hitCausesMiss then
                local strumTime = getPropertyFromGroup('notes', i, 'strumTime')
                local diff = strumTime - songPos
                local hitWindow = 50 + math.random(-10, 10)

                if diff <= hitWindow then
                    local dir       = getPropertyFromGroup('notes', i, 'noteData')
                    local noteType  = getPropertyFromGroup('notes', i, 'noteType') or ''
                    local isSustain = (getPropertyFromGroup('notes', i, 'isSustainNote') == true)
                    local noAnim    = (getPropertyFromGroup('notes', i, 'noAnimation') == true)
                    local isGfNote  = (getPropertyFromGroup('notes', i, 'gfNote') == true)
                    local animSuf   = getPropertyFromGroup('notes', i, 'animSuffix') or ''
                    if animSuf == '' and noteType == 'Alt Animation' then animSuf = '-alt' end

                    -- Gewählte Genauigkeit bestimmen (100% = immer 'sick')
                    local rc = 0
                    if botAccIndex == 2 and math.random(1, 100) > 85 then
                        rc = 1
                    elseif botAccIndex == 3 then
                        local r = math.random(1, 100)
                        rc = (r > 96) and 2 or ((r > 67) and 1 or 0)
                    end
                    local ratingNames = {[0] = 'sick', [1] = 'good', [2] = 'bad'}
                    local scores      = {[0] = 350,    [1] = 200,    [2] = 100}
                    local mods        = {[0] = 1.0,    [1] = 0.67,   [2] = 0.34}

                    -- Engine-Bewertung deaktivieren & Rating setzen
                    setPropertyFromGroup('notes', i, 'ratingDisabled', true)
                    setPropertyFromGroup('notes', i, 'rating', ratingNames[rc])

                    -- Sauberen Treffer über die Engine auslösen (0.7.2 - 1.0.4 sicher)
                    triggerAutoCopilotEngineHit(i)

                    -- Spieler-Strum aufleuchten lassen
                    local strumDir = (dir ~= nil) and (dir % 4) or math.random(0, 3)
                    pcall(function()
                        callMethod('playerStrums.members[' .. strumDir .. '].playAnim', {'confirm', true})
                    end)
                    setPropertyFromGroup('playerStrums', strumDir, 'resetAnim', isSustain and 0.12 or 0.15)

                    -- Komplettes Weekend-1 / Blazin' Animation-Mapping
                    local anim = getWeekend1CombatAnim(noteType)
                    if anim ~= nil then
                        local resolved = resolveWeekend1Anim(anim)
                        if resolved ~= nil then
                            anim = resolved
                        elseif not bfHasAnim(anim) then
                            anim = nil
                        end
                    end

                    -- Fallback: normale Sing-Animationen
                    if anim == nil and not noAnim and not isGfNote and noteType ~= 'GF Sing' then
                        local d = (dir ~= nil) and (dir % 4) or math.random(0, 3)
                        if d == 0 then anim = 'singLEFT'
                        elseif d == 1 then anim = 'singDOWN'
                        elseif d == 2 then anim = 'singUP'
                        elseif d == 3 then anim = 'singRIGHT'
                        end
                        if animSuf ~= '' and bfHasAnim(anim .. animSuf) then
                            anim = anim .. animSuf
                        end
                    end

                    -- Animation nur auf den Player anwenden
                    if anim ~= nil and getProperty('boyfriend') ~= nil then
                        characterPlayAnim('boyfriend', anim, true)
                        setProperty('boyfriend.specialAnim', anim ~= 'idle' and anim ~= 'danceLeft')
                        setProperty('boyfriend.holdTimer', 0)
                    end

                    -- Score, Hits & Ratings sauber mitzählen (da ratingDisabled = true)
                    if not isSustain then
                        addScore(scores[rc])
                        pcall(function()
                            if getProperty('ratingsData[' .. rc .. '].hits') ~= nil then
                                setProperty('ratingsData[' .. rc .. '].hits', getProperty('ratingsData[' .. rc .. '].hits') + 1)
                            end
                        end)
                        setProperty('totalNotesHit', (getProperty('totalNotesHit') or 0) + mods[rc])
                        addHits(1)
                        setProperty('totalPlayed', (getProperty('totalPlayed') or 0) + 1)
                        hitNorm = true
                    end
                end
            end
        end

        if hitNorm then
            pcall(function() callMethod('RecalculateRating', {false}) end)
            if botAccIndex == 1 then
                setProperty('ratingPercent', 1)
                setProperty('ratingFC', 'SFC')
            end
        end

        -- Auto-Idle Fix (Spritesheet & Animate Atlas wie pico-blazin, 0.7.2 - 1.0.4 sicher)
        if getProperty('boyfriend') ~= nil and getProperty('boyfriend.specialAnim') then
            local finished = false
            local handledAtlas = false
            pcall(function()
                if getProperty('boyfriend.isAnimateAtlas') == true and getProperty('boyfriend.atlas') ~= nil and getProperty('boyfriend.atlas.anim') ~= nil then
                    handledAtlas = true
                    finished = (getProperty('boyfriend.atlas.anim.finished') == true)
                end
            end)
            if not handledAtlas then
                local animCur = getProperty('boyfriend.animation.curAnim')
                if animCur ~= nil and getProperty('boyfriend.animation.curAnim.finished') then
                    finished = true
                end
            end
            if finished then
                setProperty('boyfriend.specialAnim', false)
                if bfHasAnim('idle') then
                    characterPlayAnim('boyfriend', 'idle', true)
                else
                    characterDance('boyfriend')
                end
                setProperty('boyfriend.holdTimer', 0)
            end
        end
    end

    -- Modcharts, Pendel & Kamera-Neigung / Kopfstand
    local beatPhase = getProperty('curDecBeat')
    if beatPhase == nil then
        local cVal = 500
        pcall(function()
            cVal = getPropertyFromClass('backend.Conductor', 'crochet') or 500
        end)
        beatPhase = (getSongPosition() or 0) / math.max(1, cVal)
    end

    if cheats.hypnoPendulum then
        local angDeg = math.sin(beatPhase * math.pi * 0.5) * 42
        local rad = math.rad(angDeg)
        setProperty('pgjp_hypno_rod.angle', angDeg)
        local bobX, bobY = 640 - (math.sin(rad) * 86), 20 + (math.cos(rad) * 86)
        setProperty('pgjp_hypno_ring.x', bobX - 20)
        setProperty('pgjp_hypno_ring.y', bobY - 20)
        setProperty('pgjp_hypno_bob.x', bobX - 16)
        setProperty('pgjp_hypno_bob.y', bobY - 16)
    end

    if cheats.camTilt then
        setProperty('camHUD.angle', (cheats.headstand180 and 180 or 0) + math.sin(beatPhase * math.pi * 0.5) * 6.5)
        setProperty('camGame.angle', math.sin(beatPhase * math.pi * 0.5) * 4.5)
    elseif cheats.headstand180 then
        setProperty('camHUD.angle', 180)
    end

    if not menuOpen then
        bassShakeIntensity = (cheats.bassShake and bassShakeIntensity > 0.2) and (bassShakeIntensity * math.max(0, 1 - elapsed * 14)) or 0
    end

    if cheats.waveStrums or cheats.tornadoStrums or cheats.bassShake or cheats.mirrorMode or cheats.middleScroll or cheats.liveScrollFlip or cheats.playOpponent then
        for d = 0, 3 do
            local pX, pY = getBasePlayerStrumX(d), getBasePlayerStrumY(d)
            local oX, oY = getBaseOppStrumX(d), getBaseOppStrumY(d)
            local offX, offY = 0, 0
            if cheats.waveStrums then offY = offY + math.sin((beatPhase * math.pi) + (d * 0.75)) * 18 end
            if cheats.tornadoStrums then
                offX = offX + math.cos((beatPhase * math.pi * 1.25) + (d * 1.1)) * 36
                offY = offY + math.sin((beatPhase * math.pi * 1.25) + (d * 1.1)) * 30
            end
            if not menuOpen and bassShakeIntensity > 0 then
                offX = offX + (getRandomFloat(-1, 1) * bassShakeIntensity)
                offY = offY + (getRandomFloat(-1, 1) * bassShakeIntensity)
            end
            setPropertyFromGroup('playerStrums', d, 'x', pX + offX)
            setPropertyFromGroup('playerStrums', d, 'y', pY + offY)

            if not cheats.middleScroll and not cheats.hideOppStrums then
                local oOffX = cheats.tornadoStrums and (math.cos((beatPhase * math.pi * 1.25) + (d * 1.1)) * 24) or 0
                local oOffY = cheats.waveStrums and (math.sin((beatPhase * math.pi) + (d * 0.75)) * 14) or 0
                if cheats.tornadoStrums then oOffY = oOffY + math.sin((beatPhase * math.pi * 1.25) + (d * 1.1)) * 20 end
                if not menuOpen and bassShakeIntensity > 0 then
                    oOffX = oOffX + (getRandomFloat(-1, 1) * bassShakeIntensity)
                    oOffY = oOffY + (getRandomFloat(-1, 1) * bassShakeIntensity)
                end
                setPropertyFromGroup('opponentStrums', d, 'x', oX + oOffX)
                setPropertyFromGroup('opponentStrums', d, 'y', oY + oOffY)
            end
        end
    end

    if iceActive then
        local fx = getPropertyFromGroup('playerStrums', frozenLane, 'x') or 732
        local fy = getPropertyFromGroup('playerStrums', frozenLane, 'y') or 50
        setProperty('pgjp_ice_box.x', fx + 2)
        setProperty('pgjp_ice_box.y', fy + 2)
        setProperty('pgjp_ice_txt.x', fx + 2)
        setProperty('pgjp_ice_txt.y', fy + 38)
        setPropertyFromGroup('playerStrums', frozenLane, 'color', getColorFromHex('7DF9FF'))
    end

    if cheats.rainbowArrows then
        if not menuOpen then rainbowTimer = rainbowTimer + (elapsed * 24) end
        local pLen = #rainbowPalette
        for d = 0, 3 do
            local col = rainbowPalette[(math.floor(rainbowTimer + (d * 5)) % pLen) + 1]
            if not (iceActive and d == frozenLane) then setPropertyFromGroup('playerStrums', d, 'color', col) end
            if not cheats.middleScroll and not cheats.hideOppStrums then setPropertyFromGroup('opponentStrums', d, 'color', col) end
        end
    end

    if cheats.middleScroll or cheats.hideOppStrums or cheats.stealthNotes or cheats.rainbowArrows then
        local pLen = #rainbowPalette
        local nLen = getProperty('notes.length') or 0
        for i = 0, nLen - 1 do
            local mp = getPropertyFromGroup('notes', i, 'mustPress')
            if not mp and (cheats.middleScroll or cheats.hideOppStrums) then
                setPropertyFromGroup('notes', i, 'visible', false)
            else
                if mp and cheats.stealthNotes then
                    setPropertyFromGroup('notes', i, 'alpha', getPropertyFromGroup('notes', i, 'isSustainNote') and 0.18 or 0.22)
                end
                if cheats.rainbowArrows then
                    local dir = (getPropertyFromGroup('notes', i, 'noteData') or 0) % 4
                    setPropertyFromGroup('notes', i, 'color', rainbowPalette[(math.floor(rainbowTimer + (dir * 5)) % pLen) + 1])
                end
            end
        end
    end

    if cheats.liveStats then
        local bpm = 120
        pcall(function() bpm = getPropertyFromClass('backend.Conductor', 'bpm') or 120 end)
        local acc = (getProperty('ratingPercent') or 0) * 100
        local curMs = math.max(0, menuOpen and pausedSongPos or (getSongPosition() or 0))
        local totMs = getMusicLengthMs()
        local cSec, tSec = math.floor(curMs / 1000), math.floor(totMs / 1000)
        setTextString('pgjp_stats_txt', string.format(
            'BPM: %d   |   FPS: %d\nGenauigkeit: %.2f%%\nSong-Zeit: %d:%02d / %d:%02d',
            math.floor(bpm + 0.5), currentFps, acc, math.floor(cSec / 60), cSec % 60, math.floor(tSec / 60), tSec % 60
        ))
    end

    if cheats.godMode then
        setProperty('health', 2.0)
    else
        enforceMinHp()
    end

    if cheats.hideHud then applyHudVisibility() end
    if cheats.lockCam then
        setProperty('camZooming', false)
        setProperty('camGame.zoom', lockedCamZoom)
        setProperty('camHUD.zoom', 1.0)
        cameraShake('game', 0, 0)
        cameraShake('hud', 0, 0)
    end
end

function goodNoteHitPre(id, noteData, noteType, isSustainNote)
    if drainIndex == 1 and oppHealthBefore ~= nil then
        if getHealth() < oppHealthBefore then setHealth(oppHealthBefore) end
        oppHealthBefore = nil
    end
    enforceMinHp()
    if cheats.alwaysSick and not isSustainNote then
        local rOffset = 0
        pcall(function()
            rOffset = getPropertyFromClass('backend.ClientPrefs', 'data.ratingOffset') or 0
        end)
        setPropertyFromGroup('notes', id, 'strumTime', getSongPosition() - rOffset)
    end
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
    if cheats.lifeSteal then
        addHealth(getPropertyFromGroup('notes', id, 'hitHealth') or 0.023)
    end
    if not isSustainNote then
        if hitsoundIndex == 2 then playSound('scrollMenu', 0.55)
        elseif hitsoundIndex == 3 then playSound('confirmMenu', 0.45) end

        if cheats.msOffsetDisplay then
            local sTime = getPropertyFromGroup('notes', id, 'strumTime') or getSongPosition()
            showMsOffsetPopup(math.floor((getSongPosition() - sTime) + 0.5))
        end
    end
end

function opponentNoteHitPre(id, noteData, noteType, isSustainNote)
    local minClamp = math.max(0.02, minHpValues[minHpIndex] or 0.0)
    if drainIndex == 1 and oppHealthBefore == nil then oppHealthBefore = getHealth()
    elseif drainIndex >= 3 and getHealth() >= minClamp then oppDrainProtected = true end
end

function opponentNoteHit(id, noteData, noteType, isSustainNote)
    if drainIndex == 1 then
        if oppHealthBefore ~= nil and getHealth() < oppHealthBefore then setHealth(oppHealthBefore) end
    elseif drainIndex >= 3 and not cheats.godMode then
        local dVal = drainValues[drainIndex]
        if dVal ~= nil and dVal > 0 then
            local curH = getHealth()
            local minClamp = math.max(0.02, minHpValues[minHpIndex] or 0.0)
            if curH > minClamp then
                setHealth(math.max(minClamp, curH - (isSustainNote and (dVal * 0.35) or dVal)))
            elseif oppDrainProtected and curH < minClamp then
                setHealth(minClamp)
            end
        end
    end
    enforceMinHp()
    if cheats.bassShake then bassShakeIntensity = isSustainNote and 12 or 18 end
end

function noteMiss(id, noteData, noteType, isSustainNote)
    oppHealthBefore, oppDrainProtected = nil, false
    if cheats.godMode then
        setProperty('health', 2.0)
    else
        local minHp = minHpValues[minHpIndex] or 0.0
        if minHp > 0.0 then
            if (getHealth() or 0) < minHp then setHealth(minHp) end
        elseif cheats.fcChallenge then
            setHealth(0)
        end
    end
end

function noteMissPress(direction)
    oppHealthBefore, oppDrainProtected = nil, false
    if cheats.godMode then
        setProperty('health', 2.0)
    else
        local minHp = minHpValues[minHpIndex] or 0.0
        if minHp > 0.0 then
            if (getHealth() or 0) < minHp then setHealth(minHp) end
        elseif cheats.fcChallenge then
            setHealth(0)
        end
    end
end

function onGameOver()
    if cheats.godMode then setProperty('health', 2.0); return Function_Stop end
    local minHp = minHpValues[minHpIndex] or 0.0
    if minHp > 0.0 then
        if (getHealth() or 0) < minHp then setHealth(minHp) end
        return Function_Stop
    end
    if drainIndex == 1 and oppHealthBefore ~= nil and oppHealthBefore > 0 then
        setHealth(oppHealthBefore); oppHealthBefore = nil; return Function_Stop
    end
    if drainIndex >= 3 and oppDrainProtected then
        setHealth(0.02); oppDrainProtected = false; return Function_Stop
    end

    hideDodgeWarning()
    hideIndieWarning()
    unfreezeIce()
    hideInkSplatters()

    if menuOpen then
        menuOpen = false
        setProperty('startedCountdown', savedStartedCountdown)
        setProperty('generatedMusic', savedGeneratedMusic)
        setProperty('canPause', savedCanPause)
        setDebugHotkeysPaused(false)
        setPropertyFromClass('flixel.FlxG', 'mouse.visible', savedMouseVisible)
        setCharactersPaused(false)
        for _, el in ipairs(uiElements) do
            setProperty(el.tag .. '.visible', false)
            setProperty(el.tag .. '.alpha', 0)
        end
    end
    return Function_Continue
end

function onTweenCompleted(tag)
    if tag == 'pgjp_mm_a_pgjp_mm_bg' and not menuOpen then
        for _, el in ipairs(uiElements) do setProperty(el.tag .. '.visible', false) end
    elseif tag == 'pgjp_mm_strobeFade' and getProperty('pgjp_strobe_flash.alpha') <= 0.01 then
        setProperty('pgjp_strobe_flash.visible', false)
    elseif tag == 'pgjp_ms_fade' and getProperty('pgjp_ms_txt.alpha') <= 0.01 then
        setProperty('pgjp_ms_txt.visible', false)
    elseif string.sub(tag, 1, 14) == 'pgjp_ink_fade_' then
        local idx = string.sub(tag, 15)
        if (getProperty('pgjp_ink_' .. idx .. '.alpha') or 0) <= 0.01 then
            setProperty('pgjp_ink_' .. idx .. '.visible', false)
        end
    end
end

function onTimerCompleted(tag)
    if tag == 'pgjp_mm_restorePause' then
        if not menuOpen then setProperty('canPause', savedCanPause) end
    elseif tag == 'pgjp_mm_resetLabel' then
        resetFeedbackActive = false; updateMenuDisplay()
    elseif tag == 'pgjp_mm_presetLabel' then
        presetFeedbackActive = false; updateMenuDisplay()
    elseif tag == 'pgjp_mm_chaosLabel' then
        chaosFeedbackActive = false; updateMenuDisplay()
    elseif tag == 'pgjp_mm_skipFwdLabel' then
        skipFwdFeedback = nil; updateMenuDisplay()
    elseif tag == 'pgjp_mm_skipBackLabel' then
        skipBackFeedback = nil; updateMenuDisplay()
    elseif tag == 'pgjp_mm_hideDodge' then
        if not dodgeActive then hideDodgeWarning() end
    elseif tag == 'pgjp_mm_hideIndie' then
        if not indieActive then hideIndieWarning() end
    end
end

function onDestroy()
    if uiReady then
        setDebugHotkeysPaused(false)
        setCharactersPaused(false)
        pcall(function()
            setPropertyFromClass('flixel.FlxG', 'mouse.visible', savedMouseVisible)
        end)
        savePersistentSettings()
    end
end