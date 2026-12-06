local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local cargo_util = ug_require("::/gui/main/cargo_util.tl") as CargoUtil
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local gui_react_util = ug_require("::/gui/main/gui_react_util.tl") as GuiReactUtil
local line_react_util = ug_require("::/gui/line_vehicle_mgmt/line_react_util.tl") as LineReactUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local lineSelectionUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_selection.util.tl")
  as LineSelectionUtil

local LineCargo = react.RegisterRecipe(
  "LineCargo",
  function(lineId: integer): TreeNodeId
    local cargoTypesState = engine_react_util.useStepState(
      function(): {CargoTypeId}
        local cargoTypes = cargo_util.getSortedProducedCargoTypes(
          {lineEntity = lineId, showEmpty = true}, "CAPACITY", nil, nil, false
        )
        if #cargoTypes > 0 then
          return cargoTypes
        end

        local line = api.engine.getComponent(lineId, api.type.ComponentType.LINE) as Engine.Component.Line
        if not line then
          return cargoTypes
        end

        -- If the capacity lookup returns no cargo types, use the type enabled for loading at the most stops.
        local stopCounts: {CargoTypeId: integer} = {}
        local mostCommonCargo: CargoTypeId
        local highestStopCount = 0
        for _, stop in ipairs(line.stops) do
          for cargoIndex, loadEnabled in ipairs(stop.stopConfig.load) do
            if loadEnabled then
              local cargoTypeId: CargoTypeId = cargoIndex - 1
              local count = (stopCounts[cargoTypeId] or 0) + 1
              stopCounts[cargoTypeId] = count
              if count > highestStopCount or (count == highestStopCount and cargoTypeId < mostCommonCargo) then
                mostCommonCargo = cargoTypeId
                highestStopCount = count
              end
            end
          end
        end

        cargoTypes[1] = mostCommonCargo
        return cargoTypes
      end
    )

    local cargoTypes = cargoTypesState:old()
    local cargoTypeId = cargoTypes[1]
    return builtin.FloatingLayout(
      {
        children = {
          cargoTypeId ~= nil
            and builtin.ImageView(
              {
                meta = {class = "text-icon-size-hack", tooltip = api.res.cargoTypeRep.get(cargoTypeId).name},
                path = cargo_util.getCargoIconById(cargoTypeId),
                scaling = builtin.type.ImageViewScaling.AutoFit,
              }
            ) or builtin.ImageView(
            {
              meta = {class = "text-icon-size-hack", tooltip = "Unknown or no cargo configured."},
              path = "::/gui/game_bar/icons/help.tga",
              scaling = builtin.type.ImageViewScaling.AutoFit,
            }
          ),
        },
      }
    )
  end
)

local LineName = react.RegisterRecipe(
  "LineName",
  function(
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>,
    editMode: ReactStateT<boolean>
  ): TreeNodeId
    local lineName, commitName: ReactStateT<string>, function(string) = engine_react_util.useStepStateTimerWithCommit(
      function(): string return api.engine.util.getEntityName(lineId) or "" end,
      0,
      function(newName: string): Command<EntitySetNameCommandData>, nil
        return api.cmd.makeEntitySetNameCmd(lineId, newName)
      end
    )

    return builtin.FloatingLayout(
      {
        children = {
          editMode:old()
            and gui_react_util.FocusTextInputField(
              {
                class = "font-scale-body",
                value = lineName:old(),
                onValueChange = function(newName: string)
                  if newName ~= lineName:old() then
                    commitName(newName)
                  end
                  editMode:set(false)
                end,
                onCancel = function() editMode:set(false) end,
              }
            ) or builtin.Button(
            {
              content = builtin.TextView({text = lineName:old()}),
              onClick = function()
                lineSelectionUtil.toggleLineSelection(lineId, lineManagerStateRef, vehicleManagerStateRef)
              end,
            }
          ),
        },
      }
    )
  end
)

local RemoveLineFromGroupButton = react.RegisterRecipe(
  "RemoveLineFromGroupButton",
  function(
    groupId: integer,
    lineId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  ): TreeNodeId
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

                lineSelectionUtil.deselectLine(lineId, lineManagerStateRef, vehicleManagerStateRef)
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

local EditLineNameButton = react.RegisterRecipe(
  "EditLineNameButton",
  function(editMode: ReactStateT<boolean>): TreeNodeId
    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                tooltip = "Rename line",
              },
              content = builtin.ImageView(
                {
                  path = "::/gui/line_vehicle_mgmt/icons/rename.tga",
                  scaling = builtin.type.ImageViewScaling.AutoFit,
                }
              ),
              onClick = function() editMode:set(true) end,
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
  vehicleManagerStateRef: ReactRefT<VehicleManagerState>
  cargoFilterState: ReactStateT<integer>
end

local LineGroupDetailsCell = react.RegisterRecipe(
  "LineGroupDetailsCell",
  function(params: Builtin.TableCellParamT<LineGroupDetailsCellParams>): TreeNodeId
    local lineId = params.rowKey
    local editMode: ReactStateT<boolean> = react.useState(false)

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

    local cargoFilterStateMirror = react.useMirrorState(params.userParam.cargoFilterState)
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        meta = {class = editMode:old() and "editing-line-name" or nil},
        children = {
          line_react_util.ColorWidget(
            {
              entity = params.rowKey,
              color = nil,
              tooltip = nil,
              onClick = nil,
            }
          ),
          cargoFilterStateMirror:old() == 1 and LineCargo(lineId) or nil,
          LineName(lineId, params.userParam.lineManagerStateRef, params.userParam.vehicleManagerStateRef, editMode),
          EditLineNameButton(editMode),
          LocateLineButton(lineId),
          RemoveLineFromGroupButton(
            params.userParam.groupId,
            lineId,
            params.userParam.lineManagerStateRef,
            params.userParam.vehicleManagerStateRef
          ),
          isLineSelected:old() and LineSelectedMark() or nil,
        },
      }
    )
  end
)

local LineGroupDetailsTable = react.RegisterRecipe(
  "LineGroupDetailsTable",
  function(
    groupId: integer,
    lineManagerStateRef: ReactRefT<LineManagerState>,
    vehicleManagerStateRef: ReactRefT<VehicleManagerState>,
    cargoFilterState: ReactStateT<integer>
  ): TreeNodeId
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
              userParam = {
                groupId = groupId,
                lineManagerStateRef = lineManagerStateRef,
                vehicleManagerStateRef = vehicleManagerStateRef,
                cargoFilterState = cargoFilterState,
              },
            }
          ),
        },
      }
    )
  end
)

return LineGroupDetailsTable
