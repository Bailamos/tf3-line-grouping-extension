local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a([[R::AddLineToGroupTableRecipe!add-line-to-group-table,
        R::AddLineToGroupTableRecipe DataTable]], {
        gravity = { -1, 0 },
    })

    a("R::AddLineToGroupTableRecipe DataTable", {
        size = { -1, 120 },
        maxSize = { -1, 120 },
    })

    a("R::AddLineToGroupTableRecipe Table::Header", {
        visibility = "none",
    })

    a("R::AddLineToGroupTableRecipe Table::Header TextView", {
        margin = { 0, 0, 0, 0 },
    })

    a("R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button", {
        gravity = { -1, -1 },
        size = { -1, 24 },
        margin = { 0, 0, 0, 0 },
        padding = { 0, 4, 0, 4 }
    })

    a("R::AddLineToGroupTableCell Button::Layout > BoxLayout", {
        gravity = { 0, 0.5 },
    })

    a("R::AddLineToGroupTableCell Button::Layout TextView", {
        textAlignment = { 0, 0.5 },
    })

    a([[R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button,
        R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button:hover,
        R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a("R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button:hover", {
        backgroundColor = color_util.getHoverFromRaw(colors.BaseVeryDark),
    })

    a("R::AddLineToGroupTableRecipe R::AddLineToGroupTableCell Button:active", {
        backgroundColor = color_util.getActiveFromRaw(colors.BaseVeryDark),
    })

    return result
end
