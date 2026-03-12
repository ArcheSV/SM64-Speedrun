-- LEVEL DATA & CONSTANTS

local LEVELS = {
    -- Main Courses
    bob   = { level = LEVEL_BOB,   area = 1, name = "Bob-omb Battlefield",   maxStars = 7 },
    wf    = { level = LEVEL_WF,    area = 1, name = "Whomp's Fortress",      maxStars = 7 },
    jrb   = { level = LEVEL_JRB,   area = 1, name = "Jolly Roger Bay",       maxStars = 7 },
    ccm   = { level = LEVEL_CCM,   area = 1, name = "Cool Cool Mountain",    maxStars = 7 },
    bbh   = { level = LEVEL_BBH,   area = 1, name = "Big Boo's Haunt",       maxStars = 7 },
    hmc   = { level = LEVEL_HMC,   area = 1, name = "Hazy Maze Cave",        maxStars = 7 },
    lll   = { level = LEVEL_LLL,   area = 1, name = "Lethal Lava Land",      maxStars = 7 },
    ssl   = { level = LEVEL_SSL,   area = 1, name = "Shifting Sand Land",    maxStars = 7 },
    ddd   = { level = LEVEL_DDD,   area = 1, name = "Dire Dire Docks",       maxStars = 7 },
    sl    = { level = LEVEL_SL,    area = 1, name = "Snowman's Land",         maxStars = 7 },
    wdw   = { level = LEVEL_WDW,   area = 1, name = "Wet-Dry World",         maxStars = 7 },
    ttm   = { level = LEVEL_TTM,   area = 1, name = "Tall Tall Mountain",    maxStars = 7 },
    thi   = { level = LEVEL_THI,   area = 1, name = "Tiny-Huge Island",      maxStars = 7 },
    ttc   = { level = LEVEL_TTC,   area = 1, name = "Tick Tock Clock",       maxStars = 7 },
    rr    = { level = LEVEL_RR,    area = 1, name = "Rainbow Ride",          maxStars = 7 },

    -- Bowser Stages
    bitdw = { level = LEVEL_BITDW, area = 1, name = "Bowser Dark World",     maxStars = 1 },
    bitfs = { level = LEVEL_BITFS, area = 1, name = "Bowser Fire Sea",       maxStars = 1 },
    bits  = { level = LEVEL_BITS,  area = 1, name = "Bowser in the Sky",     maxStars = 1 },

    -- Bowser Fights
    b1    = { level = LEVEL_BOWSER_1, area = 1, name = "Bowser 1 Fight",     maxStars = 1 },
    b2    = { level = LEVEL_BOWSER_2, area = 1, name = "Bowser 2 Fight",     maxStars = 1 },
    b3    = { level = LEVEL_BOWSER_3, area = 1, name = "Bowser 3 Fight",     maxStars = 1 },

    -- Cap Stages
    totwc = { level = LEVEL_TOTWC, area = 1, name = "Tower Wing Cap",        maxStars = 1 },
    cotmc = { level = LEVEL_COTMC, area = 1, name = "Cavern Metal Cap",      maxStars = 1 },
    vcutm = { level = LEVEL_VCUTM, area = 1, name = "Vanish Cap Moat",       maxStars = 1 },

    -- Castle Secret Stages
    pss   = { level = LEVEL_PSS,   area = 1, name = "Princess Slide",        maxStars = 2 },
    sa    = { level = LEVEL_SA,    area = 1, name = "Secret Aquarium",        maxStars = 1 },
    wmotr = { level = LEVEL_WMOTR, area = 1, name = "Wing Mario Rainbow",    maxStars = 1 },
    
    -- Special Category for full game runs tracking
    speedrun = { level = LEVEL_NONE, area = 1, name = "Full Game Speedrun", maxStars = 0 }, 
}

local LEVEL_ORDER = {
    "speedrun",
    "bob", "wf", "jrb", "ccm", "bbh", "hmc", "lll", "ssl", "ddd",
    "sl", "wdw", "ttm", "thi", "ttc", "rr",
    "bitdw", "bitfs", "bits", "b1", "b2", "b3",
    "totwc", "cotmc", "vcutm", "pss", "sa", "wmotr",
}

local LEVEL_CATEGORIES = {
    [1]  = "GLOBAL RUNS",
    [2]  = "MAIN COURSES",
    [17] = "BOWSER STAGES",
    [23] = "SECRET STAGES",
}

local LEVEL_TO_ABBR = {}
for abbr, data in pairs(LEVELS) do 
    if data.level ~= LEVEL_NONE then LEVEL_TO_ABBR[data.level] = abbr end
end

-- STATE VARIABLES

local currentSpeed = 0
local maxSpeed = 0

local timerFrames = 0
local timerRunning = false
local timerPaused = false
local countdownFrames = 0
local isCountingDown = false

local TIMER_MODE_NORMAL = 0
local TIMER_MODE_ONESTAR = 1
local TIMER_MODE_SPEEDRUN = 2
local timerMode = TIMER_MODE_NORMAL

local starsThisAttempt = 0
local minStars = {}

local currentLevelNum = LEVEL_NONE
local currentLevelAbbr = ""
local targetLevelAbbr = ""
local inCourse = false

-- Menu state
local MENU_TAB_LEVELS = 1
local MENU_TAB_TIMES = 2
local MENU_TAB_SETTINGS = 3
local MENU_TAB_CALC = 4
local MENU_TAB_CHECKPOINTS = 5
local TAB_NAMES = { "LEVELS", "TIMES", "SETTINGS", "CALCULATOR", "CHECKPOINTS" }

local MENU_STATE_LIST = 0
local MENU_STATE_DETAIL = 1

local menuOpen = false
local menuTab = MENU_TAB_LEVELS
local menuState = MENU_STATE_LIST
local menuDetailAbbr = ""
local menuCursor = 1
local menuCooldown = 0
local menuScroll = 0

local resetConfirm = false
local resetConfirmTimer = 0

local resetCooldown = 0
local timerToggleCooldown = 0

local levelTimes = {}
local calcSelectedLevels = {}

-- Checkpoints System
local CHECKPOINT_SLOTS = 10
local checkpoints = {}
local activeCheckpointSlot = -1
-- checkpoints[i] = { levelNum=X, areaNum=X, x=0, y=0, z=0, angle=0 }

local hudVisible = true
local inputDisplayVisible = false

-- UTILITY & STORAGE

local function format_time(frames)
    local totalSeconds = frames / 30.0
    local minutes = math.floor(totalSeconds / 60)
    local seconds = math.floor(totalSeconds % 60)
    local ms = math.floor((totalSeconds % 1) * 1000)
    return string.format("%02d:%02d.%03d", minutes, seconds, ms)
end

local function format_seconds(secs)
    local minutes = math.floor(secs / 60)
    local seconds = math.floor(secs % 60)
    local ms = math.floor((secs % 1) * 1000)
    return string.format("%02d:%02d.%03d", minutes, seconds, ms)
end

local function load_level_times(abbr)
    local csv = mod_storage_load("times_" .. abbr)
    local times = {}
    if csv ~= nil and csv ~= "" then
        for val in string.gmatch(csv, "([^,]+)") do
            local num = tonumber(val)
            if num then table.insert(times, num) end
        end
    end
    levelTimes[abbr] = times
    return times
end

