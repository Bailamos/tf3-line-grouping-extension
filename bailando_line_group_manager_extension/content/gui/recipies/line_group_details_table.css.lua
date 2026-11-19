local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)

    a("R::LineGroupDetailsTable Table::Header", {
        visibility = "none",
    })

    -- Avoid column spacing caused by the hidden header.
    a("R::LineGroupDetailsTable Table::Header TextView", {
        margin = { 0, 0, 0, 0 },
    })

    -- Match the original line table's color button and name button spacing.
    a("R::LineGroupDetailsCell R::ColorWidget", {
        margin = { 4, 4, 4, 4 },
    })

    a("R::LineGroupDetailsCell TextView", {
        margin = { 2, 3, 2, 3 },
        padding = { 0, 1, 0, 1 },
    })

    -- Reserve space for the line action buttons, regardless of line name length.
    a([[R::RemoveLineFromGroupButton,
        R::LocateLineButton,
        R::EditLineNameButton]], {
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
    })

    a([[R::RemoveLineFromGroupButton Button,
        R::LocateLineButton Button,
        R::EditLineNameButton Button]], {
        visibility = "hidden",
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 4, 4, 4, 4 },
        margin = { 0, 0, 0, 0 },
    })

    a([[R::LineGroupDetailsCell:hover R::RemoveLineFromGroupButton Button,
        R::LineGroupDetailsCell:hover R::LocateLineButton Button,
        R::LineGroupDetailsCell:hover R::EditLineNameButton Button]], {
        visibility = "visible",
    })

    a("R::LineGroupDetailsCell !editing-line-name:hover R::EditLineNameButton Button", {
        visibility = "hidden",
    })

    a([[R::RemoveLineFromGroupButton ImageView,
        R::LocateLineButton ImageView,
        R::EditLineNameButton ImageView]], {
        size = { 16, 16 },
        minSize = { 16, 16 },
        maxSize = { 16, 16 },
    })

    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a("R::LineSelectedMark ImageView", {
        size = { 12, 12 },
        minSize = { 12, 12 },
        maxSize = { 12, 12 },
        margin = { 0, 4, 0, 0 },
        color = colors.NeutralLight,
    })

    a("R::LineGroupDetailsCell:hover R::LineSelectedMark", {
        visibility = "none",
    })

    a([[R::RemoveLineFromGroupButton Button,
        R::RemoveLineFromGroupButton Button:hover,
        R::RemoveLineFromGroupButton Button:active,
        R::LocateLineButton Button,
        R::LocateLineButton Button:hover,
        R::LocateLineButton Button:active,
        R::EditLineNameButton Button,
        R::EditLineNameButton Button:hover,
        R::EditLineNameButton Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a([[R::LineGroupDetailsCell:hover R::RemoveLineFromGroupButton Button:hover,
        R::LineGroupDetailsCell:hover R::LocateLineButton Button:hover,
        R::LineGroupDetailsCell:hover R::EditLineNameButton Button:hover]], {
        backgroundColor = color_util.getHoverFromRaw(colors.BaseVeryDark),
    })

    a([[R::LineGroupDetailsCell:hover R::RemoveLineFromGroupButton Button:active,
        R::LineGroupDetailsCell:hover R::LocateLineButton Button:active,
        R::LineGroupDetailsCell:hover R::EditLineNameButton Button:active]], {
        backgroundColor = color_util.getActiveFromRaw(colors.BaseVeryDark),
    })

    a("R::LineGroupDetailsTable", {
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
        padding = { 0, 0, 0, 27 },
        size = { 400, -1 },
        maxSize = { 400, 100 },
        margin = { 0, 0, 0, 0 },
    })

    local transparency = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/transparency.gres")
    ).data

    a("R::LineGroupDetailsCell:hover", {
        backgroundColor = color_util.withTransparencyRaw(
            colors.NeutralLight,
            transparency.VeryHigh
        ),
    })

    a("R::LineGroupDetailsTable Table", {
        margin = { 0, 0, 0, 0 },
    })

    a([[R::LineName Button,
        R::LineName Button:hover,
        R::LineName Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
        padding = { 0, 0, 0, 0 },
        margin = { 0, 0, 0, 0 },
    })

    return result
end
