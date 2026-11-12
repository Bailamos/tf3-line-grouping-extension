local record LineGroupRepository
  nextId: integer
  lineGroups: {integer: LineGroup}

  addLineToGroup: function(this: LineGroupRepository, lines: {integer}): nil
  addLinesToGroup: function(this: LineGroupRepository, groupId: integer, lines: {integer}): nil
  renameGroup: function(this: LineGroupRepository, groupId: integer, newName: string): nil
  deleteGroup: function(this: LineGroupRepository, groupId: integer): nil
  removeLineFromGroup: function(this: LineGroupRepository, groupId: integer, line: integer): nil
end

function LineGroupRepository:new(): LineGroupRepository
  return setmetatable(
    {
      nextId = 1,
      lineGroups = {},
    } as LineGroupRepository,
    {__index = LineGroupRepository}
  )
end

function LineGroupRepository:addLineToGroup(lines: {integer}): nil
  self.lineGroups[self.nextId] = {lines = lines}
  self.nextId = self.nextId + 1
end

function LineGroupRepository:addLinesToGroup(groupId: integer, lines: {integer}): nil
  local group = self.lineGroups[groupId]
  if group == nil then
    return
  end

  local existingLines: {integer: boolean} = {}
  for _, lineId in ipairs(group.lines) do
    existingLines[lineId] = true
  end

  for _, lineId in ipairs(lines) do
    if not existingLines[lineId] then
      table.insert(group.lines, lineId)
      existingLines[lineId] = true
    end
  end
end

function LineGroupRepository:renameGroup(groupId: integer, newName: string): nil
  self.lineGroups[groupId].name = newName
end

function LineGroupRepository:deleteGroup(groupId: integer): nil
  self.lineGroups[groupId] = nil
end

function LineGroupRepository:removeLineFromGroup(groupId: integer, lineToRemove: integer): nil
  for current, line in ipairs(self.lineGroups[groupId].lines) do
    if line == lineToRemove then
      table.remove(self.lineGroups[groupId].lines, current)
      return
    end
  end
end

local record AddLineToGroupPayload
  lines: {integer}
  groupName: string
end

local record RenameLineGroupPayload
  groupId: integer
  newName: string
end

local record DeleteGroupPayload
  groupId: integer
end

local record RemoveLineFromGroupPayload
  groupId: integer
  lineId: integer
end

local record AddLinesToGroupPayload
  groupId: integer
  lineIds: {integer}
end

local function getRepository(state: GameScriptState<LineGroupRepository>): LineGroupRepository
  local repository = state:get() or LineGroupRepository:new()
  if getmetatable(repository) == nil then
    setmetatable(repository, {__index = LineGroupRepository})
  end

  return repository
end

local function ensureRepositoryIsInit(state: GameScriptState<LineGroupRepository>): nil
  local repository = state:get()
  if repository == nil or repository.lineGroups == nil then
    repository = LineGroupRepository:new()

    state:set(repository)
  end
end

local function syncDeletedLines(state: GameScriptState<LineGroupRepository>): nil
  local repository = getRepository(state)
  local changed = false

  for _, group in pairs(repository.lineGroups) do
    for i = #group.lines, 1, -1 do
      if not api.engine.entityExists(group.lines[i]) then
        table.remove(group.lines, i)
        changed = true
      end
    end
  end

  if changed then
    state:set(repository)
  end
end

local script: GameScript<LineGroupRepository> = {
  update = function(_userParams: table, state: GameScriptState<LineGroupRepository>, _dt: number): any
    ensureRepositoryIsInit(state)
    syncDeletedLines(state)
    if not state:hasEventSubscriptions() then
      state:subscribeToEvent("bailando.assignLineToGroup")
      state:subscribeToEvent("bailando.clearAllGroups")
      state:subscribeToEvent("bailando.renameGroup")
      state:subscribeToEvent("bailando.deleteGroup")
      state:subscribeToEvent("bailando.removeLineFromGroup")
      state:subscribeToEvent("bailando.addLinesToGroup")
    end
  end,
  handleEvent = function(
    _userParams: table,
    state: GameScriptState<LineGroupRepository>,
    _eventSenderId: string,
    eventDestinationId: string,
    eventName: string,
    eventPayload: table
  ): any
    if eventDestinationId ~= "bailando.lineManagerExtension" then
      return
    end

    if eventName == "bailando.assignLineToGroup" then
      local payload = eventPayload as AddLineToGroupPayload
      if payload.groupName == "" or #payload.lines == 0 then
        debugPrint("Group name or line not selected!")
        return
      end

      local lineGroupRepository = getRepository(state)

      lineGroupRepository:addLineToGroup(payload.lines)

      state:set(lineGroupRepository)
      debugPrint(lineGroupRepository)
      return
    end

    if eventName == "bailando.clearAllGroups" then
      local lineGroupRepository = getRepository(state)

      lineGroupRepository.lineGroups = {}

      state:set(lineGroupRepository)
      debugPrint(lineGroupRepository)

      return
    end

    if eventName == "bailando.renameGroup" then
      local payload = eventPayload as RenameLineGroupPayload
      if payload.newName == nil or payload.groupId == nil then
        debugPrint("New group name or group id not provided!")
        return
      end
      local lineGroupRepository = getRepository(state)

      lineGroupRepository:renameGroup(payload.groupId, payload.newName)
      state:set(lineGroupRepository)

      return
    end

    if eventName == "bailando.deleteGroup" then
      local payload = eventPayload as DeleteGroupPayload
      if payload.groupId == nil then
        debugPrint("Group id not provided!")
        return
      end
      local lineGroupRepository = getRepository(state)

      lineGroupRepository:deleteGroup(payload.groupId)
      state:set(lineGroupRepository)

      return
    end

    if eventName == "bailando.removeLineFromGroup" then
      local payload = eventPayload as RemoveLineFromGroupPayload
      if payload.groupId == nil then
        debugPrint("Group id not provided!")
        return
      end
      local lineGroupRepository = getRepository(state)

      lineGroupRepository:removeLineFromGroup(payload.groupId, payload.lineId)
      state:set(lineGroupRepository)

      return
    end

    if eventName == "bailando.addLinesToGroup" then
      local payload = eventPayload as AddLinesToGroupPayload
      if payload.groupId == nil or payload.lineIds == nil then
        debugPrint("Group id or line ids not provided!")
        return
      end
      local lineGroupRepository = getRepository(state)

      lineGroupRepository:addLinesToGroup(payload.groupId, payload.lineIds)
      state:set(lineGroupRepository)

      return
    end

    debugPrint("Unknown event: ", eventName)
  end,
}

return script
