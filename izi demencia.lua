script_name("{e6953e}izi demencia {ffffff}by yargoff")
script_author('yargoff')

local ev = require('lib.samp.events')
local imgui = require 'mimgui'
local hotkey = require('mimhotkey')
local ffi = require('ffi')
local encoding = require 'encoding'
encoding.default = 'CP1251'
u8 = encoding.UTF8

local tag = '{c99732}[izi demencia]{ffffff}'
local base_color = 0xFFe69f35

local fastfirst = false
local fastsecond = false
local autogunf = false
local autoguns = false

function json(filePath)
    local filePath = getWorkingDirectory()..'\\config\\'..(filePath:find('(.+).json') and filePath or filePath..'.json')
    local class = {}
    if not doesDirectoryExist(getWorkingDirectory()..'\\config') then
        createDirectory(getWorkingDirectory()..'\\config')
    end
    
    function class:Save(tbl)
        if tbl then
            local F = io.open(filePath, 'w')
            F:write(encodeJson(tbl) or {})
            F:close()
            return true, 'ok'
        end
        return false, 'table = nil'
    end

    function class:Load(defaultTable)
        if not doesFileExist(filePath) then
            class:Save(defaultTable or {})
        end
        local F = io.open(filePath, 'r+')
        local TABLE = decodeJson(F:read() or {})
        F:close()
        for def_k, def_v in next, defaultTable do
            if TABLE[def_k] == nil then
                TABLE[def_k] = def_v
            end
        end
        return TABLE
    end

    return class
end

local name_file = 'izi demencia.json'
local settings = json(name_file):Load({
    bindFirstGun = {55},
    bindSecondGun = {56},
    firstgun = '',
    idfirstgun = nil,
    secondgun = '',
    idsecondgun = nil,
    autofirstgun = false,
    firstquantitybullet = 0,
    autosecondgun = false,
    secondquantitybullet = 0,
    minfirstquantitybullet = 0,
    minsecondquantitybullet = 0,
})
local function save_settings()
    json(name_file):Save(settings)
end

local gun = {
    ['Micro Tec-9'] = {name = 'Micro Tec%-9', idgun = 32},
    ['Обрез'] = {name = 'Обрез', idgun = 26},
    ['AK47 Gold'] = {name = 'AK47 Gold', idgun = 78},               --AK47 Gold
    ['AK47 Roses'] = {name = 'AK47 Roses', idgun = ''},             --AK47 Roses
    ['Автомат M4'] = {name = 'Автомат M4', idgun = 31},             --Автомат M4
    ['Desert Eagle'] = {name = 'Desert Eagle', idgun = 24}          --Desert Eagle
}

local afg = imgui.new.bool(settings.autofirstgun)
local asg = imgui.new.bool(settings.autosecondgun)
local fqb = imgui.new.int(settings.firstquantitybullet)
local sqb = imgui.new.int(settings.secondquantitybullet)
local mfqb = imgui.new.int(settings.minfirstquantitybullet)
local msqb = imgui.new.int(settings.minsecondquantitybullet)

local renderWindow = imgui.new.bool(false)

imgui.OnInitialize(function()
    imgui.GetIO().IniFilename = nil
    theme()
end)

