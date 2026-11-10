local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local lineGroupsUtil = ug_require("bailando_line_overview_extension::/gui/utils/line_groups.util.tl") as LineGroupsUtil
local gui_react_util = ug_require("::/gui/main/gui_react_util.tl") as GuiReactUtil
local feedback_list_util = ug_require("::/gui/line_vehicle_mgmt/feedback_list_util.tl") as FeedbackListUtil

local function selectGroupLines(selectedGroupId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): nil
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

local DeleteLineGroupButton = react.RegisterRecipe(
  "DeleteLineGroupButton",
  function(
    groupId: integer,
    selectedGroupIdState: ReactStateT<integer>,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    feedbackViewerRef: ReactRefWrapApiT<FeedbackListUtil.FeedbackListParams, FeedbackListUtil.FeedBackViewerAPI>
  ): TreeNodeId
    local deleteGroup = function()
      if selectedGroupIdState:old() == groupId then
        selectedGroupIdState:set(-1)
        selectGroupLines(-1, lineManagerStateRef)
      end

      api.cmd.sendCommand(
        api.cmd.makeScriptingSendEventCmd(
          "", "bailando.lineManagerExtension", "bailando.deleteGroup", {groupId = groupId}
        )
      )
    end

    local showConfirmationPopup = function()
      local viewer = feedbackViewerRef:get()
      if not viewer then
        return
      end

      viewer:getApi().addFeedback(
        "Delete" .. lineGroupsUtil.getLineGroupDisplayName(groupId) .. " group? This won't delete assosciated lines.",
        "Question",
        {
          acceptText = "Delete",
          onAccept = deleteGroup,
        },
        nil,
        groupId,
        true
      )
    end

    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                tooltip = "Delete group",
              },
              content = builtin.ImageView(
                {
                  path = "::/gui/line_vehicle_mgmt/icons/symbol_trash_bin_20.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = showConfirmationPopup,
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

    local lineCheckbox = builtin.CheckBox(
      {
        meta = {
          tooltip = "select",
        },
        onValueChange = function(value: integer)
          if value == 1 then
            selectedGroupIdState:set(groupId)
            selectGroupLines(groupId, lineManagerStateRef)
          else
            selectedGroupIdState:set(-1)
            selectGroupLines(-1, lineManagerStateRef)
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

local record LineGroupCellParams
  feedbackViewerRef: ReactRefWrapApiT<FeedbackListUtil.FeedbackListParams, FeedbackListUtil.FeedBackViewerAPI>
  selectedGroupIdState: ReactStateT<integer>
  lineManagerStateRef: ReactRefT<LineManagerState>
end

local LineGroupCell = react.RegisterRecipe(
  "LineGroupCell",
  function(params: Builtin.TableCellParamT<LineGroupCellParams>): TreeNodeId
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
          DeleteLineGroupButton(
            groupId, userParams.selectedGroupIdState, userParams.lineManagerStateRef, userParams.feedbackViewerRef
          ),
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

    local feedbackViewerRef = react.useNodeRef(feedback_list_util.FeedbackList)

    return builtin.FloatingLayout(
      {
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
              userParam = {
                feedbackViewerRef = feedbackViewerRef,
                selectedGroupIdState = selectedGroupIdState,
                lineManagerStateRef = lineManagerStateRef,
              },
            }
          ),
          builtin.FloatingLayoutChild(
            {
              h = 0.5,
              v = 0.5,
              overflowMode = builtin.type.FloatingLayoutOverflowMode.Overflow,
              item = feedback_list_util.FeedbackList(react.ref(feedbackViewerRef), {}),
            }
          ),
        },
      }
    )
  end
)

return LineGroupsTable
