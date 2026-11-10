local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)

    a("R::LineGroupsTable Table::Header", {
        visibility = "none",
    })

    -- Avoid column spacing caused by the hidden header.
    a("R::LineGroupsTable Table::Header TextView", {
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineGroupCell TextView", {
        margin = { 0, 0, 0, 0 },
        padding = { 0, 1, 0, 1 },
    })

    -- Reserve the same space for every rename button, regardless of name length.
    a("R::ToggleEditGroupNameButton", {
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
    })

    a("R::ToggleEditGroupNameButton Button", {
        visibility = "hidden",
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 4, 4, 4, 4 },
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineGroupCell:hover R::ToggleEditGroupNameButton Button", {
        visibility = "visible",
    })

    a("R::ToggleEditGroupNameButton ImageView", {
        size = { 16, 16 },
        minSize = { 16, 16 },
        maxSize = { 16, 16 },
    })

    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a([[R::ToggleEditGroupNameButton Button,
        R::ToggleEditGroupNameButton Button:hover,
        R::ToggleEditGroupNameButton Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a("R::LineGroupCell:hover R::ToggleEditGroupNameButton Button:hover", {
        backgroundColor = color_util.getHoverFromRaw(colors.BaseVeryDark),
    })

    a("R::LineGroupCell:hover R::ToggleEditGroupNameButton Button:active", {
        backgroundColor = color_util.getActiveFromRaw(colors.BaseVeryDark),
    })

    a("R::LineGroupsTable", {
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
        backgroundColor1 = colors.BaseMedium,
        borderColor = colors.BaseVeryLight,
        padding = { 1, 1, 1, 1 },
        size = { 400, 235 },
        margin = { 0, 0, 0, 0 },
    })

    local transparency = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/transparency.gres")
    ).data

    a("R::LineGroupCell:hover", {
        backgroundColor = color_util.withTransparencyRaw(
            colors.NeutralLight,
            transparency.VeryHigh
        ),
    })

    return result
end
