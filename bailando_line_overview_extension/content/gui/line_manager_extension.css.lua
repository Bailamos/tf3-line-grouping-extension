local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
    local result = {}
    local a = ssu.makeAdder(result)

    a("BoxLayout#line-group-tables-container", {
        gravity = { 0, 0 },
        innerSpacing = { 0, 6 },
    })

    return result
end
