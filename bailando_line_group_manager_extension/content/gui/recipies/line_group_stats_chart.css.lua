local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data
    local transparency = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/transparency.gres")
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
        gravity = { -1, 0 },
    })

    a("R::LineGroupStatChart R::Component!actions-splitter", {
        backgroundColor = colors.BaseLight,
        margin = { 0, 2, 0, 2 },
        size = { -1, 1 },
        gravity = { -1, 0 },
    })

    a("R::LineGroupStatChart R::Component!line-balance-row", {
        backgroundImage1 = {
            fileName = "::/gui/builtin/button/compact_surface.tga",
            horizontal = { 0, 5, 7, 12 },
            vertical = { 0, 5, 7, 12 },
        },
        backgroundColor1 = color_util.withTransparencyRaw(colors.BaseVeryLight, transparency.High),
        gravity = { -1, 0 },
        padding = { 1, 3, 1, 3 },
    })

    a("R::LineGroupStatChart R::Component!line-balance-spacer", {
        size = { -1, 5 },
    })

    a("R::LineGroupStatChart R::Component!line-balance-color", {
        margin = { 4, 4, 4, 0 },
    })

    a("R::LineGroupStatChart ProgressBar!line-balance-bar", {
        gravity = { -1, 0.5 },
        margin = { 8, 0, 0 , 0}
    })

    a("R::LineGroupStatChart TextView!line-balance-amount", {
        size = { 120, -1 },
        minSize = { 120, -1 },
        gravity = { 1, 0.5 },
        textAlignment = { 1, 0.5},
    })

    a("R::LineGroupStatChart TextView!line-balance-amount!balance-positive", {
        color = colors.Ok,
    })

    a("R::LineGroupStatChart TextView!line-balance-amount!balance-negative", {
        color = colors.Error,
    })

    return result
end
