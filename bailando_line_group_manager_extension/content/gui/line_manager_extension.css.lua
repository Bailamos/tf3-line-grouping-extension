local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    a([[R::AssignLineToGroupButton Button,
        R::CreateLineGroupButton Button]], {
        size = { 35, 35 },
        minSize = { 35, 35 },
        maxSize = { 35, 35 },
        padding = { 0, 0, 0, 0 },
        margin = { 0, 1, 0, 1 },
    })

    a([[R::AssignLineToGroupButton Button ImageView,
        R::CreateLineGroupButton Button ImageView]], {
        size = { 35, 35 },
        minSize = { 35, 35 },
        maxSize = { 35, 35 },
    })

    a("R::Component!line-group-sidebar", {
        padding = { 0, 0, 0, 8 },
    })

    a("BoxLayout#line-group-tables-container", {
        gravity = { 0, 0 },
        innerSpacing = { 0, 6 },
        margin = { 0, 6, 0, 0 },
    })

    return result
end