local function save_level_times(abbr)
    local times = levelTimes[abbr]
    if times == nil or #times == 0 then
        mod_storage_save("times_" .. abbr, "")
        return
    end
    local parts = {}
    for _, t in ipairs(times) do table.insert(parts, string.format("%.3f", t)) end
    mod_storage_save("times_" .. abbr, table.concat(parts, ","))
end

local function load_min_stars(abbr)
    if abbr == "speedrun" then return 0 end
    local val = mod_storage_load("minstars_" .. abbr)
    if val ~= nil and val ~= "" then
        local n = tonumber(val)
        if n then return n end
    end
    local data = LEVELS[abbr]
    if data and data.maxStars >= 7 then return 1 end
    return 0
end

local function save_min_stars(abbr, val)
    if abbr == "speedrun" then return end
    minStars[abbr] = val
    mod_storage_save("minstars_" .. abbr, tostring(val))
end

local function load_calc_toggles()
    for _, abbr in ipairs(LEVEL_ORDER) do
        if abbr ~= "speedrun" then
            local val = mod_storage_load("calc_" .. abbr)
            if val == "1" then calcSelectedLevels[abbr] = true
            else calcSelectedLevels[abbr] = false end
        end
    end
end

local function save_calc_toggle(abbr, val)
    calcSelectedLevels[abbr] = val
    mod_storage_save("calc_" .. abbr, val and "1" or "0")
end

local function load_checkpoints()
    for i = 1, CHECKPOINT_SLOTS do
        local str = mod_storage_load("cp_" .. i)
        if str ~= nil and str ~= "" then
            local parts = {}
            for p in string.gmatch(str, "([^,]+)") do table.insert(parts, tonumber(p)) end
            if #parts == 6 then
                checkpoints[i] = {
                    levelNum = math.floor(parts[1]),
                    areaNum = math.floor(parts[2]),
                    x = parts[3],
                    y = parts[4],
                    z = parts[5],
                    angle = parts[6]
                }
            else
                checkpoints[i] = nil
            end
        else
            checkpoints[i] = nil
        end
    end
end

local function save_checkpoint(slotIndex)
    local cp = checkpoints[slotIndex]
    if cp == nil then
        mod_storage_save("cp_" .. slotIndex, "")
    else
        local str = string.format("%d,%d,%.2f,%.2f,%.2f,%d", cp.levelNum, cp.areaNum, cp.x, cp.y, cp.z, cp.angle)
        mod_storage_save("cp_" .. slotIndex, str)
    end
end

local function get_best_time(abbr)
    local times = levelTimes[abbr]
    if times == nil or #times == 0 then return nil end
    local best = times[1]
    for i = 2, #times do
        if times[i] < best then best = times[i] end
    end
    return best
end

local function get_sum_of_best()
    local sum = 0
    for abbr, isSelected in pairs(calcSelectedLevels) do
        if isSelected and abbr ~= "speedrun" then
            local best = get_best_time(abbr)
            if best then sum = sum + best end
        end
    end
    return sum
end

-- TIME RECORDING

local function record_time()
    if currentLevelAbbr == "" then return end
    if timerFrames <= 0 then return end
    local secs = timerFrames / 30.0
    if levelTimes[currentLevelAbbr] == nil then load_level_times(currentLevelAbbr) end
    table.insert(levelTimes[currentLevelAbbr], secs)
    save_level_times(currentLevelAbbr)
    djui_chat_message_create("\\a\\l\\f4Time: " .. format_seconds(secs))
end

local function can_record_time()
    if currentLevelAbbr == "" then return false end
    local required = minStars[currentLevelAbbr] or 0
    return starsThisAttempt >= required
end

local function reset_attempt()
    maxSpeed = 0
    timerFrames = 0
    timerRunning = true
    timerPaused = false
    starsThisAttempt = 0
end

local function get_timer_mode_name()
    if timerMode == TIMER_MODE_ONESTAR then return "ONE STAR"
    elseif timerMode == TIMER_MODE_SPEEDRUN then return "SPEEDRUN"
    else return "NORMAL" end
end

local function warp_to(abbr)
    local data = LEVELS[abbr]
    if data == nil then return false end

    if abbr == "speedrun" then
        if timerMode == TIMER_MODE_SPEEDRUN then 
            timerMode = TIMER_MODE_NORMAL
            djui_chat_message_create("\\a\\l\\f8>> Speedrun Mode Disabled")
            reset_attempt()
        else 
            timerMode = TIMER_MODE_SPEEDRUN
            reset_attempt()
            currentLevelAbbr = "speedrun"
            targetLevelAbbr = "speedrun"
            activeCheckpointSlot = -1
            timerRunning = false
            timerPaused = false
            timerFrames = 0
            countdownFrames = 90
            isCountingDown = true
            warp_to_warpnode(LEVEL_CASTLE_GROUNDS, 1, 1, 10)
            djui_chat_message_create("\\a\\l\\f3>> Speedrun Mode Enabled! Get Ready...")
        end
        return true
    end

    if timerMode ~= TIMER_MODE_SPEEDRUN then
        if timerRunning and timerFrames > 0 then
            if can_record_time() then record_time() end
        end
        reset_attempt()
        currentLevelAbbr = abbr
        targetLevelAbbr = abbr
    end

    warp_to_level(data.level, data.area, 1)
    djui_chat_message_create("\\a\\l\\f2>> Warping to " .. data.name)
    return true
end
-- MENU HUD RENDERING

local function draw_tab_bar(screenW, itemScale)
    local tabY = 15
    local tabH = 35 * itemScale
    local tabW = 140 * itemScale
    local tabCount = #TAB_NAMES
    local totalW = tabW * tabCount + 10 * (tabCount - 1)
    local startX = (screenW - totalW) / 2

    for i = 1, tabCount do
        local tx = startX + (i - 1) * (tabW + 10)

        if i == menuTab then
            djui_hud_set_color(255, 215, 0, 230)
            djui_hud_render_rect(tx, tabY, tabW, tabH)
            djui_hud_set_color(0, 0, 0, 255)
        else
            djui_hud_set_color(50, 50, 70, 200)
            djui_hud_render_rect(tx, tabY, tabW, tabH)
            djui_hud_set_color(180, 180, 180, 255)
        end

        local label = TAB_NAMES[i]
        local lw = djui_hud_measure_text(label) * itemScale * 0.8
        djui_hud_print_text(label, tx + (tabW - lw) / 2, tabY + (tabH - 20 * itemScale) / 2, itemScale * 0.8)
    end

    return tabY + tabH + 15
end

local function draw_levels_tab(screenW, screenH, contentY, itemScale)
    local itemH = 34 * itemScale
    local maxVisible = math.floor((screenH - contentY - 40 * itemScale) / itemH)

    if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
    if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
    if menuScroll < 0 then menuScroll = 0 end

    local drawY = contentY
    local drawn = 0

    for i = 1, #LEVEL_ORDER do
        if i > menuScroll and drawn < maxVisible then
            local abbr = LEVEL_ORDER[i]
            local data = LEVELS[abbr]

            if LEVEL_CATEGORIES[i] and i > menuScroll then
                djui_hud_set_color(100, 200, 255, 255)
                djui_hud_print_text(LEVEL_CATEGORIES[i], 30 * itemScale, drawY, itemScale * 0.8)
                drawY = drawY + 28 * itemScale
                drawn = drawn + 1
                if drawn >= maxVisible then break end
            end

            if i == menuCursor then
                djui_hud_set_color(255, 215, 0, 70)
                djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
            end

            local entryText = string.upper(abbr) .. "  " .. data.name
            if i == menuCursor then djui_hud_set_color(255, 255, 100, 255) else djui_hud_set_color(210, 210, 210, 255) end
            djui_hud_print_text(entryText, 40 * itemScale, drawY, itemScale * 0.9)

            if levelTimes[abbr] == nil then load_level_times(abbr) end
            local best = get_best_time(abbr)
            if best then
                local pbText = "PB: " .. format_seconds(best)
                local pbW = djui_hud_measure_text(pbText) * itemScale * 0.7
                djui_hud_set_color(0, 255, 100, 200)
                djui_hud_print_text(pbText, screenW - pbW - 40 * itemScale, drawY + 4 * itemScale, itemScale * 0.7)
            end

            drawY = drawY + itemH
            drawn = drawn + 1
        end
    end

    djui_hud_set_color(150, 150, 150, 120)
    local hint = "A: Warp | B: Close | L/R: Tab"
    local hintScale = itemScale * 0.6
    local hintW = djui_hud_measure_text(hint) * hintScale
    djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, hintScale)
