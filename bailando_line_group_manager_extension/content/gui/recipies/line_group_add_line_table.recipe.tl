local react = ug_require("::/gui/main/react.lua") as React
local line_react_util = ug_require("::/gui/line_vehicle_mgmt/line_react_util.tl") as LineReactUtil
local statistics_react_util = ug_require("::/gui/statistics/statistics_react_util.tl") as StatisticsReactUtil
local lang_util = ug_require("::/scripts/lang_util.tl") as LangUtil
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil

local record AddLineToGroupTableParams is IRecipeParamWithMeta
  groupId: integer
  onClose: function()
end

local AddLineToGroupLineName = react.RegisterRecipe(
  "AddLineToGroupLineName",
  function(lineId: integer, params: AddLineToGroupTableParams): TreeNodeId
    local lineName = api.engine.util.getEntityName(lineId)

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        child = builtin.Button(
          {
            content = builtin.BoxLayout(
              {
                orientation = builtin.type.Orientation.Horizontal,
                children = {
                  line_react_util.ColorWidget({entity = lineId}),
                  builtin.TextView({meta = {class = "font-scale-body"}, text = lineName}),
                },
              }
            ),
            onClick = function()
              api.cmd.sendCommand(
                api.cmd.makeScriptingSendEventCmd(
                  "",
                  "bailando.lineManagerExtension",
                  "bailando.addLinesToGroup",
                  {lineIds = {lineId}, groupId = params.groupId}
                )
              )
              params.onClose()
            end,
          }
        ),
      }
    )
  end
)

local AddLineToGroupTableCell = react.RegisterRecipe(
  "AddLineToGroupTableCell",
  function(params: Builtin.TableCellParamT<AddLineToGroupTableParams>): TreeNodeId
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        child = AddLineToGroupLineName(params.rowKey, params.userParam),
      }
    )
  end
)

local AddLineToGroupTableRecipe = react.RegisterRecipe(
  "AddLineToGroupTableRecipe",
  function(params: AddLineToGroupTableParams): TreeNodeId
    local groupId = params.groupId
    local allPlayerLines = api.engine.system.lineSystem.getLinesForPlayer(api.engine.util.getPlayer())
    local searchTextState = react.useState("") as ReactStateT<string>
    local searchText = searchTextState:old()

    local filterLinesAvailableForGroup = function(key: integer): boolean
      local lineName = api.engine.util.getEntityName(key)

      if groupId == -1 or groupId == nil then
        return false
      end

      local groupLines = lineGroupsUtil.getLineIdsForGroup(groupId)
      for _, lineId in ipairs(groupLines) do
        if lineId == key then
          return false
        end
      end

      for _, lineId in ipairs(allPlayerLines) do
        if lineId == key and lang_util.stringContains(lineName, searchText) then
          return true
        end
      end

      return false
    end

    return builtin.BoxLayout(
      {
        meta = {class = "add-line-to-group-table"},
        orientation = builtin.type.Orientation.Vertical,
        children = {
          statistics_react_util.createSearchField(
            searchText, function(text: string) searchTextState:set(text) end, nil
          ),
          builtin.DataTable(
            {
              columns = {
                builtin.ColumnDesc({name = "Line", recipe = AddLineToGroupTableCell, weight = 1.0}),
              },
              rowKeys = allPlayerLines,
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

return AddLineToGroupTableRecipe
