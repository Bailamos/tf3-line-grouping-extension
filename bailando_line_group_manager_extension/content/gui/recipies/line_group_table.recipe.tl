local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local line_react_util = ug_require("::/gui/line_vehicle_mgmt/line_react_util.tl") as LineReactUtil
local popover_react_util = ug_require("::/gui/main/popover_react_util.tl") as PopoverReactUtil
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local gui_react_util = ug_require("::/gui/main/gui_react_util.tl") as GuiReactUtil
local statistics_react_util = ug_require("::/gui/statistics/statistics_react_util.tl") as StatisticsReactUtil
local lang_util = ug_require("::/scripts/lang_util.tl") as LangUtil
local feedback_list_util = ug_require("::/gui/line_vehicle_mgmt/feedback_list_util.tl") as FeedbackListUtil
local LineGroupDetailsTable = ug_require(
  "bailando_line_group_manager_extension::/gui/recipies/line_group_details_table.recipe.tl"
) as Recipe3<integer, ReactRefT<LineManagerState>, ReactRefT<VehicleManagerState>>
local lineSelectionUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_selection.util.tl")
  as LineSelectionUtil
local financeUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/finance_util.tl") as FinanceUtil

local LineGroupBalanceField = react.RegisterRecipe(
  "LineGroupBalanceField",
  function(groupId: integer): TreeNodeId
    local groupBalance: ReactStateT<number> = engine_react_util.useStepState(
      function(): number
        local lines = lineGroupsUtil.getLineIdsForGroup(groupId)

        local gameTime: Engine.Component.GameTime = api.engine.getComponent(
          api.engine.util.getWorld(), api.type.ComponentType.GAME_TIME
        )

        local toTime = gameTime.gameTime
        local fromTime = math.max(toTime - api.util.getDefaultYearDuration(), 0)

        local balance = 0
        for _, lineId in ipairs(lines) do
          balance = balance + api.engine.util.finance.calculateBalance({lineId}, fromTime, toTime, true)
        end

        return balance
      end
    )

    return builtin.FloatingLayout(
      {
        children = {
          builtin.FloatingLayoutChild(
            {
              h = 1,
              v = 0.5,
              item = builtin.TextView(
                {
                  text = financeUtil.formatMoney(groupBalance:old()),
                  meta = {
                    class = groupBalance:old() > 0 and "balance-positive"
                      or groupBalance:old() < 0 and "balance-negative"
                      or "balance-zero",
                  },
                }
              ),
            }
          ),
        },
      }
    )
  end
)

local LineCountField = react.RegisterRecipe(
  "LineCountField",
  function(groupId: integer): TreeNodeId
    local groupSize: ReactStateT<integer> = engine_react_util.useStepState(
      function(): integer return lineGroupsUtil.getLineGroupSize(groupId) end
    )

    return builtin.FloatingLayout(
      {
        children = {
          builtin.FloatingLayoutChild(
            {
              h = 1,
              v = 0.5,
              item = builtin.TextView(
                {
                  text = "Lines: " .. groupSize:old(),
                }
              ),
            }
          ),
        },
      }
    )
  end
)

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
                  if newName ~= nameState:old() then
                    commitName(newName)
                  end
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

local record LineGroupCellParams
  gameCtx: GameContext
  feedbackViewerRef: ReactRefWrapApiT<FeedbackListUtil.FeedbackListParams, FeedbackListUtil.FeedBackViewerAPI>
  selectedGroupIdState: ReactStateT<integer>
  lineManagerStateRef: ReactRefT<LineManagerState>
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
end