end

local function draw_times_tab(screenW, screenH, contentY, itemScale)
    local itemH = 32 * itemScale

    if menuState == MENU_STATE_DETAIL then
        local abbr = menuDetailAbbr
        local data = LEVELS[abbr]
        local times = levelTimes[abbr] or {}
        local maxVisible = math.floor((screenH - contentY - 80 * itemScale) / itemH)
        
        djui_hud_set_color(255, 215, 0, 255)
        djui_hud_print_text("Times for " .. string.upper(abbr) .. " - " .. data.name, 30 * itemScale, contentY, itemScale * 0.9)
        
        if #times == 0 then
            djui_hud_set_color(180, 180, 180, 255)
            djui_hud_print_text("No completed runs recorded.", 45 * itemScale, contentY + 60 * itemScale, itemScale * 0.8)
        else
            local drawY = contentY + 45 * itemScale
            if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
            if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
            if menuScroll < 0 then menuScroll = 0 end
            
            local best = get_best_time(abbr)
            local drawn = 0
            
            for i = #times, 1, -1 do
                local dispIdx = #times - i + 1
                if dispIdx > menuScroll and drawn < maxVisible then
                    if dispIdx == menuCursor then
                        djui_hud_set_color(255, 215, 0, 70)
                        djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
                    end
                    
                    local mark = times[i] == best and " << PB" or ""
                    if dispIdx == menuCursor then djui_hud_set_color(255, 255, 100, 255) else djui_hud_set_color(220, 220, 220, 255) end
                    djui_hud_print_text("#" .. i .. "  :  " .. format_seconds(times[i]) .. mark, 45 * itemScale, drawY, itemScale * 0.8)
                    
                    drawY = drawY + itemH
                    drawn = drawn + 1
                end
            end
        end
        
        djui_hud_set_color(200, 50, 50, 200)
        local hintObj = "Press Z to Borrar tiempos de " .. abbr
        local hintOW = djui_hud_measure_text(hintObj) * itemScale * 0.6
        djui_hud_print_text(hintObj, (screenW - hintOW) / 2, screenH - 50 * itemScale, itemScale * 0.6)

        djui_hud_set_color(150, 150, 150, 120)
        local hint = "B: Back | Up/Down: Scroll"
        local hintW = djui_hud_measure_text(hint) * itemScale * 0.6
        djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, itemScale * 0.6)
        return
    end

    local maxVisible = math.floor((screenH - contentY - 40 * itemScale) / itemH)

    if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
    if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
    if menuScroll < 0 then menuScroll = 0 end

    local drawY = contentY
    local drawn = 0

    for i = 1, #LEVEL_ORDER do
        if i > menuScroll and drawn < maxVisible then
            local abbr = LEVEL_ORDER[i]
            local data = LEVELS[abbr]

            if LEVEL_CATEGORIES[i] and i > menuScroll then
                djui_hud_set_color(100, 200, 255, 255)
                djui_hud_print_text(LEVEL_CATEGORIES[i], 30 * itemScale, drawY, itemScale * 0.8)
                drawY = drawY + 28 * itemScale
                drawn = drawn + 1
                if drawn >= maxVisible then break end
            end

            if i == menuCursor then
                djui_hud_set_color(255, 215, 0, 70)
                djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
            end

            if levelTimes[abbr] == nil then load_level_times(abbr) end
            local times = levelTimes[abbr] or {}
            local best = get_best_time(abbr)
            local bestStr = best and format_seconds(best) or "---"
            local req = minStars[abbr] or 0

            if i == menuCursor then djui_hud_set_color(255, 255, 100, 255) else djui_hud_set_color(200, 200, 200, 255) end
            djui_hud_print_text(string.upper(abbr), 40 * itemScale, drawY, itemScale * 0.85)

            djui_hud_set_color(0, 255, 100, 220)
            djui_hud_print_text("PB:" .. bestStr, 140 * itemScale, drawY, itemScale * 0.75)

            djui_hud_set_color(180, 180, 180, 200)
            local runsText = "Runs:" .. #times .. " Min:" .. req .. "*"
            local runsW = djui_hud_measure_text(runsText) * itemScale * 0.6
            djui_hud_print_text(runsText, screenW - runsW - 40 * itemScale, drawY, itemScale * 0.6)

            drawY = drawY + itemH
            drawn = drawn + 1
        end
    end

    djui_hud_set_color(150, 150, 150, 120)
    local hint = "A: PBs Detail View | B: Close | L/R: Tab"
    local hintW = djui_hud_measure_text(hint) * itemScale * 0.6
    djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, itemScale * 0.6)
end

