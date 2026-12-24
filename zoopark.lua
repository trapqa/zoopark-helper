local author = 'trapa'
local ev = require('lib.samp.events')
local imgui = require('mimgui')
local ia = require('ADDONS')
local hotkey = require('mimgui_hotkeys')
local ffi = require('ffi')
local encoding = require('encoding')
local faicons = require('fAwesome6')
local inicfg = require('inicfg')
local vkeys = require('vkeys')
local memory = require('memory')
local socket = require('socket')
encoding.default = 'CP1251'
local u8 = encoding.UTF8
local mX, mY = getScreenResolution()
local centerX, centerY = (mX / 2) - 300, (mY / 2) - 50
local wm = require 'windows.message'
local new, str, sizeof = imgui.new, ffi.string, ffi.sizeof
local imgLogo = nil

version = '1.8.3'
version_n = 10803


textures = {
	map = nil,
	cursor = nil,
	marker = nil
}

govno = {"Негде жить? Арендуйте номер", "Проживая в отеле, Вы получаете множество бонусов", "Подробнее: /hotel"}

local hourValue = 12
local weatherValue = 1
local servernoe = 0
local active_tab = 1
local zoom = 115.0
local renderMessages = {}

local defaultAccent, defaultGoodColor, defaultBadColor = 0x83BDB5, 0x83BDB5, 0x83BDB5

local themeColors = {
    { key = 'Text',                 name = 'Текст',                            fixed = {0.13, 0.19, 0.18, 1.00} },
    { key = 'TextDisabled',         name = 'Подсказки, неактивный текст',      fixed = {0.44, 0.54, 0.52, 1.00} },
    { key = 'WindowBg',             name = 'Фон окна',                         base = 0.94, k = 0.05, a = 1.00 },
    { key = 'ChildBg',              name = 'Фон бокового меню и блоков',       base = 0.91, k = 0.06, a = 1.00 },
    { key = 'PopupBg',              name = 'Фон окон настроек и подсказок',    base = 0.94, k = 0.05, a = 0.98 },
    { key = 'TitleBg',              name = 'Заголовок окна',                   base = 0.80, k = 0.18, a = 1.00 },
    { key = 'TitleBgActive',        name = 'Заголовок окна (активное)',        base = 0.74, k = 0.24, a = 1.00 },
    { key = 'TitleBgCollapsed',     name = 'Заголовок окна (свёрнутое)',       base = 0.80, k = 0.18, a = 0.75 },
    { key = 'Border',               name = 'Рамки',                            fixed = {0.80, 0.89, 0.87, 0.80} },
    { key = 'Separator',            name = 'Разделители',                      fixed = {0.83, 0.91, 0.89, 0.90} },
    { key = 'SidebarLine',          name = 'Линия у бокового меню',            fixed = {0.82, 0.90, 0.88, 1.00}, custom = true },
    { key = 'Button',               name = 'Кнопки, выбранная вкладка',        base = 0.76, k = 0.24, a = 1.00 },
    { key = 'ButtonHovered',        name = 'Кнопки (наведение)',               base = 0.66, k = 0.30, a = 1.00 },
    { key = 'ButtonActive',         name = 'Кнопки (нажатие), переключатели',  base = 0.56, k = 0.38, a = 1.00 },
    { key = 'ButtonBorder',         name = 'Обводка кнопок',                   base = 0.55, k = 0.36, a = 1.00, custom = true },
    { key = 'FrameBg',              name = 'Поля ввода',                       base = 0.95, k = 0.05, a = 1.00 },
    { key = 'FrameBgHovered',       name = 'Поля ввода (наведение)',           base = 0.88, k = 0.12, a = 1.00 },
    { key = 'FrameBgActive',        name = 'Поля ввода (нажатие)',             base = 0.82, k = 0.18, a = 1.00 },
    { key = 'CheckMark',            name = 'Галочки',                          base = 0.00, k = 0.80, a = 1.00 },
    { key = 'SliderGrab',           name = 'Ползунки',                         base = 0.00, k = 0.85, a = 1.00 },
    { key = 'SliderGrabActive',     name = 'Ползунки (нажатие)',               base = 0.00, k = 0.70, a = 1.00 },
    { key = 'Header',               name = 'Раскрывающиеся списки',            base = 0.74, k = 0.24, a = 1.00 },
    { key = 'HeaderHovered',        name = 'Раскрывающиеся списки (наведение)', base = 0.66, k = 0.30, a = 1.00 },
    { key = 'HeaderActive',         name = 'Раскрывающиеся списки (нажатие)',  base = 0.58, k = 0.36, a = 1.00 },
    { key = 'ScrollbarBg',          name = 'Полоса прокрутки (фон)',           base = 0.84, k = 0.10, a = 0.60 },
    { key = 'ScrollbarGrab',        name = 'Полоса прокрутки',                 base = 0.45, k = 0.45, a = 0.80 },
    { key = 'ScrollbarGrabHovered', name = 'Полоса прокрутки (наведение)',     base = 0.35, k = 0.45, a = 0.80 },
    { key = 'ScrollbarGrabActive',  name = 'Полоса прокрутки (нажатие)',       base = 0.25, k = 0.45, a = 1.00 },
    { key = 'TextSelectedBg',       name = 'Выделение текста',                 fixed = {0.51, 0.74, 0.71, 0.35} },
    { key = 'ModalWindowDimBg',     name = 'Затемнение под окнами настроек',   fixed = {0.15, 0.25, 0.23, 0.30} },
}

local function toArgb(r, g, b, a)
    local function byte(v) return math.floor(math.min(math.max(v, 0), 1) * 255 + 0.5) end
    return ((byte(a) * 256 + byte(r)) * 256 + byte(g)) * 256 + byte(b)
end

local function argbToVec4(argb)
    return imgui.ImVec4(math.floor(argb / 65536) % 256 / 255, math.floor(argb / 256) % 256 / 255,
        argb % 256 / 255, math.floor(argb / 16777216) % 256 / 255)
end

local function themeFromAccent(accent, theme)
    local ar, ag, ab = math.floor(accent / 65536) % 256 / 255, math.floor(accent / 256) % 256 / 255, accent % 256 / 255
    theme = theme or {}
    theme.accent = accent
    for _, e in ipairs(themeColors) do
        if not e.fixed then
            theme[e.key] = toArgb(e.base + e.k * ar, e.base + e.k * ag, e.base + e.k * ab, e.a)
        elseif theme[e.key] == nil then
            theme[e.key] = toArgb(unpack(e.fixed))
        end
    end
    return theme
end

local config = inicfg.load({
    main = {
        timer = false,
        jt = false,
        textlovlya = false,
        text = '',
        texttime = false,
        textcap = false,
        newtimer = false,
        kapcheb = false,
        kapchebX = 240,
        kapchebY = 125,
    },
    pluschat = {
        pluschat = false,
        font = "Arial",
        size = 12,
        style = 5,
        x = centerX,
        y = centerY,
        lines = 4,
        timestamp = false,
    },
    carejector = {
        interval = 100,
        autooff = true,
        suppress = false,
        chatsucc = false,
        succtext = '',
        useignore = true,
        ignorelist = '',
        dist = 10.0,
    },
    doorpts = {},
    wpmark = {
        hideDistance   = 50.0,
        markerRadius   = 0.4,
        markerSegments = 24,
        markerWidth    = 2,
        markerColor    = 0xFFFFFFFF,
        groundOffset   = 0.03,
        showDistance   = true,
        autoRotate     = true,
        camAngle       = 15.0,
        autoRemove     = true,
        showLine       = true,
        lineWidth      = 1,
        lineColor      = 0x90FFFFFF,
    },
    additional = {
        captrain = false,
        captrainkey = '[85]',
        customizeddelay = false,
        captchazero = false,
        zerochance = 0.8,
        antibattlepass = false,
        antiwbook = false,
        fd = false,
        dist = 600,
        fdc = 'fogdist',
        fdkey = '{}',
        fdvalue = 600,
        settime = false,
        stc = 'stime',
        swc = 'sweather',
        servertime = false,
        timeX = mX / 2,
        timeY = mY / 2,
        timeColor = 'FFFFFF',
        timeStyle = 13,
        timeFont = 'Arial',
        timeSize = 20,
        showseconds = false,
        anothertime = false,
        servertimeColor = 'FFFFFF',
        anotherFont = 'Arial',
        anotherStyle = 5,
        anotherSize = 20,
        anotherX = mX * 0.45,
        anotherY = mY * 0.22,
        anotherSeconds = false,
        fams = false,
        famNameOff = false,
        famDialogOff = false,
        fastmapToggle = false,
        fastmapAlpha = 61,
        fastmapX = 0,
        fastmapY = 0,
        fastmapSize = 0,
        fastmapLine = true,
        fastmapLineWidth = 3,
        fastmapMarkerColor = 'E60F0F',
        fastmapMarkerRing = 'E60F0F',
        fastmapArrowColor = '1E88FF',
        fastmapLineColor = 'EB2828',
        fastmapRingSize = 40,
        fastmapRingWidth = 2,
        fastmapDotSize = 5,
        fastmapArrowSize = 28,
        autoExit = false,
        autoExitRadius = 1.6,
        quickmap = false,
        quickmapkey = '[77]',
        domkrat = false,
        domkratkey = '{}',
        adrenaline = false,
        adrenalinekey = '{}',
        limit = false,
        limitkey = '{}',
        sport = false,
        sportkey = '{}',
        sbiv = false,
        sbivkey = '{}',
        para = false,
        parakey = '[81]',
        capLimit = false,
        capDigits = false,
        stab = false,
        popcardoors = false,
        carejector = false,
        wpline = false,
        carlock = true,
        wplinekey = '{}',
        fastmap = false,
        fastmapkey = '[77]',
    },
    dialogs = { old = false, migrated = false },
    customization = {
        recolor = false,
    },
    reconnect = {
        cmdon = false,
        cmd = 'recc',
    },
    messages = {
        silent = false,
        console = false,
        chat = true,
        goodcolor = defaultGoodColor,
        badcolor = defaultBadColor,
    },
    theme = themeFromAccent(defaultAccent),
    captcha = {
        record = 0,
        vcode = 0,
        ncode = 0,
        code = 0,
    }
}, "zoopark")

config.doorpts = config.doorpts or {}
config.recnicks = config.recnicks or {}

if config.theme.themeRev ~= 3 then
    for _, e in ipairs(themeColors) do config.theme[e.key] = nil end
    themeFromAccent(defaultAccent, config.theme)
    config.theme.themeRev = 3
    inicfg.save(config, 'zoopark')
end

if config.messages.colorRev ~= 2 then
    config.messages.goodcolor = defaultGoodColor
    config.messages.badcolor = defaultBadColor
    config.messages.colorRev = 2
    inicfg.save(config, 'zoopark')
end

config.main.textlovlya = false
config.additional.fd = false
config.additional.settime = false
config.additional.servertime = false

if config.customization.recolorRev ~= 1 then
    config.customization.recolor = false
    config.customization.recolorRev = 1
    inicfg.save(config, 'zoopark')
end

local captcha = ''
local captchaTable = {}
local t = 0
local trainingDlgId = 8812
local testDlgId = 8813
local testButt, testInput = 0, ''
local trButt = 0
local trInput = ''
local curDlgInput = ''
local trainbuff
local quickmapbuff
local domkratbuff
local adrenalinebuff
local limitbuff
local sportbuff
local sbivbuff
local wplinebuff
local fastmapbuff
local fogdistbuff
local fogdistOn = false
local lasttry = 0
local prostoahyet = false
buffer = imgui.new.char[256](u8(config.main.text))
kapchebbX = new.int(config.main.kapchebX)
kapchebbY = new.int(config.main.kapchebY)
fdbuf = imgui.new.char[64](u8(config.additional.fdc))
fdValueinput = new.int(config.additional.fdvalue)
ejectIntervalinput = new.int(config.carejector.interval)
ejectDistinput = new.float(config.carejector.dist)
ejectTextbuf = new.char[128](u8(tostring(config.carejector.succtext)))
ejectNickbuf = new.char[32]()

local ejectIgnore = {}
for nick in tostring(config.carejector.ignorelist):gmatch('[^,]+') do table.insert(ejectIgnore, nick) end

function isEjectIgnored(nick)
    nick = nick:lower()
    for _, v in ipairs(ejectIgnore) do
        if v:lower() == nick then return true end
    end
    return false
end

function addEjectIgnore(nick)
    nick = nick:match('^%s*(.-)%s*$')
    if nick == '' or nick:find(',') or isEjectIgnored(nick) then return end
    table.insert(ejectIgnore, nick)
    config.carejector.ignorelist = table.concat(ejectIgnore, ',')
end

function removeEjectIgnore(index)
    table.remove(ejectIgnore, index)
    config.carejector.ignorelist = table.concat(ejectIgnore, ',')
end
stbuf = imgui.new.char[64](u8(config.additional.stc))
swbuf = imgui.new.char[64](u8(config.additional.swc))
styleTimeinput = new.int(config.additional.timeStyle)
sizeTimeinput = new.int(config.additional.timeSize)
fontTimeinput = new.char[30](tostring(config.additional.timeFont))
timeColorinput = new.char[8](tostring(config.additional.timeColor))
fontAnotherinput = new.char[30](tostring(config.additional.anotherFont))
sizeAnotherinput = new.int(config.additional.anotherSize)
function hexToFloat3(hex)
    hex = tostring(hex or 'FFFFFF'):gsub('[^%x]', '')
    if #hex ~= 6 then hex = 'FFFFFF' end
    return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end
anotherColorbuf = new.float[3](hexToFloat3(config.additional.servertimeColor))
anotherBold   = new.bool(bit.band(config.additional.anotherStyle, 1) ~= 0)
anotherItalic = new.bool(bit.band(config.additional.anotherStyle, 2) ~= 0)
anotherBorder = new.bool(bit.band(config.additional.anotherStyle, 4) ~= 0)
anotherShadow = new.bool(bit.band(config.additional.anotherStyle, 8) ~= 0)
ctimeColorbuf = new.float[3](hexToFloat3(config.additional.timeColor))
fastmapAlphabuf = new.int(config.additional.fastmapAlpha)
fastmapMarkerbuf = new.float[3](hexToFloat3(config.additional.fastmapMarkerColor))
fastmapRingbuf = new.float[3](hexToFloat3(config.additional.fastmapMarkerRing))
fastmapArrowbuf = new.float[3](hexToFloat3(config.additional.fastmapArrowColor))
fastmapLineWidthbuf = new.int(config.additional.fastmapLineWidth)
fastmapLineColorbuf = new.float[3](hexToFloat3(config.additional.fastmapLineColor))
fastmapRingSizebuf = new.int(tonumber(config.additional.fastmapRingSize) or 40)
fastmapRingWidthbuf = new.int(tonumber(config.additional.fastmapRingWidth) or 2)
fastmapDotSizebuf = new.int(tonumber(config.additional.fastmapDotSize) or 5)
fastmapArrowSizebuf = new.int(tonumber(config.additional.fastmapArrowSize) or 28)
autoExitRadiusbuf = new.float(math.max(1.0, math.min(2.0, tonumber(config.additional.autoExitRadius) or 1.6)))

fontList = {
    'Pirata One', 'Germania One', 'New Rocker', 'MedievalSharp', 'UnifrakturCook', 'UnifrakturMaguntia',
    'Old English Text MT', 'Lucida Blackletter', 'Blackadder ITC', 'Cinzel Decorative', 'Algerian',
    'Engravers MT', 'Gabriola', 'Segoe Script', 'Papyrus', 'Arial', 'Tahoma', 'Verdana', 'Segoe UI',
    'Trebuchet MS', 'Georgia', 'Times New Roman', 'Calibri', 'Consolas', 'Lucida Console', 'Courier New', 'Impact'
}

