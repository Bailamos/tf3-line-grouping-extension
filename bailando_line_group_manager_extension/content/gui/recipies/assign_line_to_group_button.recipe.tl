local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local AssignLineToGroupButton = react.RegisterRecipe(
  "AssignLineToGroupButton",
  function(
    params: ToolReactUtil.ToolWindowParamPayload<ManagerWindow.ManagerToolParam>,
    selectedGroupIdState: ReactStateT<integer>
  ): TreeNodeId
    local selectedGroupIdMirror = react.useMirrorState(selectedGroupIdState)

    local addLinesToGroup = function()
      local state = params.toolParam.lineManagerStateRef:get()
      local selectedLines = state.lineListEntitiesSelected
      local selectedLineIds = {}

      for i, lineEntity in ipairs(selectedLines) do
        selectedLineIds[i] = lineEntity.entity
      end

      api.cmd.sendCommand(
        api.cmd.makeScriptingSendEventCmd(
          "",
          "bailando.lineManagerExtension",
          "bailando.addLinesToGroup",
          {lineIds = selectedLineIds, groupId = selectedGroupIdMirror:old()}
        )
      )
    end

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
                        path = "bailando_line_group_manager_extension::/gui/icons/line_group_assign.tga",
                        scaling = builtin.type.ImageViewScaling.AutoFit,
                      }
                    ),
                  },
                }
              ),
              onClick = addLinesToGroup,
            }
          ),
        },
      }
    )
  end
)

return AssignLineToGroupButton