local function draw_settings_tab(screenW, screenH, contentY, itemScale)
    local itemH = 34 * itemScale
    local totalItems = #LEVEL_ORDER + 2
    local maxVisible = math.floor((screenH - contentY - 40 * itemScale) / itemH)

    if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
    if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
    if menuScroll < 0 then menuScroll = 0 end

    djui_hud_set_color(255, 215, 0, 255)
    djui_hud_print_text("Minimum Stars Required for PB", 30 * itemScale, contentY, itemScale * 0.9)
    local drawY = contentY + 34 * itemScale
    local drawn = 0

    for i = 1, totalItems do
        if i > menuScroll and drawn < maxVisible then
            if i <= #LEVEL_ORDER then
                local abbr = LEVEL_ORDER[i]
                local data = LEVELS[abbr]
                local req = minStars[abbr] or 0

                if LEVEL_CATEGORIES[i] and i > menuScroll then
                    djui_hud_set_color(100, 200, 255, 255)
                    djui_hud_print_text(LEVEL_CATEGORIES[i], 30 * itemScale, drawY, itemScale * 0.8)
                    drawY = drawY + 28 * itemScale
                    drawn = drawn + 1
                    if drawn >= maxVisible then break end
                end

                if i == menuCursor then
                    djui_hud_set_color(255, 215, 0, 70)
                    djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
                end

                if i == menuCursor then djui_hud_set_color(255, 255, 100, 255) else djui_hud_set_color(200, 200, 200, 255) end
                djui_hud_print_text(string.upper(abbr) .. "  " .. data.name, 45 * itemScale, drawY, itemScale * 0.85)

                local starDisplay = ""
                if i == menuCursor then
                    starDisplay = "<  " .. req .. " / " .. data.maxStars .. " *  >"
                    djui_hud_set_color(255, 215, 0, 255)
                else
                    starDisplay = req .. " / " .. data.maxStars .. " *"
                    djui_hud_set_color(180, 180, 180, 200)
                end
                local starW = djui_hud_measure_text(starDisplay) * itemScale * 0.85
                djui_hud_print_text(starDisplay, screenW - starW - 45 * itemScale, drawY + 2 * itemScale, itemScale * 0.85)

            elseif i == #LEVEL_ORDER + 1 then
                if i == menuCursor then
                    djui_hud_set_color(255, 215, 0, 70)
                    djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
                    djui_hud_set_color(255, 255, 100, 255)
                else
                    djui_hud_set_color(200, 200, 200, 255)
                end
                
                djui_hud_print_text("TOGGLE INPUT DISPLAY", 45 * itemScale, drawY, itemScale * 0.9)
                local valStr = inputDisplayVisible and "ON" or "OFF"
                if inputDisplayVisible then djui_hud_set_color(100, 255, 100, 255) else djui_hud_set_color(255, 100, 100, 255) end
                local valW = djui_hud_measure_text(valStr) * itemScale * 0.9
                djui_hud_print_text(valStr, screenW - valW - 45 * itemScale, drawY, itemScale * 0.9)

            else
                if i == menuCursor then
                    if resetConfirm then
                        djui_hud_set_color(255, 0, 0, 150)
                        djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH + 15 * itemScale)
                        djui_hud_set_color(255, 255, 255, 255)
                        djui_hud_print_text("!! CONFIRM: Press A to ERASE save file !!", 45 * itemScale, drawY, itemScale * 0.9)
                        djui_hud_set_color(255, 200, 200, 200)
                        djui_hud_print_text("Press B to cancel", 45 * itemScale, drawY + 22 * itemScale, itemScale * 0.6)
                    else
                        djui_hud_set_color(200, 50, 50, 150)
                        djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
                        djui_hud_set_color(255, 100, 100, 255)
                        djui_hud_print_text("RESET SAVE FILE (erase all stars)", 45 * itemScale, drawY, itemScale * 0.9)
                    end
                else
                    djui_hud_set_color(100, 30, 30, 100)
                    djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
                    djui_hud_set_color(200, 80, 80, 200)
                    djui_hud_print_text("RESET SAVE FILE (erase all stars)", 45 * itemScale, drawY, itemScale * 0.9)
                end
            end

            drawY = drawY + itemH
            drawn = drawn + 1
        end
    end

    djui_hud_set_color(150, 150, 150, 120)
    local hint = "Left/Right: Adjust Stars | A: Confirm | B: Close | L/R: Tab"
    local hintW = djui_hud_measure_text(hint) * itemScale * 0.6
    djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, itemScale * 0.6)
end

local function draw_calc_tab(screenW, screenH, contentY, itemScale)
    local itemH = 34 * itemScale
    local maxVisible = math.floor((screenH - contentY - 80 * itemScale) / itemH)

    if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
    if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
    if menuScroll < 0 then menuScroll = 0 end

    -- Draw Sum of Best Header
    local sob = get_sum_of_best()
    djui_hud_set_color(100, 255, 100, 255)
    local sobText = "Sum of Best: " .. format_time(sob * 30.0)
    local sobW = djui_hud_measure_text(sobText) * itemScale * 1.1
    djui_hud_print_text(sobText, (screenW - sobW) / 2, contentY, itemScale * 1.1)

    djui_hud_set_color(200, 200, 200, 255)
    local pt = "Press A on levels to include them in the calculation"
    local ptw = djui_hud_measure_text(pt) * itemScale * 0.6
    djui_hud_print_text(pt, (screenW - ptw) / 2, contentY + 30 * itemScale, itemScale * 0.6)

    local drawY = contentY + 55 * itemScale
    local drawn = 0

    for i = 1, #LEVEL_ORDER do
        if i > menuScroll and drawn < maxVisible then
            local abbr = LEVEL_ORDER[i]
            local data = LEVELS[abbr]

            if LEVEL_CATEGORIES[i] and i > menuScroll then
                djui_hud_set_color(100, 200, 255, 255)
                djui_hud_print_text(LEVEL_CATEGORIES[i], 30 * itemScale, drawY, itemScale * 0.8)
                drawY = drawY + 28 * itemScale
                drawn = drawn + 1
                if drawn >= maxVisible then break end
            end

            if i == menuCursor then
                djui_hud_set_color(255, 215, 0, 70)
                djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
            end

            local isSelected = calcSelectedLevels[abbr]
            if isSelected then
                djui_hud_set_color(0, 255, 0, 255)
                djui_hud_print_text("[X]", 35 * itemScale, drawY, itemScale * 0.9)
            else
                djui_hud_set_color(150, 150, 150, 255)
                djui_hud_print_text("[ ]", 35 * itemScale, drawY, itemScale * 0.9)
            end

            if i == menuCursor then djui_hud_set_color(255, 255, 100, 255)
            elseif isSelected then djui_hud_set_color(255, 255, 255, 255)
            else djui_hud_set_color(150, 150, 150, 255) end

            local entryText = string.upper(abbr) .. "  " .. data.name
            djui_hud_print_text(entryText, 75 * itemScale, drawY, itemScale * 0.9)

            local best = get_best_time(abbr)
            if best then
                local pbText = "PB: " .. format_seconds(best)
                local pbW = djui_hud_measure_text(pbText) * itemScale * 0.7
                if isSelected then djui_hud_set_color(0, 255, 100, 200) else djui_hud_set_color(100, 150, 100, 200) end
                djui_hud_print_text(pbText, screenW - pbW - 40 * itemScale, drawY + 4 * itemScale, itemScale * 0.7)
            end

            drawY = drawY + itemH
            drawn = drawn + 1
        end
    end

    djui_hud_set_color(150, 150, 150, 120)
    local hint = "A: Toggle | B: Close | L/R: Tab"
    local hintScale = itemScale * 0.6
    local hintW = djui_hud_measure_text(hint) * hintScale
    djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, hintScale)
end

local function draw_checkpoints_tab(screenW, screenH, contentY, itemScale)
    local itemH = 34 * itemScale
    local maxVisible = math.floor((screenH - contentY - 80 * itemScale) / itemH)

    if menuCursor > menuScroll + maxVisible then menuScroll = menuCursor - maxVisible end
    if menuCursor <= menuScroll then menuScroll = menuCursor - 1 end
    if menuScroll < 0 then menuScroll = 0 end

    djui_hud_set_color(255, 215, 0, 255)
    djui_hud_print_text("Saved Checkpoints", 30 * itemScale, contentY, itemScale * 0.9)
    djui_hud_set_color(200, 200, 200, 255)
    local pt = "Press Z to Save | A to Load | R-DPad to Clear"
    local ptw = djui_hud_measure_text(pt) * itemScale * 0.6
    djui_hud_print_text(pt, (screenW - ptw) / 2, contentY + 30 * itemScale, itemScale * 0.6)

    local drawY = contentY + 55 * itemScale
    local drawn = 0

    for i = 1, CHECKPOINT_SLOTS do
        if i > menuScroll and drawn < maxVisible then
            if i == menuCursor then
                djui_hud_set_color(255, 215, 0, 70)
                djui_hud_render_rect(25 * itemScale, drawY - 2 * itemScale, screenW - 50 * itemScale, itemH)
            end

            local cpText = "Slot " .. i .. " - "
            local cp = checkpoints[i]
            if cp == nil then
                cpText = cpText .. "Empty"
                if i == menuCursor then djui_hud_set_color(255, 255, 100, 255) else djui_hud_set_color(150, 150, 150, 255) end
            else
                local abbr = LEVEL_TO_ABBR[cp.levelNum] or "Unknown"
                if abbr ~= "Unknown" and LEVELS[abbr] then
                    cpText = cpText .. string.upper(abbr) .. " (" .. LEVELS[abbr].name .. ")"
                else
                    cpText = cpText .. "Level " .. cp.levelNum
                end
                
                if i == activeCheckpointSlot then
                    cpText = ">> " .. cpText .. " <<"
                    djui_hud_set_color(100, 255, 100, 255)
                elseif i == menuCursor then 
                    djui_hud_set_color(255, 255, 100, 255) 
                else 
                    djui_hud_set_color(220, 220, 220, 255) 
                end
            end

            djui_hud_print_text(cpText, 40 * itemScale, drawY, itemScale * 0.85)
            drawY = drawY + itemH
            drawn = drawn + 1
        end
    end

    djui_hud_set_color(150, 150, 150, 120)
    local hint = "B: Close | L/R: Tab | Up/Down: Select"
    local hintScale = itemScale * 0.6
    local hintW = djui_hud_measure_text(hint) * hintScale
    djui_hud_print_text(hint, (screenW - hintW) / 2, screenH - 30 * itemScale, hintScale)
