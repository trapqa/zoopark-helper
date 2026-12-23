script_name('zoopark_updater')
script_author('zoopark')
script_version('1.2')


local REPO = 'trapqa/zoopark-helper'
local BRANCH = 'main'

local requested = false

local function say(text)
    sampAddChatMessage('{83BDB5}[zoopark update]{FFFFFF} ' .. text, -1)
end

local function readFile(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local data = f:read('*a')
    f:close()
    return data
end

local function newer(remote, current)
    local function parts(v)
        local t = {}
        for n in tostring(v):gmatch('%d+') do t[#t + 1] = tonumber(n) end
        return t
    end
    local a, b = parts(remote), parts(current)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x > y end
    end
    return false
end

-- blocking download, called only from main()
local function download(url, path)
    local ml = require('moonloader')
    local finished = false
    os.remove(path)
    downloadUrlToFile(url, path, function(_, status)
        if status == ml.download_status.STATUSEX_ENDDOWNLOAD then finished = true end
    end)
    local t0 = os.clock()
    while not finished and os.clock() - t0 < 25 do wait(100) end
    return finished and doesFileExist(path)
end

local cp1251Marker = '\239\240\238\226\229\240\234\224'
local cp1251Unicode = {
    1026, 1027, 8218, 1107, 8222, 8230, 8224, 8225, 8364, 8240, 1033, 8249, 1034, 1036, 1035, 1039,
    1106, 8216, 8217, 8220, 8221, 8226, 8211, 8212, 0, 8482, 1113, 8250, 1114, 1116, 1115, 1119,
    160, 1038, 1118, 1032, 164, 1168, 166, 167, 1025, 169, 1028, 171, 172, 173, 174, 1031,
    176, 177, 1030, 1110, 1169, 181, 182, 183, 1105, 8470, 1108, 187, 1112, 1029, 1109, 1111,
    1040, 1041, 1042, 1043, 1044, 1045, 1046, 1047, 1048, 1049, 1050, 1051, 1052, 1053, 1054, 1055,
    1056, 1057, 1058, 1059, 1060, 1061, 1062, 1063, 1064, 1065, 1066, 1067, 1068, 1069, 1070, 1071,
    1072, 1073, 1074, 1075, 1076, 1077, 1078, 1079, 1080, 1081, 1082, 1083, 1084, 1085, 1086, 1087,
    1088, 1089, 1090, 1091, 1092, 1093, 1094, 1095, 1096, 1097, 1098, 1099, 1100, 1101, 1102, 1103
}

local utf8ToByte = {}
for i, cp in ipairs(cp1251Unicode) do
    if cp > 0 then
        local seq
        if cp < 2048 then
            seq = string.char(192 + math.floor(cp / 64), 128 + cp % 64)
        else
            seq = string.char(224 + math.floor(cp / 4096),
                128 + math.floor(cp / 64) % 64, 128 + cp % 64)
        end
        utf8ToByte[seq] = string.char(i + 127)
    end
end

local function normalizeEncoding(code)
    if code:sub(1, 3) == '\239\187\191' then code = code:sub(4) end
    if code:find(cp1251Marker, 1, true) then return code end
    local out, i = {}, 1
    while i <= #code do
        local b = code:byte(i)
        if b < 128 then
            local j = i + 1
            while j <= #code and code:byte(j) < 128 do j = j + 1 end
            out[#out + 1] = code:sub(i, j - 1)
            i = j
        else
            local n = (b >= 194 and b <= 223) and 2
                or ((b >= 224 and b <= 239) and 3 or 0)
            if n == 0 then return nil end
            local mapped = utf8ToByte[code:sub(i, i + n - 1)]
            if not mapped then return nil end
            out[#out + 1] = mapped
            i = i + n
        end
    end
    local converted = table.concat(out)
    if not converted:find(cp1251Marker, 1, true) then return nil end
    return converted
end

local function update()
    if REPO:find('YOUR_GITHUB_NICK', 1, true) then
        say('Не указан репозиторий в zoopark_updater.lua')
        return
    end

    local dir = getWorkingDirectory()
    local target = dir .. '\\zoopark.lua'
    local old = readFile(target)
    local current = old and old:match("\nversion = '([%d%.]+)'") or '0'

    local base = 'https://raw.githubusercontent.com/' .. REPO .. '/' .. BRANCH .. '/'
    local stamp = '?t=' .. os.time()
    local tmpDir = dir .. '\\config'
    if not doesDirectoryExist(tmpDir) then createDirectory(tmpDir) end

    say('Проверяю обновления...')
    local manifestPath = tmpDir .. '\\zoopark_version.tmp'
    if not download(base .. 'version.json' .. stamp, manifestPath) then
        say('Не удалось подключиться к GitHub')
        return
    end
    local raw = readFile(manifestPath)
    os.remove(manifestPath)
    local ok, data = pcall(decodeJson, raw or '')
    if not ok or type(data) ~= 'table' or not data.version then
        say('В репозитории повреждён файл version.json')
        return
    end

    if not newer(data.version, current) then
        say('У вас последняя версия (' .. current .. ')')
        return
    end

    say('Найдена новая версия ' .. tostring(data.version) .. ', скачиваю...')
    local newPath = tmpDir .. '\\zoopark_update.tmp'
    if not download(base .. 'zoopark.lua' .. stamp, newPath) then
        say('Не удалось скачать обновление')
        return
    end
    local code = readFile(newPath) or ''
    os.remove(newPath)

    code = normalizeEncoding(code)
    if not code then
        say('Файл на GitHub в неверной кодировке, обновление пропущено')
        return
    end

    if #code < 50000 or not loadstring(code)
        or not code:find("\nversion = '" .. tostring(data.version) .. "'", 1, true) then
        say('Файл обновления повреждён, обновление пропущено')
        return
    end

    local out = io.open(target, 'wb')
    if not out then
        say('Не удалось записать zoopark.lua')
        return
    end
    local wrote = out:write(code)
    local closed = out:close()
    if not wrote or not closed then
        if old then
            local back = io.open(target, 'wb')
            if back then back:write(old) back:close() end
        end
        say('Не удалось записать файл, возвращена прошлая версия')
        return
    end

    say('Скрипт обновлён до версии ' .. tostring(data.version) .. ', перезагружаю zoopark...')
    wait(1000)
    local reloaded = false
    for _, sc in ipairs(script.list()) do
        if sc.filename == 'zoopark.lua' then
            sc:reload()
            reloaded = true
        end
    end
    if not reloaded then script.load(target) end
end

function main()
    while not isSampLoaded() or not isSampfuncsLoaded() do wait(100) end
    while not isSampAvailable() do wait(100) end

    sampRegisterChatCommand('zpupdate', function() requested = true end)

    while true do
        wait(100)
        if requested then
            requested = false
            update()
        end
    end
end
