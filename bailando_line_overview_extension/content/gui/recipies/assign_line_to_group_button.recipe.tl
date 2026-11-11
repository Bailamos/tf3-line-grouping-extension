local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local AssignLineToGroupButton = react.RegisterRecipe(
  "AssignLineToGroupButton",
  function(
    _params: ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>,
    selectedGroupIdState: ReactStateT<integer>
  ): TreeNodeId
    local selectedGroupIdMirror = react.useMirrorState(selectedGroupIdState)
    return builtin.FloatingLayout(
      {
        children = {
          builtin.Button(
            {
              meta = {
                class = "primary, fixed-size-button, btn-new-line",
                tooltip = "Add selected lines to selected group",
                enabled = selectedGroupIdMirror:old() ~= -1,
              },
              content = builtin.BoxLayout(
                {
                  orientation = builtin.type.Orientation.Horizontal,
                  children = {
                    builtin.ImageView(
                      {
                        path = "bailando_line_overview_extension::/gui/icons/line_group_assign.tga",
                        scaling = builtin.type.ImageViewScaling.AutoFit,
                      }
                    ),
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

return AssignLineToGroupButton