end

local function draw_input_display(m, screenW, screenH)
    if not inputDisplayVisible then return end
    
    local scale = 1.3
    local baseX = 50
    local baseY = screenH - 140

    local pressed = m.controller.buttonDown

    -- Analog Stick base circle
    djui_hud_set_color(50, 50, 50, 150)
    djui_hud_render_rect(baseX, baseY, 60 * scale, 60 * scale)

    -- Stick pos
    local maxStick = 64
    local sx = m.controller.stickX
    local sy = m.controller.stickY
    local ratioX = sx / maxStick
    local ratioY = sy / maxStick
    if ratioX > 1 then ratioX = 1 elseif ratioX < -1 then ratioX = -1 end
    if ratioY > 1 then ratioY = 1 elseif ratioY < -1 then ratioY = -1 end

    local dotX = baseX + (25 * scale) + (20 * scale * ratioX)
    local dotY = baseY + (25 * scale) - (20 * scale * ratioY)

    djui_hud_set_color(200, 200, 200, 255)
    djui_hud_render_rect(dotX, dotY, 10 * scale, 10 * scale)

    -- Info stick angle
    local angleDegrees = 0
    if sx ~= 0 or sy ~= 0 then
        local angleRad = math.atan2(sy, sx)
        angleDegrees = math.floor(math.deg(angleRad))
        if angleDegrees < 0 then angleDegrees = angleDegrees + 360 end
    end
    djui_hud_set_color(255, 255, 0, 255)
    djui_hud_print_text("Angle: " .. angleDegrees .. "°", baseX, baseY - 20 * scale, 0.5)

    -- Button drawing helper
    local function draw_btn(x, y, w, h, char, bitmask, r, g, b, isC)
        if (pressed & bitmask) ~= 0 then djui_hud_set_color(r, g, b, 255)
        else djui_hud_set_color(80, 80, 80, 200) end
        djui_hud_render_rect(x, y, w, h)
        if char ~= "" then
            djui_hud_set_color(255,255,255,255)
            djui_hud_print_text(char, x + (w * 0.25), y + (h * 0.1), 0.5)
        end
    end

    local btnW = 20 * scale
    local dPadBaseX = baseX + 75 * scale
    local baseBtnX = baseX + 130 * scale
    local cBaseX = baseX + 185 * scale
    
    -- D-Pad
    local dw = 15 * scale
    local dCenterY = baseY + 25 * scale
    draw_btn(dPadBaseX + dw, dCenterY - dw, dw, dw, "", U_JPAD, 200, 200, 200)
    draw_btn(dPadBaseX + dw, dCenterY + dw, dw, dw, "", D_JPAD, 200, 200, 200)
    draw_btn(dPadBaseX, dCenterY, dw, dw, "", L_JPAD, 200, 200, 200)
    draw_btn(dPadBaseX + dw*2, dCenterY, dw, dw, "", R_JPAD, 200, 200, 200)

    -- Main Buttons
    draw_btn(baseBtnX, baseY + 35 * scale, btnW, btnW, "B", B_BUTTON, 50, 255, 50)
    draw_btn(baseBtnX + 25 * scale, baseY + 35 * scale, btnW, btnW, "A", A_BUTTON, 50, 100, 255)
    draw_btn(baseBtnX, baseY + 10 * scale, btnW, btnW, "Z", Z_TRIG, 200, 200, 200)
    draw_btn(baseBtnX, baseY - 15 * scale, btnW, btnW, "L", L_TRIG, 200, 200, 200)
    draw_btn(baseBtnX + 25 * scale, baseY - 15 * scale, btnW, btnW, "R", R_TRIG, 200, 200, 200)
    
    -- C-Buttons
    local cw = 15 * scale
    local cCenterY = baseY + 25 * scale
    draw_btn(cBaseX + cw, cCenterY - cw, cw, cw, "U", U_CBUTTONS, 255, 255, 0)
    draw_btn(cBaseX + cw, cCenterY + cw, cw, cw, "D", D_CBUTTONS, 255, 255, 0)
    draw_btn(cBaseX, cCenterY, cw, cw, "L", L_CBUTTONS, 255, 255, 0)
    draw_btn(cBaseX + cw*2, cCenterY, cw, cw, "R", R_CBUTTONS, 255, 255, 0)
end


