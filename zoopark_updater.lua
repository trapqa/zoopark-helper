script_name('zoopark_updater')
script_author('zoopark')
script_version('1.0')

-- put your GitHub nickname and repository name here, for example 'ivan123/zoopark-helper'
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

    -- the file must be complete, valid Lua and carry the announced version
    if #code < 50000 or not loadstring(code)
        or not code:find("\nversion = '" .. tostring(data.version) .. "'", 1, true) then
        say('Файл обновления повреждён, обновление пропущено')
        return
    end
    -- the marker line is written in cp1251; if the repository copy was saved as UTF-8 it is not found
    if not code:find('\239\240\238\226\229\240\234\224', 1, true) then
        say('Файл на GitHub в неверной кодировке, обновление пропущено')
        return
    end

    if old then
        local bak = io.open(target .. '.bak', 'wb')
        if bak then bak:write(old) bak:close() end
    end
    local out = io.open(target, 'wb')
    if not out then
        say('Не удалось записать zoopark.lua')
        return
    end
    local wrote = out:write(code)
    out:close()
    if not wrote then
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
