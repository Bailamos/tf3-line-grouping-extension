local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data
    local transparency = api.gui.genericRep.get(api.gui.genericRep.find("::/gui/main/transparency.gres")).data

    a([[R::LineManagerAddLineToGroup!add-line-to-group-table,
        R::LineManagerAddLineToGroup DataTable]], {
        gravity = { -1, 0 },
    })

    a("R::LineManagerAddLineToGroup DataTable", {
        size = { -1, 120 },
        maxSize = { -1, 120 },
    })

    a("R::LineManagerAddLineToGroup Table::Header", {
        visibility = "none",
    })

    a("R::LineManagerAddLineToGroup Table::Header TextView", {
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button", {
        gravity = { -1, -1 },
        margin = { 0, 0, 0, 0 },
        padding = { 2, 6, 2, 2 },
    })

    a("R::LineManagerAddLineToGroupCell Button::Layout > BoxLayout", {
        gravity = { 0, 0.5 },
    })

    a("R::LineManagerAddLineToGroupCell Button::Layout TextView", {
        textAlignment = { 0, 0.5 },
    })

    a([[R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button,
        R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button:hover,
        R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a("R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button:hover", {
        backgroundColor = color_util.withTransparencyRaw(colors.NeutralLight, transparency.VeryHigh),
    })

    a("R::LineManagerAddLineToGroup R::LineManagerAddLineToGroupCell Button:active", {
        backgroundColor = color_util.withTransparencyRaw(colors.NeutralLight, transparency.High),
    })

    return result
end