local DeleteLineGroupButton = react.RegisterRecipe(
  "DeleteLineGroupButton",
  function(groupId: integer, userParams: LineGroupCellParams): TreeNodeId
    local deleteGroup = function()
      if userParams.selectedGroupIdState:old() == groupId then
        userParams.selectedGroupIdState:set(-1)
        lineSelectionUtil.selectGroupLines(-1, userParams.lineManagerStateRef, userParams.vehicleManagerStateRef)
      end

      api.cmd.sendCommand(
        api.cmd.makeScriptingSendEventCmd(
          "", "bailando.lineManagerExtension", "bailando.deleteGroup", {groupId = groupId}
        )
      )
    end

    local showConfirmationPopup = function()
      local viewer = userParams.feedbackViewerRef:get()
      if not viewer then
        return
      end

      viewer:getApi().addFeedback(
        "Delete " .. lineGroupsUtil.getLineGroupDisplayName(groupId) .. " group? This won't delete associated lines.",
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
    selectedGroupIdState: ReactStateT<integer>,
    groupId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): TreeNodeId
    local selectedGroupState = engine_react_util.useStepState(
      function(): integer
        if selectedGroupIdState:old() ~= groupId then
          return 0
        end

        local groupLines = lineGroupsUtil.getLineIdsForGroup(groupId)
        if #groupLines == 0 then
          return 1
        end

        local selectedLines: {integer: boolean} = {}
        for _, line in ipairs(lineManagerStateRef:get().lineListEntitiesSelected) do
          selectedLines[line.entity] = true
        end

        local selectedCount = 0
        for _, lineId in ipairs(groupLines) do
          if selectedLines[lineId] then
            selectedCount = selectedCount + 1
          end
        end

        return selectedCount == #groupLines and 1 or -1
      end
    )

    local lineCheckbox = builtin.CheckBox(
      {
        meta = {
          tooltip = "select",
        },
        onValueChange = function(_: integer)
          local selectAll = selectedGroupState:old() ~= 1

          if selectAll then
            selectedGroupIdState:set(groupId)
            lineSelectionUtil.selectGroupLines(groupId, lineManagerStateRef, vehicleManagerStateRef)
          else
            selectedGroupIdState:set(-1)
            lineSelectionUtil.selectGroupLines(-1, lineManagerStateRef, vehicleManagerStateRef)
          end
        end,
        value = selectedGroupState:old(),
        triStateSupport = false,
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

local record AddLineToGroupPopupParams
  groupId: integer
  onClose: function()
end

local AddLineToGroupPopupContent = react.RegisterRecipe(
  "AddLineToGroupPopupContent",
  function(params: AddLineToGroupPopupParams): TreeNodeId
    local rowHeight = 28
    local maxVisibleRows = 5
    local rowStyle = styleutil.makeStyle({
      size = {-1, rowHeight},
      minSize = {0, rowHeight},
      maxSize = {-1, rowHeight},
      margin = {0, 0, 0, 0},
    })
    local groupLines: {integer: boolean} = {}
    for _, lineId in ipairs(lineGroupsUtil.getLineIdsForGroup(params.groupId)) do
      groupLines[lineId] = true
    end

    local rows: {TreeNodeId} = {}
    for _, lineId in ipairs(api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())) do
      if not groupLines[lineId] then
        local name = api.engine.util.getEntityName(lineId)
        if not name or name == "" then
          name = "Line " .. tostring(lineId)
        end

        rows[#rows + 1] = builtin.Button(
          {
            meta = {styleSheet = rowStyle},
            content = builtin.BoxLayout(
              {
                orientation = builtin.type.Orientation.Horizontal,
                children = {
                  line_react_util.ColorWidget({entity = lineId}),
                  builtin.TextView({text = name}),
                },
              }
            ),
            onClick = function()
              api.cmd.sendCommand(
                api.cmd.makeScriptingSendEventCmd(
                  "", "bailando.lineManagerExtension", "bailando.addLinesToGroup",
                  {groupId = params.groupId, lineIds = {lineId}}
                )
              )
              params.onClose()
            end,
          }
        )
      end
    end

    if #rows == 0 then
      rows[1] = builtin.TextView({text = "No lines available to add", meta = {styleSheet = rowStyle}})
    end

    local viewportHeight = math.min(#rows, maxVisibleRows) * rowHeight
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        child = builtin.ScrollArea(
          {
            meta = {styleSheet = styleutil.makeStyle({size = {300, viewportHeight}, maxSize = {-1, viewportHeight}})},
            horizontalPolicy = builtin.type.ScrollBarPolicy.AlwaysOff,
            verticalPolicy = builtin.type.ScrollBarPolicy.AsNeeded,
            content = builtin.Component(
              {
                layout = builtin.BoxLayout(
                  {
                    meta = {styleSheet = styleutil.makeStyle({innerSpacing = {0, 0}})},
                    orientation = builtin.type.Orientation.Vertical,
                    children = rows,
                  }
                ),
              }
            ),
          }
        ),
      }
    )
  end
)

local AddLineToGroupButton = react.RegisterRecipe(
  "AddLineToGroupButton",
  function(
    groupId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>,
    gameCtx: GameContext
  ): TreeNodeId
    local buttonRef = react.useSelfRef()
    local popupKey = "bailando.add-line-to-group." .. tostring(groupId)

    local function closePopup()
      local container = gameCtx.windowContainer:get()
      if container then
        container:getApi().removeWindow(popover_react_util.PopoverWindow, popupKey)
      end
    end

    react.onUnmount(closePopup)

    local function openPopup()
      local position = buttonRef:get():getPosition(1.0, 1.0)
      local windowApi = gameCtx.windowContainer:get():getApi()
      closePopup()
      windowApi.addWindow(popover_react_util.PopoverWindow, popupKey, {
        onClose = closePopup,
        x = position.x,
        y = position.y,
        windowTitle = "Add line to group",
        recipe = AddLineToGroupPopupContent as IRecipe,
        params = {groupId = groupId, onClose = closePopup} as AddLineToGroupPopupParams,
      })
    end

    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {tooltip = "Add line to group"},
              content = builtin.ImageView(
                {
                  path = "bailando_line_group_manager_extension::/gui/icons/line_group_assign@2x.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = openPopup,
            }
          ),
        },
      }
    )
  end
)

