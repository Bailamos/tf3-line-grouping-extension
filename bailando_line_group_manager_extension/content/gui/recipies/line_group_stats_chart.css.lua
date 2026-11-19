local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a("R::LineGroupStatChart", {
        backgroundImage1 = {
            fileName = "::/gui/entity_window/design/card_surface.tga",
            horizontal = { 0, 6, 26, 32 },
            vertical = { 0, 6, 26, 32 },
        },
        borderImage = {
            fileName = "::/gui/entity_window/design/card_contour.tga",
            horizontal = { 0, 6, 26, 32 },
            vertical = { 0, 6, 26, 32 },
        },
        backgroundColor1 = colors.BaseDark,
        borderColor = colors.BaseVeryLight,
        padding = { 1, 0, 1, 1 },
        size = { 400, 354 },
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineGroupStatChart R::Component!actions-top", {
        margin = { 1, 0, 1, 0 },
        size = { -1, 32 },
    })

    a("R::LineGroupStatChart ToggleButton!chart-mode", {
        size = { 32, 32 },
        minSize = { 32, 32 },
        maxSize = { 32, 32 },
        padding = { 4, 4, 4, 4 },
        margin = { 1, 1, 1, 1 },
    })

    a("R::LineGroupStatChart R::Component!actions-splitter", {
        backgroundColor = colors.BaseLight,
        margin = { 0, 2, 0, 2 },
        size = { -1, 1 },
        gravity = { -1, 0 },
    })

    return result
end
