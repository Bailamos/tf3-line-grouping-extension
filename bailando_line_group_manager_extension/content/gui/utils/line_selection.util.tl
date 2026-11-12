local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl") as LineGroupsUtil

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

local function deselectLine(lineId: integer, lineManagerStateRef: ReactRefT<LineManagerState>): nil
  local state = lineManagerStateRef:get()
  local selected: {EntityUtil.EntityAndRevision} = {}
  local unselected: {EntityUtil.EntityAndRevision} = {}
  for _, line in ipairs(state.lineListEntitiesUnselected) do
    unselected[#unselected + 1] = line
  end
  for _, line in ipairs(state.lineListEntitiesSelected) do
    if line.entity == lineId then
      unselected[#unselected + 1] = line
    else
      selected[#selected + 1] = line
    end
  end
  lineManagerStateRef:set({
    lineListEntitiesSelected = selected,
    lineListEntitiesUnselected = unselected,
    depotListEntitiesSelected = state.depotListEntitiesSelected,
    depotListEntitiesUnselected = state.depotListEntitiesUnselected,
  })
end

return {
  selectGroupLines = selectGroupLines,
  deselectLine = deselectLine,
}
