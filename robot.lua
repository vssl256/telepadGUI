component = require("component")
event = require("event")
sides = require("sides")
os = require("os")

modem = component.modem
robot = component.robot
inv = component.inventory_controller

port = 60065

function invInit()
    entries = {}
    slotCount = 0
    for i = 1, 10 do
        if inv.getStackInInternalSlot(i) ~= nil then
            table.insert(entries, {inv.getStackInInternalSlot(i).label, i})
            slotCount = slotCount + 1
        end
    end
    print("Initialized "..slotCount.." entries")
    print("Item: "..entries[1][1])
    print("Slot: "..entries[1][2])
    return slotCount
end

function transmit()
    entriesNum = invInit()
    print("Connection success.")
    modem.broadcast(port, "success")
    modem.broadcast(port, entriesNum)
    print("Transmitting entries data...")
        for i = 1, entriesNum do
            for y = 1, 2 do
                event.pull("modem_message")
                modem.broadcast(port, entries[i][y])
                print(entries[i][y])
            end
        end
    print("Data successfully transmitted.")
end

function setDestination(slot)
    print("Initializing destination...")
    robot.select(slot)
    inv.equip()
    robot.use(sides.front)
    inv.equip()
    print("Teleportating.")
    modem.broadcast(port, true)
end

while true do
    modem.open(port)
    print("Waiting for command...")
    _, _, _, _, _, com = event.pull("modem_message")
    print("Command recieved. Executing...")
    if com == "connect" then
        transmit()
    end
    if com == "teleport" then
        _, _, _, _, _, dest = event.pull("modem_message")
        setDestination(dest)
    end
end