local resX, resY = getScreenResolution()
local currentFirstX, currentFirstY = resX / 2, resY / 2 -- Позиция окна
local newFrame = imgui.OnFrame(
    function() return renderWindow[0] end,
    function(player)
        local sizeX, sizeY = 490, 385
        imgui.SetNextWindowPos(imgui.ImVec2(currentFirstX, currentFirstY), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(sizeX, sizeY), imgui.Cond.FirstUseEver)
        if imgui.Begin('izi demencia', renderWindow) then
            --imgui.PushItemWidth(150)
            if settings.firstgun and settings.firstgun ~= '' then
                imgui.Text(u8('Первое оружие - '..settings.firstgun))
            else
                imgui.Text(u8'Первое оружие - не установлено')
            end
            if imgui.Checkbox(u8'Автопополнение первого оружия', afg) then
                settings.autofirstgun = afg[0]
                save_settings()
            end
            local FirstGunKey = hotkey.KeyEditor('FirstGun', u8'Горячая клавиша')
            if FirstGunKey then
                sampAddChatMessage(tag..' Бинд изменен на: '..hotkey.GetBindKeys(FirstGunKey), base_color)
                settings.bindFirstGun = FirstGunKey
                save_settings()
            end
            if settings.firstquantitybullet and settings.firstquantitybullet ~= '' then
                imgui.Text(u8('Быстрое количество патрон для первого оружия - '..settings.firstquantitybullet))
            else
                imgui.Text(u8'Быстрое количество патрон для первого оружия - не установлено')
            end
            if imgui.SliderInt(u8'##11', fqb, 0, 500) then
                settings.firstquantitybullet = fqb[0]
                save_settings()
            end
            if settings.minfirstquantitybullet and settings.minfirstquantitybullet ~= '' then
                imgui.Text(u8('Минимальное количество патрон для автоиспользования первого оружия - '..settings.minfirstquantitybullet))
            else
                imgui.Text(u8'Минимальное количество патрон для первого оружия - не установлено')
            end
            if imgui.SliderInt(u8'##12', mfqb, 0, 1000) then
                settings.minfirstquantitybullet = mfqb[0]
                save_settings()
            end
            imgui.Text('')
            for i, v in pairs(gun) do
                imgui.SameLine()
                if imgui.Button(u8(i)) then
                    settings.firstgun = v.name
                    settings.idfirstgun = v.idgun
                    save_settings()
                    sampAddChatMessage(tag..' Первым оружием выбран - '..v.name, base_color)
                end
            end
            imgui.Separator()
            if settings.secondgun and settings.secondgun == '' then
                imgui.Text(u8'Второе оружие - не установлено')
            else
                imgui.Text(u8('Второе оружие - '..settings.secondgun))
            end
            if imgui.Checkbox(u8'Автопополнение второго оружия', asg) then
                settings.autosecondgun = asg[0]
                save_settings()
            end
            local SecondGunKey = hotkey.KeyEditor('SecondGun', u8'Горячая клавиша')
            if SecondGunKey then
                sampAddChatMessage(tag..' Бинд изменен на: '..hotkey.GetBindKeys(SecondGunKey), base_color)
                settings.bindSecondGun = SecondGunKey
                save_settings()
            end
            if settings.secondquantitybullet and settings.secondquantitybullet ~= '' then
                imgui.Text(u8('Быстрое количество патрон для второго оружия - '..settings.secondquantitybullet))
            else
                imgui.Text(u8'Быстрое количество патрон для второго оружия - не установлено')
            end
            if imgui.SliderInt(u8'##21', sqb, 0, 500) then
                settings.secondquantitybullet = sqb[0]
                save_settings()
            end
            if settings.minsecondquantitybullet and settings.minsecondquantitybullet ~= '' then
                imgui.Text(u8('Минимальное количество патрон для автоиспользования второго оружия - '..settings.minsecondquantitybullet))
            else
                imgui.Text(u8'Минимальное количество патрон для второго оружия - не установлено')
            end
            if imgui.SliderInt(u8'##22', msqb, 0, 1000) then
                settings.minsecondquantitybullet = msqb[0]
                save_settings()
            end
            imgui.Text('')
            for i, v in pairs(gun) do
                imgui.SameLine()
                if imgui.Button(u8(i..'##1')) then
                    settings.secondgun = v.name
                    settings.idsecondgun = v.idgun
                    save_settings()
                    sampAddChatMessage(tag..' Вторым оружием выбран - '..v.name, base_color)
                end
            end
            --imgui.PopItemWidth()
            imgui.End()
        end
    end
)
local offpt = false
function main()
    while not isSampAvailable() do wait(0) end

    sampAddChatMessage(tag..' Скрипт загружен! Автор: {7ce653}yargoff', base_color)

    sampRegisterChatCommand('izid', function()
        renderWindow[0] = not renderWindow[0]
    end)

    sampRegisterChatCommand('checkpat', function ()
        local colvoammo = getAmmoInCharWeapon(PLAYER_PED, 31)
        if colvoammo > 10 then
            sampAddChatMessage('111', 0xff0000)
        elseif colvoammo <= 10 then
            sampAddChatMessage('меньше или равно 10', 0xff0000)
        end
    end)
        
    hotkey.RegisterCallback('FirstGun', settings.bindFirstGun, FirstGun)
    hotkey.RegisterCallback('SecondGun', settings.bindSecondGun, SecondGun)
    hotkey.Text.wait_for_key = u8'Нажмите клавишу'
    hotkey.Text.no_key = u8'Отсутствует'
    while true do
        wait(0)
        
        if settings.autofirstgun and getAmmoInCharWeapon(PLAYER_PED, settings.idfirstgun) <= settings.minfirstquantitybullet then
            FirstGun()
            wait(1000)
        end

        if settings.autosecondgun and getAmmoInCharWeapon(PLAYER_PED, settings.idsecondgun) <= settings.minsecondquantitybullet then
            SecondGun()
            wait(1000)
        end
        
    end
end

function FirstGun()
    if not sampIsChatInputActive() and not sampIsCursorActive() and not sampIsDialogActive() then
        fastfirst = true
        sampSendChat('/gun')
    end
end

