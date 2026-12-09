local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
    local result = {}
    local a = ssu.makeAdder(result)
    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a("R::LineAndDepotListEntry Button!row Button!line-group-assign-row-action", {
        visibility = "hidden",
        size = { 20, 20 },
        padding = { 0, 0, 0, 0 },
    })

    a("R::LineAndDepotListEntry Button!row:hover Button!line-group-assign-row-action", {
        visibility = "visible",
    })

    a("R::LineAndDepotListEntry Button!row Button!line-group-assign-row-action ImageView", {
        size = { 26, 26 },
        minSize = { 26, 26 },
        margin = { -3, -3, -3, -3 },
        gravity = { 0.5, 0.5 },
        color = colors.NeutralLightest,
    })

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
    })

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

    
    a("R::Component#line-group-header-layout-wrapper", {
        padding = { 6, 0, 0, 0 },
        size = { -1, 36 },
        minSize = { -1, 36 },
        maxSize = { -1, 36 },
    })

    a("R::Component#line-group-header-layout-wrapper > BoxLayout", {
        innerSpacing = { 8, 0 }
    })

    a("R::Component#line-group-header-layout-wrapper Button!primary", {
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 0, 0, 0, 0 },
        margin = { 0, 0, 0, 0 },
        gravity = { 0, 0.5 },
    })

    a("R::Component#line-group-header-layout-wrapper Button!primary Button::Layout", {
        gravity = { 0.5, 0.5 },
    })

    a("R::Component#line-group-header-layout-wrapper Button!primary Button::Layout TextView", {
        margin = { 0, 0, 0, 0 },
        padding = { 0, 0, 0, 0 },
        textAlignment = { 0.5, 0.5 },
    })

    a("#menu.management !vehicle-action-list TextInputField!search", {
        margin = { 12, 0, 4, 0 },
    })

    return result
end
