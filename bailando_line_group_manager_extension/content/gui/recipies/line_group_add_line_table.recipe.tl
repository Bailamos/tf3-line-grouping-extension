local react = ug_require("::/gui/main/react.lua") as React
local line_react_util = ug_require("::/gui/line_vehicle_mgmt/line_react_util.tl") as LineReactUtil
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local lineSelectionUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_selection.util.tl")
  as LineSelectionUtil

local LineName = react.RegisterRecipe(
  "LineName",
  function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): TreeNodeId
    local lineName = api.engine.util.getEntityName(lineId)

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        child = builtin.Button(
          {
            content = builtin.TextView({text = lineName}),
            onClick = function()
              lineSelectionUtil.toggleLineSelection(lineId, lineManagerStateRef, vehicleManagerStateRef)
            end,
          }
        ),
      }
    )
  end
)

local record LineListParams is IRecipeParamWithMeta
  groupId: integer
  lineManagerStateRef: ReactRefT<LineManagerState>
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
end

local LineListCell = react.RegisterRecipe(
  "LineListCell",
  function(params: Builtin.TableCellParamT<LineListParams>): TreeNodeId
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        children = {
          line_react_util.ColorWidget(
            {
              entity = params.rowKey,
              color = nil,
              tooltip = nil,
              onClick = nil,
            }
          ),
          LineName(params.rowKey, params.userParam.lineManagerStateRef, params.userParam.vehicleManagerStateRef),
        },
      }
    )
  end
)

local LineListRecipe = react.RegisterRecipe(
  "LineListRecipe",
  function(params: LineListParams): TreeNodeId
    local groupId = params.groupId

    local lineGroupDetailsState: ReactStateT<{Engine.Entity}> = engine_react_util.useStepState(
      function(): {Engine.Entity}
        local allPlayerLines = api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())

        return allPlayerLines
      end
    )

    local filterLinesAvailableForGroup = function(key: integer): boolean
      if groupId == -1 or groupId == nil then
        return false
      end

      local allPlayerLines = api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())
      -- local linesInGroup = lineGroupsUtil.getLineIdsForGroup(groupId)
      for _, lineId in ipairs(allPlayerLines) do
        if lineId == key then
          return true
        end
      end

      return false
    end

    return builtin.BoxLayout(
      {
        meta = {class = "line-list-popover"},
        orientation = builtin.type.Orientation.Vertical,
        children = {
          builtin.DataTable(
            {
              columns = {
                builtin.ColumnDesc({name = "Line", recipe = LineListCell, weight = 1.0}),
              },
              rowKeys = lineGroupDetailsState:old(),
              userParam = params,
              fnUserFilter = filterLinesAvailableForGroup,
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