function SecondGun()
    if not sampIsChatInputActive() and not sampIsCursorActive() and not sampIsDialogActive() then
        fastsecond = true
        sampSendChat('/gun')
    end
end

function ev.onShowDialog(id, st, tit, b1, b2, text)

    if tit:find('{BFBBBA}Меню оружия') then
        if fastfirst then
            local index, line = sampGetDialogLineByText(text, "%{C0C0C0%}%[%d+%] %{FFFFFF%}"..settings.firstgun.." %(%d+ пт.%)", false, st)

            if index ~= -1 then
                sampSendDialogResponse(id, 1, index, "")
                return false
            else
                sampAddChatMessage(tag..' У вас нет с собой гана - '..settings.firstgun..'!', base_color)
                fastfirst = false
                sampSendDialogResponse(id, 0, nil, "")
                return false
            end
        end

        if fastsecond then
            local index, line = sampGetDialogLineByText(text, "%{C0C0C0%}%[%d+%] %{FFFFFF%}"..settings.secondgun.." %(%d+ пт.%)", false, st)

            if index ~= -1 then
                sampSendDialogResponse(id, 1, index, "")
                return false
            else
                sampAddChatMessage(tag..' У вас нет с собой гана - '..settings.secondgun..'!', base_color)
                fastsecond = false
                sampSendDialogResponse(id, 0, nil, "")
                return false
            end
        end
    end

    if id == 3011 then
        if fastfirst then
            sampSendDialogResponse(id, 1, nil, tostring(settings.firstquantitybullet))

            fastfirst = false
            return false
        end

        if fastsecond then
            sampSendDialogResponse(id, 1, nil, tostring(settings.secondquantitybullet))
            fastsecond = false
            return false
        end

        if offpt then
            sampSendDialogResponse(id, 0, nil, '')
            offpt = false
            return false
        end
    end

end

function ev.onServerMessage(color, text)
    if text:match('%[Информация%] {ffffff}Успешное использование!') then
        fastfirst = false
        fastsecond = false
    end

    if text:match('%[Ошибка%] {ffffff}Сейчас нельзя достать оружие!') then
        fastfirst = false
        fastsecond = false
        return
    end

    local pt = text:match('%[Ошибка%] {.*}У вас в наличии только (%d*) шт')
    if pt then
        offpt = true
        if settings.autofirstgun then
            afg[0] = false
            settings.autofirstgun = false
        end
        if settings.autosecondgun then
            asg[0] = false
            settings.autosecondgun = false
        end
        save_settings()
        local text_m = string.format('[Ошибка] {ffffff}У вас в наличии только %s шт необходимого оружия. Пополните кол-во патрон!', pt)
        sampAddChatMessage(text_m, 0xffff6347)
        return false
    end
end

function getNeededAmmo(weaponId, targetAmmo)
    local currentAmmo = getAmmoInCharWeapon(PLAYER_PED, weaponId)
    local needAmmo = targetAmmo - currentAmmo

    if needAmmo > 0 then
        needAmmo = 0
    end

    return needAmmo
end

function sampGetDialogLineByText(text, search, plain, st)
    plain = not (plain == false)
    local i = st == 5 and -1 or 0 -- фикс заголовка

    for line in text:gmatch('[^\r\n]+') do
        if line:find(search, 1, plain) then
            return i, line -- возвращаем индекс и саму строку
        end
        i = i + 1
    end

    return -1, nil
end

--[[
local index, line = sampGetDialogLineByText(text, "Положить", true, st)

if index ~= -1 then
    sampAddChatMessage("Нашёл строку: " .. line..' Пункт: '..index, -1)
    sampSendDialogResponse(id, 1, index, "")
    return false
end
]]

function sampGetListboxItemByText(text, plain)
    if not sampIsDialogActive() then return -1 end
        plain = not (plain == false)
    for i = 0, sampGetListboxItemsCount() - 1 do
        if sampGetListboxItemText(i):find(text, 1, plain) then
            return i
        end
    end
    return -1
end

