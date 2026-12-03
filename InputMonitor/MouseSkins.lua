local _, addon = ...
local L = addon.L

addon.MouseSkinOrder = {
    "diagram", "sport", "ergo", "mmo", "trackball", "retro",
    "ember", "jade", "cinder", "glacier", "cloud",
}

-- Rectangles are x, y, width, height in a 156 x 190 canvas.
-- The first five are left click, right click, wheel click, scroll up and scroll down.
-- Later rectangles represent mouse buttons 4 through 17, in order.
local skins = {
    diagram = { label = L.mouseDiagram },
    sport = {
        label = "Sport", idle = { 0.10, 0.22, 0.29, 0.96 },
        buttons = {
            { 32, 24, 35, 44 }, { 89, 24, 35, 44 }, { 69, 37, 18, 19 },
            { 69, 22, 18, 13 }, { 69, 58, 18, 13 },
            { 24, 77, 24, 16 }, { 25, 96, 24, 16 },
        },
    },
    ergo = {
        label = L.mouseErgo, idle = { 0.23, 0.16, 0.27, 0.96 },
        buttons = {
            { 49, 18, 32, 44 }, { 102, 31, 32, 44 }, { 82, 35, 18, 19 },
            { 82, 20, 18, 13 }, { 82, 56, 18, 13 },
            { 31, 65, 26, 16 }, { 23, 84, 26, 16 }, { 20, 103, 26, 16 },
        },
    },
    mmo = {
        label = "MMO", idle = { 0.15, 0.23, 0.16, 0.96 },
        buttons = {
            { 57, 19, 28, 44 }, { 107, 22, 28, 44 }, { 87, 32, 18, 19 },
            { 87, 17, 18, 13 }, { 87, 53, 18, 13 },
        },
    },
    trackball = {
        label = "Trackball", idle = { 0.18, 0.20, 0.32, 0.96 },
        buttons = {
            { 26, 94, 43, 34 }, { 75, 96, 36, 34 }, { 116, 77, 20, 19 },
            { 116, 62, 20, 13 }, { 116, 98, 20, 13 },
            { 24, 53, 24, 16 }, { 22, 72, 24, 16 }, { 111, 42, 24, 16 },
        },
    },
    retro = {
        label = "Retro", idle = { 0.29, 0.23, 0.16, 0.96 },
        buttons = {
            { 38, 29, 28, 41 }, { 90, 29, 28, 41 }, { 69, 41, 18, 19 },
            { 69, 26, 18, 13 }, { 69, 62, 18, 13 },
        },
    },
    ember = {
        label = "Ember Fang", idle = { 0.30, 0.15, 0.11, 0.96 },
        buttons = {
            { 48, 21, 33, 43 }, { 103, 26, 34, 41 }, { 83, 33, 18, 19 },
            { 83, 18, 18, 13 }, { 83, 54, 18, 13 },
            { 43, 82, 27, 16 }, { 37, 64, 27, 16 }, { 14, 54, 21, 19 },
            { 82, 73, 20, 16 }, { 82, 91, 20, 16 },
        },
    },
    jade = {
        label = "Jade Grid", idle = { 0.11, 0.25, 0.20, 0.96 },
        buttons = {
            { 59, 16, 29, 48 }, { 111, 21, 27, 45 }, { 90, 34, 19, 19 },
            { 90, 19, 19, 13 }, { 90, 55, 19, 13 },
        },
    },
    cinder = {
        label = "Cinder Arc", idle = { 0.29, 0.18, 0.21, 0.96 },
        buttons = {
            { 41, 18, 34, 50 }, { 97, 30, 33, 42 }, { 77, 34, 18, 19 },
            { 77, 19, 18, 13 }, { 77, 55, 18, 13 },
            { 23, 86, 28, 16 }, { 26, 68, 28, 16 },
        },
    },
    glacier = {
        label = "Glacier Edge", idle = { 0.17, 0.27, 0.33, 0.96 },
        buttons = {
            { 52, 18, 29, 45 }, { 106, 23, 31, 42 }, { 84, 34, 19, 19 },
            { 84, 19, 19, 13 }, { 84, 55, 19, 13 },
            { 44, 83, 27, 16 }, { 43, 65, 27, 16 }, { 15, 68, 25, 19 },
            { 30, 20, 20, 17 }, { 28, 39, 20, 17 },
            { 84, 72, 19, 16 }, { 84, 90, 19, 16 },
        },
    },
    cloud = {
        label = "Cloud Sprint", idle = { 0.22, 0.26, 0.35, 0.96 },
        buttons = {
            { 34, 19, 33, 49 }, { 89, 19, 33, 49 }, { 69, 34, 18, 19 },
            { 69, 19, 18, 13 }, { 69, 55, 18, 13 },
            { 24, 91, 25, 16 }, { 25, 73, 25, 16 },
        },
    },
}

for i = 0, 11 do
    table.insert(skins.mmo.buttons, { 11 + i % 3 * 22, 68 + math.floor(i / 3) * 18, 21, 17 })
    local column, row = i % 3, math.floor(i / 3)
    table.insert(skins.jade.buttons, { 9 + column * 23 + row, 68 + row * 18 + column * 2, 21, 16 })
end
table.insert(skins.jade.buttons, { 36, 24, 21, 17 })
table.insert(skins.jade.buttons, { 34, 43, 21, 17 })

addon.MouseSkins = skins
