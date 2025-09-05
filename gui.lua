component = require("component")
os = require("os")
event = require("event")
pull = require("event").pull

sound = component.sound
gpu = component.gpu
modem = component.modem
telepad = component.telepad

fill = gpu.fill
back = gpu.setBackground
fore = gpu.setForeground

buttonCount = 0
selectedButton = 0

port = 60065

colBack = 0x222034
colBar = {0xFFFFFF, 0xCBDBFC, 0x9BADB7}
colSel = {0xFFFF66, 0xD2DF65, 0xA9B64A}
colClose = {0xCB656F, 0xD95763, 0xAC3232}
colProg = {0x696A6A, 0x847E87, 0x595652}

buttonWidth = 75
buttonHeight = 5

barWidth = 154
barHeight = 13

windowWidth = 160
windowHeight = 3

refreshWidth = 9
refreshHeight = 3

closeWidth = 3
closeHeight = 3

progWidth = 150
progHeight = 7

exitX1, exitX2 = 158, 160
exitY1, exitY2 = 1, 3

refreshX1, refreshX2 = 148, 156
refreshY1, refreshY2 = 1, 3

function drawBar(x, y, Width, Height, Palette)
    back(Palette[2])
    fill(x, y, Width, Height, " ")
    back(Palette[1])
    fill(x, y, Width, 1, " ")
    fill(x + Width - 1, y, 1, Height - 1, " ")
    back(Palette[3])
    fill(x, y + 1, 1, Height - 1, " ")
    fill(x, y + Height - 1, Width, 1, " ")
end

function drawHelix(x, y, Palette)
    yo = y
    xo = x
    ry = 1
    ay = y + 4
    while true do
        if ry == 1 then
            back(Palette[3])
            fill(x, y, 4, 1, " ")
            back(Palette[1])
            fill(x, ay, 4, 1, " ")
            back(Palette[2])
            if x ~= xo then
                fill(x - 1, y + 2, 1, 1, " ")
            end
            fill(x + 1, y + 1, 1, 3, " ")
            fill(x + 3, y + 1, 1, 3, " ")
            x = x + 4
            if x >= 150 then return end
            fill(x + 1, y + 2, 1, 1, " ")
            y = y + 1
            ay = ay - 1
            ry = ry + 1
        end
        if ry == 2 or ry == 4 then
            back(Palette[3])
            fill(x, y, 2, 1, " ")
            back(Palette[1])
            fill(x, ay, 2, 1, " ")
            x = x + 2
            y = y + 1
            ay = ay - 1
            ry = ry + 1
        end
        if ry == 3 then
            back(Palette[3])
            fill(x, y, 1, 1, " ")
            x = x + 1
            y = y + 1
            ay = ay - 1
            ry = ry + 1
        end
        if ry == 5 then 
            back(Palette[3])
            fill(x, y, 4, 1, " ")
            back(Palette[1])
            fill(x, ay, 4, 1, " ")
            back(Palette[2])
            fill(x - 2, y - 2, 1, 1, " ")
            fill(x, y - 3, 1, 3, " ")
            fill(x + 2, y - 3, 1, 3, " ")
            fill(x + 4, y - 2, 1, 1, " ")
            x = x + 4
            y = y - 1
            ay = ay + 1
            ry = ry - 1
            
            if ry == 4 then
                back(Palette[1])
                fill(x, ay, 2, 1, " ")
                back(Palette[3])
                fill(x, y, 2, 1, " ")
                x = x + 2
                y = y - 1
                ay = ay + 1
                ry = ry - 1
            end
            if ry == 3 then
            back(Palette[1])
            fill(x, y, 1, 1, " ")
            x = x + 1
            y = y - 1
            ay = ay + 1
            ry = ry - 1
            end
            if ry == 2 then
                back(Palette[1])
                fill(x, ay, 2, 1, " ")
                back(Palette[3])
                fill(x, y, 2, 1, " ")
                x = x + 2
                y = y - 1
                ay = ay + 1
                ry = ry - 1
            end
        end
    end
end

function write(x, y, text, Fcolor, Bcolor)
    for i = 1, #text do
        fore(Fcolor)
        back(Bcolor)
        char = text:sub(i, i)
        fill(x + i - 1, y, 1, 1, char)
    end
end

function initButtons()
    offX = 4
    offY = 6 + barHeight + 1
    for i = 1, buttonCount do
        if i % 2 ~= 0 then
            _G["button"..i.."X1"] = offX
            _G["button"..i.."X2"] = offX + buttonWidth - 1
            _G["button"..i.."Y1"] = offY
            _G["button"..i.."Y2"] = offY + buttonHeight - 1
        else
            _G["button"..i.."X1"] = offX + buttonWidth + 4
            _G["button"..i.."X2"] = offX + 2 * buttonWidth + 3
            _G["button"..i.."Y1"] = offY
            _G["button"..i.."Y2"] = offY + buttonHeight - 1
            offY = offY + buttonHeight + 1
        end
    end