local function on_hud_render()
    local m = gMarioStates[0]
    if m == nil then return end

    djui_hud_set_resolution(RESOLUTION_DJUI)
    djui_hud_set_font(FONT_NORMAL)

    local screenW = djui_hud_get_screen_width()
    local screenH = djui_hud_get_screen_height()
    
    -- Global UI multiplier for the menu
    local is16x9 = (screenW / screenH) >= 1.7
    local itemScale = is16x9 and (screenH / 800) * 1.5 or 1.25

    -- MENU RENDERING
    if menuOpen then
        djui_hud_set_color(15, 15, 25, 230)
        djui_hud_render_rect(0, 0, screenW, screenH)

        local contentY = draw_tab_bar(screenW, itemScale)

        if menuTab == MENU_TAB_LEVELS then draw_levels_tab(screenW, screenH, contentY, itemScale)
        elseif menuTab == MENU_TAB_TIMES then draw_times_tab(screenW, screenH, contentY, itemScale)
        elseif menuTab == MENU_TAB_SETTINGS then draw_settings_tab(screenW, screenH, contentY, itemScale)
        elseif menuTab == MENU_TAB_CALC then draw_calc_tab(screenW, screenH, contentY, itemScale)
        elseif menuTab == MENU_TAB_CHECKPOINTS then draw_checkpoints_tab(screenW, screenH, contentY, itemScale)
        end
        return
    end

    -- MAIN HUD
    if not hudVisible then return end

    if isCountingDown then
        djui_hud_set_font(FONT_ALIASED)
        local cdScale = 4.0
        local txt = ""
        if countdownFrames > 60 then txt = "3"
        elseif countdownFrames > 30 then txt = "2"
        elseif countdownFrames > 0 then txt = "1"
        else txt = "GO!" end
        
        local txtW = djui_hud_measure_text(txt) * cdScale
        djui_hud_set_color(255, 100, 100, 255)
        djui_hud_print_text(txt, (screenW - txtW) / 2, (screenH - 100 * cdScale) / 2, cdScale)
        djui_hud_set_font(FONT_NORMAL)
    end

    local speedText = string.format("SPD: %.1f", currentSpeed)
    local maxText = string.format("MAX: %.1f", maxSpeed)
    local textScale = 0.8
    local speedWidth = djui_hud_measure_text(speedText) * textScale
    local maxWidth = djui_hud_measure_text(maxText) * textScale
    local boxWidth = math.max(speedWidth, maxWidth) + 20
    local boxHeight = 58
    local boxX = screenW - boxWidth - 10
    local boxY = 10

    djui_hud_set_color(0, 0, 0, 150)
    djui_hud_render_rect(boxX, boxY, boxWidth, boxHeight)
    djui_hud_set_color(0, 255, 255, 255)
    djui_hud_print_text(speedText, boxX + 10, boxY + 5, textScale)
    djui_hud_set_color(255, 255, 0, 255)
    djui_hud_print_text(maxText, boxX + 10, boxY + 30, textScale)

    local timeStr = format_time(timerFrames)
    local timerLabel = "TIME: " .. timeStr
    if timerPaused then timerLabel = timerLabel .. " [PAUSED]"
    elseif not timerRunning then timerLabel = timerLabel .. " [STOPPED]" end

    local timerScale = 0.9
    local timerWidth = djui_hud_measure_text(timerLabel) * timerScale
    local timerBoxWidth = timerWidth + 20
    local timerBoxX = (screenW - timerBoxWidth) / 2
    local timerBoxY = 10
    local timerBoxH = 35

    djui_hud_set_color(0, 0, 0, 150)
    djui_hud_render_rect(timerBoxX, timerBoxY, timerBoxWidth, timerBoxH)

    if timerRunning and not timerPaused then djui_hud_set_color(0, 255, 100, 255)
    elseif timerPaused then djui_hud_set_color(255, 165, 0, 255)
    else djui_hud_set_color(255, 80, 80, 255) end
    djui_hud_print_text(timerLabel, timerBoxX + 10, timerBoxY + 5, timerScale)

    local infoTexts = {}
    if currentLevelAbbr ~= "" then
        local levelData = LEVELS[currentLevelAbbr]
        if levelData then
            local req = minStars[currentLevelAbbr] or 0
            table.insert(infoTexts, string.upper(currentLevelAbbr) .. " - " .. levelData.name)
            table.insert(infoTexts, "Stars: " .. starsThisAttempt .. "/" .. req)
        end
    end
    if timerMode ~= TIMER_MODE_NORMAL then
        table.insert(infoTexts, get_timer_mode_name())
    end

    if #infoTexts > 0 then
        local infoText = table.concat(infoTexts, " | ")
        local infoScale = 0.5
        local infoWidth = djui_hud_measure_text(infoText) * infoScale
        local infoBoxW = infoWidth + 16
        local infoBoxX = (screenW - infoBoxW) / 2
        local infoBoxY = timerBoxY + timerBoxH + 4

        djui_hud_set_color(0, 0, 0, 120)
        djui_hud_render_rect(infoBoxX, infoBoxY, infoBoxW, 22)

        if timerMode == TIMER_MODE_ONESTAR then djui_hud_set_color(255, 215, 0, 255)
        elseif timerMode == TIMER_MODE_SPEEDRUN then djui_hud_set_color(255, 100, 255, 255)
        else djui_hud_set_color(200, 200, 255, 255) end
        djui_hud_print_text(infoText, infoBoxX + 8, infoBoxY + 2, infoScale)
    end

    -- Calculated PB in SPEEDRUN mode
    if timerMode == TIMER_MODE_SPEEDRUN then
        local infoBoxY = timerBoxY + timerBoxH + 4
        if #infoTexts > 0 then infoBoxY = infoBoxY + 26 end
        
        local sob = get_sum_of_best()
        local cpbText = "Calc PB: " .. format_time(sob * 30.0)
        local cpbScale = 0.6
        local cpbW = djui_hud_measure_text(cpbText) * cpbScale
        
        djui_hud_set_color(0, 0, 0, 120)
        djui_hud_render_rect((screenW - cpbW - 16) / 2, infoBoxY, cpbW + 16, 22)
        djui_hud_set_color(100, 255, 100, 255)
        djui_hud_print_text(cpbText, (screenW - cpbW) / 2, infoBoxY + 2, cpbScale)
    end

    local hintText = "L+R+Z: Reset | DPad-Down+A: Timer | R+DPad-Up: Menu"
    local hintScale = 0.4
    local hintWidth = djui_hud_measure_text(hintText) * hintScale
    djui_hud_set_color(180, 180, 180, 100)
    djui_hud_print_text(hintText, (screenW - hintWidth) / 2, screenH - 25, hintScale)
    draw_input_display(m, screenW, screenH)
end

-- MARIO INPUT & MENU LOGIC (HOOK_BEFORE_MARIO_UPDATE)