fontDownloads = {
    { name = 'Pirata One',         file = 'PirataOne-Regular.ttf',        url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/pirataone/PirataOne-Regular.ttf' },
    { name = 'Germania One',       file = 'GermaniaOne-Regular.ttf',      url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/germaniaone/GermaniaOne-Regular.ttf' },
    { name = 'New Rocker',         file = 'NewRocker-Regular.ttf',        url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/newrocker/NewRocker-Regular.ttf' },
    { name = 'MedievalSharp',      file = 'MedievalSharp.ttf',            url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/medievalsharp/MedievalSharp.ttf' },
    { name = 'UnifrakturCook',     file = 'UnifrakturCook-Bold.ttf',      url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/unifrakturcook/UnifrakturCook-Bold.ttf' },
    { name = 'UnifrakturMaguntia', file = 'UnifrakturMaguntia-Book.ttf',  url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/unifrakturmaguntia/UnifrakturMaguntia-Book.ttf' },
    { name = 'Cinzel Decorative',  file = 'CinzelDecorative-Regular.ttf', url = 'https://raw.githubusercontent.com/google/fonts/main/ofl/cinzeldecorative/CinzelDecorative-Regular.ttf' },
}

gdiOk = pcall(ffi.cdef, [[
void* __stdcall CreateCompatibleDC(void* hdc);
int   __stdcall DeleteDC(void* hdc);
void* __stdcall CreateFontA(int h, int w, int esc, int ori, int wt, unsigned long it, unsigned long ul,
                            unsigned long so, unsigned long cs, unsigned long op, unsigned long cp,
                            unsigned long q, unsigned long pf, const char* face);
void* __stdcall SelectObject(void* hdc, void* obj);
int   __stdcall DeleteObject(void* obj);
int   __stdcall GetTextFaceA(void* hdc, int c, char* buf);
]])
fontResOk = pcall(ffi.cdef, [[
int __stdcall AddFontResourceExA(const char* name, unsigned long fl, void* res);
]])
fontInstalledCache = {}

function isFontInstalled(name)
    if fontInstalledCache[name] ~= nil then return fontInstalledCache[name] end
    local res = true
    if gdiOk then
        local ok, r = pcall(function()
            local dc  = ffi.C.CreateCompatibleDC(nil)
            local f   = ffi.C.CreateFontA(-12, 0, 0, 0, 400, 0, 0, 0, 1, 0, 0, 4, 0, name)
            local old = ffi.C.SelectObject(dc, f)
            local buf = ffi.new('char[64]')
            ffi.C.GetTextFaceA(dc, 64, buf)
            ffi.C.SelectObject(dc, old)
            ffi.C.DeleteObject(f)
            ffi.C.DeleteDC(dc)
            return ffi.string(buf):lower() == name:lower()
        end)
        if ok then res = r end
    end
    fontInstalledCache[name] = res
    return res
end

function isFontFile(path)
    local f = io.open(path, 'rb')
    if not f then return false end
    local head = f:read(4)
    f:close()
    return head == '\0\1\0\0' or head == 'OTTO' or head == 'true' or head == 'ttcf'
end

function addFontFile(path)
    if fontResOk then pcall(ffi.C.AddFontResourceExA, path, 0x10, nil) end
    fontInstalledCache = {}
end

function loadCustomFonts()
    local dir = resPath('fonts')
    if not doesDirectoryExist(dir) then createDirectory(dir) end
    local okm, ml = pcall(require, 'moonloader')
    for _, f in ipairs(fontDownloads) do
        local path = dir .. '\\' .. f.file
        if doesFileExist(path) and not isFontFile(path) then os.remove(path) end
        if doesFileExist(path) then
            addFontFile(path)
        elseif okm and ml.download_status and not isFontInstalled(f.name) then
            local ds = ml.download_status
            downloadUrlToFile(f.url, path, function(id, status)
                if status == ds.STATUSEX_ENDDOWNLOAD then
                    if doesFileExist(path) and isFontFile(path) then
                        addFontFile(path)
                        fontsDirty = true
                    else
                        if doesFileExist(path) then os.remove(path) end
                    end
                end
            end)
        end
    end
end

function fontPicker(id, current, buf)
    local picked
    imgui.PushItemWidth(230)
    if imgui.BeginCombo('##fontcombo_' .. id, u8(current)) then
        for _, f in ipairs(fontList) do
            if isFontInstalled(f) and imgui.Selectable(u8(f) .. '##' .. id .. f, f == current) then picked = f end
        end
        imgui.EndCombo()
    end
    imgui.PopItemWidth()
    if picked then ffi.copy(buf, u8(picked)) end
    return picked
end

swatchColors = { 0xFFFFFF, 0xFF5A5A, 0xFFA040, 0xFFD84D, 0x6BE675, 0x4DD9C9, 0x5AB4FF, 0x9B82FF, 0xFF7ADB, 0x1A1A1A }
function colorPalette(id, buf)
    local changed = false
    local style = imgui.GetStyle()
    local oldRounding = style.FrameRounding
    style.FrameRounding = 11
    for i, c in ipairs(swatchColors) do
        if i > 1 then imgui.SameLine() end
        local r, g, b = math.floor(c / 65536) % 256 / 255, math.floor(c / 256) % 256 / 255, c % 256 / 255
        if imgui.ColorButton('##sw_' .. id .. i, imgui.ImVec4(r, g, b, 1), imgui.ColorEditFlags.NoTooltip, imgui.ImVec2(22, 22)) then
            buf[0], buf[1], buf[2] = r, g, b
            changed = true
        end
    end
    style.FrameRounding = oldRounding
    imgui.PushItemWidth(235)
    if imgui.ColorPicker3('##picker_' .. id, buf, imgui.ColorEditFlags.NoSidePreview + imgui.ColorEditFlags.NoInputs + imgui.ColorEditFlags.PickerHueBar) then changed = true end
    imgui.PopItemWidth()
    hexBuf = hexBuf or {}
    hexActive = hexActive or {}
    local cur = string.format('%02X%02X%02X', math.floor(buf[0] * 255 + 0.5), math.floor(buf[1] * 255 + 0.5), math.floor(buf[2] * 255 + 0.5))
    if not hexBuf[id] then hexBuf[id] = new.char[16]('#' .. cur) end
    if not hexActive[id] then ffi.copy(hexBuf[id], '#' .. cur) end
    imgui.Text('HEX')
    imgui.SameLine()
    imgui.PushItemWidth(110)
    if imgui.InputText('##hex_' .. id, hexBuf[id], 16) then
        local h = ffi.string(hexBuf[id]):gsub('[^%x]', '')
        if #h == 3 then h = h:gsub('(%x)', '%1%1') end
        if #h == 8 then h = h:sub(3) end
        if #h == 6 then
            buf[0], buf[1], buf[2] = hexToFloat3(h)
            changed = true
            cur = h:upper()
        end
    end
    hexActive[id] = imgui.IsItemActive()
    imgui.PopItemWidth()
    if changed then
        return cur
    end
end
zerochanceinput = new.float(config.additional.zerochance)
fontPlusChatinput = new.char[30](tostring(config.pluschat.font))
sizePlusChatinput = new.int(config.pluschat.size)
linesPlusChatinput = new.int(config.pluschat.lines)

local hasWp = false
local wpX, wpY, wpZ = 0.0, 0.0, 0.0
local plusChatFont = nil
local plusChatChangePos = false
local fontFlag = require('moonloader').font_flag
local plusChatStyleFlags = {
    {'Жирный', fontFlag.BOLD}, {'Курсив', fontFlag.ITALICS},
    {'Обводка', fontFlag.BORDER}, {'Тень', fontFlag.SHADOW},
}

resX, resY = getScreenResolution()
posX, posY = resX / 1.5, resY / 1.5
ownname = 'zoopark helper'

function applyMessageColors()
    ffgoodcolor = string.format('%06X', config.messages.goodcolor)
    ffbadcolor  = string.format('%06X', config.messages.badcolor)
    goodcolor = '{' .. ffgoodcolor .. '}'
    badcolor  = '{' .. ffbadcolor .. '}'
    btag = badcolor..'['..ownname..']: {FFFFFF}'
    gtag = goodcolor..'['..ownname..']: {FFFFFF}'
end
applyMessageColors()

menu = 1
uiSettings = false
resetConfig = false
timeSettings = false
captchaSettings = false
capFilterSettings = false
capCount = 0
anotherSettings = false
plusChatSettings = false
ejectSettings = false
reconnectSettings = false

pcall(ffi.cdef, 'void* GetModuleHandleA(const char* name);')
pcall(ffi.cdef, 'const char* GetCommandLineA(void);')

local function detectLauncher()
    if ffi.C.GetModuleHandleA('libcef.asi') ~= nil then return true end
    return (ffi.string(ffi.C.GetCommandLineA()) .. ' '):find(' %-arizona ') ~= nil
end
local detectOk, detected = pcall(detectLauncher)
isLauncherActive = detectOk and detected or false



local arizonaServers = {
    { id = '01', name = 'Phoenix',     ip = '185.169.134.3' },
    { id = '02', name = 'Tucson',      ip = '185.169.134.4' },
    { id = '03', name = 'Scottdale',   ip = '185.169.134.43' },
    { id = '04', name = 'Chandler',    ip = '185.169.134.44' },
    { id = '05', name = 'Brainburg',   ip = '185.169.134.45' },
    { id = '06', name = 'Saint-Rose',  ip = '185.169.134.5' },
    { id = '07', name = 'Mesa',        ip = '185.169.134.59' },
    { id = '08', name = 'Red-Rock',    ip = '185.169.134.61' },
    { id = '09', name = 'Yuma',        ip = '185.169.134.107' },
    { id = '10', name = 'Surprise',    ip = '185.169.134.109' },
    { id = '11', name = 'Prescott',    ip = '185.169.134.166' },
    { id = '12', name = 'Glendale',    ip = '185.169.134.171' },
    { id = '13', name = 'Kingman',     ip = '185.169.134.172' },
    { id = '14', name = 'Winslow',     ip = '185.169.134.173' },
    { id = '15', name = 'Payson',      ip = '185.169.134.174' },
    { id = '16', name = 'Gilbert',     ip = '80.66.82.191' },
    { id = '17', name = 'Show-Low',    ip = '80.66.82.190' },
    { id = '18', name = 'Casa-Grande', ip = '80.66.82.188' },
    { id = '19', name = 'Page',        ip = '80.66.82.168' },
    { id = '20', name = 'Sun-City',    ip = '80.66.82.159' },
    { id = '21', name = 'Queen-Creek', ip = '80.66.82.200' },
    { id = '22', name = 'Sedona',      ip = '80.66.82.144' },
    { id = '23', name = 'Holiday',     ip = '80.66.82.132' },
    { id = '24', name = 'Wednesday',   ip = '80.66.82.128' },
    { id = '25', name = 'Yava',        ip = '80.66.82.113' },
    { id = '26', name = 'Faraway',     ip = '80.66.82.82' },
    { id = '27', name = 'Bumble Bee',  ip = '80.66.82.87' },
    { id = '28', name = 'Christmas',   ip = '80.66.82.54' },
    { id = '29', name = 'Mirage',      ip = '80.66.82.39' },
    { id = '30', name = 'Love',        ip = '80.66.82.33' },
    { id = '31', name = 'Drake',       ip = '80.66.82.22' },
    { id = '32', name = 'Space',       ip = '80.66.82.199' },
}
local reconnectSelected = nil
reconnectNickbuf = new.char[32]()
reconnectCmdbuf = new.char[32](tostring(config.reconnect.cmd))

function currentServerIndex()
    local ip = tostring(sampGetCurrentServerAddress()):lower()
    local host = ip:match('^([%w%-]+)%.') or ''
    local function norm(s) return (s:lower():gsub('[^%w]', '')) end
    local city = norm(parseServer())
    for i, s in ipairs(arizonaServers) do
        local name = norm(s.name)
        if s.ip == ip or name == norm(host) or name == city then return i end
    end
end

for _, srv in ipairs(arizonaServers) do
    srv.key = srv.name:lower():gsub('[^%w]', '')
    srv.host = srv.key .. '.arizona-rp.com'
end

reconnectState = { id = 0, busy = false }

function reconnectNickError(nick)
    if #nick < 3 or #nick > 24 then return 'Ник должен быть от 3 до 24 символов' end
    if not nick:match('^[%w_%.=@%(%)%$%[%]]+$') then
        return 'В нике можно только английские буквы, цифры и _ . = @ ( ) $ [ ]'
    end
end

function reconnectSavedNick(srv)
    local v = srv and config.recnicks[srv.key]
    v = v ~= nil and tostring(v) or ''
    if v ~= '' and not reconnectNickError(v) then return v end
end

function reconnectLoadNick(i)
    local srv = i and arizonaServers[i]
    local nick = srv and reconnectSavedNick(srv) or ''
    ffi.fill(reconnectNickbuf, sizeof(reconnectNickbuf), 0)
    ffi.copy(reconnectNickbuf, nick)
end

function reconnectKnock(host)
    local okm, ml = pcall(require, 'moonloader')
    local tmp = getWorkingDirectory() .. '\\config\\zoopark_knock.tmp'
    pcall(downloadUrlToFile, 'http://' .. host, tmp, function(_, status)
        if okm and ml.download_status and status == ml.download_status.STATUSEX_ENDDOWNLOAD then os.remove(tmp) end
    end)
end

function reconnectCancel()
    if not reconnectState.busy then return end
    reconnectState.id = reconnectState.id + 1
    reconnectState.busy = false
    pcall(sampSetGamestate, 0)
    msg('Подключение отменено', 'bad')
end

function reconnectStart(t)
    pcall(wpResetState)
    local R = reconnectState
    R.id = R.id + 1
    R.busy = true
    local id = R.id
    local function alive() return R.id == id end
    local function sleep(ms)
        local till = os.clock() + ms / 1000
        while alive() and os.clock() < till do wait(50) end
        return alive()
    end
    local function attempt()
        if sampGetGamestate() ~= 0 then
            sampSetGamestate(0)
            pcall(sampDisconnectWithReason, 0)
            if not sleep(1200) then return end
        end
        for _ = 1, 2 do
            reconnectKnock(t.host)
            if not sleep(700) then return end
        end
        if not sleep(1000) then return end
        if t.nick then sampSetLocalPlayerName(t.nick) end
        zpDialogs.beforeConnect()
        sampConnectToServer(t.host, t.port)
        if not sleep(500) then return end
        local t0 = os.clock()
        while alive() do
            local gs, dt = sampGetGamestate(), os.clock() - t0
            if gs == 3 then return true end
            if (gs == 5 and dt > 3) or (gs ~= 2 and dt > 20) or dt > 60 then return false end
            wait(100)
        end
    end
    lua_thread.create(function()
        for n = 1, 3 do
            msg((n == 1 and 'Подключаемся к ' or 'Не получилось, пробуем ещё раз: ') .. t.name ..
                (n > 1 and string.format(' (%d из 3)', n) or ''), 'good')
            local ok, res = pcall(attempt)
            if not alive() then return end
            if not ok then
                print('[zoopark] реконнект: ' .. tostring(res))
            elseif res then
                R.busy = false
                msg('Вы на сервере ' .. t.name .. (t.nick and ('. Ник: ' .. t.nick) or ''), 'good')
                return
            end
        end
        R.busy = false
        msg('Не удалось зайти на ' .. t.name .. '. Сервер не отвечает или не пускает.', 'bad')
    end)
end

function reconnectJoin(srv, nick)
    reconnectStart({ name = srv.name, host = srv.host, port = 7777, nick = nick })
end

function reconnectCurrent()
    if reconnectState.busy then reconnectCancel() return end
    local ip, port = sampGetCurrentServerAddress()
    if not ip or ip == '' then return end
    local idx = currentServerIndex()
    local srv = idx and arizonaServers[idx]
    port = tonumber(port) or 7777
    if srv then
        reconnectStart({ name = srv.name, host = srv.host, port = port })
    else
        reconnectStart({ name = ip, host = ip, port = port })
    end
end
wpSettings = false

local WP = config.wpmark

local function wpWorldToScreen(x,y,z)
    local a,b,c = convert3DCoordsToScreen(x,y,z)
    if type(a) == "boolean" then
        if not a or b == nil or c == nil then return nil,nil end
        return b,c
    end
    return a,b
end

local function wpInFrontOfCamera(tx,ty,tz)
    local cx,cy,cz = getActiveCameraCoordinates()
    local lx,ly,lz = getActiveCameraPointAt()
    local fx,fy,fz = lx-cx, ly-cy, lz-cz
    local vx,vy,vz = tx-cx, ty-cy, tz-cz
    return (fx*vx+fy*vy+fz*vz) > 0.0
end

local function wpDrawCircle(cx,cy,cz)
    local segs = WP.markerSegments
    local r    = WP.markerRadius
    local px, py
    for i = 0, segs do
        local a  = (2.0 * math.pi) * (i / segs)
        local sx, sy = wpWorldToScreen(cx + math.cos(a)*r, cy + math.sin(a)*r, cz)
        if sx and sy then
            if px then renderDrawLine(px, py, sx, sy, WP.markerWidth, WP.markerColor) end
            px, py = sx, sy
        else
            px, py = nil, nil
        end
    end
end

wpState = { left = false }

function setWp(x, y, z)
    wpX, wpY, wpZ = x, y, z
    hasWp = true
    wpState.left = false
    wpCar = nil
end


carLock = { id = nil, wasOut = false, saved = {} }

function carLockOff()
    for car, status in pairs(carLock.saved) do
        if doesVehicleExist(car) then lockCarDoors(car, status) end
    end
    carLock.saved, carLock.id, carLock.wasOut = {}, nil, false
end


local function doorKey(model)
    return tostring(model) .. (wpSide == 'p' and 'p' or '')
end


local bikeModels = {}
for _, m in ipairs({448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 523, 581, 586}) do
    bikeModels[m] = true
end

local function useExitPoint(car)
    local model = getCarModel(car)
    if wpAir or isThisModelAHeli(model) or isThisModelAPlane(model) or bikeModels[model] then return true end
    local class = readMemory(getCarPointer(car) + 0x590, 4, false)
    local x1, _, _, x2 = getModelDimensions(model)
    return class == 3 or class == 4 or x2 - x1 > 4.5
end

local function doorOffset(model, exitOnly)
    local own = config.doorpts[doorKey(model)]
    if own then
        local x, y = tostring(own):match('([^;]+);([^;]+)')
        if tonumber(x) and tonumber(y) then return tonumber(x), tonumber(y) end
    end
    if exitOnly then return end
    local x1, y1, _, x2, y2 = getModelDimensions(model)
    if model == 431 or model == 437 then return x2 + 0.5, y2 - 1.2 end
    local x = wpSide == 'p' and x2 + 0.5 or x1 - 0.5
    if y2 - y1 > 7.0 then return x, y2 - 1.8 end
    return x, 0.0
end


local function playerOffset(car)
    local cx, cy = getCarCoordinates(car)
    local px, py = getCharCoordinates(PLAYER_PED)
    local h = math.rad(getCarHeading(car))
    local dx, dy = px - cx, py - cy
    return dx * math.cos(h) + dy * math.sin(h), -dx * math.sin(h) + dy * math.cos(h)
end

local function wpCarHandle()
    if not wpCar then return end
    local ok, car = sampGetCarHandleBySampVehicleId(wpCar)
    if ok and doesVehicleExist(car) then return car end
end


function updateDoorWp()
    local car = hasWp and wpCarHandle()
    if not car then return end
    local x, y = doorOffset(getCarModel(car), useExitPoint(car))
    
    if not x then
        if not wpExit then return end
        x, y = wpExit.x, wpExit.y
    end
    wpX, wpY, wpZ = getOffsetFromCarInWorldCoords(car, x, y, 0.0)
end


function saveDoorPoint()
    local car = wpCarHandle()
    if not car or isCharInAnyCar(PLAYER_PED) then
        return msg('Сначала поставь метку в машине, потом выйди и встань у двери.', 'bad')
    end
    local cx, cy = getCarCoordinates(car)
    local px, py = getCharCoordinates(PLAYER_PED)
    local h = math.rad(getCarHeading(car))
    local dx, dy = px - cx, py - cy
    local x = dx * math.cos(h) + dy * math.sin(h)
    local y = -dx * math.sin(h) + dy * math.cos(h)
    if math.abs(x) > 12 or math.abs(y) > 15 then return msg('Слишком далеко от машины.', 'bad') end
    config.doorpts[doorKey(getCarModel(car))] = string.format('%.2f;%.2f', x, y)
    inicfg.save(config, 'zoopark')
    msg('Точка посадки для этой модели сохранена.', 'good')
end


function resetDoorPoints()
    config.doorpts = {}
    inicfg.save(config, 'zoopark')
    carLockOff()
    hasWp, wpState.left, wpCar, wpExit = false, false, nil, nil
    msg('{FFFFFF}sbrosheno', 'good')
end

function carLockSet()
    carLockOff()
    wpAir = false
    local car
    if isCharInAnyCar(PLAYER_PED) then
        car = storeCarCharIsInNoSave(PLAYER_PED)
    else
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        local best = 10.0
        for _, v in ipairs(getAllVehicles()) do
            local x, y, z = getCarCoordinates(v)
            local d = getDistanceBetweenCoords3d(px, py, pz, x, y, z)
            if d < best and (d < 6.0 or useExitPoint(v)) then car, best = v, d end
        end
    end
    if not car then
        if config.additional.carlock then msg('Рядом нет машины, лок не включен.', 'bad') end
        return
    end
    local ok, id = sampGetVehicleIdByCarHandle(car)
    if not ok then return msg('Не удалось определить машину.', 'bad') end
    wpCar, wpState.wasOut = id, false
    wpAir = isCharInAnyHeli(PLAYER_PED) or isCharInAnyPlane(PLAYER_PED) or isCharOnAnyBike(PLAYER_PED)
    
    if isCharInAnyCar(PLAYER_PED) then
        wpSide = getDriverOfCar(car) == PLAYER_PED and 'd' or 'p'
    else
        local cx, cy = getCarCoordinates(car)
        local px, py = getCharCoordinates(PLAYER_PED)
        local h = math.rad(getCarHeading(car))
        wpSide = (px - cx) * math.cos(h) + (py - cy) * math.sin(h) > 0 and 'p' or 'd'
    end
    wpExit = nil
    if useExitPoint(car) and not isCharInAnyCar(PLAYER_PED) then
        local x, y = playerOffset(car)
        wpExit = { x = x, y = y }
    end
    updateDoorWp()
    if not config.additional.carlock then return end
    carLock.id = id
    msg('{FFFFFF}zalochen {7CFC00}id ' .. id, 'good')
end

function tickCarLock()
    if not carLock.id then return end
    if not config.additional.carlock or not config.additional.wpline then return carLockOff() end
    local current
    if isCharInAnyCar(PLAYER_PED) then
        local ok, id = sampGetVehicleIdByCarHandle(storeCarCharIsInNoSave(PLAYER_PED))
        current = ok and id or nil
    end
    if current == carLock.id then
        
        if carLock.wasOut then carLockOff() end
        return
    end
    carLock.wasOut = true
    for _, v in ipairs(getAllVehicles()) do
        local ok, id = sampGetVehicleIdByCarHandle(v)
        if ok and id ~= carLock.id then
            if carLock.saved[v] == nil then carLock.saved[v] = getCarDoorLockStatus(v) end
            lockCarDoors(v, 2)
        elseif ok and carLock.saved[v] then
            lockCarDoors(v, carLock.saved[v])
            carLock.saved[v] = nil
        end
    end
end


function ev.onSendEnterVehicle(vehicleId, passenger)
    if carLock.id and vehicleId ~= carLock.id then
        lua_thread.create(function()
            wait(0)
            clearCharTasksImmediately(PLAYER_PED)
        end)
        return false
    end
end

function toggleWp()
    if hasWp then
        carLockOff()
        hasWp, wpState.left = false, false
        msg('{FFFFFF}ubrana', 'good')
    else
        setWp(getCharCoordinates(PLAYER_PED))
        msg('{FFFFFF}metka', 'good')
        carLockSet()
    end
end

local function wpAutoRotate(px, py)
    local st = wpState
    if WP.autoRotate and hasWp and st.x then
        local jump = math.sqrt((px - st.x)^2 + (py - st.y)^2)
        if jump > 10.0 and math.sqrt((px - wpX)^2 + (py - wpY)^2) < math.sqrt((st.x - wpX)^2 + (st.y - wpY)^2) then
            local heading = math.deg(math.atan2(px - wpX, wpY - py)) % 360
            pcall(setCharHeading, PLAYER_PED, heading)
            lua_thread.create(function()
                for _ = 1, 3 do
                    pcall(setCameraPositionUnfixed, -math.rad(WP.camAngle or 15.0), math.rad(heading - 90))
                    wait(0)
                end
            end)
        end
    end
    st.x, st.y = px, py
end

function updateWp()
    if not config.additional.wpline then
        wpState.x, wpState.y = nil, nil
        return
    end
    local px, py, pz = getCharCoordinates(PLAYER_PED)
    wpAutoRotate(px, py)
    if not hasWp then return end
    if wpCar then
        local ok, id = false, nil
        if isCharInAnyCar(PLAYER_PED) then
            ok, id = sampGetVehicleIdByCarHandle(storeCarCharIsInNoSave(PLAYER_PED))
        end
        if ok and id == wpCar then
            if wpState.wasOut then
                carLockOff()
                hasWp, wpState.left, wpCar = false, false, nil
                msg('{FFFFFF}ubrana', 'good')
            end
            return
        end
        wpState.wasOut = true
        
        local car = not wpExit and not isCharInAnyCar(PLAYER_PED) and wpCarHandle()
        if car and useExitPoint(car) then
            local x, y = playerOffset(car)
            if math.abs(x) <= 12 and math.abs(y) <= 15 then wpExit = { x = x, y = y } end
        end
    end
    updateDoorWp()

    
    local d2 = math.sqrt((px - wpX)^2 + (py - wpY)^2)
    if d2 > 10.0 then
        wpState.left = true
    elseif wpState.left and not wpCar and WP.autoRemove and d2 <= 0.5 and math.abs(pz - wpZ) < 6.0 then
        hasWp, wpState.left = false, false
        msg('{FFFFFF}ubrana', 'good')
        return
    end

    local okI, interior = pcall(getInteriorFromChar, PLAYER_PED)
    if okI and type(interior) == 'number' and interior ~= 0 then return end

    local okG, gz = pcall(getGroundZFor3dCoord, wpX, wpY, wpZ + 5.0)
    if not (okG and type(gz) == 'number') then gz = wpZ end
    local tx, ty, tz = wpX, wpY, gz + WP.groundOffset
    local distance = math.sqrt((tx - px)^2 + (ty - py)^2 + (tz - pz)^2)
    if distance > WP.hideDistance then return end
    if not wpInFrontOfCamera(tx, ty, tz) then return end

    local sx, sy = wpWorldToScreen(tx, ty, tz)
    if not (sx and sy) then return end
    local sw, sh = getScreenResolution()
    if sx < 0 or sx > sw or sy < 0 or sy > sh then return end

    if WP.showLine then
        local ax, ay = wpWorldToScreen(px, py, pz)
        if ax and ay and wpInFrontOfCamera(px, py, pz) then
            renderDrawLine(ax, ay, sx, sy, WP.lineWidth, WP.lineColor)
        end
    end

    wpDrawCircle(tx, ty, tz)

    if WP.showDistance then
        wpState.font = wpState.font or renderCreateFont('Arial', 14, 13)
        local text = string.format('%.0f м', distance)
        local len = renderGetFontDrawTextLength(wpState.font, text)
        local hgt = renderGetFontDrawHeight(wpState.font)
        renderFontDrawText(wpState.font, text, sx - len / 2, sy - hgt / 2, 0xFFFFFFFF)
    end
end

local function wpSliderInt(label, key, min, max)
    local v = new.int(WP[key])
    if imgui.SliderInt(u8(label), v, min, max) then WP[key] = v[0] return true end
end

local function wpSliderFloat(label, key, min, max, format)
    local v = new.float(WP[key])
    if imgui.SliderFloat(u8(label), v, min, max, format) then WP[key] = v[0] return true end
end

local function colorEditArgb(label, tbl, key)
    local v = argbToVec4(tbl[key])
    local c = new.float[4](v.x, v.y, v.z, v.w)
    if imgui.ColorEdit4(u8(label), c, imgui.ColorEditFlags.AlphaBar + imgui.ColorEditFlags.NoInputs) then
        tbl[key] = toArgb(c[0], c[1], c[2], c[3])
        return true
    end
end

local function colorEditRgb(label, tbl, key)
    local v = argbToVec4(tbl[key])
    local c = new.float[3](v.x, v.y, v.z)
    if imgui.ColorEdit3(u8(label), c, imgui.ColorEditFlags.DisplayHex) then
        tbl[key] = toArgb(c[0], c[1], c[2], 0)
        return true
    end
end


function msg(mtext, tag)
    if config.messages.chat then 
        if tag == "good" then 
            sampAddChatMessage(gtag ..""..mtext.."", -1)
        elseif tag == "bad" then
            sampAddChatMessage(btag ..""..mtext.."", -1)
        else
            sampAddChatMessage(mtext, -1)
        end
    elseif config.messages.console then 
        if tag == "good" then 
            sampfuncsLog(gtag .. ""..mtext.."")
        elseif tag == "bad" then
            sampfuncsLog(btag .. ""..mtext.."")
        else
            sampfuncsLog(mtext)
        end
    elseif config.messages.silent then
        return false
    end
end

function setWorldTime(hour)
	hour = tonumber(hour)
    hourValue = tonumber(hour)
	if hour ~= nil and (hour >= 0 and hour <= 23) then
		local bs = raknetNewBitStream()
		raknetBitStreamWriteInt8(bs, hour)
		raknetEmulRpcReceiveBitStream(94, bs)
		raknetDeleteBitStream(bs)
        msg("Время изменено на: "..goodcolor..""..hour.."", "bad")
		return nil
	end
	msg("Используйте: "..goodcolor.."/"..config.additional.stc.."{ffffff} [0 - 23]", "bad")
end

function checkCarParts(model)
    local parts = {
        581,
        509,
        481,
        462,
        521,
        463,
        510,
        522,
        461,
        448,
        468,
        586,
    }
    for i = 1, #parts do
        if parts[i] == model then
            return false
        end
    end
    return true
end

function setWorldWeather(id)
	id = tonumber(id)
    weatherValue = tonumber(id)
	if id ~= nil and (id >= 0 and id <= 45) then
		local bs = raknetNewBitStream()
		raknetBitStreamWriteInt8(bs, id)
		raknetEmulRpcReceiveBitStream(152, bs)
		raknetDeleteBitStream(bs)
        msg("Погода изменена на: "..goodcolor..""..id.."", "bad")
		return nil
	end
	msg("Используйте: "..goodcolor.."/"..config.additional.swc.."{ffffff} [0 - 45]", "bad")
end

function getSelfName()
    result, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if result then
        if not isLauncherActive then sampSendChat('/cl '..id) end
        name = sampGetPlayerNickname(id)
    else
        name = "Unavailable"
    end
    return name
end

function parseServer()
    local raw = sampGetCurrentServerName()
    local city = string.match(raw, '|%s*([^|]+)')
    if city then city = city:match('^(.-)%s*$') end
    local serverName = city and city or raw

    return serverName
end

function setFogDistance(arg)
    if not prostoahyet then  
        memory.write(5499541, 12044272, 4, false)
        memory.write(8381985, 13213544, 4, false)
        prostoahyet = true
    end
    local dist = arg:match("(%d+)")
    dist = tonumber(dist)
    if type(dist) ~= 'number' or dist > 3600 or dist < 0 then
        msg('Используйте: '..goodcolor..'/'..config.additional.fdc..' [0-3600]', "bad")
    else
        config.additional.dist = dist
        if not isLauncherActive then
            memory.setfloat(12044272, config.additional.dist, false)
            inicfg.save(config, "zoopark")
            msg('Установлена дальность прорисовки: '..badcolor..''..config.additional.dist, "good")
        end
    end
end

function drawAvatar(dl, cx, cy, radius, nickname)
    dl:AddCircleFilled(imgui.ImVec2(cx, cy), radius, 0xFFF7D8D5, 32)
    dl:AddCircle(imgui.ImVec2(cx, cy), radius, 0xFFE8AEA8, 32, 1.5)
    local letter = string.upper(string.sub(nickname, 1, 1))
    dl:AddText(
        imgui.ImVec2(cx - 4.0, cy - 6.5),
        0xFFC8605A,
        letter
    )
end

function toggleSwitch(label, state)
    local on = state[0]
    local dl = imgui.GetWindowDrawList()
    local p = imgui.GetCursorScreenPos()
    local fh = imgui.GetFrameHeight()
    local tw, th = 36, 18
    local ts = imgui.CalcTextSize(label)
    local clicked = imgui.InvisibleButton('##tg' .. label, imgui.ImVec2(tw + 8 + ts.x, fh))
    local hov = imgui.IsItemHovered()
    local function col(r, g, b) return imgui.ColorConvertFloat4ToU32(imgui.ImVec4(r, g, b, 1)) end
    local track, border, knob
    local acc = config.theme.accent
    local ar, ag, ab = math.floor(acc / 65536) % 256 / 255, math.floor(acc / 256) % 256 / 255, acc % 256 / 255
    if on then
        local k = hov and 1.0 or 0.92
        track  = col(ar * k, ag * k, ab * k)
        border = col(ar * 0.75, ag * 0.75, ab * 0.75)
        knob   = col(1, 1, 1)
    else
        track  = hov and col(0.85, 0.90, 0.89) or col(0.83, 0.87, 0.86)
        border = col(0.78, 0.84, 0.83)
        knob   = col(1, 1, 1)
    end
    local ty = p.y + (fh - th) / 2
    dl:AddRectFilled(imgui.ImVec2(p.x, ty), imgui.ImVec2(p.x + tw, ty + th), track, th / 2)
    dl:AddRect(imgui.ImVec2(p.x, ty), imgui.ImVec2(p.x + tw, ty + th), border, th / 2)
    local kx = on and (p.x + tw - th / 2) or (p.x + th / 2)
    dl:AddCircleFilled(imgui.ImVec2(kx, ty + th / 2), th / 2 - 3, knob, 16)
    local textCol = imgui.ColorConvertFloat4ToU32(imgui.GetStyle().Colors[imgui.Col.Text])
    dl:AddText(imgui.ImVec2(p.x + tw + 8, p.y + (fh - ts.y) / 2), textCol, label)
    return clicked
end

function tabSeparator(gapBelow)
    imgui.Dummy(imgui.ImVec2(0, 0))
    imgui.Separator()
    if gapBelow then imgui.Dummy(imgui.ImVec2(0, 10)) end
end

function switchButton(label, config_table, config_key)
    imgui.SetCursorPosX(5)
    if toggleSwitch(u8(label), imgui.new.bool(config_table[config_key])) then
        config_table[config_key] = not config_table[config_key]
    end
end

function tabButton(label, id, width)
    local is_active = (active_tab == id)
    imgui.SetCursorPosX(3)

    imgui.PushStyleColor(imgui.Col.Button, is_active and argbToVec4(0xFF000000 + config.theme.accent)
        or imgui.ImVec4(0.05, 0.05, 0.05, 0.00))

    if materialButton(label, imgui.ImVec2(width, 38)) then
        active_tab = id
    end

    imgui.PopStyleColor()
end

function materialButton(label, size)
    imgui.PushStyleColor(imgui.Col.ButtonHovered, argbToVec4(config.theme.ButtonBorder))
    local result = ia.MaterialButton(label, size)
    imgui.PopStyleColor()
    return result
end

MARKER_SIZE = 52

function resPath(name)
    return getWorkingDirectory() .. '\\resource\\zoopark\\' .. name
end

function loadResTexture(name)
    local path = resPath(name)
    if not doesFileExist(path) then
        sampfuncsLog('[zoopark] Не найден файл: ' .. path)
        return nil
    end
    return renderLoadTextureFromFile(path)
end

function initResources()
    loadCustomFonts()
    textures.map    = loadResTexture(doesFileExist(resPath('map_round.png')) and 'map_round.png' or 'map.png')
    
    renderTimeFont  = renderCreateFont(config.additional.timeFont, config.additional.timeSize, config.additional.timeStyle)
    updateAnotherFont()
    updatePlusChatFont()
end

function updateTimeFont()
    if renderTimeFont then renderReleaseFont(renderTimeFont) end
    renderTimeFont = renderCreateFont(config.additional.timeFont, math.max(1, config.additional.timeSize), config.additional.timeStyle)
end

function updateAnotherFont()
    if renderAnotherFont then renderReleaseFont(renderAnotherFont) end
    renderAnotherFont = renderCreateFont(config.additional.anotherFont, math.max(1, config.additional.anotherSize), config.additional.anotherStyle)
end

function updatePlusChatFont()
    if plusChatFont then renderReleaseFont(plusChatFont) end
    plusChatFont = renderCreateFont(config.pluschat.font, config.pluschat.size, config.pluschat.style)
end

pcall(ffi.cdef, 'void* GetForegroundWindow(void);')
pcall(ffi.cdef, 'unsigned long GetWindowThreadProcessId(void* hWnd, unsigned long* lpdwProcessId);')
pcall(ffi.cdef, 'unsigned long GetCurrentProcessId(void);')

local para = {
    TITLE = 'Меню транспорта',
    KEY = 'парашютом',
    arrived = false,
    fireOnArrive = false,
    pendingId = nil,
    knownId = nil,
    cooldownUntil = 0,
    ignoreUntil = 0,
}

function para.getPing()
    local ok, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if ok then return sampGetPlayerPing(id) end
    return 100
end

function para.isDriver()
    if not isCharInAnyCar(PLAYER_PED) then return false end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    return getDriverOfCar(car) == PLAYER_PED
end

function para.canWork()
    if not para.isDriver() then return false end
    if not isPlayerInWorld(getActiveInterior()) then return false end
    return true
end

function para.gameFocused()
    local ok, res = pcall(function()
        local pid = ffi.new('unsigned long[1]')
        ffi.C.GetWindowThreadProcessId(ffi.C.GetForegroundWindow(), pid)
        return pid[0] == ffi.C.GetCurrentProcessId()
    end)
    if not ok then return true end
    return res
end

function para.pressTwo()
    setVirtualKeyDown(vkeys.VK_2, true)
    wait(30)
    setVirtualKeyDown(vkeys.VK_2, false)
end

function para.arm()
    para.arrived = false
    local startTime = os.clock()
    while config.additional.para and not para.arrived and os.clock() - startTime < 2.5
          and para.canWork() and para.gameFocused()
          and not sampIsChatInputActive() and not sampIsCursorActive() and not sampIsDialogActive() do
        para.pressTwo()
        local gap = para.getPing() + 80
        local t = os.clock()
        while config.additional.para and not para.arrived and (os.clock() - t) * 1000 < gap do
            wait(0)
        end
    end
    if not para.arrived then
        if os.clock() - startTime >= 2.5 then
            para.needArm = false
        end
        para.cooldownUntil = os.clock() + 2
        para.fireOnArrive = false
    end
end

function para.loop()
    local was = config.additional.para and true or false
    local wasDriving = false
    para.needArm = false
    while true do
        wait(100)
        local on = config.additional.para and true or false
        local driving = para.canWork()
        if driving and not wasDriving then para.needArm = true end
        if not driving then para.needArm = false end
        wasDriving = driving
        if on ~= was then
            was = on
            if on and driving then para.needArm = true end
            para.fireOnArrive = false
            para.cooldownUntil = 0
            para.ignoreUntil = 0
            if not on and para.pendingId then
                sampSendDialogResponse(para.pendingId, 0, -1, '')
                para.pendingId = nil
            end
        end
        if not para.canWork() then
            if para.pendingId then
                sampSendDialogResponse(para.pendingId, 0, -1, '')
            end
            para.pendingId = nil
            para.fireOnArrive = false
        elseif on
           and para.needArm
           and not para.pendingId
           and os.clock() > para.cooldownUntil
           and os.clock() > para.ignoreUntil
           and para.gameFocused()
           and not sampIsCursorActive()
           and not sampIsDialogActive()
           and not sampIsChatInputActive() then
            para.arm()
        end
    end
end

function para.fire()
    if config.additional.para
       and para.canWork()
       and not sampIsCursorActive()
       and not sampIsChatInputActive()
       and not sampIsDialogActive() then
        if para.pendingId then
            sampSendDialogResponse(para.pendingId, 1, 0, '')
            para.pendingId = nil
            para.ignoreUntil = os.clock() + (para.getPing() * 2 + 150) / 1000
            para.needArm = true
        else
            para.needArm = true
            para.fireOnArrive = true
            para.cooldownUntil = 0
            para.ignoreUntil = 0
        end
    end
end

function para.onDialog(id, style, title, text)
    if not config.additional.para then return false end
    if not para.canWork() then
        para.pendingId = nil
        para.fireOnArrive = false
        return false
    end
    local match = (para.knownId and id == para.knownId)
        or title:find(para.TITLE, 1, true)
        or text:find(para.KEY, 1, true)
    if not match then
        para.pendingId = nil
        return false
    end
    para.knownId = id
    para.arrived = true
    if para.fireOnArrive then
        para.fireOnArrive = false
        sampSendDialogResponse(id, 1, 0, '')
        para.ignoreUntil = os.clock() + (para.getPing() * 2 + 150) / 1000
    else
        para.pendingId = id
    end
    return true
end

function initHotkeys()
    trainbuff = hotkey.RegisterHotKey('trainbuff', false, decodeJson(config.additional.captrainkey), function()
        lua_thread.create(function()
            if isPlayerActive() then
                if config.additional.captrain then
                    wait(config.additional.customizeddelay and math.random() * (340 - 40) + 40 or 34)
                    showCaptcha()
                end
            end
        end)
    end)
    wplinebuff = hotkey.RegisterHotKey('wplinebuff', false, decodeJson(config.additional.wplinekey), function()
        if config.additional.wpline and isPlayerActive() then toggleWp() end
    end)
    fastmapbuff  = hotkey.RegisterHotKey('fastmapbuff',  false, decodeJson(config.additional.fastmapkey),  function() end)
    quickmapbuff = hotkey.RegisterHotKey('quickmapbuff', false, decodeJson(config.additional.quickmapkey), function() end)
    domkratbuff  = hotkey.RegisterHotKey('domkratbuff',  false, decodeJson(config.additional.domkratkey), function()
        if config.additional.domkrat and not sampIsCursorActive() and isPlayerPlaying(PLAYER_PED) and isCharInAnyCar(PLAYER_PED) then
            sampSendChat('/domkrat')
        end
    end)
    adrenalinebuff = hotkey.RegisterHotKey('adrenalinebuff', false, decodeJson(config.additional.adrenalinekey), function()
        if config.additional.adrenaline and not sampIsCursorActive() and isPlayerPlaying(PLAYER_PED) and not isCharInAnyCar(PLAYER_PED) then
            sampSendChat('/adrenaline')
        end
    end)
    limitbuff = hotkey.RegisterHotKey('limitbuff', false, decodeJson(config.additional.limitkey), function()
        if config.additional.limit and not sampIsCursorActive() and isPlayerPlaying(PLAYER_PED) and isCharInAnyCar(PLAYER_PED) then
            lua_thread.create(function()
                sampSendChat('/limit 30')
                wait(100)
                sampSendChat('/limit 0') 
            end)
        end
    end)
    sportbuff = hotkey.RegisterHotKey('sportbuff', false, decodeJson(config.additional.sportkey), function()
        if config.additional.sport and not sampIsCursorActive() and isPlayerPlaying(PLAYER_PED) and isCharInAnyCar(PLAYER_PED) then
            sampSendChat("/style")
        end
    end)
    sbivbuff = hotkey.RegisterHotKey('sbivbuff', false, decodeJson(config.additional.sbivkey), function()
        if config.additional.sbiv and not sampIsCursorActive() and isPlayerPlaying(PLAYER_PED) and not isCharInAnyCar(PLAYER_PED) then
            sampSendChat("/piss")
        end
    end)
    para.hk = hotkey.RegisterHotKey('parabuff', false, decodeJson(config.additional.parakey or '[81]'), function()
        para.fire()
    end)
    fogdistbuff = hotkey.RegisterHotKey('fogdistbuff', false, decodeJson(config.additional.fdkey), function()
        if config.additional.fd and isLauncherActive and isPlayerActive() then
            fogdistOn = not fogdistOn
            local command = fogdistOn and ('/fogdist ' .. config.additional.fdvalue) or '/fogdist'
            if sampProcessChatInput then sampProcessChatInput(command) else sampSendChat(command) end
        end
    end)
    hotkey.Text.NoKey = u8'Пусто'
    hotkey.Text.WaitForKey = u8'Ждем клавишу...'
end

function unregisterHotkeys()
    hotkey.unRegisterHotKey(trainbuff)
    hotkey.unRegisterHotKey(wplinebuff)
    hotkey.unRegisterHotKey(fastmapbuff)
    hotkey.unRegisterHotKey(quickmapbuff)
    hotkey.unRegisterHotKey(domkratbuff)
    hotkey.unRegisterHotKey(adrenalinebuff)
    hotkey.unRegisterHotKey(limitbuff)
    hotkey.unRegisterHotKey(sportbuff)
    hotkey.unRegisterHotKey(sbivbuff)
    hotkey.unRegisterHotKey(para.hk)
    hotkey.unRegisterHotKey(fogdistbuff)
end

function tickCarDoors()
    if not (isCharInAnyCar(PLAYER_PED) and not isCharOnAnyBike(PLAYER_PED)
        and not isCharInAnyHeli(PLAYER_PED) and not isCharInAnyTrain(PLAYER_PED)
        and not isCharInAnyBoat(PLAYER_PED)) then return end

    local veh = storeCarCharIsInNoSave(PLAYER_PED)
    if checkCarParts(getCarModel(veh)) then
        if config.additional.popcardoors then
            popCarDoor(veh, 2) popCarDoor(veh, 3)
        else
            fixCarDoor(veh, 2) fixCarDoor(veh, 3)
        end
    end
end

function getFirstKey(keyJson)
    local key = decodeJson(keyJson)
    local vk = type(key) == 'table' and key[1] or key
    return (vk and vk > 0) and vk or nil
end

function capFilterActive()
    if not (config.additional.capLimit or config.additional.capDigits) then return false end
    if not sampIsDialogActive() then return false end
    local ok, caption = pcall(sampGetDialogCaption)
    if not ok or type(caption) ~= 'string' then return false end
    return caption:find('Проверка на робота', 1, true) ~= nil
end

function isPlayerActive()
    return not sampIsCursorActive()
        and isPlayerPlaying(playerHandle)
        and not sampIsChatInputActive()
        and not sampIsDialogActive()
        and not isPauseMenuActive()
end

function tickQuickmap()
    if not config.additional.quickmap then return end
    local vk = getFirstKey(config.additional.quickmapkey)
    if not vk or not isPlayerActive() or not isKeyDown(vk) then return end

    if not isLauncherActive then
        local menuPtr = 0x00BA6748
        writeMemory(menuPtr + 0x33,  1, 1, false)
        wait(0)
        writeMemory(menuPtr + 0x15C, 1, 1, false)
        writeMemory(menuPtr + 0x15D, 1, 5, false)
        writeMemory(menuPtr + 0x64,  4, representFloatAsInt(300.0), false)
        while isKeyDown(vk) do wait(50) end
        writeMemory(menuPtr + 0x32,  1, 1, false)
    else
        return
    end
end

function tickFastmap()
    if not config.additional.fastmap then
        map_render = false
        fastmapShown = false
        fastmapEdit = false
        return
    end
    if fastmapEdit then
        map_render = true
        showCursor(true)
        if isKeyJustPressed(vkeys.VK_LBUTTON) or isKeyJustPressed(vkeys.VK_RBUTTON) then
            local x, y, size = getMapSize()
            config.additional.fastmapX, config.additional.fastmapY, config.additional.fastmapSize = x, y, size
            fastmapEdit = false
            showCursor(false)
            inicfg.save(config, "zoopark")
            msg("Положение и размер карты сохранены", "good")
        elseif isKeyJustPressed(vkeys.VK_ESCAPE) then
            fastmapEdit = false
            showCursor(false)
            msg("Изменение карты отменено", "bad")
        end
        return
    end
    local vk = getFirstKey(config.additional.fastmapkey)
    if config.additional.fastmapToggle then
        if vk and isPlayerActive() and isKeyJustPressed(vk) then fastmapShown = not fastmapShown end
        map_render = fastmapShown or false
    else
        fastmapShown = false
        map_render = vk and isPlayerActive() and isKeyDown(vk) or false
    end
end

function tickServerTime()
    if not config.additional.servertime then return end
    local date_table = os.date("*t", getTime)
    local ms         = tonumber(string.sub(tostring(math.ceil(socket.gettime() * 1000)), -3))
    local renderTime = os.date("%H:%M:%S", getTime)
    local renderSecondsTime = string.format("%02d:%02d:%02d{%s}:%03d",
        date_table.hour, date_table.min, date_table.sec, config.additional.timeColor, ms)

    local text = config.additional.showseconds and renderSecondsTime or renderTime

    if changePos then
        showCursor(true)
        local cX, cY = getCursorPos()
        renderFontDrawText(renderTimeFont, text, cX, cY, 0xFFFFFFFF, false)
        if isKeyJustPressed(vkeys.VK_LBUTTON) or isKeyJustPressed(vkeys.VK_RBUTTON) then
            config.additional.timeX, config.additional.timeY = cX, cY
            changePos = false
            msg("Расположение времени сохранено", "good")
            showCursor(false)
        end
    else
        renderFontDrawText(renderTimeFont, text, config.additional.timeX, config.additional.timeY,
            tonumber("0xFF" .. config.additional.timeColor), false)
    end
end

function tickAnotherTime()
    if fontsDirty then
        fontsDirty = false
        updateTimeFont()
        updateAnotherFont()
    end
    if sampTextdrawIsExists(223) then sampTextdrawDelete(223) end
    if not config.additional.anothertime or not renderAnotherFont then return end

    local date_table = os.date("*t", getTime)
    local ms         = tonumber(string.sub(tostring(math.ceil(socket.gettime() * 1000)), -3))
    local text       = config.additional.anotherSeconds
        and string.format("%02d:%02d:%02d:%03d", date_table.hour, date_table.min, date_table.sec, ms)
        or os.date("%H:%M:%S", getTime)
    local color = tonumber("0xFF" .. config.additional.servertimeColor) or 0xFFFFFFFF

    if changeAnotherPos then
        showCursor(true)
        local cX, cY = getCursorPos()
        renderFontDrawText(renderAnotherFont, text, cX, cY, color, false)
        if isKeyJustPressed(vkeys.VK_LBUTTON) or isKeyJustPressed(vkeys.VK_RBUTTON) then
            config.additional.anotherX, config.additional.anotherY = cX, cY
            changeAnotherPos = false
            inicfg.save(config, "zoopark")
            msg("Расположение серверного времени сохранено", "good")
            showCursor(false)
        elseif isKeyJustPressed(vkeys.VK_ESCAPE) then
            changeAnotherPos = false
            msg("Изменение расположения отменено", "bad")
            showCursor(false)
        end
    else
        renderFontDrawText(renderAnotherFont, text, config.additional.anotherX, config.additional.anotherY, color, false)
    end
end

function tickPlusChat()
    if not config.pluschat.pluschat or not plusChatFont then return end
    if #renderMessages > config.pluschat.lines then
        table.remove(renderMessages, 1)
    end

    local x, y = config.pluschat.x, config.pluschat.y
    local messages = renderMessages
    if plusChatChangePos then
        showCursor(true)
        x, y = getCursorPos()
        if #messages == 0 then messages = {{0xFFFFFF, 'Здесь будет плюс-чат', os.time()}} end
        if isKeyJustPressed(vkeys.VK_LBUTTON) then
            config.pluschat.x, config.pluschat.y = x, y
            plusChatChangePos = false
            inicfg.save(config, "zoopark")
            msg("Расположение плюс-чата сохранено", "good")
            showCursor(false)
        end
    end

    for k, v in ipairs(messages) do
        if k > config.pluschat.lines then break end
        local text = config.pluschat.timestamp and os.date("[%H:%M:%S] ", v[3]) .. v[2] or v[2]
        renderFontDrawText(plusChatFont, text, x, y, bit.bor(v[1], 0xFF000000))
        y = y + renderGetFontDrawHeight(plusChatFont) + 2
    end
end

function tickCaptcha()
    local result, button, _, input = sampHasDialogRespond(trainingDlgId)
    if not result then return end
    time2 = string.format("%.3f", os.clock() - captime)
    if button == 255 then
        button, input = trButt, trInput
    end

    if button == 1 then
        if input == captcha then
            config.captcha.vcode = config.captcha.vcode + 1
            if config.main.newtimer then
                printStyledString('~g~' .. time2 .. ' sec!', 1000, 7)
            else
                msg(string.format('{ffffff}Верный код! [%.3f]', time2), "good")
            end
            if os.clock() - captime < config.captcha.record or config.captcha.record == 0 then
                config.captcha.record = floorStep(os.clock() - captime, 0.001)
            end
        else
            config.captcha.ncode = config.captcha.ncode + 1
            if config.main.newtimer then
                printStyledString('~r~' .. time2 .. ' sec!', 1000, 7)
            else
                msg(string.format('{ffffff}Неверный код! [%.3f] (' .. captcha .. '|' .. input .. ')', time2), "bad")
            end
        end
    end

    trButt, trInput = 0, ''
    removeTextdraws()
end

function tickCaptchaTest()
    local result, button, _, input = sampHasDialogRespond(testDlgId)
    if not result then return end
    local elapsed = captime and (os.clock() - captime) or 0
    if button == 255 then
        button, input = testButt, testInput
    end
    if button == 1 then
        if input == captcha then
            msg(string.format('{ffffff}Тест: верный код! [%.3f]', elapsed), "good")
        else
            msg(string.format('{ffffff}Тест: неверный код! [%.3f] (' .. captcha .. '|' .. input .. ')', elapsed), "bad")
        end
    end
    testButt, testInput = 0, ''
    removeTextdraws()
end

function show_arz_notify(type, title, text, time)
    local function escape_js(s)
        return s:gsub("\\", "\\\\"):gsub('"', '\\"')
    end
    local safe_type = escape_js(type)
    local safe_title = escape_js(title)
    local safe_text = escape_js(text)
    local safe_time = tostring(time)
    local str = ('window.executeEvent("event.notify.initialize", "[\\"%s\\", \\"%s\\", \\"%s\\", \\"%s\\"]");'):format(safe_type, safe_title, safe_text, safe_time)
    visualCEF(str, true)
end
function visualCEF(str, is_encoded)
    local bs = raknetNewBitStream()
    raknetBitStreamWriteInt8(bs, 17)
    raknetBitStreamWriteInt32(bs, 0)
    raknetBitStreamWriteInt16(bs, #str)
    raknetBitStreamWriteInt8(bs, is_encoded and 1 or 0)
    if is_encoded then
        raknetBitStreamEncodeString(bs, str)
    else
        raknetBitStreamWriteString(bs, str)
    end
    raknetEmulPacketReceiveBitStream(220, bs)
    raknetDeleteBitStream(bs)
end

function imgui.Link(link, text)
    text = text or link
    local tSize = imgui.CalcTextSize(text)
    local p = imgui.GetCursorScreenPos()
    local DL = imgui.GetWindowDrawList()
    local col = { 0xFFFF7700, 0xFFFF9900 }
    if imgui.InvisibleButton("##" .. link, tSize) then os.execute("explorer " .. link) end
    local color = imgui.IsItemHovered() and col[1] or col[2]
    DL:AddText(p, color, text)
    DL:AddLine(imgui.ImVec2(p.x, p.y + tSize.y), imgui.ImVec2(p.x + tSize.x, p.y + tSize.y), color)
end

function imgui.Theme()
    imgui.SwitchContext()
    local style = imgui.GetStyle()
    local colors = style.Colors
    imgui.GetStyle().WindowPadding = imgui.ImVec2(5, 5)
    imgui.GetStyle().FramePadding = imgui.ImVec2(5, 5)
    imgui.GetStyle().ItemSpacing = imgui.ImVec2(5, 8)
    imgui.GetStyle().ItemInnerSpacing = imgui.ImVec2(2, 2)
    imgui.GetStyle().TouchExtraPadding = imgui.ImVec2(0, 0)
    imgui.GetStyle().IndentSpacing = 0
    imgui.GetStyle().ScrollbarSize = 10
    imgui.GetStyle().GrabMinSize = 10

    imgui.GetStyle().WindowBorderSize = 1
    imgui.GetStyle().ChildBorderSize = 1
    imgui.GetStyle().PopupBorderSize = 1
    imgui.GetStyle().FrameBorderSize = 1
    imgui.GetStyle().TabBorderSize = 1

    imgui.GetStyle().WindowRounding = 5
    imgui.GetStyle().ChildRounding = 0
    imgui.GetStyle().FrameRounding = 8
    imgui.GetStyle().PopupRounding = 5
    imgui.GetStyle().ScrollbarRounding = 5
    imgui.GetStyle().GrabRounding = 8
    imgui.GetStyle().TabRounding = 8

    imgui.GetStyle().WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
    imgui.GetStyle().SelectableTextAlign = imgui.ImVec2(0.5, 0.5)
    
    applyTheme()
end

function applyTheme()
    local colors = imgui.GetStyle().Colors
    for _, e in ipairs(themeColors) do
        if not e.custom then colors[imgui.Col[e.key]] = argbToVec4(config.theme[e.key]) end
    end

    for i = 1, 64 do
        local name, pools = debug.getupvalue(ia.MaterialButton, i)
        if name == nil then break end
        if name == 'AI_MATERIAL' then
            for _, pool in pairs(pools) do pool.hovered.color = argbToVec4(config.theme.ButtonBorder) end
            break
        end
    end
end

local renderWindow = new.bool()

imgui.OnInitialize(function()
    local glyph_ranges = imgui.GetIO().Fonts:GetGlyphRangesCyrillic()
    imgui.GetIO().Fonts:Clear()

    local function mergeIcons(size)
        local cfg = imgui.ImFontConfig()
        cfg.MergeMode = true
        cfg.PixelSnapH = true
        imgui.GetIO().Fonts:AddFontFromMemoryCompressedBase85TTF(
            faicons.get_font_data_base85('solid'), size, cfg, iconRanges)
    end

    iconRanges = imgui.new.ImWchar[3](faicons.min_range, faicons.max_range, 0)

    imgui.GetIO().Fonts:AddFontFromFileTTF(resPath('default.ttf'), 14.0, nil, glyph_ranges)
    mergeIcons(14)
    font_small = imgui.GetIO().Fonts:AddFontFromFileTTF(resPath('default.ttf'), 12.0, nil, glyph_ranges)
    mergeIcons(12)
    font_title = imgui.GetIO().Fonts:AddFontFromFileTTF(resPath('bold.ttf'), 19.0, nil, glyph_ranges)
    mergeIcons(19)

    imgui.GetIO().IniFilename = nil
    imgui.Theme()
end)

local taxServers = {
    { name = 'Phoenix',     house = 1000, biz = 2500 },
    { name = 'Tucson',      house = 1000, biz = 2000 },
    { name = 'Scottdale',   house = 1000, biz = 1500 },
    { name = 'Chandler',    house = 500,  biz = 1500 },
    { name = 'Brainburg',   house = 1000, biz = 2000 },
    { name = 'Saint-Rose',  house = 1000, biz = 2500 },
    { name = 'Mesa',        house = 1000, biz = 2000 },
    { name = 'Red-Rock',    house = 1000, biz = 2400 },
    { name = 'Yuma',        house = 500,  biz = 1300 },
    { name = 'Surprise',    house = 1000, biz = 2000 },
    { name = 'Prescott',    house = 800,  biz = 2000 },
    { name = 'Glendale',    house = 1000, biz = 2300 },
    { name = 'Kingman',     house = 1000, biz = 2500 },
    { name = 'Winslow',     house = 500,  biz = 3500 },
    { name = 'Payson',      house = 619,  biz = 1489 },
    { name = 'Gilbert',     house = 1000, biz = 2700 },
    { name = 'Show-Low',    house = 619,  biz = 1489 },
    { name = 'Casa-Grande', house = 1000, biz = 2500 },
    { name = 'Page',        house = 1000, biz = 2000 },
    { name = 'Sun-City',    house = 700,  biz = 1350 },
    { name = 'Queen-Creek', house = 1000, biz = 2000 },
    { name = 'Sedona',      house = 1000, biz = 1500 },
    { name = 'Holiday',     house = 1000, biz = 2000 },
    { name = 'Wednesday',   house = 1000, biz = 2500 },
    { name = 'Yava',        house = 650,  biz = 1300 },
    { name = 'Faraway',     house = 750,  biz = 1250 },
    { name = 'Bumble Bee',  house = 900,  biz = 1300 },
    { name = 'Christmas',   house = 500,  biz = 1000 },
    { name = 'Mirage',      house = 1000, biz = 2000 },
    { name = 'Love',        house = 1000, biz = 2000 },
    { name = 'Drake',       house = 1000, biz = 1500 },
    { name = 'Space',       house = 1000, biz = 3000 },
    { name = 'Home',        house = 1000, biz = 800 },
}
local TAX_LIMIT = { 104000, 250000 }

local taxSrv  = nil
local taxProp = 1
local taxIns  = true
local taxD    = new.int(0)
local taxH    = new.int(0)

local function taxNorm(s) return (tostring(s):lower():gsub('[^%w]', '')) end

local function taxDetectServer()
    local idx = currentServerIndex()
    local want = idx and taxNorm(arizonaServers[idx].name) or taxNorm(parseServer())
    for i, s in ipairs(taxServers) do
        if taxNorm(s.name) == want then return i end
    end
end

local function taxFmt(n)
    local s = tostring(math.floor(n + 0.5))
    local r = s:reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (r:gsub('^ ', ''))
end

local function taxDur(h)
    if h >= 24 then
        return string.format('%d д %d ч (%d ч)', math.floor(h / 24), h % 24, h)
    end
    return string.format('%d ч', h)
end

function drawTaxTab()
    if not taxSrv then taxSrv = taxDetectServer() or 1 end

    imgui.SetCursorPosX(5)
    imgui.Text(u8'Калькулятор налога')
    imgui.Separator()
    imgui.Dummy(imgui.ImVec2(0, 3))

    imgui.SetCursorPosX(5)
    imgui.Text(u8'Сервер:')
    imgui.SameLine()
    imgui.PushItemWidth(150)
    if imgui.BeginCombo('##taxsrv', taxServers[taxSrv].name) then
        for i, s in ipairs(taxServers) do
            if imgui.Selectable(s.name .. '##tx' .. i, i == taxSrv) then taxSrv = i end
        end
        imgui.EndCombo()
    end
    imgui.PopItemWidth()
    imgui.SameLine()
    if imgui.Button(u8'Авто##taxauto') then taxSrv = taxDetectServer() or taxSrv end

    imgui.SetCursorPosX(5)
    if imgui.RadioButtonBool(u8'Дом##taxprop', taxProp == 1) then taxProp = 1 end
    imgui.SameLine()
    if imgui.RadioButtonBool(u8'Бизнес##taxprop', taxProp == 2) then taxProp = 2 end

    imgui.SetCursorPosX(5)
    if imgui.RadioButtonBool(u8'Со страховкой##taxins', taxIns) then taxIns = true end
    imgui.SameLine()
    if imgui.RadioButtonBool(u8'Без страховки##taxins', not taxIns) then taxIns = false end


    imgui.Separator()
    imgui.Dummy(imgui.ImVec2(0, 2))

    local S     = taxServers[taxSrv]
    local base  = (taxProp == 1) and S.house or S.biz
    local rate  = taxIns and base or base * 2
    local limit = TAX_LIMIT[taxProp]
    local total = math.ceil(limit / rate - 0.000001)
    local ago   = 0
    local left  = total - ago
    local thing = (taxProp == 1) and 'дом' or 'бизнес'

    local nowT = os.date('*t')
    nowT.min, nowT.sec = 0, 0
    local hourStart = os.time(nowT)

    imgui.SetCursorPosX(5)
    imgui.Text(u8(string.format('Налог: %s $/ч, лимит %s $', taxFmt(rate), taxFmt(limit))))
    imgui.Dummy(imgui.ImVec2(0, 3))

    imgui.SetCursorPosX(5)
    if left >= 1 then
        local ts = hourStart + left * 3600
        imgui.TextColored(imgui.ImVec4(0.10, 0.55, 0.30, 1), u8(string.format('Значит %s упадёт через %s', thing, taxDur(left))))
        imgui.SetCursorPosX(5)
        imgui.Text(u8(os.date('Дата: %d.%m.%Y, время: %H:%M', ts)))
    else
        local ts = hourStart + left * 3600
        local txt = 'Уже должен был слететь'
        if left < 0 then txt = txt .. ' ' .. taxDur(-left) .. ' назад' end
        imgui.TextColored(imgui.ImVec4(0.80, 0.20, 0.25, 1), u8(txt))
        imgui.SetCursorPosX(5)
        imgui.Text(u8(os.date('Это было: %d.%m.%Y, %H:%M', ts)))
    end
end

local newFrame = imgui.OnFrame(
    function() return renderWindow[0] end,
    function(player)
        imgui.SetNextWindowPos(imgui.ImVec2(posX, posY), imgui.Cond.FirstUseEver, imgui.ImVec2(1, 1))
        imgui.SetNextWindowSize(imgui.ImVec2(520, 410), imgui.Cond.Always)
        imgui.Begin('##main', renderWindow, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)
            local dl      = imgui.GetWindowDrawList()
            imgui.BeginChild('##sidebar', imgui.ImVec2(190, -1), false)

            imgui.SetCursorPos(imgui.ImVec2(14, 14))
            imgui.PushFont(font_title)
            imgui.Text(ownname)
            imgui.PopFont()

            imgui.SetCursorPos(imgui.ImVec2(14, 32))
            imgui.Text(u8('v' .. version))
            imgui.SetCursorPosY(58)
            imgui.Separator()
            imgui.Dummy(imgui.ImVec2(0, 15))

            tabButton(u8'  Работа с капчей',       1, 180)
            tabButton(u8'  Визуальные скрипты', 2, 180)
            tabButton(u8'  Помощь в ловле',        3, 180)
            tabButton(u8'  Налоги',                   5, 180)
            tabButton(u8'  Настройки',                4, 180)

            imgui.SetCursorPosY(imgui.GetWindowHeight() - 56)
            imgui.Separator()

            imgui.SetCursorPosY(imgui.GetWindowHeight() - 40)
            drawAvatar(dl, imgui.GetCursorScreenPos().x + 20, imgui.GetCursorScreenPos().y + 14, 14, nickname)

            imgui.SetCursorPos(imgui.ImVec2(43, imgui.GetWindowHeight() - 42))
            imgui.PushFont(font_title)
            imgui.Text(u8(nickname))
            imgui.PopFont()

            imgui.SetCursorPos(imgui.ImVec2(43, imgui.GetWindowHeight() - 26))
            imgui.PushFont(font_small)
            imgui.Text(u8(server_city .. ' · ' .. date_str))
            imgui.PopFont()

        imgui.EndChild()

        dl:AddLine(
            imgui.ImVec2(imgui.GetWindowPos().x + 195, imgui.GetWindowPos().y + 24),
            imgui.ImVec2(imgui.GetWindowPos().x + 195, imgui.GetWindowPos().y + imgui.GetWindowHeight() - 1),
            imgui.ColorConvertFloat4ToU32(argbToVec4(config.theme.SidebarLine)), 1.0
        )

        imgui.SameLine()
        imgui.SetCursorPosX(200)
        imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0, 0, 0, 0))
        imgui.BeginChild('##content', imgui.ImVec2(-1, -1), false)
        imgui.Dummy(imgui.ImVec2(0, 5))
            if active_tab == 1 then
                SEP_FISRT_COLUMN = 200
                imgui.Separator()
                imgui.Dummy(imgui.ImVec2(0, 5))
                switchButton('Таймер ввода капчи', config.main, 'timer')
                if not isLauncherActive then switchButton('Таймер на экране', config.main, 'newtimer') end
                switchButton('Время ввода в строке покупки', config.main, 'jt')
                tabSeparator(true)
                switchButton('Центрирование капчи', config.main, 'kapcheb')
                if config.main.kapcheb then
                    SEP_FISRT_COLUMN = SEP_FISRT_COLUMN + 30
                    imgui.PushItemWidth(100)
                    imgui.SetCursorPosX(5)
                    if imgui.InputInt('##kapchebX', kapchebbX, 10, 0) then
                        config.main.kapchebX = tonumber(kapchebbX[0])
                        inicfg.save(config, "zoopark")
                    end
                    imgui.SameLine()
                    if imgui.InputInt('##kapchebY', kapchebbY, 10, 0) then
                        config.main.kapchebY = tonumber(kapchebbY[0])
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                end
                ia.Hint('##kapcheb', u8'При появлении капчи, она будет выставляться точно по центру', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                switchButton('Тренировка капчи', config.additional, 'captrain')
                if config.additional.captrain then
                    imgui.SameLine()
                    if imgui.Button(faicons('gear')) then captchaSettings = true end
                end
                tabSeparator(false)
            elseif active_tab == 2 then
                SEP_SECOND_COLUMN = 190
                imgui.Separator()
                imgui.Dummy(imgui.ImVec2(0, 5))
                switchButton('Анти баттл-пас', config.additional, 'antibattlepass')
                ia.Hint('##antibp', u8'Не открывает баттл-пас при нажатии на B', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                switchButton('Анти /wbook', config.additional, 'antiwbook')
                ia.Hint('##antiwb', u8'Не открывает меню организации при нажатии на M, команда всё ещё работает', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                switchButton('Плюс-чат', config.pluschat, 'pluschat')
                ia.Hint('##pluschat', u8'При активации, строка о том, что пришел пейдей выводится на экран', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                if config.pluschat.pluschat then
                    imgui.SameLine()
                    if imgui.Button(faicons('gear') .. '##pluschatgear') then plusChatSettings = true end
                end
                SEP_SECOND_COLUMN = SEP_SECOND_COLUMN + 30
                switchButton('Server time', config.additional, 'anothertime')
                ia.Hint('##servertime', u8'Второе время на экране со своим шрифтом, цветом и позицией', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                if config.additional.anothertime then
                    imgui.SameLine()
                    if imgui.Button(faicons('gears')) then anotherSettings = true end
                end
                switchButton('Fams', config.additional, 'fams')
                ia.Hint('##fams', u8'Настройки семейного транспорта', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                if config.additional.fams then
                    imgui.SameLine()
                    if imgui.Button(faicons('gear') .. '##famsgear') then famSettings = true end
                end
                tabSeparator(false)
            elseif active_tab == 3 then
                SEP_THIRD_COLUMN = 332
                imgui.Separator()
                imgui.Dummy(imgui.ImVec2(0, 5))
                switchButton('Спиливание передний дверей', config.additional, 'popcardoors') 
                ia.Hint('##kpkgobombmyhouse', u8'При активации, у транспорта в который вы сядете спилятся двери', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                switchButton('Авто-выкидывание из транспорта', config.additional, 'carejector')
                ia.Hint('##autoejector', u8'При активации, будет выкидывать всех, кто сел в машину', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                if config.additional.carejector then
                    imgui.SameLine()
                    if imgui.Button(faicons('gear') .. '##ejectgear') then ejectSettings = true end
                end
                if not isLauncherActive then
                        switchButton('Быстрое открытие карты', config.additional, 'quickmap')
                        ia.Hint('##quickmap', u8'При зажатии заданной клавиши, у вас откроется мапа', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                        if config.additional.quickmap then
                            imgui.SameLine()
                            if quickmapbuff:ShowHotKey() then 
                                config.additional.quickmapkey = encodeJson(quickmapbuff:GetHotKey()) 
                                inicfg.save(config, "zoopark")
                            end
                        end
                end
                    switchButton('Фаст-мап', config.additional, 'fastmap')
                    ia.Hint('##fastmap', u8'При активации, при зажатии назначенной клавиши будет рендерится карта', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if config.additional.fastmap then
                        imgui.SameLine()
                        if fastmapbuff:ShowHotKey() then 
                            config.additional.fastmapkey = encodeJson(fastmapbuff:GetHotKey()) 
                            inicfg.save(config, "zoopark")
                        end
                        imgui.SameLine()
                        if imgui.Button(faicons('gear') .. '##fastmapgear') then fastmapSettings = true end
                    end
                    switchButton('Трейсер до метки', config.additional, 'wpline')
                    ia.Hint('##wplinehaha', u8'Бинд ставит метку на вашу позицию, повторное нажатие убирает её', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if config.additional.wpline then
                        imgui.SameLine()
                        if wplinebuff:ShowHotKey() then 
                            config.additional.wplinekey = encodeJson(wplinebuff:GetHotKey()) 
                            inicfg.save(config, "zoopark")
                        end
                        imgui.SameLine()
                        if imgui.Button(faicons('gear') .. '##wpgear') then wpSettings = true end
                    end
                tabSeparator(true)
                switchButton('Хот-кей на домкрат', config.additional, 'domkrat')
                if config.additional.domkrat then
                    imgui.SameLine()
                    if domkratbuff:ShowHotKey() then 
                        config.additional.domkratkey = encodeJson(domkratbuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                switchButton('Хот-кей на адреналин', config.additional, 'adrenaline')
                if config.additional.adrenaline then
                    imgui.SameLine()
                    if adrenalinebuff:ShowHotKey() then 
                        config.additional.adrenalinekey = encodeJson(adrenalinebuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                switchButton('Хот-кей на лимит', config.additional, 'limit')
                if config.additional.limit then
                    imgui.SameLine()
                    if limitbuff:ShowHotKey() then 
                        config.additional.limitkey = encodeJson(limitbuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                switchButton('Хот-кей на спорт-режим', config.additional, 'sport')
                if config.additional.sport then
                    imgui.SameLine()
                    if sportbuff:ShowHotKey() then 
                        config.additional.sportkey = encodeJson(sportbuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                switchButton('Хот-кей на сбив анимации', config.additional, 'sbiv')
                if config.additional.sbiv then
                    imgui.SameLine()
                    if sbivbuff:ShowHotKey() then 
                        config.additional.sbivkey = encodeJson(sbivbuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                switchButton('Хот-кей на парашут', config.additional, 'para')
                if config.additional.para then
                    imgui.SameLine()
                    if para.hk:ShowHotKey() then 
                        config.additional.parakey = encodeJson(para.hk:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                end
                tabSeparator(false)
            elseif active_tab == 4 then
                SEP_LAST_COLUMN = 290
                imgui.SetCursorPosX(5)
                imgui.Text(u8"zoopark by trapa")
                if imgui.IsItemHovered() and imgui.IsMouseDoubleClicked(0) then capFilterSettings = true end
                imgui.Dummy(imgui.ImVec2(0, 2))
                imgui.Separator()
                imgui.Dummy(imgui.ImVec2(0, 5))
                switchButton('Перекраска сообщений о покупке имущества', config.customization, 'recolor')
                imgui.Dummy(imgui.ImVec2(0, 2))
                if imgui.Button(faicons('arrows_rotate') .. u8'  Проверить обновления') then
                    zpCheckUpdate()
                end
                imgui.Dummy(imgui.ImVec2(0, 2))
                imgui.AlignTextToFramePadding()
                imgui.Text(u8('Диалоги: ' .. zpDialogs.label()))
                imgui.SameLine()
                if imgui.Button(u8'Переключить') then zpDialogs.toggle() end
                tabSeparator(true)
                imgui.SetCursorPosX(5)
                local buttonsRowY = imgui.GetCursorPosY()
                if imgui.Button(faicons('power_off')) then thisScript():unload() end
                ia.Hint('##offnitvar', u8'Выключить скрипт.') 
                if imgui.Button(faicons('trash'), imgui.SameLine()) then
                    if doesFileExist(thisScript().filename)then
                        os.remove(thisScript().filename)
                    end
                    if doesFileExist('moonloader\\config\\zoopark.ini') then
                        os.remove('moonloader\\config\\zoopark.ini')
                    end
                    thisScript():unload()
                end
                ia.Hint('##nenadadyadya', u8'Удалить скрипт.') 
                if imgui.Button(faicons('rotate'), imgui.SameLine()) then thisScript():reload() end
                ia.Hint('rebut', u8'Перезагрузить скрипт.') 
                if imgui.Button(faicons('floppy_disk'), imgui.SameLine()) then msg("Настройки успешно сохранены", "good") inicfg.save(config, "zoopark")  end
                ia.Hint('##sohrnastr', u8'Сохранить настройки.')  
                if imgui.Button(faicons('file_contract'), imgui.SameLine()) then 
                    if doesFileExist('moonloader\\config\\zoopark.ini') then
                        resetConfig = true
                        thisScript():reload()
                    end
                    msg("Настройки успешно сброшены", "good")
                end
                ia.Hint('stoknastr', u8'Вернуть скрипт к стандартным настройкам.') 
                imgui.SameLine(253)
                imgui.SetCursorPosY(buttonsRowY)
                if materialButton(faicons('server')..'##reconnect') then
                    reconnectSelected = currentServerIndex()
                    reconnectLoadNick(reconnectSelected)
                    reconnectSettings = true
                end
                ia.Hint('##reconnect', u8'Реконнект по серверам', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                imgui.SameLine(285)
                imgui.SetCursorPosY(buttonsRowY)
                if materialButton(faicons('gear')..'##uisettings') then
                    uiSettings = true
                end
                ia.Hint('##uisettings', u8'Кастомизация интерфейса', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
            elseif active_tab == 5 then
                drawTaxTab()
            end
        imgui.EndChild()
        imgui.PopStyleColor()
        imgui.End()
        if uiSettings then imgui.OpenPopup(u8'Кастомизация интерфейса')
            if (imgui.BeginPopupModal(u8'Кастомизация интерфейса', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                imgui.Text(u8'Сообщения скрипта')
                if imgui.Checkbox(u8'Включить все сообщения в чат', imgui.new.bool(config.messages.chat)) then config.messages.console = false config.messages.silent = false config.messages.chat = not config.messages.chat end
                if imgui.Checkbox(u8'Вывод всех сообщения в консоль', imgui.new.bool(config.messages.console)) then config.messages.chat = false config.messages.silent = false config.messages.console = not config.messages.console end
                if imgui.Checkbox(u8'Выключить любые сообщения от скрипта', imgui.new.bool(config.messages.silent)) then config.messages.chat = false config.messages.console = false  config.messages.silent = not config.messages.silent end
                imgui.PushItemWidth(120)
                if colorEditRgb('Успех', config.messages, 'goodcolor') then applyMessageColors() end
                imgui.SameLine(220)
                imgui.TextColored(argbToVec4(0xFF000000 + config.messages.goodcolor), u8('[' .. ownname .. ']:'))
                imgui.SameLine()
                imgui.Text(u8'Настройки успешно сохранены')
                if colorEditRgb('Ошибка', config.messages, 'badcolor') then applyMessageColors() end
                imgui.SameLine(220)
                imgui.TextColored(argbToVec4(0xFF000000 + config.messages.badcolor), u8('[' .. ownname .. ']:'))
                imgui.SameLine()
                imgui.Text(u8'Загружен! Активация: F2')
                imgui.Separator()
                imgui.Text(u8'Тема')
                if colorEditRgb('Акцентный цвет', config.theme, 'accent') then
                    themeFromAccent(config.theme.accent, config.theme)
                    applyTheme()
                end
                imgui.PopItemWidth()
                ia.Hint('##accent', u8'Перекрашивает весь интерфейс в оттенки выбранного цвета. Ручные правки фонов, кнопок, полей и ползунков при этом сбрасываются', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                if imgui.CollapsingHeader(u8'Ручная настройка цветов') then
                    imgui.BeginChild('##themecolors', imgui.ImVec2(360, 220), true)
                    for _, e in ipairs(themeColors) do
                        if colorEditArgb(e.name, config.theme, e.key) then applyTheme() end
                    end
                    imgui.EndChild()
                end
                imgui.Separator()
                if imgui.Button(u8'Сбросить цвета') then
                    for k, v in pairs(themeFromAccent(defaultAccent)) do config.theme[k] = v end
                    config.messages.goodcolor, config.messages.badcolor = defaultGoodColor, defaultBadColor
                    applyTheme()
                    applyMessageColors()
                end
                imgui.SameLine()
                if imgui.Button(u8'Закрыть') then
                    inicfg.save(config, "zoopark")
                    imgui.CloseCurrentPopup()
                    uiSettings = false
                end
                imgui.EndPopup()
            end
        end
        if captchaSettings then imgui.OpenPopup(u8'Настройки тренинга капчи')
            if (imgui.BeginPopupModal(u8'Настройки тренинга капчи', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                    imgui.Dummy(imgui.ImVec2(0, 2))
                    imgui.Text(u8'Кнопка активации тренинга ')
                    imgui.SameLine()
                    if trainbuff:ShowHotKey() then 
                        config.additional.captrainkey = encodeJson(trainbuff:GetHotKey()) 
                        inicfg.save(config, "zoopark")
                    end
                    switchButton('Рандомная задержка', config.additional, 'customizeddelay')
                    ia.Hint('##customizeddelay', u8'Задержка после нажатия клавиши открытия капчи', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    switchButton('Включить капчи без нуля', config.additional, 'captchazero')
                    ia.Hint('##capzero', u8'При активации, в тренинге начнут выпадать капчи без нулей', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if config.additional.captchazero then
                        imgui.PushItemWidth(80)
                        if imgui.SliderFloat(u8"Шанс выпадения нуля", zerochanceinput, 0.1, 1, '%.1f') then
                            config.additional.zerochance = zerochanceinput[0]
                            inicfg.save(config, "zoopark")
                        end
                        imgui.PopItemWidth()
                    end
                    ia.Hint('##debilsadkljsajdlfsjdf', u8'1.0 - всегда ноль, 0.1 - редкое выпадение нуля', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if imgui.Button(u8'Закрыть') then
                        imgui.CloseCurrentPopup() 
                        captchaSettings = false
                    end
                imgui.EndPopup()
            end
        end
        if capFilterSettings then imgui.OpenPopup(u8'Фильтр ввода капчи')
            if (imgui.BeginPopupModal(u8'Фильтр ввода капчи', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                imgui.Dummy(imgui.ImVec2(0, 2))
                switchButton('Ограничение в 5 символов', config.additional, 'capLimit')
                switchButton('Блокировка других символов', config.additional, 'capDigits')
                switchButton('nobike', config.additional, 'stab')
                switchButton('Автовыход из риелторки', config.additional, 'autoExit')
                if config.additional.autoExit then
                    imgui.Text(u8'Радиус от двери')
                    imgui.PushItemWidth(200)
                    if imgui.SliderFloat('##aeradius', autoExitRadiusbuf, 1.0, 2.0, u8'%.1f м') then
                        config.additional.autoExitRadius = math.floor(autoExitRadiusbuf[0] * 10 + 0.5) / 10
                    end
                    imgui.PopItemWidth()
                end
                imgui.Dummy(imgui.ImVec2(0, 2))
                if imgui.Button(u8'Закрыть') then
                    inicfg.save(config, "zoopark")
                    imgui.CloseCurrentPopup()
                    capFilterSettings = false
                end
                imgui.EndPopup()
            end
        end
        if timeSettings then imgui.OpenPopup(u8'Настройки показа времени')
            if (imgui.BeginPopupModal(u8'Настройки показа времени', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                imgui.Text(u8'Шрифт')
                imgui.SameLine()
                local pf = fontPicker('ct', config.additional.timeFont, fontTimeinput)
                if pf then
                    config.additional.timeFont = pf
                    updateTimeFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.Text(u8'Свой шрифт')
                imgui.PushItemWidth(170)
                imgui.SameLine()
                if imgui.InputText('##11', fontTimeinput, sizeof(fontTimeinput) - 1) then
                    config.additional.timeFont = u8:decode(str(fontTimeinput))
                    updateTimeFont()
                end
                imgui.PopItemWidth()

                imgui.Text(u8'Стиль')
                imgui.PushItemWidth(90)
                imgui.SameLine()
                if imgui.InputInt('##12', styleTimeinput, 0, 0) then
                    if styleTimeinput[0] < 0 then styleTimeinput[0] = 0 end
                    config.additional.timeStyle = tonumber(styleTimeinput[0])
                    updateTimeFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.PopItemWidth()
                imgui.Text(u8'Размер')
                imgui.PushItemWidth(90)
                imgui.SameLine()
                if imgui.InputInt('##13', sizeTimeinput, 1, 5) then
                    if sizeTimeinput[0] < 1 then sizeTimeinput[0] = 1 end
                    config.additional.timeSize = tonumber(sizeTimeinput[0])
                    updateTimeFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.PopItemWidth()

                imgui.Text(u8'Цвет')
                local hex = colorPalette('ct', ctimeColorbuf)
                if hex then
                    config.additional.timeColor = hex
                    inicfg.save(config, "zoopark")
                end

                if toggleSwitch(u8'Показывать миллисекунды', imgui.new.bool(config.additional.showseconds)) then
                    config.additional.showseconds = not config.additional.showseconds
                end
                if imgui.Button(u8'Изменить расположение') then
                    changePos = true
                    imgui.CloseCurrentPopup()
                    timeSettings = false
                    renderWindow[0] = false
                    msg("Наведите время мышкой куда нужно и нажмите ЛКМ или ПКМ", "bad")
                end
                if imgui.Button(u8'Закрыть') then
                    imgui.CloseCurrentPopup()
                    timeSettings = false
                end
                imgui.EndPopup()
            end
        end
        if anotherSettings then imgui.OpenPopup(u8'Настройки показа серверного времени')
            if (imgui.BeginPopupModal(u8'Настройки показа серверного времени', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                imgui.Text(u8'Шрифт')
                imgui.SameLine()
                local pf = fontPicker('an', config.additional.anotherFont, fontAnotherinput)
                if pf then
                    config.additional.anotherFont = pf
                    updateAnotherFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.Text(u8'Свой шрифт')
                imgui.PushItemWidth(170)
                imgui.SameLine()
                if imgui.InputText('##an_font', fontAnotherinput, sizeof(fontAnotherinput) - 1) then
                    config.additional.anotherFont = u8:decode(str(fontAnotherinput))
                    updateAnotherFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.PopItemWidth()

                imgui.Text(u8'Размер')
                imgui.PushItemWidth(90)
                imgui.SameLine()
                if imgui.InputInt('##an_size', sizeAnotherinput, 1, 5) then
                    if sizeAnotherinput[0] < 1 then sizeAnotherinput[0] = 1 end
                    config.additional.anotherSize = sizeAnotherinput[0]
                    updateAnotherFont()
                    inicfg.save(config, "zoopark")
                end
                imgui.PopItemWidth()

                imgui.Text(u8'Цвет')
                local hex = colorPalette('an', anotherColorbuf)
                if hex then
                    config.additional.servertimeColor = hex
                    inicfg.save(config, "zoopark")
                end

                local styleChanged = false
                if imgui.Checkbox(u8'Жирный', anotherBold) then styleChanged = true end
                imgui.SameLine()
                if imgui.Checkbox(u8'Курсив', anotherItalic) then styleChanged = true end
                if imgui.Checkbox(u8'Обводка', anotherBorder) then styleChanged = true end
                imgui.SameLine()
                if imgui.Checkbox(u8'Тень', anotherShadow) then styleChanged = true end
                if styleChanged then
                    config.additional.anotherStyle = (anotherBold[0] and 1 or 0) + (anotherItalic[0] and 2 or 0)
                        + (anotherBorder[0] and 4 or 0) + (anotherShadow[0] and 8 or 0)
                    updateAnotherFont()
                    inicfg.save(config, "zoopark")
                end

                if toggleSwitch(u8'Показывать миллисекунды', imgui.new.bool(config.additional.anotherSeconds)) then
                    config.additional.anotherSeconds = not config.additional.anotherSeconds
                    inicfg.save(config, "zoopark")
                end

                if imgui.Button(u8'Изменить расположение') then
                    changeAnotherPos = true
                    imgui.CloseCurrentPopup()
                    anotherSettings = false
                    renderWindow[0] = false
                    msg("Наведите время мышкой куда нужно и нажмите ЛКМ или ПКМ (ESC - отмена)", "bad")
                end
                if imgui.Button(u8'Закрыть') then
                    imgui.CloseCurrentPopup()
                    anotherSettings = false
                end
                imgui.EndPopup()
            end
        end
        if fastmapSettings then imgui.OpenPopup(u8'Настройки Фаст-мапа')
            if (imgui.BeginPopupModal(u8'Настройки Фаст-мапа', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                imgui.Text(u8'Прозрачность')
                imgui.PushItemWidth(200)
                if imgui.SliderInt('##fmalpha', fastmapAlphabuf, 10, 100, '%d%%') then
                    config.additional.fastmapAlpha = fastmapAlphabuf[0]
                    inicfg.save(config, "zoopark")
                end
                imgui.PopItemWidth()
                if toggleSwitch(u8'Нажать вместо зажатия', imgui.new.bool(config.additional.fastmapToggle)) then
                    config.additional.fastmapToggle = not config.additional.fastmapToggle
                    fastmapShown = false
                    inicfg.save(config, "zoopark")
                end
                if toggleSwitch(u8'Линия до метки', imgui.new.bool(config.additional.fastmapLine)) then
                    config.additional.fastmapLine = not config.additional.fastmapLine
                    inicfg.save(config, "zoopark")
                end
                if config.additional.fastmapLine then
                    imgui.Text(u8'Толщина линии')
                    imgui.PushItemWidth(200)
                    if imgui.SliderInt('##fmlinewidth', fastmapLineWidthbuf, 1, 12, '%d px') then
                        config.additional.fastmapLineWidth = fastmapLineWidthbuf[0]
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                    imgui.Text(u8'Цвет линии')
                    imgui.SameLine()
                    if imgui.ColorEdit3('##fmlinecolor', fastmapLineColorbuf, imgui.ColorEditFlags.NoInputs) then
                        config.additional.fastmapLineColor = string.format('%02X%02X%02X',
                            math.floor(fastmapLineColorbuf[0] * 255 + 0.5),
                            math.floor(fastmapLineColorbuf[1] * 255 + 0.5),
                            math.floor(fastmapLineColorbuf[2] * 255 + 0.5))
                        inicfg.save(config, "zoopark")
                    end
                end
                if true then
                    imgui.Text(u8'Размер кольца метки')
                    imgui.PushItemWidth(200)
                    if imgui.SliderInt('##fmringsize', fastmapRingSizebuf, 16, 90, '%d px') then
                        config.additional.fastmapRingSize = fastmapRingSizebuf[0]
                        inicfg.save(config, "zoopark")
                    end
                    imgui.Text(u8'Толщина кольца метки')
                    if imgui.SliderInt('##fmringwidth', fastmapRingWidthbuf, 1, 8, '%d px') then
                        config.additional.fastmapRingWidth = fastmapRingWidthbuf[0]
                        inicfg.save(config, "zoopark")
                    end
                    imgui.Text(u8'Размер точки метки')
                    if imgui.SliderInt('##fmdotsize', fastmapDotSizebuf, 2, 30, '%d px') then
                        config.additional.fastmapDotSize = fastmapDotSizebuf[0]
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                    imgui.Text(u8'Цвет метки')
                    imgui.SameLine()
                    if imgui.ColorEdit3('##fmmarkercolor', fastmapMarkerbuf, imgui.ColorEditFlags.NoInputs) then
                        config.additional.fastmapMarkerColor = string.format('%02X%02X%02X',
                            math.floor(fastmapMarkerbuf[0] * 255 + 0.5),
                            math.floor(fastmapMarkerbuf[1] * 255 + 0.5),
                            math.floor(fastmapMarkerbuf[2] * 255 + 0.5))
                        inicfg.save(config, "zoopark")
                    end
                end
                if true then
                    imgui.Text(u8'Размер вашего маркера')
                    imgui.PushItemWidth(200)
                    if imgui.SliderInt('##fmarrowsize', fastmapArrowSizebuf, 12, 80, '%d px') then
                        config.additional.fastmapArrowSize = fastmapArrowSizebuf[0]
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                    imgui.Text(u8'Цвет стрелки')
                    imgui.SameLine()
                    if imgui.ColorEdit3('##fmarrowcolor', fastmapArrowbuf, imgui.ColorEditFlags.NoInputs) then
                        config.additional.fastmapArrowColor = string.format('%02X%02X%02X',
                            math.floor(fastmapArrowbuf[0] * 255 + 0.5),
                            math.floor(fastmapArrowbuf[1] * 255 + 0.5),
                            math.floor(fastmapArrowbuf[2] * 255 + 0.5))
                        inicfg.save(config, "zoopark")
                    end
                end
                if imgui.Button(u8'Сбросить цвета и размеры') then
                    config.additional.fastmapMarkerColor = 'E60F0F'
                    config.additional.fastmapMarkerRing = 'E60F0F'
                    config.additional.fastmapArrowColor = '1E88FF'
                    fastmapMarkerbuf[0], fastmapMarkerbuf[1], fastmapMarkerbuf[2] = hexToFloat3('E60F0F')
                    fastmapRingbuf[0], fastmapRingbuf[1], fastmapRingbuf[2] = hexToFloat3('E60F0F')
                    fastmapArrowbuf[0], fastmapArrowbuf[1], fastmapArrowbuf[2] = hexToFloat3('1E88FF')
                    config.additional.fastmapRingSize, config.additional.fastmapRingWidth = 40, 2
                    config.additional.fastmapDotSize, config.additional.fastmapArrowSize = 5, 28
                    fastmapRingSizebuf[0], fastmapRingWidthbuf[0] = 40, 2
                    fastmapDotSizebuf[0], fastmapArrowSizebuf[0] = 5, 28
                    inicfg.save(config, "zoopark")
                end
                if imgui.Button(u8'Изменить положение и размер') then
                    local _, _, size = getMapSize()
                    fastmapEditSize = size
                    fastmapEdit = true
                    imgui.CloseCurrentPopup()
                    fastmapSettings = false
                    renderWindow[0] = false
                    msg("Мышкой выберите положение, колесиком размер, затем ЛКМ или ПКМ (ESC - отмена)", "bad")
                end
                if imgui.Button(u8'Сбросить положение и размер') then
                    config.additional.fastmapSize = 0
                    inicfg.save(config, "zoopark")
                end
                if imgui.Button(u8'Закрыть') then
                    imgui.CloseCurrentPopup()
                    fastmapSettings = false
                end
                imgui.EndPopup()
            end
        end
        if famSettings then imgui.OpenPopup(u8'Настройки Fams')
            if (imgui.BeginPopupModal(u8'Настройки Fams', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                if toggleSwitch(u8'Отключить название фамы', imgui.new.bool(config.additional.famNameOff)) then
                    config.additional.famNameOff = not config.additional.famNameOff
                    inicfg.save(config, "zoopark")
                end
                if toggleSwitch(u8'Отключить табличку фамкара', imgui.new.bool(config.additional.famDialogOff)) then
                    config.additional.famDialogOff = not config.additional.famDialogOff
                    inicfg.save(config, "zoopark")
                end
                if imgui.Button(u8'Закрыть') then
                    imgui.CloseCurrentPopup()
                    famSettings = false
                end
                imgui.EndPopup()
            end
        end
        if plusChatSettings then imgui.OpenPopup(u8'Настройки плюс-чата')
            if (imgui.BeginPopupModal(u8'Настройки плюс-чата', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                    imgui.Text(u8'Шрифт')
                    imgui.PushItemWidth(170)
                    imgui.SameLine()
                    if imgui.InputText('##pcFont', fontPlusChatinput, sizeof(fontPlusChatinput) - 1) then
                        config.pluschat.font = u8:decode(str(fontPlusChatinput))
                        updatePlusChatFont()
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                    imgui.Text(u8'Размер')
                    imgui.PushItemWidth(90)
                    imgui.SameLine()
                    if imgui.InputInt('##pcSize', sizePlusChatinput, 1, 0) then
                        if sizePlusChatinput[0] < 1 then sizePlusChatinput[0] = 1 end
                        config.pluschat.size = tonumber(sizePlusChatinput[0])
                        updatePlusChatFont()
                        inicfg.save(config, "zoopark")
                    end
                    imgui.Text(u8'Строк')
                    imgui.SameLine()
                    if imgui.InputInt('##pcLines', linesPlusChatinput, 1, 0) then
                        if linesPlusChatinput[0] < 1 then linesPlusChatinput[0] = 1 end
                        config.pluschat.lines = tonumber(linesPlusChatinput[0])
                        inicfg.save(config, "zoopark")
                    end
                    imgui.PopItemWidth()
                    for i, f in ipairs(plusChatStyleFlags) do
                        if i % 2 == 0 then imgui.SameLine(120) end
                        if imgui.Checkbox(u8(f[1]), imgui.new.bool(bit.band(config.pluschat.style, f[2]) ~= 0)) then
                            config.pluschat.style = bit.bxor(config.pluschat.style, f[2])
                            updatePlusChatFont()
                            inicfg.save(config, "zoopark")
                        end
                    end
                    if toggleSwitch(u8'Показывать время сообщения', imgui.new.bool(config.pluschat.timestamp)) then
                        config.pluschat.timestamp = not config.pluschat.timestamp
                        inicfg.save(config, "zoopark")
                    end
                    if imgui.Button(u8'Изменить расположение') then
                        plusChatChangePos = true
                        imgui.CloseCurrentPopup()
                        plusChatSettings = false
                        renderWindow[0] = false
                        msg("Измените расположение плюс-чата курсором мыши и нажмите ЛКМ", "bad")
                    end
                    imgui.SameLine()
                    if imgui.Button(u8'Очистить') then
                        renderMessages = {}
                    end
                    if imgui.Button(u8'Закрыть') then
                        imgui.CloseCurrentPopup()
                        plusChatSettings = false
                    end
                imgui.EndPopup()
            end
        end
        if wpSettings then imgui.OpenPopup(u8'Настройки трейсера до метки')
            if (imgui.BeginPopupModal(u8'Настройки трейсера до метки', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                    imgui.TextDisabled(u8'Метка видна только на улице и в пределах дальности')
                    imgui.PushItemWidth(180)
                    wpSliderFloat('Видна не дальше (м)', 'hideDistance', 5.0, 1000.0, '%.0f')
                    wpSliderFloat('Размер значка (м)', 'markerRadius', 0.3, 6.0, '%.1f')
                    wpSliderInt('Сегменты окружности', 'markerSegments', 8, 120)
                    wpSliderInt('Толщина линий', 'markerWidth', 1, 6)
                    wpSliderFloat('Смещение от земли (м)', 'groundOffset', 0.0, 0.2, '%.2f')
                    colorEditArgb('Цвет значка', WP, 'markerColor')
                    imgui.PopItemWidth()
                    if toggleSwitch(u8'Линия до метки', imgui.new.bool(WP.showLine)) then
                        WP.showLine = not WP.showLine
                    end
                    if WP.showLine then
                        imgui.PushItemWidth(180)
                        wpSliderInt('Толщина трейсера', 'lineWidth', 1, 6)
                        colorEditArgb('Цвет трейсера', WP, 'lineColor')
                        imgui.PopItemWidth()
                    end
                    if toggleSwitch(u8'Показывать расстояние', imgui.new.bool(WP.showDistance)) then
                        WP.showDistance = not WP.showDistance
                    end
                    if toggleSwitch(u8'Разворачивать к метке', imgui.new.bool(WP.autoRotate)) then
                        WP.autoRotate = not WP.autoRotate
                    end
                    if WP.autoRotate then
                        imgui.PushItemWidth(180)
                        wpSliderFloat('Наклон камеры после выхода', 'camAngle', 0.0, 45.0, '%.0f')
                        imgui.PopItemWidth()
                    end
                    if toggleSwitch(u8'Лок на свою машину', imgui.new.bool(config.additional.carlock)) then
                        config.additional.carlock = not config.additional.carlock
                        inicfg.save(config, "zoopark")
                    end
                    if toggleSwitch(u8'Удалять метку, когда дошел', imgui.new.bool(WP.autoRemove)) then
                        WP.autoRemove = not WP.autoRemove
                    end
                    imgui.Separator()
                    if imgui.Button(u8'Запомнить точку посадки') then saveDoorPoint() end
                    if imgui.Button(u8'Сбросить точку посадки') then resetDoorPoints() end
                    if imgui.Button(u8'На мою позицию') then setWp(getCharCoordinates(PLAYER_PED)) end
                    imgui.SameLine()
                    if imgui.Button(u8'Убрать метку') then carLockOff() hasWp, wpCar = false, nil end
                    if imgui.Button(u8'Закрыть') then
                        inicfg.save(config, "zoopark")
                        imgui.CloseCurrentPopup()
                        wpSettings = false
                    end
                imgui.EndPopup()
            end
        end
        if ejectSettings then imgui.OpenPopup(u8'Настройки авто-выкидывания')
            if (imgui.BeginPopupModal(u8'Настройки авто-выкидывания', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                    local ce = config.carejector
                    imgui.PushItemWidth(180)
                    if imgui.SliderInt(u8'Задержка (мс)', ejectIntervalinput, 0, 10000) then
                        ce.interval = ejectIntervalinput[0]
                    end
                    imgui.PopItemWidth()
                    ia.Hint('##ejectinterval', u8'Пауза между попытками /eject. Ctrl+клик - ввести число', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if toggleSwitch(u8'Выключать после успешного выкидывания', imgui.new.bool(ce.autooff)) then
                        ce.autooff = not ce.autooff
                    end
                    if toggleSwitch(u8'Скрывать сообщения о флуде и попытках', imgui.new.bool(ce.suppress)) then
                        ce.suppress = not ce.suppress
                    end
                    if toggleSwitch(u8'Сообщение в чат после выкидывания', imgui.new.bool(ce.chatsucc)) then
                        ce.chatsucc = not ce.chatsucc
                    end
                    if ce.chatsucc then
                        imgui.PushItemWidth(300)
                        if imgui.InputText('##ejecttext', ejectTextbuf, sizeof(ejectTextbuf) - 1) then
                            ce.succtext = u8:decode(str(ejectTextbuf))
                        end
                        imgui.PopItemWidth()
                    end
                    imgui.Separator()
                    if toggleSwitch(u8'Не выкидывать игроков из игнор-листа', imgui.new.bool(ce.useignore)) then
                        ce.useignore = not ce.useignore
                    end
                    imgui.PushItemWidth(200)
                    imgui.InputText('##ejectnick', ejectNickbuf, sizeof(ejectNickbuf) - 1)
                    imgui.PopItemWidth()
                    imgui.SameLine()
                    if imgui.Button(u8'Добавить в игнор') then
                        addEjectIgnore(u8:decode(str(ejectNickbuf)))
                        ejectNickbuf[0] = 0
                    end
                    imgui.BeginChild('##ejectignore', imgui.ImVec2(320, 90), true)
                    if #ejectIgnore == 0 then imgui.TextDisabled(u8'Игнор-лист пуст') end
                    for i, nick in ipairs(ejectIgnore) do
                        if imgui.Button(faicons('xmark') .. '##ejectdel' .. i) then
                            removeEjectIgnore(i)
                            break
                        end
                        imgui.SameLine()
                        imgui.Text(u8(nick))
                    end
                    imgui.EndChild()
                    imgui.Separator()
                    imgui.PushItemWidth(180)
                    if imgui.SliderFloat(u8'Игроки рядом (м)', ejectDistinput, 1.0, 100.0, '%.0f') then
                        ce.dist = ejectDistinput[0]
                    end
                    imgui.PopItemWidth()
                    imgui.BeginChild('##ejectnear', imgui.ImVec2(320, 90), true)
                    local px, py, pz = getCharCoordinates(PLAYER_PED)
                    for _, ped in ipairs(getAllChars()) do
                        if doesCharExist(ped) and ped ~= PLAYER_PED then
                            local ok, id = sampGetPlayerIdByCharHandle(ped)
                            if ok then
                                local nick = sampGetPlayerNickname(id)
                                local x, y, z = getCharCoordinates(ped)
                                local d = getDistanceBetweenCoords3d(px, py, pz, x, y, z)
                                if d <= ce.dist and not isEjectIgnored(nick) then
                                    if imgui.Button(u8'В игнор##ejectnear' .. id) then addEjectIgnore(nick) end
                                    imgui.SameLine()
                                    imgui.Text(u8(string.format('[%d] %s - %.1f м', id, nick, d)))
                                end
                            end
                        end
                    end
                    imgui.EndChild()
                    if imgui.Button(u8'Закрыть') then
                        inicfg.save(config, "zoopark")
                        imgui.CloseCurrentPopup()
                        ejectSettings = false
                    end
                imgui.EndPopup()
            end
        end
        if reconnectSettings then imgui.OpenPopup(u8'Реконнект по серверам')
            if (imgui.BeginPopupModal(u8'Реконнект по серверам', _, imgui.WindowFlags.AlwaysAutoResize + imgui.WindowFlags.NoMove + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse)) then
                    local colors = imgui.GetStyle().Colors
                    local current = currentServerIndex()
                    local ip, port = sampGetCurrentServerAddress()
                    local function closeReconnect()
                        imgui.CloseCurrentPopup()
                        reconnectSettings = false
                        renderWindow[0] = false
                    end

                    imgui.TextDisabled(u8'Текущий сервер')
                    imgui.Text(faicons('location_dot') .. ' ' .. u8(parseServer()))
                    imgui.SameLine()
                    imgui.TextDisabled(tostring(ip) .. ':' .. tostring(port))
                    if imgui.Button(faicons('arrows_rotate') .. u8(reconnectState.busy and '  Отменить подключение' or '  Переподключиться'), imgui.ImVec2(340, 30)) then
                        reconnectCurrent()
                        closeReconnect()
                    end

                    imgui.Separator()
                    imgui.TextDisabled(u8'Другой сервер')
                    imgui.AlignTextToFramePadding()
                    imgui.Text(u8'Ник')
                    imgui.SameLine(50)
                    imgui.PushItemWidth(295)
                    imgui.InputText('##reconnectnick', reconnectNickbuf, sizeof(reconnectNickbuf) - 1)
                    imgui.PopItemWidth()
                    imgui.TextDisabled(u8'Пусто - зайти с текущим ником. Ник запоминается для сервера')
                    local connect = false
                    imgui.BeginChild('##servers', imgui.ImVec2(340, 200), true)
                    for i, s in ipairs(arizonaServers) do
                        if imgui.Selectable(u8(s.id .. '   ' .. s.name) .. '##server' .. i, reconnectSelected == i) then
                            reconnectSelected = i
                            reconnectLoadNick(i)
                            if imgui.IsMouseDoubleClicked(0) then connect = true end
                        end
                        imgui.SameLine(200)
                        if i == current then
                            imgui.TextColored(colors[imgui.Col.CheckMark], u8'вы здесь')
                        else
                            local savedNick = reconnectSavedNick(s)
                            imgui.TextDisabled(u8(savedNick or ' '))
                        end
                    end
                    imgui.EndChild()
                    local server = arizonaServers[reconnectSelected or 0]
                    local label = server and ('  Подключиться к ' .. server.name) or '  Выберите сервер'
                    if imgui.Button(faicons('right_to_bracket') .. u8(label) .. '##connect', imgui.ImVec2(340, 30)) or connect then
                        if server then
                            local nick = u8:decode(str(reconnectNickbuf)):gsub('%s+', '')
                            local nickErr = nick ~= '' and reconnectNickError(nick)
                            if nickErr then
                                msg(nickErr, 'bad')
                            else
                                config.recnicks[server.key] = nick ~= '' and nick or nil
                                inicfg.save(config, 'zoopark')
                                reconnectJoin(server, nick ~= '' and nick or nil)
                                closeReconnect()
                            end
                        end
                    end
                    imgui.TextDisabled(u8'Двойной клик по серверу - сразу подключиться')

                    imgui.Separator()
                    if toggleSwitch(u8'Команда реконнекта', imgui.new.bool(config.reconnect.cmdon)) then
                        config.reconnect.cmdon = not config.reconnect.cmdon
                    end
                    if config.reconnect.cmdon then
                        imgui.SameLine()
                        imgui.PushItemWidth(90)
                        if imgui.InputText('##reconnectcmd', reconnectCmdbuf, sizeof(reconnectCmdbuf) - 1) then
                            config.reconnect.cmd = u8:decode(str(reconnectCmdbuf)):gsub('^/', '')
                        end
                        imgui.PopItemWidth()
                    end
                    ia.Hint('##reconnectcmd', u8'Команда в чат, которая переподключает к текущему серверу', imgui.GetStyle().Colors[imgui.Col.TextDisabled])
                    if imgui.Button(u8'Закрыть', imgui.ImVec2(340, 0)) then
                        inicfg.save(config, "zoopark")
                        imgui.CloseCurrentPopup()
                        reconnectSettings = false
                    end
                imgui.EndPopup()
            end
        end
    end
)

local nobikeOn = false
function nobike()
    if config.additional.stab then
        if doesCharExist(PLAYER_PED) and isCharOnAnyBike(PLAYER_PED) then
            setCharCanBeKnockedOffBike(PLAYER_PED, true)
            nobikeOn = true
        end
    elseif nobikeOn then
        nobikeOn = false
        if doesCharExist(PLAYER_PED) then setCharCanBeKnockedOffBike(PLAYER_PED, false) end
    end
end

function main()
    while not isSampAvailable() do wait(0) end

    initResources()
    initHotkeys()
    zpDialogs.init()

    lua_thread.create(para.loop)
    lua_thread.create(autoExitLoop)


    sampRegisterChatCommand('testzoopark', function()
        if autoExit.armed then
            autoExit.armed = false
            autoExit.test = false
            msg('Тест автовыхода выключен', 'bad')
        else
            autoExit.armed = true
            autoExit.test = true
            autoExit.armedAt = os.clock()
            msg('Тест автовыхода включён: подбегите к двери риелторки', 'good')
        end
    end)

    sampRegisterChatCommand('zoopark', function() 
        nickname    = getSelfName()
        server_city = parseServer()
        date_str    = os.date('%a') .. ', ' .. os.date('%d') .. ' ' .. os.date('%B')
        renderWindow[0] = not renderWindow[0]
    end)

    if thisScript().filename ~= 'zoopark.lua' then
        os.rename(getGameDirectory() .. "/moonloader/" .. thisScript().filename,
                  getGameDirectory() .. "/moonloader/zoopark.lua")
    end
    msg('Загружен! Активация: ' .. badcolor .. 'F2 {ffffff}или ' ..  badcolor ..'/zoopark', "bad")

    addEventHandler('onWindowMessage', function(var_msg, wparam, lparam)
        if (var_msg==0x0204 or var_msg==0x0206) and not renderWindow[0] then zpDialogs.press() end
        if fastmapEdit and var_msg == 0x020A then
            local delta = bit.arshift(wparam, 16)
            local _, sh = getScreenResolution()
            fastmapEditSize = math.max(150, math.min(sh * 1.6, fastmapEditSize + (delta / 120) * 30))
            consumeWindowMessage(true, true)
        end
        if var_msg == wm.WM_KEYDOWN or var_msg == wm.WM_SYSKEYDOWN then
            if (wparam == vkeys.VK_ESCAPE or wparam == vkeys.VK_TAB) and not renderWindow[0]
                and bit.band(lparam, 0x40000000) == 0 then
                zpDialogs.onMenuKey()
            end
            if wparam == vkeys.VK_F2 then
                nickname    = getSelfName()
                server_city = parseServer()
                date_str    = os.date('%a') .. ', ' .. os.date('%d') .. ' ' .. os.date('%B')
                renderWindow[0] = not renderWindow[0]
            end
        end
        if var_msg == 0x0102 and capFilterActive() then
            if wparam >= 32 then
                if config.additional.capDigits and not (wparam >= 48 and wparam <= 57) then
                    consumeWindowMessage(true, false)
                elseif config.additional.capLimit and capCount >= 5 then
                    consumeWindowMessage(true, false)
                else
                    capCount = capCount + 1
                end
            elseif wparam == 8 then
                capCount = math.max(0, capCount - 1)
            elseif wparam == 22 then
                consumeWindowMessage(true, false)
            end
        end
        if var_msg == 0x001C and wparam == 1 then
            hotkey.ActiveKeys = {}
        end
        if var_msg == 0x100 or var_msg == 0x101 then
            if wparam == vkeys.VK_ESCAPE and renderWindow[0] and not isPauseMenuActive() then
                consumeWindowMessage(true, false)
                renderWindow[0] = false
            end
            if config.additional.antibattlepass and wparam == vkeys.VK_B then
                consumeWindowMessage(true, false)
            end
            if config.additional.antiwbook and wparam == vkeys.VK_M then
                consumeWindowMessage(true, false)
            end
        end
    end)

    while true do
        wait(0)
        getTime = os.time() + servernoe

        zpDialogs.tick()
        tickCarDoors()
        tickQuickmap()
        tickFastmap()
        tickServerTime()
        tickAnotherTime()
        tickCaptcha()
        tickCaptchaTest()
        tickPlusChat()
        nobike()

        updateWp()
        tickCarLock()
        if config.additional.fastmap then renderMap() end
    end
end

function ev.onPassengerSync(player_id, passengersyncdata)
    local nick = sampGetPlayerNickname(player_id)
    if config.additional.carejector and ((os.clock() - lasttry) > (config.carejector.interval/1000)) then
        if player_id ~= select(2,sampGetPlayerIdByCharHandle(PLAYER_HANDLE)) then
            if config.carejector.useignore and isEjectIgnored(nick) then return end
            lasttry = os.clock()
            sampSendChat(("/eject %s"):format(player_id))
        end
    end
end

function ev.onShowTextDraw(textdrawId, data)
	if config.main.kapcheb then
		if data.boxColor == -2139062144 and data.backgroundColor == -16777216 and data.letterColor == -6054539 then
			kapchebX = data.position.x
			kapchebY = data.position.y
			for kapchebId = 2000, 2400 do
				if sampTextdrawIsExists(kapchebId) then
					posX, posY = sampTextdrawGetPos(kapchebId)
					if posX < 450 and posY < 170 then
						posX = posX - kapchebX + config.main.kapchebX
						posY = posY - kapchebY + config.main.kapchebY
						letSizeX, letSizeY, color1 = sampTextdrawGetLetterSizeAndColor(kapchebId)
						box, color2, sizeX, sizeY = sampTextdrawGetBoxEnabledColorAndSize(kapchebId)
						if tonumber(box) == tonumber(1) and tonumber(color1) == tonumber(4292993505) and tonumber(color2) == tonumber(4279903282) then
							sizeX = sizeX - kapchebX + config.main.kapchebX + 1
							sampTextdrawSetBoxColorAndSize(kapchebId, box, color2, sizeX, sizeY)
						end
						sampTextdrawSetPos(kapchebId, posX, posY)
					end
				end
			end
			data.position.x,data.position.y = config.main.kapchebX, config.main.kapchebY
			return {textdrawId, data}
		end
	end
end

function ev.onCreate3DText(id, color, position, distance, testLOS, attachedPlayerId, attachedVehicleId, text)
    if config.additional.fams and config.additional.famNameOff and text:find('Семейный транспорт', 1, true) then
        return false
    end
end

function ev.onShowDialog(id, style, title, b1, b2, text)
    pcall(autoExitOnDialog, title, text)
    if para.onDialog(id, style, title, text) then
        return false
    end
    if config.additional.fams and config.additional.famDialogOff and title:find('Аренда семейного авто', 1, true) then
        lua_thread.create(function()
            wait(50)
            sampSendDialogResponse(id, 1, nil, nil)
        end)
        return false
    end
    if title:find("Проверка на робота") then
        did = id
        capCount = 0
        start = os.clock()
    end
    if string.match(text, "Текущее время") then
		chislo, mesyac, god = string.match(text, "Сегодняшняя дата: 	{2EA42E}(%d+):(%d+):(%d+)")
		chas, minuti, sekundi = string.match(text, "Текущее время: 	{345690}(%d+):(%d+):(%d+)")
		datetime = {year = god,month = mesyac,day = chislo,hour = chas,min = minuti,sec = sekundi}
		servernoe = tostring(os.time(datetime)) - os.time()
	end
    return zpDialogs.convert(id, style, title, b1, b2, text)
end

function ev.onSendDialogResponse(id, but, lis, input)
    if id == trainingDlgId then
        trButt = but
        trInput = input
    end
    if id == testDlgId then
        testButt = but
        testInput = input
    end
    curDlgInput = input
    if id == did then
        time = os.clock() - start
        time1 = string.format("%.3f", time)
        if config.main.timer and time ~= nil then
            msg('You entered captcha: '.. goodcolor ..'['..input..']{FFFFFF}, time: '.. goodcolor ..'['..time1..']{FFFFFF}', "good")
        end
        if config.main.newtimer and time ~= nil then
            printStyledString('~y~'..time1..' sec!', 3000, 7)
        end
    end
end

function ev.onSendCommand(str)
    local cmd, args = str:match('^/(%S+)%s*(.*)')
    if not cmd then return end
    cmd = cmd:lower()

    if config.reconnect.cmdon and cmd == tostring(config.reconnect.cmd):lower() then
        reconnectCurrent()
        return false
    end

    if config.additional.fd and not isLauncherActive then
        if cmd == config.additional.fdc:lower() then
            setFogDistance(args)
            return false
        end
    end

    if config.additional.settime then
        if cmd == config.additional.stc:lower() then
            setWorldTime(args)
            return false
        end
        if cmd == config.additional.swc:lower() then
            setWorldWeather(args)
            return false
        end
    end

    if cmd == 'time' and args == '' then zpDialogs.requestOldTime() end
end

function wpResetState()
    time = nil
    pcall(carLockOff)
    hasWp, wpAir = false, false
    wpCar, wpExit = nil, nil
    if wpState then
        wpState.left, wpState.wasOut, wpState.x, wpState.y = false, nil, nil, nil
    end
    autoExit.armed = false
end

function ev.onSendClientJoin(Ver, mod, nick, response, authKey, clientver, unk)
	pcall(wpResetState)
    zpDialogs.onJoin()
	if clientver == 'Arizona PC' then isLauncherActive = true end
end

function ev.onInitGame()
    zpDialogs.onJoin()
end


function ev.onTogglePlayerControllable(controllable)
    zpDialogs.onControllable(controllable)
end

function ev.onServerMessage(color, text)
    if config.additional.fams and config.additional.famDialogOff then
        local clean = text:gsub('{%x%x%x%x%x%x}', '')
        if clean:find('Этот транспорт принадлежит семье', 1, true) or clean:find('транспорт будет отправлен в семейный пар', 1, true) then
            return false
        end
    end
    if text:find('{90EE90}Поздравляем! Теперь этот транспорт принадлежит вам!') and type(time) == 'number' then
      config.captcha.vcode = config.captcha.vcode + 1
      if time < config.captcha.record or config.captcha.record == 0 then
          config.captcha.record = floorStep(time, 0.001)
      end
      if config.main.textlovlya then
          if config.main.texttime and config.main.textcap then sampSendChat(string.format('%s [%.3f] ['..curDlgInput..']', config.main.text, time))
              elseif config.main.texttime then sampSendChat(string.format('%s [%.3f]', config.main.text, time))
              elseif config.main.textcap then sampSendChat(string.format('%s ['..curDlgInput..']', config.main.text))
          else sampSendChat((config.main.text)) end
      end
      if config.customization.recolor and config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format(goodcolor ..'Поздравляем! Теперь этот транспорт принадлежит вам! [%.3f]', time), -1)
        return false
    elseif config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format('{90EE90}Поздравляем! Теперь этот транспорт принадлежит вам! [%.3f]', time), -1)
        return false
    elseif config.customization.recolor then
          sampAddChatMessage(goodcolor ..'Поздравляем! Теперь этот транспорт принадлежит вам!', -1)
          return false
      end
    end
    for _, v in ipairs(govno) do
        if find(text, v) then
            table.insert(renderMessages, {bit.rshift(color, 8), text, os.time()})
        end
    end
    if text:find('PC LAUNCHER') then isLauncherActive = true return false end
    if config.additional.carejector then
        if config.carejector.suppress and (text:find('Не флуди!') or text:find('попытался выкинуть из транспорта игрока')) then
            return false
        end
        if text:find("выкинул") then
            if config.carejector.chatsucc and tostring(config.carejector.succtext) ~= '' then
                sampSendChat(tostring(config.carejector.succtext))
            end
            if config.carejector.autooff then
                config.additional.carejector = false
            end
        end
    end
    if text:find('этот бизнес ваш!') and color == 1941201407 and type(time) == 'number' then
      config.captcha.vcode = config.captcha.vcode + 1
      if time < config.captcha.record or config.captcha.record == 0 then
          config.captcha.record = floorStep(time, 0.001)
      end
      if config.main.textlovlya then
          if config.main.texttime and config.main.textcap then sampSendChat(string.format('%s [%.3f] ['..curDlgInput..']', config.main.text, time))
              elseif config.main.texttime then sampSendChat(string.format('%s [%.3f]', config.main.text, time))
              elseif config.main.textcap then sampSendChat(string.format('%s ['..curDlgInput..']', config.main.text))
          else sampSendChat((config.main.text)) end
      end
      if config.customization.recolor and config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format(goodcolor ..'[Информация] {FFFFFF}Поздравляю! Теперь этот бизнес ваш! [%.3f]', time), -1)
        return false
    elseif config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format('{73B461}[Информация] {FFFFFF}Поздравляю! Теперь этот бизнес ваш! [%.3f]', time), -1)
        return false
    elseif config.customization.recolor then
          sampAddChatMessage(goodcolor ..'[Информация] {FFFFFF}Поздравляю! Теперь этот бизнес ваш!', -1)
          return false
      end
    end
    if text:find('этот дом ваш!') and color == 1941201407 and type(time) == 'number' then 
      config.captcha.vcode = config.captcha.vcode + 1
      if time < config.captcha.record or config.captcha.record == 0 then
          config.captcha.record = floorStep(time, 0.001)
      end
      if config.main.textlovlya then
          if config.main.texttime and config.main.textcap then sampSendChat(string.format('%s [%.3f] ['..curDlgInput..']', config.main.text, time))
              elseif config.main.texttime then sampSendChat(string.format('%s [%.3f]', config.main.text, time))
              elseif config.main.textcap then sampSendChat(string.format('%s ['..curDlgInput..']', config.main.text))
          else sampSendChat((config.main.text)) end
      end
      if config.customization.recolor and config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format(goodcolor ..'[Информация] {FFFFFF}Поздравляю! Теперь этот дом ваш! [%.3f]', time), -1)
        return false
    elseif config.main.jt and time ~= nil then 
        sampAddChatMessage(string.format('{73B461}[Информация] {FFFFFF}Поздравляю! Теперь этот дом ваш! [%.3f]', time), -1)
        return false
    elseif config.customization.recolor then
          sampAddChatMessage(goodcolor ..'[Информация] {FFFFFF}Поздравляю! Теперь этот дом ваш!', -1)
          return false
      end
    end
    if text:find('Ответ неверный!') and color == -10270721 then 
      config.captcha.ncode = config.captcha.ncode + 1
      if config.customization.recolor and config.main.jt and time ~= nil then
          sampAddChatMessage(string.format(badcolor ..'[Ошибка] {FFFFFF}Ответ неверный! [%.3f]', time), -1)
          return false
      elseif config.main.jt and time ~= nil then
          sampAddChatMessage(string.format('{FF6347}[Ошибка] {FFFFFF}Ответ неверный! [%.3f]', time), -1)
          return false
      elseif config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Ответ неверный!', -1)
          return false
      end
    end
    if text:find('Неверный код!') and color == -10270721 then 
      config.captcha.ncode = config.captcha.ncode + 1
      if config.customization.recolor and config.main.jt and time ~= nil then 
          sampAddChatMessage(string.format(badcolor ..'[Ошибка] {FFFFFF}Неверный код! [%.3f]', time), -1)
          return false
      elseif config.main.jt and time ~= nil then 
          sampAddChatMessage(string.format('{FF6347}[Ошибка] {FFFFFF}Неверный код! [%.3f]', time), -1)
          return false
      elseif config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Неверный код!', -1)
          return false
      end
    end
    if text:find('Этот дом уже куплен!') and color == -10270721 then 
      if config.customization.recolor and config.main.jt and time ~= nil then 
          sampAddChatMessage(string.format(badcolor ..'[Ошибка] {FFFFFF}Этот дом уже куплен! [%.3f]', time), -1)
          return false
      elseif config.main.jt and time ~= nil then 
          sampAddChatMessage(string.format('{FF6347}[Ошибка] {FFFFFF}Этот дом уже куплен! [%.3f]', time), -1)
          return false
      elseif config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Этот дом уже куплен!', -1)
          return false
      end
    end
    if text:find('Этот дом уже кем то куплен!') and color == -10270721 then 
      if config.customization.recolor and config.main.jt and time ~= nil then
          sampAddChatMessage(string.format(badcolor ..'[Ошибка] {FFFFFF}Этот дом уже кем то куплен! [%.3f]', time), -1)
          return false
      elseif config.main.jt and time ~= nil then
          sampAddChatMessage(string.format('{FF6347}[Ошибка] {FFFFFF}Этот дом уже кем то куплен! [%.3f]', time), -1)
          return false
      elseif config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Этот дом уже кем то куплен!', -1)
          return false
      end
    end
    if text:find('Этот бизнес уже кем то куплен') and (color == -10270721 or color == -1347440641) then
      if config.customization.recolor and config.main.jt and time ~= nil then
          sampAddChatMessage(string.format(badcolor ..'[Ошибка] {FFFFFF}Этот бизнес уже кем то куплен! [%.3f]', time), -1)
          return false
      elseif config.main.jt and time ~= nil then
          sampAddChatMessage(string.format('{FF6347}[Ошибка] {FFFFFF}Этот бизнес уже кем то куплен! [%.3f]', time), -1)
          return false
      elseif config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Этот бизнес уже кем то куплен!', -1)
          return false
      end
    end
    if text:find('Не флуди!') and color == -10270721 then
      if config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Не флуди!', -1)
          return false
      end
    end
    if text:find('Вы продали ваш бизнес') and color == 1941201407 then
      if config.customization.recolor then
          sampAddChatMessage(goodcolor ..'[Информация] {FFFFFF}Вы продали ваш бизнес!', -1)
          return false
      end
    end
    if text:find('Вы продали ваш дом') and color == 1941201407 then
      if config.customization.recolor then
          sampAddChatMessage(goodcolor ..'[Информация] {FFFFFF}Вы продали ваш дом!', -1)
          return false
      end
    end
    if text:find('Этот дом только недавно слетел, он будет доступен для покупки в течении 3 часов.') and color == -10270721 then
      if config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Этот дом только недавно слетел, он будет доступен для покупки в течении 3 часов.', -1)
          return false
      end
    end
    if text:find('Этот бизнес только недавно слетел, он будет доступен для покупки в течении 3 часов.') and color == -10270721 then
      if config.customization.recolor then
          sampAddChatMessage(badcolor ..'[Ошибка] {FFFFFF}Этот дом только недавно слетел, он будет доступен для покупки в течении 3 часов.', -1)
          return false
      end
    end
    if text:find('Капча введена верно!') and color == 1941201407 then
      if config.customization.recolor then
          sampAddChatMessage(goodcolor ..'[Информация] {FFFFFF}Капча введена верно!', -1)
          return false
      end
    end
end

function floorStep(num, step)
    return num - num % step
end

function showCaptcha(dlgId, dlgTitle)
    dlgId = dlgId or trainingDlgId
    dlgTitle = dlgTitle or '{F89168}Тренировка капчи'
    removeTextdraws()
    math.randomseed(os.time() + math.floor(os.clock() * 1000000))
    for i = 1, 20 do math.random() end

    local r = math.random()^0.4
    if math.random(0, 1) == 1 then r = 1 - r end
    local scale = 0.93 + r * (1.06 - 0.94)

    t = t + 1
    sampTextdrawCreate(t, "LD_SPAC:white", 240, 116)
    sampTextdrawSetLetterSizeAndColor(t, 0, 7.3 * scale, 0x80808080)
    sampTextdrawSetBoxColorAndSize(t, 1, 0xFF1A2432, 404, 0.000000)

    t = t + 1
    sampTextdrawCreate(t, "LD_SPAC:white", 242, 119)
    sampTextdrawSetLetterSizeAndColor(t, 0, 6.5 * scale, 0x80808080)
    sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, 400, 0.000000)

    nextPos = math.random() * (31 - 30) - 30.5
    for i = 1, 4 do
        a = math.random(0, 9)
        table.insert(captchaTable, a)
        captcha = captcha..a
    end

    local lastDigit
    if not config.additional.captchazero or math.random() < config.additional.zerochance then
        lastDigit = 0
    else
        lastDigit = math.random(0, 9)
    end
    table.insert(captchaTable, lastDigit)
    captcha = captcha..lastDigit

    for i = 0, 4 do
        nextPos = nextPos + math.random() * (31 - 30) + 29.5
        t = t + 1
        sampTextdrawCreate(t, "usebox", 259 + nextPos, 124)
        sampTextdrawSetLetterSizeAndColor(t, 0, (math.random() * (5.3 - 5) + 5) * scale, 0x80808080)
        sampTextdrawSetBoxColorAndSize(t, 1, 0xFF1A2432, 30, math.random() * (26.5 - 25) + 25)
        sampTextdrawSetAlign(t, 2)
        GenerateTextDraw(captchaTable[i + 1], 259 + nextPos, 124, 3 + i * 2, scale)
    end
    captchaTable = {}
    sampShowDialog(dlgId, dlgTitle, '{FFFFFF}Введите {C6FB4A}5{FFFFFF} символов, которые\nпоявились у Вас {C6FB4A}на{FFFFFF} экране.', 'Принять', 'Отмена', 1)
    captime = os.clock()
end

function removeTextdraws()
  if t > 0 then
    for i = 1, t do sampTextdrawDelete(i) end
    t = 0
    captcha = ''
    captime = nil
  end
end

function GenerateTextDraw(id, PosX, PosY, _, scale)
    scale = scale or 1.0

    if id == 0 then
        t = t + 1
        sampTextdrawCreate(t, "LD_SPAC:white", PosX - 5, PosY + 5)
        sampTextdrawSetLetterSizeAndColor(t, 0, (math.random()*(4-3)+3)*scale, 0x80808080)
        sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX+8, 0.000000)

    elseif id == 1 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then offsetX=2; offsetBX=17 else offsetX=-3; offsetBX=-17 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX-offsetX, PosY)
            sampTextdrawSetLetterSizeAndColor(t, 0, 5.7*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end

    elseif id == 2 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then offsetX=-8; offsetY=8; offsetBX=16
            else offsetX=8; offsetY=28; offsetBX=-15 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX-offsetX, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, 0.85*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end

    elseif id == 3 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=1.1; offsetY=6 else size=1.3; offsetY=25 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX+10, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-16.5, 0.000000)
        end

    elseif id == 4 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=1.6; offsetX=-10; offsetY=0; offsetBX=7
            else size=2.75; offsetX=-10; offsetY=25; offsetBX=16 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX-offsetX, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end

    elseif id == 5 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=0.8; offsetX=6; offsetY=7; offsetBX=-15
            else size=1.2; offsetX=-10; offsetY=26; offsetBX=16 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX-offsetX, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end

    elseif id == 6 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=1; offsetX=7.5; offsetY=7; offsetBX=-15
            else size=1.1; offsetX=-10; offsetY=math.random()*(29-27)+27; offsetBX=10 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX-offsetX, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end

    elseif id == 7 then
        t = t + 1
        sampTextdrawCreate(t, "LD_SPAC:white", PosX-14, PosY+6)
        sampTextdrawSetLetterSizeAndColor(t, 0, 5.1*scale, 0x80808080)
        sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX+7, 0.000000)

    elseif id == 8 then
        local sizefor8 = math.random()*(9-8)+8
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=1.275; offsetY=8 else size=1.2; offsetY=28 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX+sizefor8, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-6, 0.000000)
        end

    elseif id == 9 then
        for i = 0, 1 do
            t = t + 1
            if i == 0 then size=1.25; offsetY=7; offsetBX=7
            else size=1.275; offsetY=26; offsetBX=16 end
            sampTextdrawCreate(t, "LD_SPAC:white", PosX+7, PosY+offsetY)
            sampTextdrawSetLetterSizeAndColor(t, 0, size*scale, 0x80808080)
            sampTextdrawSetBoxColorAndSize(t, 1, 0xFF759DA3, PosX-offsetBX, 0.000000)
        end
    end
end

function onScriptTerminate(script, quitGame)
    if script == thisScript() then
        zpDialogs.stop(quitGame)
        inicfg.save(config, "zoopark")
    end
    if resetConfig then 
        if doesFileExist('moonloader\\config\\zoopark.ini') then
            os.remove('moonloader\\config\\zoopark.ini')
        end
    end
end

function onQuitGame()
    inicfg.save(config, "zoopark")
end

function isPlayerInWorld(interior_id)
	local ip, port = sampGetCurrentServerAddress()
	local address = ("%s:%s"):format(ip, port)
	if address == "80.66.82.147:7777" then
		return (interior_id == 20)
	end
	return (interior_id == 0)
end
function find(s, p) return string.rlower(s):find(string.rlower(p), 1, true) end
function rainbow(speed, alpha) return math.floor(math.sin(os.clock() * speed) * 127 + 128), math.floor(math.sin(os.clock() * speed + 2) * 127 + 128), math.floor(math.sin(os.clock() * speed + 4) * 127 + 128), alpha end
function join_argb(a, r, g, b) local argb = b argb = bit.bor(argb, bit.lshift(g, 8)) argb = bit.bor(argb, bit.lshift(r, 16)) argb = bit.bor(argb, bit.lshift(a, 24)) return argb end
function explode_argb(argb) local a = bit.band(bit.rshift(argb, 24), 0xFF) local r = bit.band(bit.rshift(argb, 16), 0xFF) local g = bit.band(bit.rshift(argb, 8), 0xFF) local b = bit.band(argb, 0xFF) return a, r, g, b end
function convertCoord(xx,yy)
	local function limitToMap(x, y)
		if x > 3000 then
			x = 3000
		elseif x < -3000 then
			x = -3000
		end
		if y > 3000 then
			y = 3000
		elseif y < -3000 then
			y = -3000
		end
		return x, y
	end

	local mapSize = {getMapSize()}

	local multiplier = mapSize[3] / 6000

	local bottom_y = mapSize[2] + mapSize[3]
	local bottom_x = mapSize[1] + mapSize[3]
	local wx, wy = limitToMap((xx), (yy))
	local x = mapSize[1] + (wx + 3000) * multiplier
	local y = mapSize[2] + mapSize[3] - (wy + 3000) * multiplier
	return x,y
end

local russian_characters = {
    [168] = 'Ё', [184] = 'ё', [192] = 'А', [193] = 'Б', [194] = 'В', [195] = 'Г', [196] = 'Д', [197] = 'Е', [198] = 'Ж', [199] = 'З', [200] = 'И', [201] = 'Й', [202] = 'К', [203] = 'Л', [204] = 'М', [205] = 'Н', [206] = 'О', [207] = 'П', [208] = 'Р', [209] = 'С', [210] = 'Т', [211] = 'У', [212] = 'Ф', [213] = 'Х', [214] = 'Ц', [215] = 'Ч', [216] = 'Ш', [217] = 'Щ', [218] = 'Ъ', [219] = 'Ы', [220] = 'Ь', [221] = 'Э', [222] = 'Ю', [223] = 'Я', [224] = 'а', [225] = 'б', [226] = 'в', [227] = 'г', [228] = 'д', [229] = 'е', [230] = 'ж', [231] = 'з', [232] = 'и', [233] = 'й', [234] = 'к', [235] = 'л', [236] = 'м', [237] = 'н', [238] = 'о', [239] = 'п', [240] = 'р', [241] = 'с', [242] = 'т', [243] = 'у', [244] = 'ф', [245] = 'х', [246] = 'ц', [247] = 'ч', [248] = 'ш', [249] = 'щ', [250] = 'ъ', [251] = 'ы', [252] = 'ь', [253] = 'э', [254] = 'ю', [255] = 'я',
}
function string.rlower(s)
    s = tostring(s):lower()
    local strlen = s:len()
    if strlen == 0 then return s end
    s = s:lower()
    local output = ''
    for i = 1, strlen do
        local ch = s:byte(i)
        if ch >= 192 and ch <= 223 then
            output = output .. russian_characters[ch + 32]
        elseif ch == 168 then
            output = output .. russian_characters[184]
        else
            output = output .. string.char(ch)
        end
    end
    return output
end

function getMapSize()
	if fastmapEdit then
		local cx, cy = getCursorPos()
		local size = fastmapEditSize
		return cx - size / 2, cy - size / 2, size
	end
	if config.additional.fastmapSize > 0 then
		return config.additional.fastmapX, config.additional.fastmapY, config.additional.fastmapSize
	end
	return defaultMapSize()
end

function defaultMapSize()
	local sh, sw = getScreenResolution()
	local map_size = math.floor(sw * 0.8)
	sw = sw - (zoom*4.5)
	map_size = map_size + zoom
	local top_x = sh / 2 - map_size / 2
	local top_y = sw * 0.1

	return top_x,top_y,map_size
end

function SearchMarker(isRace)
    local ret_posX = 0.0
    local ret_posY = 0.0
    local ret_posZ = 0.0
    local isFind = false

    for id = 0, 31 do
        local MarkerStruct = 0
        if isRace then MarkerStruct = 0xC7F168 + id * 56
        else MarkerStruct = 0xC7DD88 + id * 160 end
        local MarkerPosX = representIntAsFloat(readMemory(MarkerStruct + 0, 4, false))
        local MarkerPosY = representIntAsFloat(readMemory(MarkerStruct + 4, 4, false))
        local MarkerPosZ = representIntAsFloat(readMemory(MarkerStruct + 8, 4, false))

        if MarkerPosX ~= 0.0 or MarkerPosY ~= 0.0 or MarkerPosZ ~= 0.0 then
            ret_posX = MarkerPosX
            ret_posY = MarkerPosY
            ret_posZ = MarkerPosZ
            isFind = true
        end
    end

    return isFind, ret_posX, ret_posY, ret_posZ
end

function hexColorToArgb(hex, a)
	local h = tostring(hex or ''):gsub('[^%x]', '')
	if #h ~= 6 then h = 'E60F0F' end
	return join_argb(a, tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
end

autoExit = { armed = false, armedAt = 0 }
AUTOEXIT_DOOR = { x = 368.642, y = 162.187, z = 1025.789, interior = 3 }
AUTOEXIT_CAPTION = '\194\251\245\238\228\251'

pcall(ffi.cdef, 'void keybd_event(uint8_t bVk, uint8_t bScan, uint32_t dwFlags, uintptr_t dwExtraInfo);')

function autoExitTap(vk, sc)
    pcall(function() ffi.C.keybd_event(vk, sc, 0, 0) end)
    wait(15)
    pcall(function() ffi.C.keybd_event(vk, sc, 2, 0) end)
    wait(25)
end

function autoExitRelease(vk, sc)
    pcall(function() ffi.C.keybd_event(vk, sc, 2, 0) end)
end

function autoExitArm(source)
    local a = autoExit
    if a.armed or not config.additional.autoExit then return end
    a.armed = true
    a.armedAt = os.clock()
    print('[zoopark] autoexit armed (' .. source .. ')')
end


function autoExitOnDialog(title, text)
    if not config.additional.autoExit then return end
    local t = tostring(title or ''):gsub('{%x%x%x%x%x%x}', '')
    local x = tostring(text or ''):gsub('{%x%x%x%x%x%x}', '')
    if t:find('Разрешение на покупку имущества', 1, true)
        and x:find('Вы успешно приобрели разрешение', 1, true) then
        autoExitArm('dialog')
    end
end


zpDialogs = { old = nil, conflict = false }
do




local function createNativeCursor()
    local ffi = require('ffi')
    local bit = require('bit')
    local api = {}
    local M = {installed=false, enabled=true, serverFrozen=false}
    local S = {keyboardOwned=false, mouseShown=nil, dragging=nil, lastLeft=false}
    local KEY = 0x541DF5
    local MOUSE = 0x746ED0
    local MOUSE_CALL_ADDR, MOUSE_TEST_ADDR = 0x53F417, 0x53F41F
    local MOUSE_CALL, MOUSE_LOCK = string.char(0xE8,0xB4,0x7A,0x20,0), string.rep(string.char(0x90),5)
    local MOUSE_TEST, MOUSE_TEST_LOCK = string.char(0x85,0xC0,0x0F,0x8C), string.char(0x33,0xC0,0x0F,0x84)
    local MODE_HEAD = string.char(0x55,0x8B,0xEC,0x8B,0x45,0x08)
    local KEY_CALL = string.char(0xE8,0x46,0xF3,0xFE,0xFF)
    local KEY_LOCK = string.rep(string.char(0x90),5)
    local MOUSE_HEAD = string.char(0xA1,0x54,0x70,0xC1,0x00)
    local function hex(h) return (h:gsub('%x%x',function(v) return string.char(tonumber(v,16)) end)) end
    local function log(s) print('[Native CursorPatch] '..tostring(s)) end
    local function address(p) return tonumber(ffi.cast('uintptr_t',p)) end
    local function ptr(a) return ffi.cast('void*',a) end
    local function le(v)
        v=v%4294967296
        return string.char(v%256,math.floor(v/256)%256,math.floor(v/65536)%256,math.floor(v/16777216)%256)
    end
    local function jmp(from,to) return string.char(0xE9)..le(to-from-5) end
    local function declare(s) pcall(ffi.cdef,s) end
    local function setupAPI()
        if not ffi.abi('32bit') or ffi.os~='Windows' then error('Windows x86 required') end
        declare('void* __stdcall GetModuleHandleA(const char*);')
        declare('void* __stdcall VirtualAlloc(void*, size_t, unsigned long, unsigned long);')
        declare('int __stdcall VirtualFree(void*, size_t, unsigned long);')
        declare('int __stdcall VirtualProtect(void*, size_t, unsigned long, unsigned long*);')
        declare('size_t __stdcall VirtualQuery(const void*, void*, size_t);')
        declare('void* __stdcall GetCurrentProcess(void);')
        declare('unsigned long __stdcall GetCurrentProcessId(void);')
        declare('int __stdcall FlushInstructionCache(void*, const void*, size_t);')
        declare('void* __stdcall GetForegroundWindow(void);')
        declare('unsigned long __stdcall GetWindowThreadProcessId(void*, unsigned long*);')
        declare('short __stdcall GetAsyncKeyState(int);')
        declare('int __stdcall GetCursorPos(void*);')
        declare('int __stdcall SetCursorPos(int,int);')
        declare('int __stdcall ScreenToClient(void*,void*);')
        declare([[typedef struct { void* base; void* allocation; uint32_t allocationProtect;
          size_t regionSize; uint32_t state; uint32_t protect; uint32_t kind; } ZCP_MBI;]])
        local k,u=ffi.load('kernel32'),ffi.load('user32')
        local function bind(lib,name,signature) return ffi.cast(signature,lib[name]) end
        api.module=bind(k,'GetModuleHandleA','void* (__stdcall*)(const char*)')
        api.alloc=bind(k,'VirtualAlloc','void* (__stdcall*)(void*,size_t,uint32_t,uint32_t)')
        api.free=bind(k,'VirtualFree','int (__stdcall*)(void*,size_t,uint32_t)')
        api.protect=bind(k,'VirtualProtect','int (__stdcall*)(void*,size_t,uint32_t,uint32_t*)')
        api.query=bind(k,'VirtualQuery','size_t (__stdcall*)(const void*,void*,size_t)')
        api.process=bind(k,'GetCurrentProcess','void* (__stdcall*)(void)')
        api.pid=bind(k,'GetCurrentProcessId','uint32_t (__stdcall*)(void)')
        api.flush=bind(k,'FlushInstructionCache','int (__stdcall*)(void*,const void*,size_t)')
        api.window=bind(u,'GetForegroundWindow','void* (__stdcall*)(void)')
        api.windowPid=bind(u,'GetWindowThreadProcessId','uint32_t (__stdcall*)(void*,uint32_t*)')
        api.key=bind(u,'GetAsyncKeyState','int16_t (__stdcall*)(int)')
        api.getMouse=bind(u,'GetCursorPos','int (__stdcall*)(void*)')
        api.setMouse=bind(u,'SetCursorPos','int (__stdcall*)(int,int)')
        api.toClient=bind(u,'ScreenToClient','int (__stdcall*)(void*,void*)')
        
        S.kernel,S.user=k,u
        S.info=ffi.new('ZCP_MBI[1]')
        S.protection=ffi.new('uint32_t[1]')
        S.point=ffi.new('int32_t[2]')
        S.pid=ffi.new('uint32_t[1]')
    end
    local function region(a,n,write)
        if not a or a<0x10000 or a+n>0x100000000 then return false end
        if api.query(ptr(a),S.info,ffi.sizeof(S.info))==0 then return false end
        local m=S.info[0]
        local p=tonumber(m.protect)
        if tonumber(m.state)~=0x1000 or bit.band(p,0x101)~=0 then return false end
        if address(m.base)+tonumber(m.regionSize)<a+n then return false end
        if write and bit.band(p,0xff)~=0x04 and bit.band(p,0xff)~=0x08
            and bit.band(p,0xff)~=0x40 and bit.band(p,0xff)~=0x80 then return false end
        return true
    end
    local function bytes(a,n)
        if not region(a,n,false) then return nil end
        return ffi.string(ffi.cast('const char*',a),n)
    end
    local function uint(a)
        if not region(a,4,false) then return nil end
        return tonumber(ffi.cast('const uint32_t*',a)[0])
    end
    local function int(a)
        if not region(a,4,false) then return nil end
        return tonumber(ffi.cast('const int32_t*',a)[0])
    end
    local function byte(a)
        if not region(a,1,false) then return nil end
        return tonumber(ffi.cast('const uint8_t*',a)[0])
    end
    local function setInt(a,v)
        if not region(a,4,true) then return false end
        ffi.cast('int32_t*',a)[0]=v
        return true
    end
    local function writeCode(a,expected,replacement)
        if #expected~=#replacement or bytes(a,#expected)~=expected then return false,'unexpected bytes' end
        if api.protect(ptr(a),#replacement,0x40,S.protection)==0 then return false,'VirtualProtect failed' end
        local old=tonumber(S.protection[0])
        local ok,err=pcall(ffi.copy,ptr(a),replacement,#replacement)
        local restored=api.protect(ptr(a),#replacement,old,S.protection)~=0
        api.flush(api.process(),ptr(a),#replacement)
        if not ok then return false,tostring(err) end
        if not restored then log('Could not restore original page protection') end
        return bytes(a,#replacement)==replacement
    end
    local function focus()
        local w=api.window()
        if w==nil then return nil end
        api.windowPid(w,S.pid)
        return tonumber(S.pid[0])==tonumber(api.pid()) and w or nil
    end
    local function pe(base,entry,stamp,imageSize)
        if bytes(base,2)~='MZ' then return false end
        local offset=uint(base+0x3c)
        if not offset or offset>0x1000 then return false end
        local h=base+offset
        return bytes(h,4)=='PE\0\0' and bytes(h+4,2)==hex('4c01')
            and uint(h+8)==stamp and uint(h+0x28)==entry and uint(h+0x50)==imageSize
    end
    local function matches(a,h) return bytes(a,#h/2)==hex(h) end
    local function verifyBuild()
        local sa=api.module(nil)
        local samp=api.module('samp.dll')
        if sa==nil or samp==nil then return false,'game modules not loaded' end
        S.base=address(samp)
        if address(sa)~=0x400000 or not pe(0x400000,0x424570,0x437101ca,0x1177000) then
            return false,'GTA SA executable differs from supplied build'
        end
        if not pe(S.base,0xCC4D0,0x5c0b4243,0x27E000) then
            return false,'SA-MP executable differs from supplied R3 build'
        end
        if not matches(S.base+0x9ffe0,'558bec8b450883f80256578bf1756f') then
            return false,'SA-MP cursor function already modified (remove old ASI)'
        end
        if not matches(KEY-5,'b99801b700') or not matches(KEY+5,'b99801b700e89cf6feff') then
            return false,'GTA keyboard code differs'
        end
        local k=bytes(KEY,5)
        if k~=KEY_CALL and k~=KEY_LOCK then return false,'GTA keyboard call already modified' end
        if not matches(MOUSE,'a15470c1008b481c85c97506b801000000c3') then
            return false,'mouse function already modified (remove old ASI)'
        end
        local mc,mt=bytes(MOUSE_CALL_ADDR,5),bytes(MOUSE_TEST_ADDR,4)
        if (mc~=MOUSE_CALL and mc~=MOUSE_LOCK) or (mt~=MOUSE_TEST and mt~=MOUSE_TEST_LOCK) then
            return false,'GTA mouse update code already modified'
        end
        return true
    end
    local function cefActive()
        if not S.cefQuery and not S.cefTried then
            S.cefTried=true
            if api.module('vorbisFile.dll')~=nil then
                local ok,lib,fn=pcall(function()
                    declare('uint8_t __cdecl IsCefMenuActive(void);')
                    local d=ffi.load('vorbisFile.dll')
                    return d,d.IsCefMenuActive
                end)
                if ok then S.cefLib,S.cefQuery=lib,fn end
            end
        end
        if not S.cefQuery then return false end
        local ok,v=pcall(S.cefQuery)
        return ok and tonumber(v)==1
    end
    local function nativeDialog()
        return sampIsDialogActive()
    end
    local function dialogInfo()
        local d=uint(S.base+0x26E898)
        if not d or d==0 or not region(d,0x34,false) then return nil end
        if uint(d+0x28)~=1 then return nil end
        local style=int(d+0x2c)
        if not style or style<0 or style>5 then return nil end
        return d,style
    end
    local function typing()
        if sampIsChatInputActive() or isSampfuncsConsoleActive() then return true end
        if not nativeDialog() then return false end
        local d,style=dialogInfo()
        if not d then return true end
        if style==1 or style==3 then
            
            local edit=uint(d+0x24)
            if not edit or edit==0 then return true end
            local f=byte(edit+6)
            return f==nil or f~=0
        end
        return false
    end
    local function cursorVisible(visible)
        if S.mouseShown==visible then return end
        local d=uint(S.base+0x26E888)
        if not d or d==0 then return end
        local tablePtr=uint(d)
        local fn=tablePtr and uint(tablePtr+0x30)
        if not fn or fn==0 or not region(fn,1,false) then return end
        local show=ffi.cast('int (__stdcall*)(void*,int)',fn)
        show(ptr(d),visible and 1 or 0)
        S.mouseShown=visible
    end
    local function restoreKeyboard(keepStockLock)
        if S.keyboardOwned then
            S.keyboardOwned=false
            if keepStockLock and bytes(KEY,5)==KEY_CALL then
                writeCode(KEY,KEY_CALL,KEY_LOCK)
            end
        end
    end
    local function stockLockForText()
        if not isSampAvailable() then return false end
        local m=sampGetCursorMode()
        return (m==1 or m==2) and (nativeDialog() or sampIsChatInputActive())
    end
    local function restoreMouseCode(keepStockLock)
        if S.mouseCallOwned then
            S.mouseCallOwned=false
            if keepStockLock and bytes(MOUSE_CALL_ADDR,5)==MOUSE_CALL then
                writeCode(MOUSE_CALL_ADDR,MOUSE_CALL,MOUSE_LOCK)
            end
        end
        if S.mouseTestOwned then
            S.mouseTestOwned=false
            if keepStockLock and bytes(MOUSE_TEST_ADDR,4)==MOUSE_TEST then
                writeCode(MOUSE_TEST_ADDR,MOUSE_TEST,MOUSE_TEST_LOCK)
            end
        end
    end
    local function release()
        S.releasedAt=nil
        S.rmb=false
        S.savedX,S.savedY=nil,nil
        S.prepareMouse=false
        if S.flags then S.flags[0]=0; S.flags[1]=0 end
        if S.keyboardOwned then restoreKeyboard(stockLockForText() and not cefActive()) end
        if S.mouseCallOwned or S.mouseTestOwned then
            local m=isSampAvailable() and sampGetCursorMode() or -1
            restoreMouseCode((m==2 or m==3) and (nativeDialog() or sampIsScoreboardOpen()) and not cefActive())
        end
        if S.mouseShown==false and isSampAvailable() and (nativeDialog() or sampIsScoreboardOpen())
            and not cefActive() then pcall(cursorVisible,true) end
        S.mouseShown=nil
        S.dragging=nil
        S.lastLeft=false
    end
    local function drag(w)
        local left=bit.band(tonumber(api.key(1)),0x8000)~=0
        local newPress=left and not S.lastLeft
        S.lastLeft=left
        if not left or not nativeDialog() or (S.flags and S.flags[1]~=0) then
            S.dragging=nil; return
        end
        local d=dialogInfo()
        if not d then S.dragging=nil; return end
        local panel=uint(d+0x1c)
        if not panel or panel==0 or not region(panel+0x116,20,true) or not region(d+4,8,true) then
            S.dragging=nil; return
        end
        if api.getMouse(S.point)==0 or api.toClient(w,S.point)==0 then return end
        local x,y=tonumber(S.point[0]),tonumber(S.point[1])
        local px,py=int(panel+0x116),int(panel+0x11a)
        local width,caption=int(panel+0x11e),int(panel+0x126)
        if not px or not py or not width or not caption or width<=0 or width>16384
            or caption<=0 or caption>256 then S.dragging=nil; return end
        if S.dragging and S.dragging.dialog~=d then S.dragging=nil end
        if not S.dragging and newPress and x>=px and x<px+width and y>=py and y<py+caption then
            S.dragging={dialog=d,ox=x-px,oy=y-py}
        end
        if S.dragging then
            local nx,ny=x-S.dragging.ox,y-S.dragging.oy
            setInt(d+4,nx); setInt(d+8,ny)
            setInt(panel+0x116,nx); setInt(panel+0x11a,ny)
        end
    end
    local mouseTemplate=hex('ff742404b811111111ffd083c404833d2222222200747885c0787450568b74240c85f67468f6460d807448833d3333333300751c6844444444b866666666ffd085c0742fc7053333333301000000eb13ff3555555555ff3544444444b877777777ffd0c7460c00000000c7461000000000eb1ac705333333330000000031c0890689460489460889460c8946105e58c3')
    
    
    
    local function makeMouseCode(tramp,data)
        local values={tramp,data,data+4,data+8,data+12,address(api.getMouse),address(api.setMouse)}
        local out,pos={},1
        while pos<=#mouseTemplate do
            local mark=mouseTemplate:byte(pos)
            local i=mark/17
            if i>=1 and i<=7 and i==math.floor(i)
                and mouseTemplate:sub(pos,pos+3)==string.rep(string.char(mark),4) then
                out[#out+1]=le(values[i]); pos=pos+4
            else
                out[#out+1]=mouseTemplate:sub(pos,pos); pos=pos+1
            end
        end
        return table.concat(out)
    end
    local modeTemplate=hex("833d2222222200742a8b44240483f802741b83f8037416c7052222222200000000c7053333333300000000eb06894161c208005589e58b45086888888888c3")
    local function makeModeCode(data,resume)
        local values={[2]=data,[3]=data+4,[8]=resume}
        local out,pos={},1
        while pos<=#modeTemplate do
            local mark=modeTemplate:byte(pos)
            local i=mark/17
            if values[i] and modeTemplate:sub(pos,pos+3)==string.rep(string.char(mark),4) then
                out[#out+1]=le(values[i]); pos=pos+4
            else
                out[#out+1]=modeTemplate:sub(pos,pos); pos=pos+1
            end
        end
        return table.concat(out)
    end
    local function cleanupHooks()
        if S.flags then S.flags[0]=0; S.flags[1]=0 end
        local function undo(a,head,patch)
            if not patch then return true end
            local current=bytes(a,#head)
            if current==head then return true end
            if current==patch then return writeCode(a,patch,head) end
            return false
        end
        local mouseOK=undo(MOUSE,MOUSE_HEAD,S.jump)
        local modeOK=undo(S.modeAddr,MODE_HEAD,S.modeJump)
        if mouseOK and modeOK then
            if S.code~=nil then api.free(S.code,0,0x8000) end
            if S.data~=nil then api.free(S.data,0,0x8000) end
            S.code,S.data,S.flags,S.jump,S.modeJump=nil,nil,nil,nil,nil
            return true
        end
        log('External hook detected; allocation left inactive for safety.')
        return false
    end
    function M.install()
        if M.installed then return true end
        if S.code~=nil then return false,'Previous hooks could not be restored; restart game' end
        local ok,err=pcall(function()
            setupAPI()
            local valid,reason=verifyBuild()
            if not valid then error(reason) end
            S.data=api.alloc(nil,4096,0x3000,0x04)
            if S.data==nil then error('flag allocation failed') end
            S.flags=ffi.cast('uint32_t*',S.data)
            S.flags[0]=0; S.flags[1]=0
            S.code=api.alloc(nil,4096,0x3000,0x04)
            if S.code==nil then error('code allocation failed') end
            local b=address(S.code)
            
            local tramp=MOUSE_HEAD..jmp(b+5,MOUSE+5)
            local hook=makeMouseCode(b,address(S.data))
            ffi.copy(ptr(b),tramp,#tramp)
            ffi.copy(ptr(b+32),hook,#hook)
            S.modeAddr=S.base+0x9FFE0
            local modeHook=makeModeCode(address(S.data),S.modeAddr+6)
            ffi.copy(ptr(b+256),modeHook,#modeHook)
            if api.protect(S.code,4096,0x20,S.protection)==0 then error('code protection failed') end
            api.flush(api.process(),S.code,4096)
            S.jump=jmp(MOUSE,b+32)
            local written,reason=writeCode(MOUSE,MOUSE_HEAD,S.jump)
            if not written then error('mouse hook: '..tostring(reason)) end
            S.modeJump=jmp(S.modeAddr,b+256)..string.char(0x90)
            written,reason=writeCode(S.modeAddr,MODE_HEAD,S.modeJump)
            if not written then error('cursor mode hook: '..tostring(reason)) end
            M.installed=true
            log('Installed for verified SA-MP 0.3.7-R3. Native key bindings preserved.')
        end)
        if not ok then
            log(err)
            pcall(cleanupHooks)
            return false,tostring(err)
        end
        return true
    end
    function M.beforeDialog(id,style,allow)
        if not M.installed or not S.flags then return end
        local menu=style==0 or style==2 or style==4 or style==5
        if not menu or id<0 or id>=32768 or not allow or not M.enabled or M.serverFrozen then
            if S.flags[0]~=0 then release() end
            return
        end
        if not isSampAvailable() or not focus() or isPauseMenuActive() or cefActive()
            or typing() or sampIsScoreboardOpen() then return end
        if type(sampSetCursorMode)~="function" or sampGetCursorMode()~=0 or nativeDialog() then return end
        if bytes(KEY,5)~=KEY_CALL or bytes(MOUSE_CALL_ADDR,5)~=MOUSE_CALL
            or bytes(MOUSE_TEST_ADDR,4)~=MOUSE_TEST then return end
        S.keyboardOwned=true
        S.mouseCallOwned=true
        S.mouseTestOwned=true
        S.flags[1]=0
        S.prepareMouse=true
        S.flags[0]=1
    end
    local function rightButton(down)
        if down then
            if S.rmb then return end
            S.releasedAt=nil
            S.rmb=true
            S.dragging=nil
            if S.flags[1]~=0 then
                local p=ffi.cast('int32_t*',S.data)
                S.savedX,S.savedY=tonumber(p[2]),tonumber(p[3])
            elseif api.getMouse(S.point)~=0 then
                S.savedX,S.savedY=S.point[0],S.point[1]
            end
            if S.mouseShown~=false then cursorVisible(false) end
        else
            S.flags[1]=0
            if S.rmb then S.releasedAt=getGameTimer() end
            if S.rmb and S.savedX then api.setMouse(S.savedX,S.savedY) end
            S.savedX,S.savedY=nil,nil
            S.rmb=false
            if S.releasedAt then
                if (getGameTimer()-S.releasedAt)%4294967296<50 then return end
                S.releasedAt=nil
            end
            if S.mouseShown~=true then cursorVisible(true) end
        end
    end
    function M.press()
        if not M.installed or not S.flags or S.flags[0]==0 or S.prepareMouse or S.rmb then return end
        if focus() and isSampAvailable() and not isPauseMenuActive() and not cefActive()
            and (nativeDialog() or sampIsScoreboardOpen()) and not typing() then
            rightButton(true)
        end
    end
    function M.tick(allow)
        if not M.installed then return end
        local w=focus()
        local mode=isSampAvailable() and sampGetCursorMode() or -1
        local native=isSampAvailable() and (nativeDialog() or sampIsScoreboardOpen())
        local eligible=M.enabled and allow~=false and w and native and (mode==2 or mode==3)
            and not M.serverFrozen and not isPauseMenuActive() and not cefActive()
            and not typing()
        if not eligible then release(); return end
        if S.prepareMouse then
            S.prepareMouse=false
            S.flags[0]=0
            S.mouseShown=nil
            sampSetCursorMode(3)
        end
        local k=bytes(KEY,5)
        if k==KEY_LOCK then
            local success,err=writeCode(KEY,KEY_LOCK,KEY_CALL)
            if not success then error('keyboard update: '..tostring(err)) end
            S.keyboardOwned=true
        elseif k~=KEY_CALL then
            error('keyboard code changed by another module')
        end
        local function unlock(addr,stock,locked,owner)
            local state=bytes(addr,#stock)
            if state==locked then
                local ok,err=writeCode(addr,locked,stock)
                if not ok then error('mouse update: '..tostring(err)) end
                S[owner]=true
            elseif state~=stock then
                error('mouse update changed by another module')
            end
        end
        unlock(MOUSE_CALL_ADDR,MOUSE_CALL,MOUSE_LOCK,'mouseCallOwned')
        unlock(MOUSE_TEST_ADDR,MOUSE_TEST,MOUSE_TEST_LOCK,'mouseTestOwned')
        S.flags[0]=1
        local right=bit.band(tonumber(api.key(2)),0x8000)~=0
        rightButton(right)
        if not right then drag(w) end
    end
    function M.setControllable(v)
        M.serverFrozen=(v==false or v==0)
        if M.serverFrozen and M.installed then release() end
    end
    function M.reset()
        if M.installed then release() end
        M.serverFrozen=false
    end
    function M.uninstall()
        if not M.installed then return end
        pcall(release)
        M.installed=false
        cleanupHooks()
    end
    return M
end

local nativeCursor = createNativeCursor()
function zpDialogs.press()
    pcall(nativeCursor.press)
end
local nativeAttempted = false
local dll, toggleFn, areEnabledFn
local pendingCurrencyInfo
local pendingMode, lastError
local nextCheck = 0
local restoreCef = nil
local function uiClock()
    if type(getGameTimer) == 'function' then return getGameTimer() / 1000 end
    return os.time()
end
local fastUntil, retryAt, failures = 0, 0, 0
local lastGamestate
local function retryLater()
    failures = failures + 1
    retryAt = uiClock() + math.min(30, 2 ^ math.min(5, failures))
end
local menusApplied = false
local menusRefresh = 0
local menuErrorLogged = false



local MENU_JS = [=[
(() => {
  const legacy = true;
  let state = window.__zpLegacyMenus;
  const hadState = !!state;
  if (!state) state = window.__zpLegacyMenus = { active: false, original: null, wrapper: null };
  state.active = legacy;
  const isScoreboard = name => /score|(?:^|[._-])tab(?:$|[._-])|tab$|tab(?:list|menu|show|hide|toggle|enable)/i.test(name);
  const emit = (name, value) => {
    try {
      if (typeof window.executeEvent === 'function')
        window.executeEvent(name, JSON.stringify([value]));
    } catch (_) {}
  };
  if (legacy) {
    if (typeof window.executeEvent === 'function' && window.executeEvent !== state.wrapper) {
      const original = window.executeEvent;
      const wrapper = function(evt, ...args) {
        const name = String(evt).toLowerCase();
        if (state.active && isScoreboard(name) && /show|toggle|enable/.test(name)
            && !/disable/.test(name)) return;
        return original.apply(this, [evt, ...args]);
      };
      state.original = original;
      state.wrapper = wrapper;
      window.executeEvent = wrapper;
    }
    try {
      if (window.cef && typeof window.cef.HandleGameMenu === 'function')
        window.cef.HandleGameMenu(false);
    } catch (_) {}
    state.restored = false;
    if (!state.nativeKeys) state.nativeKeys = [];
    try {
      if (window.cef) {
        for (const key in window.cef) {
          if (isScoreboard(key) && typeof window.cef[key] === 'function') {
            try {
              window.cef[key](false);
              if (!state.nativeKeys.includes(key)) state.nativeKeys.push(key);
            } catch (_) {}
          }
        }
      }
    } catch (_) {}
  } else {
    if (state.wrapper && window.executeEvent === state.wrapper)
      window.executeEvent = state.original;
    state.original = null;
    state.wrapper = null;


    try {
      if (window.cef && hadState && !state.restored) {
        const keys = state.nativeKeys || Object.keys(window.cef).filter(isScoreboard);
        for (const key of keys) {
          if (typeof window.cef[key] === 'function') {
            try { window.cef[key](true); } catch (_) {}
          }
        }
        state.nativeKeys = [];
        state.restored = true;
      }
    } catch (_) {}
  }
  emit('event.mainMenu.setMainMenuDisabled', legacy);
  emit('event.scoreboard.setDisabled', legacy);
  emit('event.scoreboard.setScoreboardDisabled', legacy);
})();
]=]

local function applyMenus(oldMode)
    local code = oldMode and MENU_JS or MENU_JS:gsub('const legacy = true;', 'const legacy = false;', 1)
    menusRefresh = uiClock() + 2
    local ok, err = pcall(visualCEF, code, false)
    if not ok then
        if not menuErrorLogged then
            menuErrorLogged = true
            print('[zoopark] legacy ESC/TAB: ' .. tostring(err))
        end
        return false
    end
    menusApplied = oldMode
    return true
end

function zpDialogs.onMenuKey()
    if zpDialogs.old and not zpDialogs.conflict and not sampIsChatInputActive()
        and not isSampfuncsConsoleActive() then
        applyMenus(true)
    end
end

local function externalLoaded()
    local ok, list = pcall(function() return script.list() end)
    if not ok or type(list) ~= 'table' then return false end
    for _, sc in pairs(list) do
        if tostring(sc.filename):lower() == 'oldui.lua' then return true end
    end
    return false
end

local function loadDll()
    if dll and toggleFn and areEnabledFn then return true end
    local ok, lib, toggle, enabled = pcall(function()
        
        pcall(ffi.cdef, [[
            void __cdecl ToggleCefDialogs(int enabled);
            uint8_t __cdecl AreCefDialogsEnabled(void);
        ]])
        local path = getGameDirectory() .. '\\vorbisFile.dll'
        local library
        if doesFileExist(path) then
            library = ffi.load(path)
        else
            library = ffi.load('vorbisFile.dll')
        end
        return library, library.ToggleCefDialogs, library.AreCefDialogsEnabled
    end)
    if not ok then
        lastError = 'DLL: ' .. tostring(lib)
        return false
    end
    dll, toggleFn, areEnabledFn = lib, toggle, enabled
    lastError = nil
    return true
end

local function readState()
    if not areEnabledFn then return nil end
    local ok, result = pcall(areEnabledFn)
    if not ok then
        lastError = 'проверка AreCefDialogsEnabled: ' .. tostring(result)
        return nil
    end
    
    if tonumber(result) == 0 then return true end
    if tonumber(result) == 1 then return false end
    lastError = 'проверка AreCefDialogsEnabled: ' .. tostring(result)
    return nil
end

local function reportError()
    print('[zoopark] dialog error: ' .. tostring(lastError or 'unknown'))
    if not dll then
        msg('Не удалось загрузить vorbisFile.dll (подробности в moonloader.log)', 'bad')
    else
        msg('Не удалось переключить диалоги (подробности в moonloader.log)', 'bad')
    end
end

local function finishMode(oldMode, save)
    failures, retryAt = 0, 0
    if not oldMode then pendingCurrencyInfo = nil end
    applyMenus(oldMode)
    if save then
        config.dialogs.old = oldMode
        config.dialogs.migrated = true
        inicfg.save(config, 'zoopark')
        msg('Диалоги: ' .. zpDialogs.label(), 'good')
    end
end

local function setMode(oldMode, save)
    if not loadDll() then return false end
    local before = readState()
    if before == nil then return false end
    zpDialogs.old = before
    if before == oldMode then
        finishMode(oldMode, save)
        return true
    end
    local ok, err = pcall(toggleFn, oldMode and 0 or 1)
    if not ok then
        lastError = 'ToggleCefDialogs: ' .. tostring(err)
        return false
    end
    if restoreCef == nil then restoreCef = before end
    
    pendingMode = { old = oldMode, save = save, deadline = uiClock() + 3 }
    return true
end

local function verifyMode()
    if not pendingMode then return end
    zpDialogs.old = readState()
    if zpDialogs.old == pendingMode.old then
        local p = pendingMode
        pendingMode = nil
        finishMode(p.old, p.save)
    elseif uiClock() >= pendingMode.deadline then
        lastError = 'ToggleCefDialogs did not confirm requested mode; actual old=' .. tostring(zpDialogs.old)
        pendingMode = nil
        retryLater()
        if failures == 1 then reportError() end
    end
end

function zpDialogs.onControllable(v)
    nativeCursor.setControllable(v)
end

function zpDialogs.label()
    if zpDialogs.conflict then return 'конфликт oldui.lua' end
    if pendingMode then return 'переключение...' end
    if zpDialogs.old == nil then return 'недоступно' end
    return zpDialogs.old and 'старые (SA-MP)' or 'новые (CEF)'
end

function zpDialogs.toggle()
    if pendingMode then return end
    if zpDialogs.conflict or externalLoaded() then
        zpDialogs.conflict = true
        msg('Отключите отдельный oldui.lua и перезагрузите Zoopark', 'bad')
        return
    end
    zpDialogs.conflict = false
    if not loadDll() then reportError(); return end
    local actual = readState()
    if actual == nil then reportError(); return end
    if sampIsDialogActive() then
        msg('Сначала закройте открытый диалог', 'bad')
        return
    end
    if not setMode(not actual, true) then reportError(); return end
    verifyMode()
end

local function closeTimeWidget()
    local bs = raknetNewBitStream()
    local ok, err = pcall(function()
        raknetBitStreamWriteInt8(bs, 220)
        raknetBitStreamWriteInt8(bs, 0)
        raknetBitStreamWriteInt8(bs, 27)
        raknetBitStreamWriteInt8(bs, 64)
        raknetSendBitStream(bs)
    end)
    raknetDeleteBitStream(bs)
    if not ok then error(err) end
end

-- OldTime uses the normal /time response. No global Arizona event parser.
local oldTimeRequest
local oldTimeTimeout = 5
local oldTimeLimit = 8192

local function oldTimeActive()
    return zpDialogs.old and not zpDialogs.conflict and not pendingMode
end

function zpDialogs.requestOldTime()
    if oldTimeActive() then oldTimeRequest = uiClock() end
end

local function expireOldTime(now)
    if not oldTimeRequest then return end
    if not oldTimeActive() or now < oldTimeRequest then
        oldTimeRequest = nil
    elseif now - oldTimeRequest >= oldTimeTimeout then
        oldTimeRequest = nil
        print('[zoopark] OldTime: no matching /time reply, kept the original display')
    end
end

-- Limit native reads to the display layout from the supplied init.lua.
local function readTimeDisplay(bs)
    local bits = raknetBitStreamGetNumberOfBitsUsed(bs)
    if bits < 80 or bits > (oldTimeLimit * 2 + 64) * 8 then return end
    raknetBitStreamSetReadOffset(bs, 0)
    if raknetBitStreamReadInt8(bs) % 256 ~= 220 or raknetBitStreamReadInt8(bs) ~= 17 then return end
    raknetBitStreamIgnoreBits(bs, 32)
    local size = raknetBitStreamReadInt16(bs) % 65536
    local encoded = raknetBitStreamReadInt8(bs)
    if size < 16 or size > oldTimeLimit then return end
    local remaining = raknetBitStreamGetNumberOfUnreadBits(bs)
    if remaining ~= bits - 72 then return end
    local text
    if encoded == 0 then
        if remaining ~= size * 8 then return end
        text = raknetBitStreamReadString(bs, size)
    elseif encoded == 1 then
        if remaining < 8 or remaining > (size * 2 + 32) * 8 then return end
        text = raknetBitStreamDecodeString(bs, size + 1)
    end
    if type(text) ~= 'string' then return end
    if #text == size then return text end
end

local function timePayload(text)
    if not text:find('playedHour', 1, true) then return end
    local payload = text:match('^%s*(.-)%s*$')
    -- Accept a single display event or an already unpacked JSON object/array.
    if payload:sub(1, 1) ~= '[' and payload:sub(1, 1) ~= '{' then
        local name, arg = payload:match([[^window%.executeEvent%s*%(%s*['"]([%w_%.:%-]+)['"]%s*,%s*(.-)%s*%);?%s*$]])
        if not name or not arg or arg:find('window.executeEvent', 1, true) then return end
        local quote = arg:sub(1,1)
        if quote == string.char(96) or quote == "'" or quote == '"' then
            if arg:sub(-1) ~= quote then return end
            arg = arg:sub(2, -2)
            if quote == '"' then arg = arg:gsub([[\"]], '"') end
        end
        payload = arg
    end
    if not payload:find('"playedHour"', 1, true) then return end
    local ok, obj = pcall(decodeJson, payload)
    if not ok or type(obj) ~= 'table' then return end
    -- Time data can be the object itself or one of the event's arguments.
    local value = obj.playedHour
    for _, arg in ipairs(obj) do
        if type(arg) == 'table' and arg.playedHour ~= nil then
            if value ~= nil then return end
            value = arg.playedHour
        end
    end
    if type(value) == 'string' and value:match('^%d+$') then value = tonumber(value) end
    if type(value) == 'number' and value >= 0 and value <= 2147483647 and value % 1 == 0 then
        return value
    end
end

local function showOldTime(played)
    local stamp = os.time() + 3 * 3600
    local t = os.date('!*t', stamp)
    printStyledString(
        ('~y~%02d %s~n~~w~%02d:%02d~n~ ~g~ Played ~w~%d min.'):format(
            t.day, os.date('!%B', stamp), t.hour, t.min, math.floor(played / 60)),
        1500, 2)
    closeTimeWidget()
end

local function handleTimeReply(bs)
    expireOldTime(uiClock())
    if not oldTimeRequest or not bs or bs == 0 then return end
    local original = raknetBitStreamGetReadOffset(bs)
    if type(original) ~= 'number' or original < 0 then return end
    local ok, text = pcall(readTimeDisplay, bs)
    raknetBitStreamSetReadOffset(bs, original)
    if not ok or not text then return end
    local played = timePayload(text)
    if played == nil then return end
    oldTimeRequest = nil
    showOldTime(played)
    return false
end

local function setupOldTime()
    addEventHandler('onReceivePacket', function(id, bs)
        if id ~= 220 or not oldTimeRequest then return end
        local ok, result = pcall(handleTimeReply, bs)
        if not ok then
            oldTimeRequest = nil
            print('[zoopark] OldTime: display unavailable, kept the original window')
        elseif result == false then
            return false
        end
    end)
end

local function syncDialogs()
    if zpDialogs.conflict then return end
    if externalLoaded() then
        zpDialogs.conflict = true
        pendingMode, zpDialogs.old = nil, nil
        return
    end
    if not loadDll() then return end
    if pendingMode then return end
    local actual = readState()
    if actual == nil then return end
    zpDialogs.old = actual
    if actual == config.dialogs.old then
        failures, retryAt = 0, 0
        return
    end
    if sampIsDialogActive() or uiClock() < retryAt then return end
    if not setMode(config.dialogs.old, false) then
        retryLater()
        if failures == 1 then reportError() end
        return
    end
    verifyMode()
end

local function queueRefresh()
    oldTimeRequest = nil
    local now = uiClock()
    fastUntil, nextCheck, menusRefresh = now + 12, 0, 0
    pendingCurrencyInfo = nil
end

function zpDialogs.beforeConnect()
    queueRefresh()
    syncDialogs()
end

function zpDialogs.init()
    if externalLoaded() then
        zpDialogs.conflict = true
        msg('Для встроенных диалогов отключите отдельный oldui.lua', 'bad')
        return
    end
    config.dialogs.movement = nil
    if not config.dialogs.migrated then
        local f = io.open(getWorkingDirectory() .. '\\config\\oldui.ini', 'r')
        if f then
            local text = '\n' .. f:read('*a')
            f:close()
            local value = text:match('[\r\n]%s*dialogs%s*=%s*(%a+)')
            if value then config.dialogs.old = value:lower() == 'true' end
        end
        config.dialogs.migrated = true
        inicfg.save(config, 'zoopark')
    end
    if loadDll() then
        zpDialogs.old = readState()
        if not sampIsDialogActive() and not setMode(config.dialogs.old) then
            retryLater()
            reportError()
        end
    elseif config.dialogs.old then
        reportError()
    end
    setupOldTime()
    queueRefresh()
end

function zpDialogs.onJoin()
    nativeCursor.reset()
    nativeAttempted = false
    queueRefresh()
end

function zpDialogs.tick()
    local now = uiClock()
    if oldTimeRequest then expireOldTime(now) end
    local gs = sampGetGamestate()
    if gs ~= lastGamestate then
        lastGamestate = gs
        queueRefresh()
    end
    if pendingMode then verifyMode() end
    if now >= nextCheck then
        nextCheck = now + (now < fastUntil and 0.25 or 1)
        syncDialogs()
    end
    if not zpDialogs.conflict and zpDialogs.old and now >= menusRefresh then
        if applyMenus(true) and now < fastUntil then menusRefresh = now + 1 end
    elseif menusApplied and (zpDialogs.old == false or zpDialogs.conflict) and now >= menusRefresh then
        applyMenus(false)
    end
    if zpDialogs.old and not zpDialogs.conflict then
        if not nativeAttempted then
            nativeAttempted = true
            local ok,err=nativeCursor.install()
            if not ok then
                print('[zoopark] native cursor: '..tostring(err))
                msg('CursorPatch: несовместимый клиент. Подробности в moonloader.log', 'bad')
            end
        end
        if nativeCursor.installed then
            local ok,err=pcall(nativeCursor.tick,not renderWindow[0])
            if not ok then
                print('[zoopark] native cursor: '..tostring(err))
                nativeCursor.uninstall()
            end
        end
    else
        nativeAttempted = false
        if nativeCursor.installed then nativeCursor.uninstall() end
    end
end

function zpDialogs.stop(quitGame)
    oldTimeRequest = nil
    pcall(nativeCursor.uninstall)
    if quitGame then return end
    if menusApplied then applyMenus(false) end
    if not zpDialogs.conflict and restoreCef ~= nil and toggleFn then
        pcall(toggleFn, restoreCef and 0 or 1)
    end
end

local function formatWithDots(num)
    num = math.floor(tonumber(num) or 0)
    local rev = tostring(num):reverse():gsub('(%d%d%d)', '%1.')
    local s = rev:reverse()
    if s:sub(1, 1) == '.' then s = s:sub(2) end
    return s
end

local function parseK(str)
    str = tostring(str or ''):gsub('%.', '')
    return tonumber(str) or 0
end

local function buildMoney(m, kk, k)
    local total = 0
    if m then total = total + (tonumber(m) or 0) * 1000000000 end
    if kk then total = total + (tonumber(kk) or 0) * 1000000 end
    if k then total = total + parseK(k) end
    return formatWithDots(total)
end

local function convertMoneyTags(text)
    if type(text) ~= 'string' or text == '' then return text end
    text = text:gsub(':M:%s*(%d+)%s*:KK:%s*(%d+)%s*:K:%s*([%d%.]+)', function(m, kk, k) return buildMoney(m, kk, k) end)
    text = text:gsub(':M:%s*(%d+)%s*:KK:%s*(%d+)', function(m, kk) return buildMoney(m, kk, nil) end)
    text = text:gsub(':M:%s*(%d+)%s*:K:%s*([%d%.]+)', function(m, k) return buildMoney(m, nil, k) end)
    text = text:gsub(':KK:%s*(%d+)%s*:K:%s*([%d%.]+)', function(kk, k) return buildMoney(nil, kk, k) end)
    text = text:gsub(':M:%s*(%d+)', function(m) return buildMoney(m, nil, nil) end)
    text = text:gsub(':KK:%s*(%d+)', function(kk) return buildMoney(nil, kk, nil) end)
    text = text:gsub(':K:%s*([%d%.]+)', function(k) return buildMoney(nil, nil, k) end)
    return text
end

local function convertCashTags(text)
    if type(text) ~= 'string' or text == '' then return text end
    text = text:gsub(':CASH:%s*([%d%.]+)', function(v) return formatWithDots(parseK(v)) end)
    return text
end

function zpDialogs.convert(id, style, title, button1, button2, text)
    if not zpDialogs.old or zpDialogs.conflict then return end
    pcall(nativeCursor.beforeDialog,id,style,not renderWindow[0])

    if style == 6 then
        return { id, 1, convertMoneyTags(title), button1, button2, convertMoneyTags(text) }
    end

    if style == 8 then
        title = convertCashTags(title)
        text = convertCashTags(text)
        if pendingCurrencyInfo then
            local info = pendingCurrencyInfo
            pendingCurrencyInfo = nil
            if info.money then
                text = text .. ('\n{FFFFFF}Доступно: {FFD700}%s'):format(formatWithDots(info.money))
            end
            if info.minMoney and info.maxMoney then
                text = text .. ('\n{AAAAAA}Лимит: %s - %s'):format(
                    formatWithDots(info.minMoney), formatWithDots(info.maxMoney))
            end
        end
        return { id, 1, title, button1, button2, text }
    end
end

end

function zpCheckUpdate()
    local found = false
    local okl, list = pcall(function() return script.list() end)
    if okl and type(list) == 'table' then
        for _, sc in ipairs(list) do
            if sc.filename == 'zoopark_updater.lua' then found = true end
        end
    else
        found = true
    end
    if found then
        sampProcessChatInput('/zpupdate')
    else
        msg('Положите zoopark_updater.lua в папку moonloader', 'bad')
    end
end

function autoExitLoop()
    local zoneSince, dialogSeen, dialogSince = nil, false, nil
    while true do
        wait(0)
        local a = autoExit
        if not ((config.additional.autoExit or a.test) and a.armed) then
            if not a.armed then a.test = false end
            zoneSince, dialogSeen, dialogSince = nil, false, nil
        elseif os.clock() - a.armedAt > 60 then
            a.armed = false
        elseif not (sampIsChatInputActive() or isSampfuncsConsoleActive()) then
            local active = sampIsDialogActive()
            local isExit = active and getActiveInterior() == AUTOEXIT_DOOR.interior
                and (sampGetDialogCaption() or ''):find(AUTOEXIT_CAPTION, 1, true) ~= nil
            if isExit then
                if not dialogSeen then
                    dialogSeen = true
                    dialogSince = os.clock()
                    autoExitRelease(0x12, 0x38)
                    wait(40)
                end
                if os.clock() - dialogSince > 4 then
                    a.armed = false
                else
                    autoExitTap(0x0D, 0x1C)
                end
            elseif dialogSeen then
                a.armed = false
                zoneSince, dialogSeen, dialogSince = nil, false, nil
            elseif not active then
                local D = AUTOEXIT_DOOR
                local inside = false
                if getActiveInterior() == D.interior then
                    local px, py, pz = getCharCoordinates(PLAYER_PED)
                    local dist = math.sqrt((px - D.x) ^ 2 + (py - D.y) ^ 2 + (pz - D.z) ^ 2)
                    inside = dist <= math.min(2.0, tonumber(config.additional.autoExitRadius) or 1.6)
                end
                if inside then
                    zoneSince = zoneSince or os.clock()
                    if os.clock() - zoneSince > 6 then
                        autoExitRelease(0x12, 0x38)
                        a.armed = false
                        zoneSince = nil
                    else
                        autoExitTap(0x12, 0x38)
                    end
                else
                    zoneSince = nil
                end
            end
        end
    end
end

function drawMapLine(x1, y1, x2, y2, mapSize)
	local dx, dy = x2 - x1, y2 - y1
	if dx * dx + dy * dy < 1 then return end
	local width = math.max(1, config.additional.fastmapLineWidth)
	local hex = tostring(config.additional.fastmapLineColor):gsub('[^%x]', '')
	if #hex ~= 6 then hex = 'EB2828' end
	local color = join_argb(230, tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	renderDrawLine(x1, y1, x2, y2, width, color)
end

function computeMapOverlay()
    local o = {}
    local myPos = { getCharCoordinates(playerPed) }
    o.x, o.y = convertCoord(myPos[1], myPos[2])
    o.rot = -360 - getCharHeading(PLAYER_PED)
    local blip = { getTargetBlipCoordinates() }
    if blip[1] then
        local bx, by = convertCoord(blip[2], blip[3])
        o.blip = { bx, by }
    end
    local marker = { SearchMarker(true) }
    if marker[1] then
        local mx, my = convertCoord(marker[2], marker[3])
        o.marker = { mx, my }
    end
    return o
end

function overlayColor(hex, alpha)
    local h = tostring(hex or ''):gsub('[^%x]', '')
    if #h ~= 6 then h = 'E60F0F' end
    return imgui.ColorConvertFloat4ToU32(imgui.ImVec4(
        tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255, alpha))
end

function drawMapOverlay()
    local o = computeMapOverlay()
    local cfg = config.additional
    local dl = imgui.GetBackgroundDrawList()

    local markerColor = overlayColor(cfg.fastmapMarkerColor, 0.92)
    local ringR = math.max(8, tonumber(cfg.fastmapRingSize) or 40) / 2
    local ringW = math.max(1, tonumber(cfg.fastmapRingWidth) or 2)
    local dotR = math.max(1.5, (tonumber(cfg.fastmapDotSize) or 5) / 2)
    local points = {}
    if o.blip then points[#points + 1] = o.blip end
    if o.marker then points[#points + 1] = o.marker end
    for _, p in ipairs(points) do
        local c = imgui.ImVec2(p[1], p[2])
        dl:AddCircle(c, ringR, markerColor, 48, ringW)
        dl:AddCircleFilled(c, dotR, markerColor, 24)
    end

    if o.x then
        local size = math.max(10, tonumber(cfg.fastmapArrowSize) or 28)
        local th = math.rad(o.rot or 0)
        local st, ct = math.sin(th), math.cos(th)
        local function pt(lx, ly) return imgui.ImVec2(o.x + lx * ct - ly * st, o.y + lx * st + ly * ct) end
        local tip = pt(0, -size * 0.5)
        local left = pt(-size * 0.38, size * 0.5)
        local right = pt(size * 0.38, size * 0.5)
        local notch = pt(0, size * 0.2)
        local arrowColor = overlayColor(cfg.fastmapArrowColor, 1.0)
        dl:AddTriangleFilled(tip, left, notch, arrowColor)
        dl:AddTriangleFilled(tip, notch, right, arrowColor)
    end
end

mapOverlayFrame = imgui.OnFrame(
    function() return config.additional.fastmap and map_render and not sampIsDialogActive() and not sampIsScoreboardOpen() end,
    function(player)
        player.HideCursor = true
        local ok, err = pcall(drawMapOverlay)
        if not ok and not safeDrawLogged then
            safeDrawLogged = true
            print('[zoopark] ошибка отрисовки: ' .. tostring(err))
        end
    end
)

function renderMap(mode)
	if map_render then
		if not sampIsDialogActive() and not sampIsScoreboardOpen() then
			local mapSize = {getMapSize()}

			local myPos = {getCharCoordinates(playerPed)}

			renderDrawTexture(textures.map, mapSize[1], mapSize[2], mapSize[3], mapSize[3], 0, join_argb(math.floor(config.additional.fastmapAlpha * 2.55),255,255,255))

			local my_x,my_y = convertCoord(myPos[1],myPos[2])

			local blip = {getTargetBlipCoordinates()}
			local blip_x, blip_y
			if blip[1] then blip_x, blip_y = convertCoord(blip[2],blip[3]) end

			local marker = {SearchMarker(true)}
			local marker_x, marker_y
			if marker[1] then marker_x, marker_y = convertCoord(marker[2],marker[3]) end

			if config.additional.fastmapLine then
				if blip_x then drawMapLine(my_x, my_y, blip_x, blip_y, mapSize[3]) end
				if marker_x then drawMapLine(my_x, my_y, marker_x, marker_y, mapSize[3]) end
			end


		end

	end
end

