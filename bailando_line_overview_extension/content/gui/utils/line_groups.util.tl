local function getLineGroups(): {integer: LineGroup}
  local entity = api.engine.system.gameScriptSystem.getEntityForGameScript(
    "bailando_line_overview_extension::/gui/line_groups.gs"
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

local function getGroups(): {integer}
  local lineGroups = getLineGroups()
  local lineGroupsIds: {integer} = {}

  for id, _ in pairs(lineGroups) do
    lineGroupsIds[#lineGroupsIds + 1] = id
  end

  return lineGroupsIds
end

local function getGroupById(searchedId: integer): string
  local lineGroups = getLineGroups()

  if lineGroups[searchedId] then
    local names: {string} = {}
    for _, lineId in ipairs(lineGroups[searchedId].lines) do
      local name = api.engine.util.getEntityName(lineId)
      if name then
        names[#names + 1] = name
      end
    end
    return table.concat(names, ",")
  end

  return ""
end

local function getLinesForGroup(groupId: integer): {integer}
  local lineGroups = getLineGroups()

  if lineGroups[groupId] then
    return lineGroups[groupId].lines
  end

  return {}
end

local function getGroupNameById(searchedId: integer): string
  local lineGroups = getLineGroups()
  local searchedGroups = lineGroups[searchedId]

  if searchedGroups.name then
    return searchedGroups.name
  end

  local lines = getGroupById(searchedId)

  if lines == nil then
    return nil
  end

  return "Group " .. searchedId .. " (" .. lines .. ")"
end

return {
  getGroups = getGroups,
  getGroupById = getGroupById,
  getGroupNameById = getGroupNameById,
  getLinesForGroup = getLinesForGroup,
}
