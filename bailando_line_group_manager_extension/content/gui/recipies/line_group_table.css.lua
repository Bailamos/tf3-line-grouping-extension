local ssu = require "::/gui/main/stylesheetutil.lua"
local color_util = require "::/gui/main/color_util.tl"

function data()
    local result = {}
    local a = ssu.makeAdder(result)

    a([[R::LineGroupCell R::LineGroupBalanceField,
        R::LineGroupCell R::LineCountField]], {
        gravity = { 1, 0 },
        margin = {4, 0, 0 , 0}
    })

    a("R::LineGroupCell R::LineGroupBalanceField TextView", {
        padding = { 0, 4, 0, 0 },
    })

    a("R::LineGroupCell Button!line-group-expand-button", {
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 4, 4, 4, 4 },
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineGroupCell ImageView!line-group-expand-indicator", {
        size = { 16, 16 },
        minSize = { 16, 16 },
        maxSize = { 16, 16 },
        margin = { 0, 0, 0, 0 },
    })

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

    a([[R::LineGroupCell R::Component!line-group-header:hover R::LineCountField,
        R::LineGroupCell R::Component!line-group-header:hover R::LineGroupBalanceField]], {
        visibility = "none",
    })

    a([[R::LineGroupCell R::AddLineToGroupButton,
        R::LineGroupCell R::ToggleEditGroupNameButton,
        R::LineGroupCell R::DeleteLineGroupButton]], {
        visibility = "none",
    })

    a([[R::LineGroupCell R::Component!line-group-header:hover R::AddLineToGroupButton,
        R::LineGroupCell R::Component!line-group-header:hover R::ToggleEditGroupNameButton,
        R::LineGroupCell R::Component!line-group-header:hover R::DeleteLineGroupButton]], {
        visibility = "visible",
    })

    -- Keep the row action buttons the same size.
    a([[R::AddLineToGroupButton,
        R::ToggleEditGroupNameButton,
        R::DeleteLineGroupButton]], {
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
    })

    a([[R::ToggleEditGroupNameButton Button,
        R::DeleteLineGroupButton Button]], {
        visibility = "hidden",
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 4, 4, 4, 4 },
        margin = { 0, 0, 0, 0 },
    })

    a([[R::AddLineToGroupButton Button]], {
        visibility = "hidden",
        size = { 24, 24 },
        minSize = { 24, 24 },
        maxSize = { 24, 24 },
        padding = { 0, 0, 0, 0 },
        margin = { 0, 0, 0, 0 },
    })

    a([[R::LineGroupCell R::Component!line-group-header:hover R::AddLineToGroupButton Button,
        R::LineGroupCell R::Component!line-group-header:hover R::ToggleEditGroupNameButton Button,
        R::LineGroupCell R::Component!line-group-header:hover R::DeleteLineGroupButton Button]], {
        visibility = "visible",
    })

    a([[R::ToggleEditGroupNameButton ImageView,
        R::DeleteLineGroupButton ImageView]], {
        size = { 16, 16 },
        minSize = { 16, 16 },
        maxSize = { 16, 16 },
    })

    local colors = api.gui.genericRep.get(
        api.gui.genericRep.find("::/gui/main/default_colors.gres")
    ).data

    a("R::AddLineToGroupButton ImageView", {
        size = { 26, 26 },
        minSize = { 26, 26 },
        margin = { -3, -3, -3, -3 },
        gravity = { 0.5, 0.5 },
        color = colors.NeutralLightest,
    })

    a("R::LineGroupCell R::LineGroupBalanceField TextView!balance-positive", {
        color = colors.Ok,
    })

    a("R::LineGroupCell R::LineGroupBalanceField TextView!balance-negative", {
        color = colors.Error,
    })

    a("R::LineGroupCell R::LineGroupBalanceField TextView!balance-zero", {
        color = colors.NeutralLight,
    })

    a("R::LineGroupCell R::LineCountField TextView", {
        color = colors.NeutralLight,
        padding = { 0, 4, 0, 0 },
    })

    a("R::LineGroupCell", {
        borderWidth = { 0, 0, 1, 0 },
        borderColor = colors.BaseVeryLight,
    })

    a([[R::LineGroupCell Button!line-group-expand-button,
        R::LineGroupCell Button!line-group-expand-button:hover,
        R::LineGroupCell Button!line-group-expand-button:active,
        R::AddLineToGroupButton Button,
        R::AddLineToGroupButton Button:hover,
        R::AddLineToGroupButton Button:active,
        R::ToggleEditGroupNameButton Button,
        R::ToggleEditGroupNameButton Button:hover,
        R::ToggleEditGroupNameButton Button:active,
        R::DeleteLineGroupButton Button,
        R::DeleteLineGroupButton Button:hover,
        R::DeleteLineGroupButton Button:active]], {
        backgroundImage1 = { fileName = "" },
        backgroundImage2 = { fileName = "" },
        backgroundColor = colors.Invisible,
        backgroundColor1 = colors.Invisible,
        backgroundColor2 = colors.Invisible,
        borderImage = { fileName = "" },
        borderColor = colors.Invisible,
    })

    a([[R::LineGroupCell Button!line-group-expand-button:hover,
        R::LineGroupCell R::Component!line-group-header:hover R::AddLineToGroupButton Button:hover,
        R::LineGroupCell R::Component!line-group-header:hover R::ToggleEditGroupNameButton Button:hover,
        R::LineGroupCell R::Component!line-group-header:hover R::DeleteLineGroupButton Button:hover]], {
        backgroundColor = color_util.getHoverFromRaw(colors.BaseVeryDark),
    })

    a([[R::LineGroupCell R::Component!line-group-header:hover R::AddLineToGroupButton Button:active,
        R::LineGroupCell R::Component!line-group-header:hover R::ToggleEditGroupNameButton Button:active,
        R::LineGroupCell R::Component!line-group-header:hover R::DeleteLineGroupButton Button:active]], {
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
        size = { 400, 480 },
        margin = { 0, 0, 0, 0 },
    })

    a("R::LineGroupsTable R::Component!actions-top TextInputField!search", {
        size = { 300, 22 },
        gravity = { -1, 0.5 },
    })

    a("R::LineGroupsTable ToggleButton!line-group-cargo-toggle", {
        margin = { 1, 1, 1, 1 },
        padding = { 6, 6, 6, 6 },
    })

    a("R::LineGroupsTable ToggleButton!line-group-cargo-toggle!unchecked", {
        backgroundColor1 = colors.Invisible,
    })

    a("R::LineGroupsTable ToggleButton!line-group-cargo-toggle:hover", {
        borderColor = color_util.getHoverFromRaw(colors.AccentMedium),
    })

    a("R::LineGroupsTable ToggleButton!line-group-cargo-toggle ImageView", {
        size = { 18, 18 },
    })

    a("R::LineGroupsTable TextView!line-group-empty-message", {
        textAlignment = { 0.5, 0.5 },
        textAutoWrap = true,
        maxSize = { 398, -1 },
        padding = { 32, 32, 32, 32 },
    })

    a([[R::LineGroupsTable R::LineGroupCell,
        R::LineGroupsTable R::LineGroupCell!highlight,
        R::LineGroupsTable R::LineGroupCell R::Component!line-group-header]], {
        backgroundColor = { 48 / 255, 57 / 255, 67 / 255, 1 },
    })

    a("R::LineGroupsTable R::LineGroupCell R::Component!line-group-header:hover", {
        backgroundColor = { 53 / 255, 65 / 255, 75 / 255, 1 }, -- #35414B
    })

    -- Keep the header's available width stable throughout renaming.
    a([[R::LineGroupCell R::Component!line-group-header!editing R::LineCountField,
        R::LineGroupCell R::Component!line-group-header!editing R::LineGroupBalanceField]], {
        visibility = "none",
    })

    a([[R::LineGroupCell R::Component!line-group-header!editing R::ToggleEditGroupNameButton,
        R::LineGroupCell R::Component!line-group-header!editing R::DeleteLineGroupButton,
        R::LineGroupCell R::Component!line-group-header!editing R::ToggleEditGroupNameButton Button,
        R::LineGroupCell R::Component!line-group-header!editing R::DeleteLineGroupButton Button]], {
        visibility = "visible",
    })

    return result
end
