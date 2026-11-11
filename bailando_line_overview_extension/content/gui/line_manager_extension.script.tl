local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local manager_window = ug_require("::/gui/line_vehicle_mgmt/manager_window.tl") as ManagerWindow
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local LineGroupTable = ug_require("bailando_line_overview_extension::/gui/recipies/line_group_table.recipe.tl")
  as Recipe2<ReactStateT<integer>, ReactRefT<LineManagerState>>
local LineGroupDetailsTable = ug_require(
  "bailando_line_overview_extension::/gui/recipies/line_group_details_table.recipe.tl"
) as Recipe2<ReactStateT<integer>, ReactRefT<LineManagerState>>
local LineGroupStatChart = ug_require(
  "bailando_line_overview_extension::/gui/recipies/line_group_stats_chart.recipe.tl"
) as Recipe<ReactStateT<integer>>
local CreateLineGroupButton = ug_require(
  "bailando_line_overview_extension::/gui/recipies/create_line_group_button.recipe.tl"
) as Recipe<ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>>
local ClearLineGroupsButton = ug_require(
  "bailando_line_overview_extension::/gui/recipies/clear_line_groups_button.recipe.tl"
) as Recipe<ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>>

local AssignLineToGroupButton = ug_require(
  "bailando_line_overview_extension::/gui/recipies/assign_line_to_group_button.recipe.tl"
) as Recipe2<ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>, ReactStateT<integer>>

local ManagerContentReplacement = react.RegisterRecipe(
  "LineOverviewManagerContentReplacement",
  function(params: ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>): TreeNodeId
    local selectedGroupId = react.useState(-1) as ReactStateT<integer>

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        children = {
          builtin.Component(
            {
              layout = builtin.BoxLayout(
                {
                  id = "line-group-tables-container",
                  orientation = builtin.type.Orientation.Vertical,
                  children = {
                    builtin.Component(
                      {
                        meta = {
                          styleSheet = styleutil.makeStyle(
                            {
                              size = {0, 42},
                              minSize = {0, 42},
                              maxSize = {-1, 42},
                            }
                          ),
                        },
                      }
                    ),
                    LineGroupTable(selectedGroupId, params.toolParam.lineManagerStateRef),
                    LineGroupDetailsTable(selectedGroupId, params.toolParam.lineManagerStateRef),
                    LineGroupStatChart(selectedGroupId),
                  },
                }
              ),
            }
          ),
          builtin.FloatingLayout(
            {
              children = {
                builtin.FloatingLayoutChild(
                  {
                    item = react.CallOriginalRecipe(manager_window.ManagerWindowContent, params),
                  }
                ),
                builtin.FloatingLayoutChild(
                  {
                    h = 0.68,
                    v = 0.056,
                    overflowMode = builtin.type.FloatingLayoutOverflowMode.Overflow,
                    item = builtin.BoxLayout(
                      {
                        orientation = builtin.type.Orientation.Horizontal,
                        children = {
                          AssignLineToGroupButton(params, selectedGroupId),
                          CreateLineGroupButton(params),
                        },
                      }
                    ),
                  }
                ),
              },
            }
          ),
        },
      }
    )
  end
)

local function extendOriginalLineManagerWindow(replacementApi: ReactReplacementApi)
  replacementApi.ReplaceRecipe(manager_window.ManagerWindowContent, ManagerContentReplacement)
end

return {
  doReplaceFn = extendOriginalLineManagerWindow,
}
