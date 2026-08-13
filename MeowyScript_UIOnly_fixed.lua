local function loadWindUI()
    local urls = {
        "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
    }

    local lastError
    for _, url in ipairs(urls) do
        local ok, result = pcall(function()
            return loadstring(game:HttpGet(url))()
        end)
        if ok and result then
            return result
        end
        lastError = result
    end
    error("โหลด WindUI ไม่สำเร็จ: " .. tostring(lastError))
end

local ok, WindUI = pcall(loadWindUI)
if not ok or not WindUI then
    warn("[UI] " .. tostring(WindUI))
    return
end

local state = {
    running = true,
    rebirth = 1,
    lifts = 25,
    fastRebirth = false,
    fastTraining = false,
    autoBoost = false,
    statEffect = true,
    started = os.clock()
}

local function commas(n)
    n = tonumber(n) or 0
    local s = tostring(math.floor(n))
    local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return r:gsub("^,", "")
end

local function formatTime(x)
    x = math.max(0, math.floor(x))
    return string.format("%d:%02d:%02d", math.floor(x/3600), math.floor(x%3600/60), x%60)
end

local Window = WindUI:CreateWindow({
    Title = "เสือก",
    Icon = "door-open",
    Author = "โดย johumnoy"
})

Window:EditOpenButton({
    Title = "เสือก",
    Icon = "monitor",
    CornerRadius = UDim.new(0,16),
    StrokeThickness = 2,
    Color = ColorSequence.new(Color3.fromHex("FF0000"), Color3.fromHex("FF0000")),
    OnlyMobile = false,
    Enabled = true,
    Draggable = true
})

local StatusTab = Window:Tab({Title="สถานะ", Icon="bird", Locked=false})
local AutoTab = Window:Tab({Title="อัตโนมัติ", Icon="bird", Locked=false})

local StatusCode = StatusTab:Code({
    Title = "สถานะ",
    Code = "กำลังโหลด..."
})

AutoTab:Input({
    Title = "เป้าหมาย Rebirth",
    Desc = "UI-only",
    Value = 1,
    InputIcon = "bird",
    Type = "Input",
    Placeholder = "ใส่จำนวนเป้าหมาย...",
    Callback = function(v)
        local n = tonumber(v)
        if n then state.rebirth = math.max(0, math.floor(n)) end
    end
})

local LiftInput
LiftInput = AutoTab:Input({
    Title = "จำนวนยก (25)",
    Desc = "UI-only",
    Value = 25,
    InputIcon = "bird",
    Type = "Input",
    Placeholder = "ใส่จำนวนเป้าหมาย...",
    Callback = function(v)
        local n = tonumber(v)
        if n then
            state.lifts = math.clamp(math.floor(n),1,100)
            LiftInput:SetTitle(("จำนวนยก (%s)"):format(state.lifts))
        end
    end
})

local function addToggle(title, key, value)
    AutoTab:Toggle({
        Title = title,
        Desc = "UI-only",
        Icon = "bird",
        Type = "Checkbox",
        Value = value,
        Callback = function(v) state[key] = v end
    })
end

addToggle("Rebirth ไว", "fastRebirth", false)
addToggle("ฟาร์มไว", "fastTraining", false)
addToggle("บัฟอัตโนมัติ", "autoBoost", false)
addToggle("ปิด StatEffect", "statEffect", true)

Window:OnDestroy(function()
    state.running = false
end)

task.spawn(function()
    while state.running do
        local mode = "ไม่มีโหมดทำงาน"
        if state.fastRebirth and not state.fastTraining then
            mode = "เลือก Rebirth ไว"
        elseif state.fastTraining and not state.fastRebirth then
            mode = "เลือกฟาร์มไว"
        elseif state.fastRebirth and state.fastTraining then
            mode = "เลือกพร้อมกัน"
        end

        pcall(function()
            StatusCode:SetCode(("\nเวลาที่เปิด UI : %s\nเป้าหมาย Rebirth : %s\nจำนวนยก : %s\nโหมด : %s\nบัฟอัตโนมัติ : %s\nStatEffect : %s\n\nUI-only"):format(
                formatTime(os.clock()-state.started),
                commas(state.rebirth),
                commas(state.lifts),
                mode,
                state.autoBoost and "เปิด" or "ปิด",
                state.statEffect and "เปิด" or "ปิด"
            ))
        end)
        task.wait(0.25)
    end
end)