end

function drawButtons(bCount, selected)
    offX = 4
    offY = 6 + barHeight + 1
    color = colBar
    for i = 1, bCount do
        if i % 2 ~= 0 then
            if i == selected then color = colSel end
            drawBar(offX, offY, buttonWidth, buttonHeight, color)
            write(offX + 2, offY + 2, entries[i][1], 0x000000, color[2])
            if i == selected then color = colBar end
        else
            if i == selected then color = colSel end
            drawBar(offX + 4 + buttonWidth, offY, buttonWidth, buttonHeight, color)
            write(offX + 6 + buttonWidth, offY + 2, entries[i][1], 0x000000, color[2])
            offY = offY + 1 + buttonHeight
            if i == selected then color = colBar end
        end  
    end
end

function colorRestore()
    fore(0xFFFFFF)
    back(0)
end

function clickHandler()
    while true do
        click = {pull("touch")}
        x = click[3]
        y = click[4]

        if x >= refreshX1 and x <= refreshX2
        and y >= refreshY1 and y <= refreshY2 then
            drawRefresh(refreshX1, refreshY1, colSel)
            playSound(392)
            update()
            drawRefresh(refreshX1, refreshY1, colBar)
            playSound(783.99)
        end

        if x >= exitX1 and x <= exitX2 
        and y >= exitY1 and y <= exitY2 then
            colorRestore()
            os.execute("cls")
            os.exit()
        end

        for i = 1, buttonCount do
            x1, x2, y1, y2 = _G["button"..i.."X1"], _G["button"..i.."X2"], _G["button"..i.."Y1"], _G["button"..i.."Y2"]
            if x >= x1 and x <= x2
            and y >= y1 and y <= y2 then
                selectedButton = i
                drawButtons(buttonCount, i)
                playSound(440)
                modem.open(port)
                modem.broadcast(port, "teleport")
                modem.broadcast(port, selectedButton)
                _, _, _, _, _, teleport = event.pull(5, "modem_message")
                if teleport then
                    telepad.teleport()
                    while true do
                        progress = telepad.getEnergyStored()
                        if progress < 100000 then
                            drawHelix(7, 9, colSel)    
                        else
                            drawHelix(7, 9, colBar)
                            break
                        end
                    end
                else print("Teleportation error")
                end
                modem.close(port)
            end
        end
    end
end

function drawRefresh(x, y, Palette)
    drawBar(x, y, refreshWidth, refreshHeight, Palette)
    write(x + 1, y + 1, "Refresh", 0, Palette[2])
end

function drawUpdate()
    back(colBack)
    fill(1, 1, 160, 50, " ")
    drawBar(1, 1, windowWidth - 14, windowHeight, colBar)
    drawRefresh(refreshX1, refreshY1, colBar)
    drawBar(158, 1, 3, 3, colClose) -- close button
    drawBar(4, 6, barWidth, barHeight, colBar)
    drawBar(6, 8, progWidth, progHeight, colProg)
    drawHelix(7, 9, colBar)
    drawButtons(buttonCount, 0)
end

function playSound(hz)
    computer.beep(hz)
--    freqs = {245, 556, 855}
--    for ch = 1, #freqs do
--        sound.open(ch)
--        sound.setWave(ch, sound.modes.sine)
--    end
--
--    for ch = 1, #freqs do
--        sound.setFrequency(ch, freqs[ch])
--    end
--    sound.setVolume(1, 0.5/3)
--    sound.setVolume(2, 0.5/10)
--    sound.setVolume(3, 0.5/1.5)
--    sound.delay(100)
--    sound.process()
--    for i = 1, #freqs do
--        sound.close(i)
--    end
end

function getEntries()
    modem.open(port)
    modem.broadcast(port, "connect")
    _, _, _, _, _, com = event.pull("modem_message")
    if com == "success" then
        _, _, _, _, _, entriesNum = event.pull("modem_message")
        buttonCount = entriesNum
        entries = {}
        for i = 1, entriesNum do
            entries[i] = {}
            for y = 1, 2 do
                modem.broadcast(port)
                _, _, _, _, _, entries[i][y] = event.pull("modem_message")
            end
        end
    end
    modem.close(port)
end

function update()
    getEntries()
    drawUpdate()
    colorRestore()
    initButtons()
end
drawUpdate()
clickHandler()