function theme() -- Стиль mimgui
    imgui.SwitchContext()
    local style = imgui.GetStyle()
    local colors = style.Colors
    local clr = imgui.Col
    local ImVec4 = imgui.ImVec4
    local ImVec2 = imgui.ImVec2

    style.WindowPadding = imgui.ImVec2(8, 8)
    style.WindowRounding = 6
    style.ChildRounding = 5
    style.FramePadding = imgui.ImVec2(5, 3)
    style.FrameRounding = 3.0
    style.ItemSpacing = imgui.ImVec2(5, 4)
    style.ItemInnerSpacing = imgui.ImVec2(4, 4)
    style.IndentSpacing = 21
    style.ScrollbarSize = 10.0
    style.ScrollbarRounding = 13
    style.GrabMinSize = 8
    style.GrabRounding = 1
    style.WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    style.ButtonTextAlign = imgui.ImVec2(0.5, 0.5)

    colors[clr.Text]                   = ImVec4(0.95, 0.96, 0.98, 1.00);
    colors[clr.TextDisabled]           = ImVec4(0.29, 0.29, 0.29, 1.00);
    colors[clr.WindowBg]               = ImVec4(0.14, 0.14, 0.14, 1.00);
    colors[clr.ChildBg]                = ImVec4(0.12, 0.12, 0.12, 1.00);
    colors[clr.PopupBg]                = ImVec4(0.08, 0.08, 0.08, 0.94);
    colors[clr.Border]                 = ImVec4(0.14, 0.14, 0.14, 1.00);
    colors[clr.BorderShadow]           = ImVec4(1.00, 1.00, 1.00, 0.10);
    colors[clr.FrameBg]                = ImVec4(0.22, 0.22, 0.22, 1.00);
    colors[clr.FrameBgHovered]         = ImVec4(0.18, 0.18, 0.18, 1.00);
    colors[clr.FrameBgActive]          = ImVec4(0.09, 0.12, 0.14, 1.00);
    colors[clr.TitleBg]                = ImVec4(0.14, 0.14, 0.14, 0.81);
    colors[clr.TitleBgActive]          = ImVec4(0.14, 0.14, 0.14, 1.00);
    colors[clr.TitleBgCollapsed]       = ImVec4(0.00, 0.00, 0.00, 0.51);
    colors[clr.MenuBarBg]              = ImVec4(0.20, 0.20, 0.20, 1.00);
    colors[clr.ScrollbarBg]            = ImVec4(0.02, 0.02, 0.02, 0.39);
    colors[clr.ScrollbarGrab]          = ImVec4(0.36, 0.36, 0.36, 1.00);
    colors[clr.ScrollbarGrabHovered]   = ImVec4(0.18, 0.22, 0.25, 1.00);
    colors[clr.ScrollbarGrabActive]    = ImVec4(0.24, 0.24, 0.24, 1.00);
    colors[clr.CheckMark]              = ImVec4(1.00, 0.28, 0.28, 1.00);
    colors[clr.SliderGrab]             = ImVec4(1.00, 0.28, 0.28, 1.00);
    colors[clr.SliderGrabActive]       = ImVec4(1.00, 0.28, 0.28, 1.00);
    colors[clr.Button]                 = ImVec4(0.76, 0.16, 0.16, 1.00);
    colors[clr.ButtonHovered]          = ImVec4(1.00, 0.39, 0.39, 1.00);
    colors[clr.ButtonActive]           = ImVec4(1.00, 0.21, 0.21, 1.00);
    colors[clr.Header]                 = ImVec4(1.00, 0.28, 0.28, 1.00);
    colors[clr.HeaderHovered]          = ImVec4(1.00, 0.39, 0.39, 1.00);
    colors[clr.HeaderActive]           = ImVec4(1.00, 0.21, 0.21, 1.00);
    colors[clr.ResizeGrip]             = ImVec4(1.00, 0.28, 0.28, 1.00);
    colors[clr.ResizeGripHovered]      = ImVec4(1.00, 0.39, 0.39, 1.00);
    colors[clr.ResizeGripActive]       = ImVec4(1.00, 0.19, 0.19, 1.00);
    colors[clr.Tab]                    = ImVec4(0.09, 0.09, 0.09, 1.00);
    colors[clr.TabHovered]             = ImVec4(0.58, 0.23, 0.23, 1.00);
    colors[clr.TabActive]              = ImVec4(0.76, 0.16, 0.16, 1.00);
    colors[clr.Button]                 = ImVec4(0.40, 0.39, 0.38, 0.16);
    colors[clr.ButtonHovered]          = ImVec4(0.40, 0.39, 0.38, 0.39);
    colors[clr.ButtonActive]           = ImVec4(0.40, 0.39, 0.38, 1.00);
    colors[clr.PlotLines]              = ImVec4(0.61, 0.61, 0.61, 1.00);
    colors[clr.PlotLinesHovered]       = ImVec4(1.00, 0.43, 0.35, 1.00);
    colors[clr.PlotHistogram]          = ImVec4(1.00, 0.21, 0.21, 1.00);
    colors[clr.PlotHistogramHovered]   = ImVec4(1.00, 0.18, 0.18, 1.00);
    colors[clr.TextSelectedBg]         = ImVec4(1.00, 0.32, 0.32, 1.00);
    colors[clr.ModalWindowDimBg]   = ImVec4(0.26, 0.26, 0.26, 0.60);
end