local function before_mario_update(m)
    if m.playerIndex ~= 0 then return end

    if isCountingDown then
        if countdownFrames > 0 then
            countdownFrames = countdownFrames - 1
            m.controller.buttonDown = 0
            m.controller.buttonPressed = 0
            m.controller.buttonReleased = 0
            m.controller.stickX = 0
            m.controller.stickY = 0
            m.controller.stickMag = 0
            return
        else
            isCountingDown = false
            timerRunning = true
            timerPaused = false
            timerFrames = 0
        end
    end

    local buttons = m.controller.buttonDown
    local pressed = m.controller.buttonPressed

    if menuCooldown > 0 then menuCooldown = menuCooldown - 1 end
    if resetConfirmTimer > 0 then
        resetConfirmTimer = resetConfirmTimer - 1
        if resetConfirmTimer <= 0 then resetConfirm = false end
    end

    if menuOpen then
        if menuCooldown <= 0 then
            local maxItems = #LEVEL_ORDER
            if menuTab == MENU_TAB_TIMES and menuState == MENU_STATE_DETAIL then
                maxItems = #(levelTimes[menuDetailAbbr] or {})
                if maxItems == 0 then maxItems = 1 end
            elseif menuTab == MENU_TAB_SETTINGS then
                maxItems = #LEVEL_ORDER + 2
            elseif menuTab == MENU_TAB_CHECKPOINTS then
                maxItems = 10
            end

            if (pressed & U_JPAD) ~= 0 then
                menuCursor = menuCursor - 1
                if menuCursor < 1 then menuCursor = maxItems end
                menuCooldown = 4
                resetConfirm = false
            end

            if (pressed & D_JPAD) ~= 0 then
                menuCursor = menuCursor + 1
                if menuCursor > maxItems then menuCursor = 1 end
                menuCooldown = 4
                resetConfirm = false
            end

            if menuState == MENU_STATE_LIST then
                if (pressed & L_TRIG) ~= 0 then
                    menuTab = menuTab - 1
                    if menuTab < 1 then menuTab = 5 end
                    menuCursor = 1; menuScroll = 0
                    menuCooldown = 10; resetConfirm = false
                end
                if (pressed & R_TRIG) ~= 0 then
                    menuTab = menuTab + 1
                    if menuTab > 5 then menuTab = 1 end
                    menuCursor = 1; menuScroll = 0
                    menuCooldown = 10; resetConfirm = false
                end
            end

            if (pressed & A_BUTTON) ~= 0 then
                menuCooldown = 15

                if menuTab == MENU_TAB_LEVELS then
                    if menuCursor >= 1 and menuCursor <= #LEVEL_ORDER then
                        local abbr = LEVEL_ORDER[menuCursor]
                        menuOpen = false; warp_to(abbr)
                    end
                elseif menuTab == MENU_TAB_TIMES then
                    if menuState == MENU_STATE_LIST then
                        if menuCursor >= 1 and menuCursor <= #LEVEL_ORDER then
                            menuDetailAbbr = LEVEL_ORDER[menuCursor]
                            menuState = MENU_STATE_DETAIL
                            menuCursor = 1; menuScroll = 0
                        end
                    end
                elseif menuTab == MENU_TAB_SETTINGS then
                    if menuCursor == #LEVEL_ORDER + 1 then
                        inputDisplayVisible = not inputDisplayVisible
                        mod_storage_save("input_display", inputDisplayVisible and "1" or "0")
                        djui_chat_message_create("\\a\\l\\f4Input Display: " .. (inputDisplayVisible and "Visible" or "Hidden"))
                    elseif menuCursor == #LEVEL_ORDER + 2 then
                        if resetConfirm then
                            save_file_erase(get_current_save_file_num() - 1)
                            resetConfirm = false; menuOpen = false
                            djui_chat_message_create("\\a\\l\\f8>> SAVE FILE ERASED!")
                            warp_to_castle(LEVEL_CASTLE, 1)
                        else
                            resetConfirm = true; resetConfirmTimer = 90
                        end
                    end
                elseif menuTab == MENU_TAB_CALC then
                    if menuCursor >= 1 and menuCursor <= #LEVEL_ORDER then
                        local abbr = LEVEL_ORDER[menuCursor]
                        local nv = not calcSelectedLevels[abbr]
                        save_calc_toggle(abbr, nv)
                    end
                end
            end
            
            -- CLEAR times with Z
            if menuTab == MENU_TAB_TIMES and menuState == MENU_STATE_DETAIL then
                if (pressed & Z_TRIG) ~= 0 then
                    levelTimes[menuDetailAbbr] = {}
                    save_level_times(menuDetailAbbr)
                    djui_chat_message_create("\\a\\l\\f3>> Cleared times for " .. menuDetailAbbr)
                    menuState = MENU_STATE_LIST
                    menuCursor = 1
                    for i, abbr in ipairs(LEVEL_ORDER) do
                        if abbr == menuDetailAbbr then menuCursor = i; break end
                    end
                    menuCooldown = 15
                end
            end

            -- CHECKPOINTS Logic
            if menuTab == MENU_TAB_CHECKPOINTS then
                local slot = menuCursor
                if (pressed & A_BUTTON) ~= 0 then
                    if checkpoints[slot] ~= nil then
                        activeCheckpointSlot = slot
                        djui_chat_message_create("\\a\\l\\f2>> Loaded Checkpoint " .. slot)
                        menuOpen = false; menuCooldown = 15
                    end
                elseif (pressed & Z_TRIG) ~= 0 then
                    checkpoints[slot] = {
                        levelNum = gNetworkPlayers[0].currLevelNum,
                        areaNum = gNetworkPlayers[0].currAreaIndex,
                        x = m.pos.x,
                        y = m.pos.y,
                        z = m.pos.z,
                        angle = m.faceAngle.y
                    }
                    save_checkpoint(slot)
                    djui_chat_message_create("\\a\\l\\fA>> Saved Checkpoint " .. slot)
                    menuCooldown = 15
                elseif (pressed & R_JPAD) ~= 0 then
                    checkpoints[slot] = nil
                    save_checkpoint(slot)
                    if activeCheckpointSlot == slot then activeCheckpointSlot = -1 end
                    djui_chat_message_create("\\a\\l\\f3>> Cleared Checkpoint " .. slot)
                    menuCooldown = 15
                end
            end

            if menuTab == MENU_TAB_SETTINGS and menuCursor >= 1 and menuCursor <= #LEVEL_ORDER then
                local abbr = LEVEL_ORDER[menuCursor]
                local data = LEVELS[abbr]
                local current = minStars[abbr] or 0
                local stickX = m.controller.stickX

                if stickX < -50 then
                    save_min_stars(abbr, math.max(0, current - 1))
                    menuCooldown = 8
                elseif stickX > 50 then
                    save_min_stars(abbr, math.min(data.maxStars, current + 1))
                    menuCooldown = 8
                end
            end

            if (pressed & B_BUTTON) ~= 0 then
                if resetConfirm then
                    resetConfirm = false; menuCooldown = 15
                elseif menuTab == MENU_TAB_TIMES and menuState == MENU_STATE_DETAIL then
                    menuState = MENU_STATE_LIST; menuCursor = 1
                    for i, abbr in ipairs(LEVEL_ORDER) do
                        if abbr == menuDetailAbbr then menuCursor = i; break end
                    end
                    menuScroll = 0; menuCooldown = 15
                else
                    menuOpen = false; menuCooldown = 15
                end
            end
        end

        m.controller.buttonDown = 0
        m.controller.buttonPressed = 0
        m.controller.buttonReleased = 0
        m.controller.stickX = 0
        m.controller.stickY = 0
        m.controller.stickMag = 0
        return
    end

    if not menuOpen and menuCooldown <= 0 then
        if (buttons & R_TRIG) ~= 0 and (pressed & U_JPAD) ~= 0 then
            menuOpen = true
            menuTab = MENU_TAB_LEVELS
            menuState = MENU_STATE_LIST
            menuCursor = 1; menuScroll = 0; menuCooldown = 15
            resetConfirm = false
            
            m.controller.buttonDown = 0; m.controller.buttonPressed = 0
            m.controller.stickX = 0; m.controller.stickY = 0; m.controller.stickMag = 0
        end
    end
end
-- MARIO POST-UPDATE (Combo actions)

