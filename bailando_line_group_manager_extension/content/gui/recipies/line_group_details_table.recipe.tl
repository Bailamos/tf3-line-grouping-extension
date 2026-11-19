local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local line_react_util = ug_require("::/gui/line_vehicle_mgmt/line_react_util.tl") as LineReactUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local lineSelectionUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_selection.util.tl")
  as LineSelectionUtil

local LineName = react.RegisterRecipe(
  "LineName",
  function(lineId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): TreeNodeId
    local lineName: ReactStateT<string> = engine_react_util.useStepState(
      function(): string
        local lineName = api.engine.util.getEntityName(lineId) or ""

        return lineName
      end
    )

    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              content = builtin.TextView({text = lineName:old()}),
              onClick = function() lineSelectionUtil.toggleLineSelection(lineId, lineManagerStateRef) end,
            }
          ),
        },
      }
    )
  end
)

local RemoveLineFromGroupButton = react.RegisterRecipe(
  "RemoveLineFromGroupButton",
  function(groupId: integer, lineId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): TreeNodeId
    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                tooltip = "Remove line from group",
              },
              content = builtin.ImageView(
                {
                  path = "::/gui/line_vehicle_mgmt/icons/symbol_trash_bin_20.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = function()
                api.cmd.sendCommand(
                  api.cmd.makeScriptingSendEventCmd(
                    "",
                    "bailando.lineManagerExtension",
                    "bailando.removeLineFromGroup",
                    {groupId = groupId, lineId = lineId}
                  )
                )

                lineSelectionUtil.deselectLine(lineId, lineManagerStateRef)
              end,
            }
          ),
        },
      }
    )
  end
)

local LocateLineButton = react.RegisterRecipe(
  "LocateLineButton",
  function(lineId: integer): TreeNodeId
    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                tooltip = "Locate line on map",
              },
              content = builtin.ImageView(
                {
                  path = "::/gui/line_vehicle_mgmt/icons/symbol_locate_20.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = function() api.gui.camera.followEntity(lineId, true) end,
            }
          ),
        },
      }
    )
  end
)

local LineSelectedMark = react.RegisterRecipe(
  "LineSelectedMark",
  function(): TreeNodeId
    return builtin.FloatingLayout(
      {
        children = {
          builtin.ImageView(
            {
              path = "::/gui/construction/build_control/symbol_check_20.tga",
              scaling = builtin.type.ImageViewScaling.AutoFit,
            }
          ),
        },
      }
    )
  end
)

local record LineGroupDetailsCellParams
  groupId: integer
  lineManagerStateRef: ReactRefT<LineManagerState>
end

local LineGroupDetailsCell = react.RegisterRecipe(
  "LineGroupDetailsCell",
  function(params: Builtin.TableCellParamT<LineGroupDetailsCellParams>): TreeNodeId
    local lineId = params.rowKey

    local isLineSelected: ReactStateT<boolean> = engine_react_util.useStepState(
      function(): boolean
        local lineState = params.userParam.lineManagerStateRef:get()
        if not lineState then
          return false
        end

        for _, line in ipairs(lineState.lineListEntitiesSelected) do
          if lineId == line.entity then
            return true
          end
        end

        return false
      end
    )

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
          LineName(lineId, params.userParam.lineManagerStateRef),
          LocateLineButton(params.rowKey),
          RemoveLineFromGroupButton(params.userParam.groupId, params.rowKey, params.userParam.lineManagerStateRef),
          isLineSelected:old() and LineSelectedMark() or nil,
        },
      }
    )
  end
)

local LineGroupDetailsTable = react.RegisterRecipe(
  "LineGroupDetailsTable",
  function(groupId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): TreeNodeId
    local lineGroupDetailsState: ReactStateT<{Engine.Entity}> = engine_react_util.useStepState(
      function(): {Engine.Entity}
        local allPlayerLines = api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())

        return allPlayerLines
      end
    )

    local filterLinesForGroup = function(key: integer): boolean
      if groupId == -1 or groupId == nil then
        return false
      end

      local linesForGroup = lineGroupsUtil.getLineIdsForGroup(groupId)

      for _, lineId in ipairs(linesForGroup) do
        if lineId == key then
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
              scrollPolicyVertical = builtin.type.ScrollBarPolicy.AlwaysOff,
              scrollPolicyHorizontal = builtin.type.ScrollBarPolicy.AlwaysOff,
              keyboardNavigation = false,
              fnUserFilter = filterLinesForGroup,
              userParam = {groupId = groupId, lineManagerStateRef = lineManagerStateRef},
            }
          ),
        },
      }
    )
  end
)

return LineGroupDetailsTable
