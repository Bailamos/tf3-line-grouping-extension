local function getAllLineGroups(): {integer: LineGroup}
  local entity = api.engine.system.gameScriptSystem.getEntityForGameScript(
    "bailando_line_group_manager_extension::/gui/line_groups.gs"
  )

  if not entity or entity < 0 then
    return {}
  end

  local component: Engine.Component.GameScript<table> = api.engine.getComponent(
    entity, api.type.ComponentType.GAME_SCRIPT
  )

  if not component then
    return {}
  end

  local state = component.state as {string: {integer: LineGroup}}
  local lineGroups = state.lineGroups

  return lineGroups or {}
end

local function getAllLineGroupsIds(): {integer}
  local lineGroups = getAllLineGroups()
  local lineGroupsIds: {integer} = {}

  for id, _ in pairs(lineGroups) do
    lineGroupsIds[#lineGroupsIds + 1] = id
  end

  return lineGroupsIds
end

local function getLineIdsForGroup(groupId: integer): {integer}
  local lineGroups = getAllLineGroups()

  if lineGroups[groupId] then
    return lineGroups[groupId].lines
  end

  return {}
end

local function getLineGroupDisplayName(searchedId: integer): string
  local lineGroups = getAllLineGroups()
  local searchedGroups = lineGroups[searchedId]

  if not searchedGroups then
    return nil
  end

  if searchedGroups.name then
    return searchedGroups.name
  end

  local lines = searchedGroups.lines

  if lines == nil then
    return nil
  end

  local lineNames: {string} = {}
  for _, lineId in ipairs(lines) do
    local lineName = api.engine.util.getEntityName(lineId)
    if lineName then
      lineNames[#lineNames + 1] = lineName
    end
  end

  return "Group " .. searchedId
end

local function getLineGroupSize(searchedId: integer): integer
  local lineGroups = getAllLineGroups()
  local searchedGroups = lineGroups[searchedId]

  return #searchedGroups.lines
end

local function getGroupsForLine(lineId: integer): {integer: boolean}
  local lineGroups = getAllLineGroups()
  local groups: {integer: boolean} = {}

  for groupId, group in pairs(lineGroups) do
    for _, id in ipairs(group.lines) do
      if id == lineId then
        groups[groupId] = true
        break
      end
    end
  end

  return groups
end

return {
  getAllLineGroupsIds = getAllLineGroupsIds,
  getLineGroupDisplayName = getLineGroupDisplayName,
  getLineIdsForGroup = getLineIdsForGroup,
  getLineGroupSize = getLineGroupSize,
  getGroupsForLine = getGroupsForLine,
}
