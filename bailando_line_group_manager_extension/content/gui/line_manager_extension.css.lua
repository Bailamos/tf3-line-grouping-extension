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

    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a([[R::LineGroupStatChart R::Component!actions-top,
        R::LineGroupsTable R::Component!actions-top]], {
        margin = { 1, 0, 1, 0 },
        size = { -1, 32 },
        gravity = { -1, 0 },
    })

    a([[R::LineGroupStatChart R::Component!actions-splitter,
        R::LineGroupsTable R::Component!actions-splitter]], {
        backgroundColor = colors.BaseLight,
        margin = { 0, 2, 0, 2 },
        size = { -1, 1 },
        gravity = { -1, 0 },
    })

    return result
end