local LineGroupCell = react.RegisterRecipe(
  "LineGroupCell",
  function(params: Builtin.TableCellParamT<LineGroupCellParams>): TreeNodeId
    local groupId = params.rowKey
    local userParams = params.userParam
    local lineGroupNameEditModeEnabled: ReactStateT<boolean> = react.useState(false)
    local lineGroupNameEditLockState: ReactStateT<boolean> = react.useState(false)
    local isGroupExpanded: ReactStateT<boolean> = react.useState(false)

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
        orientation = builtin.type.Orientation.Vertical,
        meta = {
          class = isGroupExpanded:old() and "line-group-expanded" or "line-group-collapsed",
        },
        children = (
          {
            builtin.Component(
              {
                meta = {
                  class = "line-group-header" .. (lineGroupNameEditModeEnabled:old() and ", editing" or ""),
                },
                layout = builtin.BoxLayout(
                  {
                    orientation = builtin.type.Orientation.Horizontal,
                    children = {
                      builtin.Button(
                        {
                          meta = {class = "line-group-expand-button"},
                          content = builtin.ImageView(
                            {
                              meta = {class = "line-group-expand-indicator"},
                              path = isGroupExpanded:old() and "::/gui/menu/icons/chevron_down.tga"
                                or "::/gui/menu/icons/chevron_right.tga",
                              scaling = builtin.type.ImageViewScaling.AutoFit,
                            }
                          ),
                          onClick = function()
                            local isExpanded = isGroupExpanded:old()
                            isGroupExpanded:set(not isExpanded)
                          end,
                        }
                      ),
                      ToggleSelectGroupCheckbox(
                        userParams.selectedGroupIdState,
                        params.rowKey,
                        userParams.lineManagerStateRef,
                        userParams.vehicleManagerStateRef
                      ),
                      LineGroupNameField(groupId, lineGroupNameEditModeEnabled),
                      builtin.Component({meta = {class = "horizontal-spacer"}}),
                      AddLineToGroupButton(
                        groupId,
                        userParams.lineManagerStateRef,
                        userParams.vehicleManagerStateRef,
                        userParams.gameCtx
                      ),
                      ToggleEditGroupNameButton(lineGroupNameEditModeEnabled, lineGroupNameEditLockState),
                      DeleteLineGroupButton(groupId, userParams),
                      LineGroupBalanceField(groupId),
                      LineCountField(groupId),
                    },
                  }
                ),
              }
            ),
            isGroupExpanded:old()
              and LineGroupDetailsTable(
                groupId, userParams.lineManagerStateRef, userParams.vehicleManagerStateRef
              ) or nil,
          }
        ),
      }
    )
  end
)

local LineGroupsTable = react.RegisterRecipe(
  "LineGroupsTable",
  function(
    selectedGroupIdState: ReactStateT<integer>,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>,
    gameCtx: GameContext
  ): TreeNodeId
    local searchState = react.useState("") as ReactStateT<string>
    local lineGroupTableState: ReactStateT<{integer}> = engine_react_util.useStepState(
      function(): {integer}
        local allPlayerGroups = lineGroupsUtil.getAllLineGroupsIds()

        return allPlayerGroups
      end
    )

    local feedbackViewerRef = react.useNodeRef(feedback_list_util.FeedbackList)
    local searchText = searchState:old()
    local function filterGroups(groupId: integer): boolean
      if searchText == "" then
        return true
      end

      local groupName = lineGroupsUtil.getLineGroupDisplayName(groupId)
      return groupName ~= nil and lang_util.stringContains(groupName, searchText)
    end

    local lineGroups = lineGroupTableState:old()
    local dataTable = builtin.DataTable(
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
        rowKeys = lineGroups,
        scrollPolicyVertical = builtin.type.ScrollBarPolicy.AsNeeded,
        scrollPolicyHorizontal = builtin.type.ScrollBarPolicy.AlwaysOff,
        keyboardNavigation = false,
        fnUserFilter = filterGroups,
        userParam = {
          gameCtx = gameCtx,
          feedbackViewerRef = feedbackViewerRef,
          selectedGroupIdState = selectedGroupIdState,
          lineManagerStateRef = lineManagerStateRef,
          vehicleManagerStateRef = vehicleManagerStateRef,
        },
      }
    )

    return builtin.FloatingLayout(
      {
        children = {
          builtin.BoxLayout(
            {
              orientation = builtin.type.Orientation.Vertical,
              children = {
                builtin.Component(
                  {
                    meta = {class = "actions-top"},
                    layout = builtin.BoxLayout(
                      {
                        orientation = builtin.type.Orientation.Horizontal,
                        children = {
                          statistics_react_util.createSearchField(
                            searchText, function(text: string) searchState:set(text) end, nil
                          ),
                        },
                      }
                    ),
                  }
                ),
                builtin.Component({meta = {class = "actions-splitter"}}),
                dataTable,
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
          #lineGroups == 0
            and builtin.FloatingLayoutChild(
              {
                h = 0.5,
                v = 0.5,
                item = builtin.TextView(
                  {
                    text = "No line group exists.",
                    meta = {
                      class = "font-scale-body, line-group-empty-message",
                      mouseTransparent = true,
                    },
                  }
                ),
              }
            ) or nil,
        },
      }
    )
  end
)

return LineGroupsTable
