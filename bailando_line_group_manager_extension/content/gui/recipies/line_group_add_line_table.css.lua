local ssu = require "::/gui/main/stylesheetutil.lua"

function data()
    local result = {}
    local a = ssu.makeAdder(result)

    a("R::LineListRecipe DataTable", {
        size = { 180, 120 },
    })

    return result
end