local function on_mario_update(m)
    if m.playerIndex ~= 0 then return end
    local hSpeed = math.sqrt(m.vel.x * m.vel.x + m.vel.z * m.vel.z)
    currentSpeed = hSpeed
    if hSpeed > maxSpeed then maxSpeed = hSpeed end

    if timerRunning and not timerPaused and not menuOpen then timerFrames = timerFrames + 1 end

    if resetCooldown > 0 then resetCooldown = resetCooldown - 1 end
    if timerToggleCooldown > 0 then timerToggleCooldown = timerToggleCooldown - 1 end

    local buttons = m.controller.buttonDown
    if resetCooldown <= 0 then
        if (buttons & L_TRIG) ~= 0 and (buttons & R_TRIG) ~= 0 and (buttons & Z_TRIG) ~= 0 then
            resetCooldown = 30
            
            -- Specific reset behavior for SPEEDRUN
            if timerMode == TIMER_MODE_SPEEDRUN then
                -- Always reset speedrun from castle grounds
                reset_attempt()
                currentLevelAbbr = "speedrun"
                targetLevelAbbr = "speedrun"
                activeCheckpointSlot = -1 -- Force disable checkpoint in speedrun reseet
                timerRunning = false
                timerPaused = false
                timerFrames = 0
                countdownFrames = 90
                isCountingDown = true
                warp_to_warpnode(LEVEL_CASTLE_GROUNDS, 1, 1, 10)
                djui_chat_message_create("\\a\\l\\f3>> Speedrun Reset! Get Ready...")
                return
            end

            -- Normal / OneStar reset behavior
            if timerRunning and timerFrames > 0 then
                if can_record_time() then record_time()
                else
                    local req = minStars[currentLevelAbbr] or 0
                    djui_chat_message_create("\\a\\l\\f8Not enough stars (" .. starsThisAttempt .. "/" .. req .. ") - time not saved")
                end
            end
            reset_attempt()
            
            -- Check for active custom checkpoint
            if activeCheckpointSlot ~= -1 and checkpoints[activeCheckpointSlot] ~= nil then
                local cp = checkpoints[activeCheckpointSlot]
                currentLevelAbbr = LEVEL_TO_ABBR[cp.levelNum] or ""
                targetLevelAbbr = currentLevelAbbr
                
                -- We must warp and set position combo:
                warp_to_level(cp.levelNum, cp.areaNum, 1)
                
                -- Defer setting exact positions until after warp (hooked in on_warp or next frame conceptually, 
                -- but warp_to_level often loads immediate enough for setting m.pos next frame).
                -- To be safe, I set them immediately, if the engine overrides on the exact load tick, MAYBE I might need a 1 frame delay.
                -- Standard approach in coop dx: setting m.pos here will apply for the new level upon load if done carefully, 
                -- or we can wait for `on_warp`.
                m.pos.x = cp.x
                m.pos.y = cp.y
                m.pos.z = cp.z
                m.faceAngle.y = cp.angle
                
                djui_chat_message_create("\\a\\l\\f3>> Transported to Checkpoint " .. activeCheckpointSlot)
            else
                -- Standard level reset
                if targetLevelAbbr ~= "" then
                    local data = LEVELS[targetLevelAbbr]
                    if data then
                        currentLevelAbbr = targetLevelAbbr
                        warp_to_level(data.level, data.area, 1)
                        djui_chat_message_create("\\a\\l\\f3>> Attempt Reset! -> " .. data.name)
                    end
                end
            end
        end
    end

    if timerToggleCooldown <= 0 then
        if (buttons & D_JPAD) ~= 0 and (buttons & A_BUTTON) ~= 0 then
            timerToggleCooldown = 20
            if not timerRunning then
                timerFrames = 0; timerRunning = true; timerPaused = false
                starsThisAttempt = 0
            elseif timerRunning and not timerPaused then timerPaused = true
            else timerPaused = false end
        end
    end
end

-- WARP HOOK

local function on_warp(type, levelNum, areaIdx, nodeId, arg)
    local prevLevel = currentLevelNum
    currentLevelNum = levelNum
    local abbr = LEVEL_TO_ABBR[levelNum]

    if abbr then
        if prevLevel ~= levelNum then
            if timerMode == TIMER_MODE_SPEEDRUN then
                currentLevelAbbr = "speedrun"
                targetLevelAbbr = "speedrun"
                inCourse = true
            else
                if timerRunning and timerFrames > 0 and currentLevelAbbr ~= "" then
                    if timerMode == TIMER_MODE_NORMAL then
                        if can_record_time() then record_time()
                        else
                            local req = minStars[currentLevelAbbr] or 0
                            djui_chat_message_create("\\a\\l\\f8Not enough stars (" .. starsThisAttempt .. "/" .. req .. ") - time not saved")
                        end
                    end
                end
                currentLevelAbbr = abbr
                if targetLevelAbbr == "" then targetLevelAbbr = abbr end
                inCourse = true
                reset_attempt()
            end
        end
    else
        if inCourse and timerRunning and timerFrames > 0 then
            if timerMode == TIMER_MODE_NORMAL then
                if can_record_time() then record_time() end
                timerRunning = false; timerPaused = false
            elseif timerMode == TIMER_MODE_ONESTAR then
                timerPaused = true
            elseif timerMode == TIMER_MODE_SPEEDRUN then
            end
        end
        inCourse = false
    end
end

-- STAR COLLECTION HOOK
local function on_interact(m, obj, intType, intValue)
    if m.playerIndex ~= 0 then return end
    if intType ~= INTERACT_STAR_OR_KEY then return end

    starsThisAttempt = starsThisAttempt + 1
    if not timerRunning then return end

    if timerMode == TIMER_MODE_ONESTAR then
        timerRunning = false; timerPaused = false
        if can_record_time() then record_time() end
        djui_chat_message_create("\\a\\l\\f4>> STAR! Timer Stopped: " .. format_time(timerFrames))
    elseif timerMode == TIMER_MODE_SPEEDRUN then
        if currentLevelNum == LEVEL_BOWSER_3 then
            timerRunning = false; timerPaused = false; record_time()
            djui_chat_message_create("\\a\\l\\f4>> GRAND STAR! SPEEDRUN COMPLETE: " .. format_time(timerFrames))
        end
    end
end

-- CHAT COMMANDS

for abbr, data in pairs(LEVELS) do
    hook_chat_command(abbr, "Warp to " .. data.name, function(msg) return warp_to(abbr) end)
end

hook_chat_command("onestar", "Toggle one-star timer mode", function(msg)
    if timerMode == TIMER_MODE_ONESTAR then timerMode = TIMER_MODE_NORMAL
    else timerMode = TIMER_MODE_ONESTAR end
    return true
end)

hook_chat_command("speedrun", "Toggle speedrun mode", function(msg)
    if timerMode == TIMER_MODE_SPEEDRUN then 
        timerMode = TIMER_MODE_NORMAL
        djui_chat_message_create("\\a\\l\\f8>> Speedrun Mode Disabled")
        reset_attempt()
    else 
        timerMode = TIMER_MODE_SPEEDRUN
        reset_attempt()
        currentLevelAbbr = "speedrun"
        targetLevelAbbr = "speedrun"
        activeCheckpointSlot = -1
        timerRunning = false
        timerPaused = false
        timerFrames = 0
        countdownFrames = 90
        isCountingDown = true
        warp_to_warpnode(LEVEL_CASTLE_GROUNDS, 1, 1, 10)
        djui_chat_message_create("\\a\\l\\f3>> Speedrun Mode Enabled! Get Ready...")
    end
    return true
end)

hook_chat_command("input", "Toggle input display on screen", function(msg)
    inputDisplayVisible = not inputDisplayVisible
    djui_chat_message_create("\\a\\l\\f4Input Display: " .. (inputDisplayVisible and "Visible" or "Hidden"))
    return true
end)

hook_chat_command("hud", "Toggle HUD", function(msg)
    hudVisible = not hudVisible
    return true
end)

-- REGISTER HOOKS

hook_event(HOOK_BEFORE_MARIO_UPDATE, before_mario_update)
hook_event(HOOK_ON_HUD_RENDER, on_hud_render)
hook_event(HOOK_MARIO_UPDATE, on_mario_update)
hook_event(HOOK_ON_WARP, on_warp)
hook_event(HOOK_ON_INTERACT, on_interact)

-- INITIALIZATION


for _, abbr in ipairs(LEVEL_ORDER) do
    load_level_times(abbr)
    minStars[abbr] = load_min_stars(abbr)
end
load_calc_toggles()
load_checkpoints()

local idSave = mod_storage_load("input_display")
if idSave == "1" then inputDisplayVisible = true end

djui_chat_message_create("\\a\\l\\f1==============================================")
djui_chat_message_create("\\a\\l\\f4  SPEEDRUN PRACTICE TOOL v1.5 loaded!")
djui_chat_message_create("\\a\\l\\f7  Menu: R + DPad-Up (Controls freeze while open)")
djui_chat_message_create("\\a\\l\\f7  /input : Toggle Controller Display HUD")
djui_chat_message_create("\\a\\l\\f1==============================================")
