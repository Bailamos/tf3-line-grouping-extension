local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local statistics_react_util = ug_require("::/gui/statistics/statistics_react_util.tl") as StatisticsReactUtil
local lang_util = ug_require("::/scripts/lang_util.tl") as LangUtil
local popover_react_util = ug_require("::/gui/main/popover_react_util.tl") as PopoverReactUtil
local game_react_globals = ug_require("::/gui/main/game_react_globals.tl") as GameReactGlobals
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil

local record LineManagerAddLineToGroupParams is IRecipeParamWithMeta
  lineId: integer
  onClose: function()
end

local LineCell = react.RegisterRecipe(
  "LineManagerAddLineToGroupCell",
  function(params: Builtin.TableCellParamT<LineManagerAddLineToGroupParams>): TreeNodeId
    local groupId = params.rowKey
    local userParams = params.userParam

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        child = builtin.Button(
          {
            content = builtin.BoxLayout(
              {
                orientation = builtin.type.Orientation.Horizontal,
                child = builtin.TextView(
                  {meta = {class = "font-scale-body"}, text = lineGroupsUtil.getLineGroupDisplayName(groupId)}
                ),
              }
            ),
            onClick = function()
              api.cmd.sendCommand(
                api.cmd.makeScriptingSendEventCmd(
                  "",
                  "bailando.lineManagerExtension",
                  "bailando.addLinesToGroup",
                  {lineIds = {userParams.lineId}, groupId = groupId}
                )
              )
              userParams.onClose()
            end,
          }
        ),
      }
    )
  end
)

local LineManagerAddLineToGroup = react.RegisterRecipe(
  "LineManagerAddLineToGroup",
  function(params: LineManagerAddLineToGroupParams): TreeNodeId
    local allPlayerGroups = lineGroupsUtil.getAllLineGroupsIds()
    local searchState = react.useState("") as ReactStateT<string>
    local searchText = searchState:old()
    local groupsContainingLine = lineGroupsUtil.getGroupsForLine(params.lineId)

    local function filterGroups(groupId: integer): boolean
      if groupsContainingLine[groupId] then
        return false
      end

      if searchText == "" then
        return true
      end

      local groupName = lineGroupsUtil.getLineGroupDisplayName(groupId)
      return groupName ~= nil and lang_util.stringContains(groupName, searchText)
    end

    return builtin.BoxLayout(
      {
        meta = {class = "add-line-to-group-table"},
        orientation = builtin.type.Orientation.Vertical,
        children = {
          statistics_react_util.createSearchField(searchText, function(text: string) searchState:set(text) end, nil),
          builtin.DataTable(
            {
              columns = {
                builtin.ColumnDesc({name = "Group", recipe = LineCell, weight = 1.0}),
              },
              rowKeys = allPlayerGroups,
              fnUserFilter = filterGroups,
              userParam = params,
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

local function openAddLineToGroupWindow(lineId: integer): function()
  local buttonRef = react.useSelfRef()
  local windowKey = "assign-line-to-group-" .. tostring(lineId)
  local function closePopup()
    local windowApi = game_react_globals.getDefaultWindowApi()
    if windowApi then
      windowApi.removeWindow(popover_react_util.PopoverWindow, windowKey)
    end
  end
  react.onUnmount(closePopup)

  return function()
    local windowApi = game_react_globals.getDefaultWindowApi()
    if not windowApi then
      return
    end
    local ref = buttonRef:get()
    local pos = ref:getPosition(1.0, 1.0)

    windowApi.addWindow(
      popover_react_util.PopoverWindow,
      windowKey,
      {
        onClose = closePopup,
        x = pos.x,
        y = pos.y,
        windowTitle = "Assign " .. api.engine.util.getEntityName(lineId) .. " to group",
        windowClass = "select-line",
        recipe = LineManagerAddLineToGroup,
        params = {
          lineId = lineId,
          onClose = closePopup,
        },
      }
    )
  end
end

return openAddLineToGroupWindow
