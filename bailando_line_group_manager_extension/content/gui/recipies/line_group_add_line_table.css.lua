local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a([[R::LineListRecipe!line-list-popover,
        R::LineListRecipe DataTable]], {
        gravity = { -1, 0 },
    })

    a("R::LineListRecipe DataTable", {
        size = { -1, 120 },
        maxSize = { -1, 120 },
    })

    a("R::LineListRecipe Table::Header", {
        visibility = "none",
    })

    a("R::LineListRecipe Table::Header TextView", {
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineListRecipe R::LineListCell Button", {
        gravity = { -1, -1 },
        size = { -1, 24 },
        margin = { 0, 0, 0, 0 },
    })

    a([[R::LineListRecipe R::LineListCell Button,
        R::LineListRecipe R::LineListCell Button:hover,
        R::LineListRecipe R::LineListCell Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a("R::LineListRecipe R::LineListCell Button:hover", {
        backgroundColor = color_util.getHoverFromRaw(colors.BaseVeryDark),
    })

    a("R::LineListRecipe R::LineListCell Button:active", {
        backgroundColor = color_util.getActiveFromRaw(colors.BaseVeryDark),
    })

    return result
end
