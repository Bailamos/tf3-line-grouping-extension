local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local manager_window = ug_require("::/gui/line_vehicle_mgmt/manager_window.tl") as ManagerWindow
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local LineGroupTable = ug_require("bailando_line_group_manager_extension::/gui/recipies/line_group_table.recipe.tl")
  as Recipe4<ReactStateT<integer>, ReactRefT<LineManagerState>, ReactRefT<VehicleManagerState>, GameContext>
local LineGroupStatChart = ug_require(
  "bailando_line_group_manager_extension::/gui/recipies/line_group_stats_chart.recipe.tl"
) as Recipe<ReactStateT<integer>>
local CreateLineGroupButton = ug_require(
  "bailando_line_group_manager_extension::/gui/recipies/create_line_group_button.recipe.tl"
) as Recipe<ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>>
local AssignLineToGroupButton = ug_require(
  "bailando_line_group_manager_extension::/gui/recipies/assign_line_to_group_button.recipe.tl"
) as Recipe2<ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>, ReactStateT<integer>>

local ManagerContentReplacement = react.RegisterRecipe(
  "LineGroupManagerContentReplacement",
  function(params: ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>): TreeNodeId
    local selectedGroupId = react.useState(-1) as ReactStateT<integer>
    local showLineGroupPanel = react.useState(true)

    local shouldShowPanel = showLineGroupPanel:old()
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Horizontal,
        children = {
          builtin.Component(
            {
              meta = {class = "line-group-sidebar"},
              layout = builtin.BoxLayout(
                {
                  id = "line-group-tables-container",
                  orientation = builtin.type.Orientation.Vertical,
                  children = {
                    builtin.Component(
                      {
                        meta = {id = "line-group-header-layout-wrapper"},
                        layout = builtin.BoxLayout(
                          {
                            orientation = builtin.type.Orientation.Horizontal,
                            children = {
                              shouldShowPanel
                                and builtin.Button(
                                  {
                                    meta = {class = "primary", tooltip = "Hide line group manager"},
                                    content = {text = ">", meta = {class = "font-scale-body"}},
                                    onClick = function()
                                      local isPanelHidden = showLineGroupPanel:old()
                                      showLineGroupPanel:set(not isPanelHidden)
                                    end,
                                  }
                                ) or builtin.Button(
                                {
                                  meta = {
                                    class = "primary",
                                    tooltip = "Open line group manager",
                                  },
                                  content = builtin.TextView({text = "<", meta = {class = "font-scale-body"}}),
                                  onClick = function()
                                    local isPanelHidden = showLineGroupPanel:old()
                                    showLineGroupPanel:set(not isPanelHidden)
                                  end,
                                }
                              ),
                              shouldShowPanel
                                and builtin.TextView(
                                  {
                                    text = "Line Group Manager",
                                    meta = {
                                      class = "font-scale-headline",
                                    },
                                  }
                                ) or nil,
                            },
                          }
                        ),
                      }
                    ),
                    shouldShowPanel
                      and LineGroupTable(
                        selectedGroupId,
                        params.toolParam.lineManagerStateRef,
                        params.toolParam.vehicleManagerStateRef,
                        params.toolParam.gameCtx
                      ) or nil,
                    shouldShowPanel and LineGroupStatChart(selectedGroupId) or nil,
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
                    h = 0.851,
                    v = 0.015,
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
