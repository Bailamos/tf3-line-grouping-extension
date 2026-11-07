local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local lineGroupsUtil = ug_require("bailando_line_overview_extension::/gui/utils/line_groups.util.tl") as LineGroupsUtil

local ToggleSelectLineGroupDetails = react.RegisterRecipe(
  "ToggleSelectLineGroupDetails",
  function(): TreeNodeId
    local isSelectedState = react.useState(0)
    local lineCheckbox = builtin.CheckBox(
      {
        meta = {
          tooltip = "select",
        },
        onValueChange = function(__val: integer)
          if isSelectedState:old() == 0 then
            isSelectedState:set(1)
          else
            isSelectedState:set(0)
          end
        end,
        value = isSelectedState:old(),
      }
    )

    return builtin.FloatingLayout(
      {
        children = {
          builtin.FloatingLayoutChild(
            {
              h = -1,
              v = -1,
              item = lineCheckbox,
            }
          ),
        },
      }
    )
  end
)

local record LineGroupRepository
  selectedGroupIdState: ReactStateT<integer>
end

local LineGroupDetailsCell = react.RegisterRecipe(
  "LineGroupDetailsCell",
  function(params: Builtin.TableCellParamT<LineGroupRepository>): TreeNodeId
    -- local selectedGroupIdState = params.userParam.selectedGroupIdState

    -- debugPrint("SELECTED GROUP FROM line group details cell: " .. selectedGroupIdState:old())
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        children = {
          ToggleSelectLineGroupDetails(),
          builtin.TextView(
            {
              text = "test",
            }
          ),
        },
      }
    )
  end
)

local LineGroupDetailsTable = react.RegisterRecipe(
  "LineGroupDetailsTable",
  function(selectedGroupIdState: ReactStateT<integer>): TreeNodeId
    local lineGroupDetailsState: ReactStateT<{Engine.Entity}> = engine_react_util.useStepState(
      function(): {Engine.Entity}
        local allPlayerLines = api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())

        return allPlayerLines
      end
    )

    local selectedGroup = selectedGroupIdState:old()
    local filterLinesForSelectedGroup = function(key: integer): boolean
      if selectedGroup == -1 or selectedGroup == nil then
        return false
      end

      local lineName = api.engine.util.getEntityName(key)

      local linesForSelectedGroup = lineGroupsUtil.getLinesForGroup(selectedGroup)

      for _, name in ipairs(linesForSelectedGroup) do
        if name == lineName then
          return true
        end
      end

      return false
    end

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {
          builtin.DataTable(
            {
              disableSortKey = true,
              columns = {
                builtin.ColumnDesc(
                  {
                    name = "Group",
                    recipe = LineGroupDetailsCell,
                    weight = 1.0,
                  }
                ),
              },
              rowKeys = lineGroupDetailsState:old(),
              scrollPolicyVertical = builtin.type.ScrollBarPolicy.AsNeededButAlwaysReserveSpace,
              scrollPolicyHorizontal = builtin.type.ScrollBarPolicy.AlwaysOff,
              keyboardNavigation = false,
              fnUserFilter = filterLinesForSelectedGroup,
            }
          ),
        },
      }
    )
  end
)

return LineGroupDetailsTable
