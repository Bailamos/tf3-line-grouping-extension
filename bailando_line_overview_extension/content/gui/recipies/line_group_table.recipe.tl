local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local lineGroupsUtil = ug_require("bailando_line_overview_extension::/gui/utils/line_groups.util.tl") as LineGroupsUtil
local gui_react_util = ug_require("::/gui/main/gui_react_util.tl") as GuiReactUtil

local LineGroupNameField = react.RegisterRecipe(
  "LineGroupNameField",
  function(groupId: integer, lineGroupNameEditModeEnabled: ReactStateT<boolean>): TreeNodeId
    local makeNameState = function(): string
      local groupName = lineGroupsUtil.getLineGroupDisplayName(groupId)
      return groupName
    end

    local makeNameCommand = function(newName: string): Command<ScriptingSendEventCommandData>, nil
      return api.cmd.makeScriptingSendEventCmd(
        "", "bailando.lineManagerExtension", "bailando.renameGroup", {groupId = groupId, newName = newName}
      )
    end

    local nameState, commitName: ReactStateT<string>, function(string) = engine_react_util.useStepStateTimerWithCommit(
      makeNameState, 0, makeNameCommand
    )

    return builtin.FloatingLayout(
      {
        children = {
          lineGroupNameEditModeEnabled:old()
            and gui_react_util.FocusTextInputField(
              {
                class = "font-scale-body",
                value = nameState:old(),
                onValueChange = function(newName: string)
                  commitName(newName)
                  lineGroupNameEditModeEnabled:set(false)
                end,
                onCancel = function() lineGroupNameEditModeEnabled:set(false) end,
              }
            ) or builtin.TextView(
            {
              text = nameState:old(),
            }
          ),
        },
      }
    )
  end
)

local ToggleEditGroupNameButton = react.RegisterRecipe(
  "ToggleEditGroupNameButton",
  function(
    lineGroupNameEditModeEnabled: ReactStateT<boolean>, lineGroupNameEditLockState: ReactStateT<boolean>
  ): TreeNodeId
    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                tooltip = "Rename group",
              },
              content = builtin.ImageView(
                {
                  path = "::/gui/line_vehicle_mgmt/icons/rename.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = function()
                if not lineGroupNameEditLockState:old() then
                  local value = lineGroupNameEditModeEnabled:old()
                  lineGroupNameEditModeEnabled:set(not value)
                end
              end,
            }
          ),
        },
      }
    )
  end
)

local ToggleSelectGroupCheckbox = react.RegisterRecipe(
  "ToggleSelectGroupCheckbox",
  function(
    selectedGroupIdState: ReactStateT<integer>, groupId: integer, lineManagerStateRef: ReactRefT<LineManagerState>
  ): TreeNodeId
    local selectedGroupIdMirror = react.useMirrorState(selectedGroupIdState)

    local selectGroupLines = function(selectedGroupId: integer): nil
      local groupLines: {integer: boolean} = {}
      for _, lineId in ipairs(lineGroupsUtil.getLineIdsForGroup(selectedGroupId)) do
        groupLines[lineId] = true
      end

      local selected: {EntityUtil.EntityAndRevision} = {}
      local unselected: {EntityUtil.EntityAndRevision} = {}
      for _, lineId in ipairs(api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())) do
        local line = entity_util.makeEntityAndRevision(lineId)
        if groupLines[lineId] then
          selected[#selected + 1] = line
        else
          unselected[#unselected + 1] = line
        end
      end

      local state = lineManagerStateRef:get()
      lineManagerStateRef:set(
        {
          lineListEntitiesSelected = selected,
          lineListEntitiesUnselected = unselected,
          depotListEntitiesSelected = state.depotListEntitiesSelected,
          depotListEntitiesUnselected = state.depotListEntitiesUnselected,
        }
      )
    end

    local lineCheckbox = builtin.CheckBox(
      {
        meta = {
          tooltip = "select",
        },
        onValueChange = function(value: integer)
          if value == 1 then
            selectedGroupIdState:set(groupId)
            selectGroupLines(groupId)
          else
            selectedGroupIdState:set(-1)
            selectGroupLines(-1)
          end
        end,
        value = selectedGroupIdMirror:old() == groupId and 1 or 0,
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
  lineManagerStateRef: ReactRefT<LineManagerState>
end

local LineGroupCell = react.RegisterRecipe(
  "LineGroupCell",
  function(params: Builtin.TableCellParamT<LineGroupRepository>): TreeNodeId
    local groupId = params.rowKey
    local userParams = params.userParam
    local lineGroupNameEditModeEnabled: ReactStateT<boolean> = react.useState(false)
    local lineGroupNameEditLockState: ReactStateT<boolean> = react.useState(false)

    react.onMouseEvent(
      function(evt: Gui.Mouse.Event): boolean
        if evt.type == api.gui.mouse.Event.Type.Pressed then
          if lineGroupNameEditModeEnabled:old() then
            lineGroupNameEditLockState:set(true)
          end
        elseif evt.type == api.gui.mouse.Event.Type.Released then
          lineGroupNameEditLockState:set(false)
        end
        return false
      end
    )

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        children = {
          ToggleSelectGroupCheckbox(userParams.selectedGroupIdState, params.rowKey, userParams.lineManagerStateRef),
          LineGroupNameField(groupId, lineGroupNameEditModeEnabled),
          ToggleEditGroupNameButton(lineGroupNameEditModeEnabled, lineGroupNameEditLockState),
        },
      }
    )
  end
)

local LineGroupsTable = react.RegisterRecipe(
  "LineGroupsTable",
  function(selectedGroupIdState: ReactStateT<integer>, lineManagerStateRef: ReactRefT<LineManagerState>): TreeNodeId
    local lineGroupTableState: ReactStateT<{integer}> = engine_react_util.useStepState(
      function(): {integer}
        local allPlayerGroups = lineGroupsUtil.getAllLineGroupsIds()

        return allPlayerGroups
      end
    )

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
                    recipe = LineGroupCell,
                    weight = 1.0,
                  }
                ),
              },
              rowKeys = lineGroupTableState:old(),
              scrollPolicyVertical = builtin.type.ScrollBarPolicy.AsNeededButAlwaysReserveSpace,
              scrollPolicyHorizontal = builtin.type.ScrollBarPolicy.AlwaysOff,
              keyboardNavigation = false,
              userParam = {selectedGroupIdState = selectedGroupIdState, lineManagerStateRef = lineManagerStateRef},
            }
          ),
        },
      }
    )
  end
)

return LineGroupsTable
