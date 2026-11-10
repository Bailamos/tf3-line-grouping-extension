local record LineGroupRepository
  nextId: integer
  lineGroups: {integer: LineGroup}

  addLineToGroup: function(this: LineGroupRepository, lines: {integer}): nil
  renameGroup: function(this: LineGroupRepository, groupId: integer, newName: string): nil
  deleteGroup: function(this: LineGroupRepository, groupId: integer): nil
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

function LineGroupRepository:renameGroup(groupId: integer, newName: string): nil
  self.lineGroups[groupId].name = newName
end

function LineGroupRepository:deleteGroup(groupId: integer): nil
  self.lineGroups[groupId] = nil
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

local script: GameScript<LineGroupRepository> = {
  update = function(_userParams: table, state: GameScriptState<LineGroupRepository>, _dt: number): any
    ensureRepositoryIsInit(state)

    if not state:hasEventSubscriptions() then
      state:subscribeToEvent("bailando.assignLineToGroup")
      state:subscribeToEvent("bailando.clearAllGroups")
      state:subscribeToEvent("bailando.renameGroup")
    end
    state:subscribeToEvent("bailando.deleteGroup")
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

    debugPrint("Unknown event: ", eventName)
  end,
}

return script
