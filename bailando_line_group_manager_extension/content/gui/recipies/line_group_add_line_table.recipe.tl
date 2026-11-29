local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin

local LineListCell = react.RegisterRecipe(
  "LineListCell",
  function(params: Builtin.TableCellParamT<IRecipeParamWithMeta>): TreeNodeId
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        child = builtin.TextView({text = "Line " .. tostring(params.rowKey)}),
      }
    )
  end
)

local LineListRecipe = react.RegisterRecipe(
  "LineListRecipe",
  function(_: IRecipeParamWithMeta): TreeNodeId
    return builtin.FloatingLayout(
      {
        meta = {class = "line-list-popover"},
        children = {
          builtin.DataTable(
            {
              columns = {
                builtin.ColumnDesc({name = "Line", recipe = LineListCell, weight = 1.0}),
              },
              rowKeys = {1, 2, 3},
              disableSortKey = true,
              scrollPolicyVertical = builtin.type.ScrollBarPolicy.AsNeeded,
              scrollPolicyHorizontal = builtin.type.ScrollBarPolicy.AlwaysOff,
            }
          ),
        },
      }
    )
  end
)

return LineListRecipe
